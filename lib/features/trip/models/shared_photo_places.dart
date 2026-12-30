import '../../../core/database/database.dart';
import 'stop_group.dart';
import 'trip_photo.dart';

/// Finds the place of a trip a shared photo belongs to, among [stops]: every
/// stop of the trip, the deleted ones too, since a stop folded into another
/// is deleted but its photos now belong to the one it went into.
class TripStopLookup {
  final Map<String, Stop> _byId;

  TripStopLookup(Iterable<Stop> stops) : _byId = {for (final s in stops) s.id: s};

  /// [stopId]'s stop, or the one it was folded into; null when it's gone.
  Stop? live(String? stopId) {
    final seen = <String>{};
    var id = stopId;
    while (id != null && seen.add(id)) {
      final stop = _byId[id];
      if (stop == null) return null;
      if (stop.deletedAt == null) return stop;
      id = stop.mergedInto;
    }
    return null;
  }

  /// The stop for a photo of [stopId], else for one taken at [placeKey].
  Stop? stopFor({String? stopId, String? placeKey}) {
    if (live(stopId) case final stop?) return stop;
    if (placeKey == null) return null;
    Stop? folded;
    for (final stop in _byId.values) {
      if (stop.placeKey != placeKey) continue;
      if (stop.deletedAt == null) return stop;
      folded ??= live(stop.id);
    }
    return folded;
  }

  Stop? stopOf(TripPhoto photo) => stopFor(stopId: photo.stopId, placeKey: photo.placeKey);
}

/// Shared photos of one place of the trip; [stop] is null for photos whose
/// place isn't in the trip (any more).
typedef SharedPhotosAtPlace = ({Stop? stop, List<TripPhoto> photos});

/// The place's name: its group's, for stops not folded into one yet.
String placeNameOf(Stop stop) => stopGroup(stop) ?? stop.name;

/// [photos] (newest first) by the trip's places: the place with the newest
/// photo first, and the ones at no place of the trip last.
List<SharedPhotosAtPlace> groupSharedPhotosByPlace(List<TripPhoto> photos, TripStopLookup stops) {
  final groups = <String?, SharedPhotosAtPlace>{};
  for (final photo in photos) {
    final stop = stops.stopOf(photo);
    final key = stop == null ? null : (stopGroup(stop) ?? stop.id);
    groups.putIfAbsent(key, () => (stop: stop, photos: [])).photos.add(photo);
  }
  final elsewhere = groups.remove(null);
  return [...groups.values, ?elsewhere];
}

/// The shared [photos] of the place made of the stops [stopIds].
List<TripPhoto> sharedPhotosAt(List<TripPhoto> photos, TripStopLookup stops, Set<String> stopIds) =>
    [for (final p in photos) if (stopIds.contains(stops.stopOf(p)?.id)) p];
