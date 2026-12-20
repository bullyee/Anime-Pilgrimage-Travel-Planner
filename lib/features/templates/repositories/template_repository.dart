import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../routes/models/example_route.dart';
import '../../trip/models/stop_group.dart' show clampText;
import '../models/published_template.dart';

/// Thrown when a template cannot be published because it fails local validation.
class TemplateValidationException implements Exception {
  final String message;
  const TemplateValidationException(this.message);

  @override
  String toString() => message;
}

/// Thrown when a unique 6-character template code could not be allocated.
class TemplateCollisionException implements Exception {
  const TemplateCollisionException();

  @override
  String toString() => 'Could not allocate a unique template code. Please try again.';
}

/// Abstract repository for user-published route templates.
abstract class TemplateRepository {
  Future<PublishedTemplate> publishTemplate({
    required String authorId,
    required String authorName,
    String? sourceTripHash,
    required ExampleRoute route,
    String? area,
    String? coverUrl,
  });

  Future<PublishedTemplate> republishTemplate({
    required String code,
    required String authorId,
    required String authorName,
    String? sourceTripHash,
    required ExampleRoute route,
    String? area,
    String? coverUrl,
    required PublishedTemplate existing,
  });

  Future<void> unpublishTemplate({required String code});

  Future<PublishedTemplate?> getTemplate(String code);

  Future<List<PublishedTemplate>> listPublishedTemplates({int limit = 100});

  Future<List<PublishedTemplate>> listMyTemplates(String authorId, {int limit = 50});

  Future<void> incrementCopyCount(String code);

  Future<void> reportTemplate({
    required String code,
    required String reporterId,
    required TemplateReportReason reason,
    String? note,
  });
}

void _validateTemplateForUpload(PublishedTemplate template) {
  if (template.title.trim().isEmpty) {
    throw const TemplateValidationException('Please enter a route title.');
  }
  if (template.placeCount < 1) {
    throw const TemplateValidationException('Add at least one place before publishing.');
  }
  if (template.placeCount > maxTemplatePlaces) {
    throw const TemplateValidationException('This route has too many places to publish (max $maxTemplatePlaces).');
  }
  if (template.frameCount > maxTemplateFrames) {
    throw const TemplateValidationException('This route has too many frames to publish (max $maxTemplateFrames).');
  }
  final encodedLength = jsonEncode(template.route.toJson()).length;
  if (encodedLength > maxTemplateRouteJsonLength) {
    throw const TemplateValidationException('This route is too large to publish as a single template.');
  }
}

/// Firestore-backed [TemplateRepository] operating on `templates/{code}`.
class FirestoreTemplateRepository implements TemplateRepository {
  final FirebaseFirestore _firestore;
  final String Function() _codeGenerator;

  FirestoreTemplateRepository(
    this._firestore, {
    String Function()? codeGenerator,
  }) : _codeGenerator = codeGenerator ?? generateTemplateCode;

  CollectionReference<Map<String, dynamic>> get _templates => _firestore.collection('templates');

  @override
  Future<PublishedTemplate> publishTemplate({
    required String authorId,
    required String authorName,
    String? sourceTripHash,
    required ExampleRoute route,
    String? area,
    String? coverUrl,
  }) async {
    final safeAuthorName = authorName.trim().isEmpty ? 'Pilgrim' : authorName.trim();
    for (var attempt = 0; attempt < 5; attempt++) {
      final code = _codeGenerator().toUpperCase();
      final docRef = _templates.doc(code);
      final existing = await docRef.get();
      if (existing.exists) continue;

      final template = PublishedTemplate.fromRoute(
        code: code,
        authorId: authorId,
        authorName: safeAuthorName,
        sourceTripHash: sourceTripHash,
        route: route,
        area: area,
        coverUrl: coverUrl,
      );
      _validateTemplateForUpload(template);

      final payload = template.toFirestore(
        createdAtValue: FieldValue.serverTimestamp(),
        updatedAtValue: FieldValue.serverTimestamp(),
      );
      try {
        await docRef.set(payload);
        return template;
      } on FirebaseException catch (e) {
        // A racing client may have created the same code first (update denied).
        if (e.code == 'already-exists' || e.code == 'permission-denied') {
          final check = await docRef.get().catchError((_) => existing);
          if (check.exists) continue;
        }
        rethrow;
      }
    }
    throw const TemplateCollisionException();
  }

