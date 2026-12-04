import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// A user photo opted into a shared trip, stored in `tripsV2/{tripId}/photos/{photoId}`
/// with the image file hosted in the sharer's own Google Drive (`drive.file`).
@immutable
class TripPhoto {
  final String id;
  final String tripId;
  final String? placeKey;
  final String? stopId;
  final String? dayId;
  final String driveFileId;
  final String url;
  final String? caption;
  final String uploadedBy;
  final String? uploadedByName;
  final DateTime? takenAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TripPhoto({
    required this.id,
    required this.tripId,
    this.placeKey,
    this.stopId,
    this.dayId,
    required this.driveFileId,
    required this.url,
    this.caption,
    required this.uploadedBy,
    this.uploadedByName,
    this.takenAt,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Canonical direct-download URL for a Drive file shared by link.
  static String downloadUrlForFileId(String fileId) =>
      'https://drive.google.com/uc?export=download&id=$fileId';

  static DateTime _wholeMs(DateTime dt) => DateTime.fromMillisecondsSinceEpoch(dt.millisecondsSinceEpoch);

  /// Constructs a new shared [TripPhoto] normalized to whole-millisecond timestamps.
  factory TripPhoto.create({
    required String id,
    required String tripId,
    String? placeKey,
    String? stopId,
    String? dayId,
    required String driveFileId,
    String? url,
    String? caption,
    required String uploadedBy,
    String? uploadedByName,
    DateTime? takenAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final created = _wholeMs(createdAt ?? DateTime.now());
    final updated = _wholeMs(updatedAt ?? created);
    return TripPhoto(
      id: id,
      tripId: tripId,
      placeKey: placeKey,
      stopId: stopId,
      dayId: dayId,
      driveFileId: driveFileId,
      url: url ?? downloadUrlForFileId(driveFileId),
      caption: caption,
      uploadedBy: uploadedBy,
      uploadedByName: uploadedByName,
      takenAt: takenAt == null ? null : _wholeMs(takenAt),
      createdAt: created,
      updatedAt: updated,
    );
  }

  /// Timestamp used for chronological ordering and per-day grouping.
  DateTime get displayTime => takenAt ?? createdAt;

  TripPhoto copyWith({
    String? id,
    String? tripId,
    String? placeKey,
    String? stopId,
    String? dayId,
    String? driveFileId,
    String? url,
    String? caption,
    String? uploadedBy,
    String? uploadedByName,
    DateTime? takenAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TripPhoto(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    placeKey: placeKey ?? this.placeKey,
    stopId: stopId ?? this.stopId,
    dayId: dayId ?? this.dayId,
    driveFileId: driveFileId ?? this.driveFileId,
    url: url ?? this.url,
    caption: caption ?? this.caption,
    uploadedBy: uploadedBy ?? this.uploadedBy,
    uploadedByName: uploadedByName ?? this.uploadedByName,
    takenAt: takenAt ?? this.takenAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'tripId': tripId,
    if (placeKey != null) 'placeKey': placeKey,
    if (stopId != null) 'stopId': stopId,
    if (dayId != null) 'dayId': dayId,
    'driveFileId': driveFileId,
    'url': url,
    if (caption != null) 'caption': caption,
    'uploadedBy': uploadedBy,
    if (uploadedByName != null) 'uploadedByName': uploadedByName,
    if (takenAt != null) 'takenAt': Timestamp.fromDate(takenAt!),
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory TripPhoto.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic val, {DateTime? fallback}) {
      if (val is Timestamp) return _wholeMs(val.toDate());
      if (val is DateTime) return _wholeMs(val);
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      if (val is String) {
        final parsed = DateTime.tryParse(val);
        if (parsed != null) return _wholeMs(parsed);
      }
      return fallback ?? _wholeMs(DateTime.now());
    }

    final createdAt = parseDate(map['createdAt']);
    final updatedAt = parseDate(map['updatedAt'], fallback: createdAt);
    final takenAt = map['takenAt'] != null ? parseDate(map['takenAt']) : null;
    final driveFileId = map['driveFileId'] as String? ?? '';

    return TripPhoto(
      id: map['id'] as String? ?? '',
      tripId: map['tripId'] as String? ?? '',
      placeKey: map['placeKey'] as String?,
      stopId: map['stopId'] as String?,
      dayId: map['dayId'] as String?,
      driveFileId: driveFileId,
      url: (map['url'] as String?) ?? (driveFileId.isEmpty ? '' : downloadUrlForFileId(driveFileId)),
      caption: map['caption'] as String?,
      uploadedBy: map['uploadedBy'] as String? ?? '',
      uploadedByName: map['uploadedByName'] as String?,
      takenAt: takenAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TripPhoto &&
          id == other.id &&
          tripId == other.tripId &&
          placeKey == other.placeKey &&
          stopId == other.stopId &&
          dayId == other.dayId &&
          driveFileId == other.driveFileId &&
          url == other.url &&
          caption == other.caption &&
          uploadedBy == other.uploadedBy &&
          uploadedByName == other.uploadedByName &&
          takenAt == other.takenAt &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    tripId,
    placeKey,
    stopId,
    dayId,
    driveFileId,
    url,
    caption,
    uploadedBy,
    uploadedByName,
    takenAt,
    createdAt,
    updatedAt,
  );

  @override
  String toString() => 'TripPhoto(id: $id, tripId: $tripId, uploadedBy: $uploadedBy, driveFileId: $driveFileId)';
}

int _comparePhotosNewestFirst(TripPhoto a, TripPhoto b) {
  final byDisplay = b.displayTime.compareTo(a.displayTime);
  if (byDisplay != 0) return byDisplay;
  final byCreated = b.createdAt.compareTo(a.createdAt);
  if (byCreated != 0) return byCreated;
  return a.id.compareTo(b.id);
}

/// Groups [photos] by local calendar date of [TripPhoto.displayTime],
/// ordered newest day first and newest photo first within each day.
List<(DateTime, List<TripPhoto>)> groupTripPhotosByDay(List<TripPhoto> photos) {
  final groups = <DateTime, List<TripPhoto>>{};
  for (final photo in photos) {
    final t = photo.displayTime.toLocal();
    groups.putIfAbsent(DateTime(t.year, t.month, t.day), () => []).add(photo);
  }
  final out = [
    for (final entry in groups.entries) (entry.key, [...entry.value]..sort(_comparePhotosNewestFirst)),
  ];
  out.sort((a, b) => b.$1.compareTo(a.$1));
  return out;
}

/// Groups [photos] by [TripPhoto.placeKey], ordered by each group's newest
/// photo first, and newest photo first within each group.
List<(String?, List<TripPhoto>)> groupTripPhotosByPlace(List<TripPhoto> photos) {
  final groups = <String?, List<TripPhoto>>{};
  for (final photo in photos) {
    groups.putIfAbsent(photo.placeKey, () => []).add(photo);
  }
  final out = [
    for (final entry in groups.entries) (entry.key, [...entry.value]..sort(_comparePhotosNewestFirst)),
  ];
  out.sort((a, b) => _comparePhotosNewestFirst(a.$2.first, b.$2.first));
  return out;
}

/// Filters shared [photos] belonging to [stopId] (or matching [placeKey] when
/// [TripPhoto.stopId] is unset), sorted newest first.
List<TripPhoto> filterTripPhotosForStop(
  List<TripPhoto> photos, {
  required String stopId,
  String? placeKey,
}) {
  final matches = [
    for (final photo in photos)
      if (photo.stopId == stopId || (photo.stopId == null && placeKey != null && photo.placeKey == placeKey)) photo,
  ];
  matches.sort(_comparePhotosNewestFirst);
  return matches;
}
