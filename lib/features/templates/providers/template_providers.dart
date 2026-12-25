import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';
import '../models/published_template.dart';
import '../repositories/template_repository.dart';

final templateRepositoryProvider = Provider<TemplateRepository>((ref) {
  return FirestoreTemplateRepository(FirebaseFirestore.instance);
});

/// Public list of non-hidden user-published templates.
final publishedTemplatesProvider = FutureProvider.autoDispose<List<PublishedTemplate>>((ref) {
  return ref.watch(templateRepositoryProvider).listPublishedTemplates();
});

/// Templates published by the currently signed-in user (empty when signed out).
final myPublishedTemplatesProvider = FutureProvider.autoDispose<List<PublishedTemplate>>((ref) {
  final user = ref.watch(authStateChangesProvider).valueOrNull;
  if (user == null) return Future.value(const <PublishedTemplate>[]);
  return ref.watch(templateRepositoryProvider).listMyTemplates(user.uid);
});

/// A single published template by 6-character code (`null` if missing).
final publishedTemplateProvider = FutureProvider.autoDispose.family<PublishedTemplate?, String>((ref, code) {
  return ref.watch(templateRepositoryProvider).getTemplate(code);
});