  @override
  Future<PublishedTemplate> republishTemplate({
    required String code,
    required String authorId,
    required String authorName,
    String? sourceTripHash,
    required ExampleRoute route,
    String? area,
    String? coverUrl,
    required PublishedTemplate existing,
  }) async {
    final upperCode = code.toUpperCase();
    final safeAuthorName = authorName.trim().isEmpty ? existing.authorName : authorName.trim();
    final template = PublishedTemplate.fromRoute(
      code: upperCode,
      authorId: authorId,
      authorName: safeAuthorName,
      sourceTripHash: sourceTripHash ?? existing.sourceTripHash,
      route: route,
      area: area,
      coverUrl: coverUrl,
      copyCount: existing.copyCount,
      hidden: existing.hidden,
      createdAt: existing.createdAt,
    );
    _validateTemplateForUpload(template);

    final payload = template.toFirestore(
      createdAtValue: Timestamp.fromDate(existing.createdAt),
      updatedAtValue: FieldValue.serverTimestamp(),
    );
    await _templates.doc(upperCode).set(payload);
    return template;
  }

  @override
  Future<void> unpublishTemplate({required String code}) async {
    final upperCode = code.toUpperCase();
    if (!isTemplateCode(upperCode)) {
      throw const TemplateValidationException('Invalid template code.');
    }
    await _templates.doc(upperCode).delete();
  }

  @override
  Future<PublishedTemplate?> getTemplate(String code) async {
    final upperCode = code.toUpperCase();
    if (!isTemplateCode(upperCode)) return null;
    final snap = await _templates.doc(upperCode).get();
    final data = snap.data();
    if (!snap.exists || data == null) return null;
    return PublishedTemplate.fromFirestore(snap.id, data);
  }

  @override
  Future<List<PublishedTemplate>> listPublishedTemplates({int limit = 100}) async {
    final snap = await _templates.where('hidden', isEqualTo: false).limit(limit).get();
    return _decodeSnapshot(snap);
  }

  @override
  Future<List<PublishedTemplate>> listMyTemplates(String authorId, {int limit = 50}) async {
    final snap = await _templates.where('authorId', isEqualTo: authorId).limit(limit).get();
    return _decodeSnapshot(snap);
  }

  List<PublishedTemplate> _decodeSnapshot(QuerySnapshot<Map<String, dynamic>> snap) {
    final out = <PublishedTemplate>[];
    for (final doc in snap.docs) {
      try {
        out.add(PublishedTemplate.fromFirestore(doc.id, doc.data()));
      } catch (_) {
        // Skip malformed documents so one corrupt entry never breaks browsing.
      }
    }
    return out;
  }

  @override
  Future<void> incrementCopyCount(String code) async {
    final upperCode = code.toUpperCase();
    if (!isTemplateCode(upperCode)) return;
    await _templates.doc(upperCode).update({'copyCount': FieldValue.increment(1)});
  }

  @override
  Future<void> reportTemplate({
    required String code,
    required String reporterId,
    required TemplateReportReason reason,
    String? note,
  }) async {
    final upperCode = code.toUpperCase();
    if (!isTemplateCode(upperCode)) {
      throw const TemplateValidationException('Invalid template code.');
    }
    final trimmedNote = note?.trim();
    final safeNote = (trimmedNote == null || trimmedNote.isEmpty)
        ? null
        : clampText(trimmedNote, maxTemplateReportNoteLength);
    await _templates.doc(upperCode).collection('reports').doc(reporterId).set({
      'templateCode': upperCode,
      'reporterId': reporterId,
      'reason': reason.wireValue,
      'note': safeNote,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
