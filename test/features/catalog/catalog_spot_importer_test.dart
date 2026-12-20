import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/features/catalog/models/catalog_models.dart';
import 'package:trip_planner/features/catalog/services/catalog_spot_importer.dart';
import 'package:trip_planner/features/library/repositories/place_repository.dart';
import 'package:trip_planner/features/library/services/anitabi_import.dart';

NearbyWorkHit _hit({
  required String workId,
  required String title,
  String? localizedTitle,
  String? area,
  String? nearestSpotName,
  double distance = 120,
}) =>
    NearbyWorkHit(
      work: CatalogWorkSummary(
        workId: workId,
        title: title,
        localizedTitle: localizedTitle,
        area: area,
        source: CatalogSourceKind.anitabi,
      ),
      matchedSpotCount: 2,
      minDistanceMeters: distance,
      nearestLat: 34.89,
      nearestLng: 135.80,
      nearestSpotName: nearestSpotName,
    );

void main() {
  group('catalog_spot_importer helpers', () {
    test('catalogSpotPlaceKey prefixes by source kind', () {
      const spot = CatalogSpot(id: '42', workId: 'w1', name: 'Uji Bridge', lat: 34.89, lng: 135.80);
      expect(catalogSpotPlaceKey(spot, CatalogSourceKind.anitabi), 'anitabi:42');
      expect(catalogSpotPlaceKey(spot, CatalogSourceKind.bangumi), 'anitabi:42');
      expect(catalogSpotPlaceKey(spot, CatalogSourceKind.curatedRoutes), 'route:42');
    });

    test('filterNearbyWorkHits matches Trad/Simp Chinese, JP, EN, area, and spot name', () {
      final hits = [
        _hit(
          workId: '115908',
          title: '響け！ユーフォニアム',
          localizedTitle: '吹响吧！上低音号',
          area: '宇治',
          nearestSpotName: '宇治橋',
        ),
        _hit(
          workId: '2',
          title: 'Bocchi the Rock!',
          localizedTitle: '孤独摇滚！',
          area: 'Shimokitazawa',
          nearestSpotName: 'STARRY',
        ),
      ];

      // Traditional Chinese query matching Simplified localizedTitle.
      expect(filterNearbyWorkHits(hits, '吹響').map((h) => h.work.workId), ['115908']);
      expect(filterNearbyWorkHits(hits, '孤獨搖滾').map((h) => h.work.workId), ['2']);
      // Simplified query matching Traditional spot name.
      expect(filterNearbyWorkHits(hits, '宇治桥').map((h) => h.work.workId), ['115908']);
      // Case-insensitive English area / spot matching.
      expect(filterNearbyWorkHits(hits, 'shimokitazawa').map((h) => h.work.workId), ['2']);
      expect(filterNearbyWorkHits(hits, 'starry').map((h) => h.work.workId), ['2']);
      // Empty query returns all hits.
      expect(filterNearbyWorkHits(hits, '   '), hasLength(2));
    });

    test('sortSpotsByDistance sorts ascending and tags withinRadius', () {
      const spots = [
        CatalogSpot(id: 'far', workId: 'w', name: 'Far Spot', lat: 34.95, lng: 135.80),
        CatalogSpot(id: 'near_b', workId: 'w', name: 'B Spot', lat: 34.8904, lng: 135.8077),
        CatalogSpot(id: 'near_a', workId: 'w', name: 'A Spot', lat: 34.8904, lng: 135.8077),
      ];
      final sorted = sortSpotsByDistance(
        spots: spots,
        lat: 34.8904,
        lng: 135.8077,
        radiusMeters: 2000,
      );
      expect(sorted.map((t) => t.spot.id), ['near_a', 'near_b', 'far']);
      expect(sorted.map((t) => t.withinRadius), [true, true, false]);
    });

    test('formatExploreDistance switches between m and km', () {
      expect(formatExploreDistance(0), '0 m');
      expect(formatExploreDistance(420.4), '420 m');
      expect(formatExploreDistance(999.4), '999 m');
      expect(formatExploreDistance(1000), '1.0 km');
      expect(formatExploreDistance(2450), '2.5 km');
    });
  });

  group('importCatalogSpots', () {
    late AppDatabase db;
    late DriftPlaceRepository places;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      places = DriftPlaceRepository(db);
    });
    tearDown(() => db.close());

    test('imports Anitabi spots via AnitabiImport with bangumiId and preserves existing facts', () async {
      await db.into(db.places).insert(PlacesCompanion.insert(
            placeKey: 'anitabi:old',
            name: 'Custom Name',
            lat: 34.89,
            lng: 135.80,
            visibility: const Value('trip_only'),
          ));

      const work = CatalogWorkSummary(
        workId: '115908',
        title: '響け！ユーフォニアム',
        source: CatalogSourceKind.anitabi,
      );
      final summary = await importCatalogSpots(
        places: places,
        work: work,
        spots: const [
          CatalogSpot(
            id: 'new1',
            workId: '115908',
            name: '宇治橋',
            localizedName: '宇治桥',
            lat: 34.8935,
            lng: 135.8075,
            episode: '1',
            seconds: 90,
            imageUrl: 'https://image.anitabi.cn/1.jpg',
          ),
          CatalogSpot(
            id: 'old',
            workId: '115908',
            name: '朝霧橋',
            localizedName: '朝雾桥',
            lat: 34.89,
            lng: 135.80,
          ),
        ],
        pending: PendingFrames.inMemory(),
        download: (url) async => '/frames/1.jpg',
      );
      await summary.frames;

      expect((summary.added, summary.alreadySaved), (1, 1));
      final added = (await places.getPlace('anitabi:new1'))!;
      expect(added.name, '宇治橋');
      expect(added.chineseName, '宇治桥');
      expect(added.visibility, 'saved');

      final existing = (await places.getPlace('anitabi:old'))!;
      expect(existing.name, 'Custom Name', reason: 'existing user facts stay intact');
      expect(existing.visibility, 'saved', reason: 'trip_only promoted to saved');
      expect(existing.chineseName, '朝雾桥');

      final label = (await places.getLabels(kind: 'anime')).single;
      expect(label.bangumiId, '115908');
      expect((await places.getReferenceImagesForPlace('anitabi:new1')).single.localPath, '/frames/1.jpg');
    });

    test('imports curated route spots with route: prefix and no bogus bangumiId', () async {
      await db.into(db.places).insert(PlacesCompanion.insert(
            placeKey: 'route:r1:1',
            name: 'User Renamed Spot',
            lat: 34.89,
            lng: 135.80,
            visibility: const Value('trip_only'),
          ));

      const work = CatalogWorkSummary(
        workId: 'route:uji-walk',
        title: 'Uji Walk',
        source: CatalogSourceKind.curatedRoutes,
      );
      final summary = await importCatalogSpots(
        places: places,
        work: work,
        spots: const [
          CatalogSpot(
            id: 'r1:0',
            workId: 'route:uji-walk',
            name: 'Uji Station',
            lat: 34.8904,
            lng: 135.8077,
            imageUrl: 'https://example.org/station.jpg',
            source: 'Trip Planner',
          ),
          CatalogSpot(
            id: 'r1:1',
            workId: 'route:uji-walk',
            name: 'Daikichiyama',
            localizedName: '大吉山',
            lat: 34.891,
            lng: 135.815,
          ),
        ],
        download: (url) async => '/frames/station.jpg',
      );
      await summary.frames;

      expect((summary.added, summary.alreadySaved, summary.withoutLocation), (1, 1, 0));
      final added = (await places.getPlace('route:r1:0'))!;
      expect(added.visibility, 'saved');
      expect(added.source, 'Trip Planner');
      final existing = (await places.getPlace('route:r1:1'))!;
      expect(existing.name, 'User Renamed Spot');
      expect(existing.visibility, 'saved');
      expect(existing.chineseName, '大吉山');

      final label = (await places.getLabels(kind: 'anime')).single;
      expect(label.bangumiId, isNull, reason: 'curated routes must not carry a bogus bangumiId');
      expect((await places.getReferenceImagesForPlace('route:r1:0')).single.localPath, '/frames/station.jpg');
    });
  });
}
