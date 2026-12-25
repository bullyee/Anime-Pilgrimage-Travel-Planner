import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:trip_planner/core/database/database.dart';

const _currentTableNames = [
  'places',
  'labels',
  'place_labels',
  'photos',
  'place_visits',
  'v10_reference_images',
  'trips',
  'trip_days',
  'stops',
  'stop_labels',
  'schedule_items',
  'trip_activities',
  'trip_views',
];

const _legacyTableNames = [
  'rois',
  'pois',
  'animes',
  'tags',
  'poi_animes',
  'poi_tags',
  'time_chunks',
  'reference_images',
  'media_assets',
];

/// Exact v0.1.0 (schema 5) DDL matching tag `v0.1.0:lib/core/database/tables.dart`.
void _createSchema5Tables(sqlite.Database raw) {
  raw.execute('''
    CREATE TABLE rois (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      description TEXT,
      is_offline_cached INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE animes (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      description TEXT,
      bangumi_id TEXT UNIQUE,
      created_at INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE tags (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      description TEXT,
      created_at INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE pois (
      id TEXT PRIMARY KEY,
      roi_id TEXT REFERENCES rois(id) ON DELETE SET NULL,
      name TEXT NOT NULL,
      description TEXT,
      address TEXT,
      lat REAL NOT NULL,
      lng REAL NOT NULL,
      business_hours TEXT,
      contact_info TEXT,
      cover_image_uri TEXT,
      created_at INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE poi_animes (
      poi_id TEXT NOT NULL REFERENCES pois(id) ON DELETE CASCADE,
      anime_id TEXT NOT NULL REFERENCES animes(id) ON DELETE CASCADE,
      PRIMARY KEY (poi_id, anime_id)
    );
    CREATE TABLE poi_tags (
      poi_id TEXT NOT NULL REFERENCES pois(id) ON DELETE CASCADE,
      tag_id TEXT NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
      PRIMARY KEY (poi_id, tag_id)
    );
    CREATE TABLE time_chunks (
      id TEXT PRIMARY KEY,
      poi_id TEXT NOT NULL REFERENCES pois(id),
      date TEXT,
      start_time TEXT,
      end_time TEXT,
      status TEXT NOT NULL DEFAULT 'backlog'
    );
    CREATE TABLE reference_images (
      id TEXT PRIMARY KEY,
      poi_id TEXT NOT NULL REFERENCES pois(id),
      local_uri TEXT NOT NULL,
      remote_url TEXT,
      metadata TEXT,
      created_at INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE media_assets (
      id TEXT PRIMARY KEY,
      poi_id TEXT NOT NULL REFERENCES pois(id),
      type TEXT NOT NULL,
      local_uri TEXT NOT NULL,
      remote_url TEXT,
      metadata TEXT,
      reference_image_id TEXT REFERENCES reference_images(id) ON DELETE SET NULL,
      created_at INTEGER NOT NULL DEFAULT 0
    );
  ''');
}

/// Exact v0.1.1 / v0.1.2 (schema 8) DDL matching tag `v0.1.1:lib/core/database/tables.dart`.
void _createSchema8Tables(sqlite.Database raw) {
  raw.execute('''
    CREATE TABLE rois (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      description TEXT,
      author_id TEXT NOT NULL,
      is_shared INTEGER NOT NULL DEFAULT 0,
      is_offline_cached INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL DEFAULT 0,
      cloud_version INTEGER NOT NULL DEFAULT 0,
      sync_lock_expires_at INTEGER
    );
    CREATE TABLE animes (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      description TEXT,
      bangumi_id TEXT UNIQUE,
      author_id TEXT NOT NULL,
      is_shared INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE tags (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      description TEXT,
      author_id TEXT NOT NULL,
      is_shared INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE pois (
      id TEXT PRIMARY KEY,
      roi_id TEXT REFERENCES rois(id) ON DELETE SET NULL,
      author_id TEXT NOT NULL,
      name TEXT NOT NULL,
      description TEXT,
      address TEXT,
      lat REAL NOT NULL,
      lng REAL NOT NULL,
      business_hours TEXT,
      contact_info TEXT,
      local_cover_image_path TEXT,
      remote_cover_image_url TEXT,
      created_at INTEGER NOT NULL DEFAULT 0,
      is_shared INTEGER NOT NULL DEFAULT 0,
      sort_order INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE poi_animes (
      poi_id TEXT NOT NULL REFERENCES pois(id) ON DELETE CASCADE,
      anime_id TEXT NOT NULL REFERENCES animes(id) ON DELETE CASCADE,
      PRIMARY KEY (poi_id, anime_id)
    );
    CREATE TABLE poi_tags (
      poi_id TEXT NOT NULL REFERENCES pois(id) ON DELETE CASCADE,
      tag_id TEXT NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
      PRIMARY KEY (poi_id, tag_id)
    );
    CREATE TABLE time_chunks (
      id TEXT PRIMARY KEY,
      poi_id TEXT NOT NULL REFERENCES pois(id),
      date TEXT,
      start_time TEXT,
      end_time TEXT,
      status TEXT NOT NULL DEFAULT 'backlog',
      sort_order INTEGER NOT NULL DEFAULT 0,
      duration INTEGER NOT NULL DEFAULT 60,
      transit_duration INTEGER NOT NULL DEFAULT 0,
      is_fixed_time INTEGER NOT NULL DEFAULT 0,
      author_id TEXT NOT NULL,
      is_shared INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL DEFAULT 0,
      sync_status INTEGER NOT NULL DEFAULT 0,
      is_deleted INTEGER NOT NULL DEFAULT 0,
      has_ever_synced INTEGER NOT NULL DEFAULT 0,
      original_start_time TEXT,
      original_end_time TEXT,
      last_modified_at INTEGER
    );
    CREATE TABLE reference_images (
      id TEXT PRIMARY KEY,
      poi_id TEXT NOT NULL REFERENCES pois(id),
      author_id TEXT NOT NULL,
      local_path TEXT,
      remote_url TEXT,
      metadata TEXT,
      created_at INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE media_assets (
      id TEXT PRIMARY KEY,
      poi_id TEXT NOT NULL REFERENCES pois(id),
      author_id TEXT NOT NULL,
      type TEXT NOT NULL,
      local_path TEXT,
      remote_url TEXT,
      metadata TEXT,
      reference_image_id TEXT REFERENCES reference_images(id) ON DELETE SET NULL,
      created_at INTEGER NOT NULL DEFAULT 0
    );
  ''');
}

/// Exact v0.1.3 (schema 9) DDL matching tag `v0.1.3:lib/core/database/tables.dart`.
void _createSchema9Tables(sqlite.Database raw) {
  _createSchema8Tables(raw);
  raw.execute('''
    ALTER TABLE pois ADD COLUMN sync_status INTEGER NOT NULL DEFAULT 0;
    ALTER TABLE pois ADD COLUMN is_deleted INTEGER NOT NULL DEFAULT 0;
    ALTER TABLE pois ADD COLUMN has_ever_synced INTEGER NOT NULL DEFAULT 0;
    ALTER TABLE pois ADD COLUMN last_modified_at INTEGER;
  ''');
}

/// Creates v10+ tables matching the exact column set of schema [version] (10..14).
void _createV10FamilyTables(sqlite.Database raw, int version) {
  final hasChineseName = version >= 14;
  final hasKeepAsIs = version >= 14;
  final hasStopArea = version >= 11;
  final hasStopNote = version >= 12;

  raw.execute('''
    CREATE TABLE places (
      place_key TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      ${hasChineseName ? 'chinese_name TEXT,' : ''}
      lat REAL NOT NULL,
      lng REAL NOT NULL,
      description TEXT,
      address TEXT,
      business_hours TEXT,
      contact_info TEXT,
      access_tips TEXT,
      links TEXT,
      cover_local_path TEXT,
      cover_remote_url TEXT,
      source TEXT,
      source_url TEXT,
      private_note TEXT,
      visibility TEXT NOT NULL DEFAULT 'saved',
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    );
    CREATE TABLE labels (
      id TEXT PRIMARY KEY,
      kind TEXT NOT NULL,
      name TEXT NOT NULL,
      bangumi_id TEXT,
      created_at INTEGER NOT NULL
    );
    CREATE UNIQUE INDEX idx_labels_kind_name
      ON labels(kind, name) WHERE kind IN ('tag', 'region');
    CREATE UNIQUE INDEX idx_labels_bangumi_id
      ON labels(bangumi_id) WHERE bangumi_id IS NOT NULL;
    CREATE TABLE place_labels (
      place_key TEXT NOT NULL REFERENCES places(place_key) ON DELETE CASCADE,
      label_id TEXT NOT NULL REFERENCES labels(id) ON DELETE CASCADE,
      PRIMARY KEY (place_key, label_id)
    );
    CREATE TABLE photos (
      id TEXT PRIMARY KEY,
      place_key TEXT NOT NULL REFERENCES places(place_key) ON DELETE CASCADE,
      trip_id TEXT,
      kind TEXT NOT NULL DEFAULT 'original',
      derived_from_id TEXT,
      reference_image_id TEXT,
      local_path TEXT NOT NULL,
      remote_url TEXT,
      is_shared INTEGER NOT NULL DEFAULT 0,
      ${hasKeepAsIs ? 'keep_as_is INTEGER NOT NULL DEFAULT 0,' : ''}
      taken_at INTEGER,
      created_at INTEGER NOT NULL
    );
    CREATE TABLE place_visits (
      id TEXT PRIMARY KEY,
      place_key TEXT NOT NULL REFERENCES places(place_key) ON DELETE CASCADE,
      date TEXT NOT NULL,
      trip_id TEXT,
      created_at INTEGER NOT NULL
    );
    CREATE TABLE v10_reference_images (
      id TEXT PRIMARY KEY,
      place_key TEXT REFERENCES places(place_key) ON DELETE CASCADE,
      stop_id TEXT,
      local_path TEXT,
      remote_url TEXT,
      anime_label_id TEXT,
      episode TEXT,
      timestamp_s INTEGER,
      source TEXT,
      source_url TEXT,
      created_at INTEGER NOT NULL
    );
    CREATE TABLE trips (
      id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      description TEXT,
      owner_id TEXT NOT NULL,
      sharing TEXT NOT NULL DEFAULT 'private',
      start_date TEXT,
      day_count INTEGER NOT NULL DEFAULT 1,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      updated_by TEXT,
      deleted_at INTEGER,
      sync_status INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE trip_days (
      id TEXT PRIMARY KEY,
      trip_id TEXT NOT NULL REFERENCES trips(id) ON DELETE CASCADE,
      sort_key TEXT NOT NULL,
      title TEXT,
      pinned_date TEXT,
      updated_at INTEGER NOT NULL,
      updated_by TEXT,
      deleted_at INTEGER,
      sync_status INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE stops (
      id TEXT PRIMARY KEY,
      trip_id TEXT NOT NULL REFERENCES trips(id) ON DELETE CASCADE,
      place_key TEXT NOT NULL,
      name TEXT NOT NULL,
      lat REAL NOT NULL,
      lng REAL NOT NULL,
      description TEXT,
      address TEXT,
      business_hours TEXT,
      contact_info TEXT,
      access_tips TEXT,
      links TEXT,
      cover_local_path TEXT,
      cover_remote_url TEXT,
      source TEXT,
      source_url TEXT,
      ${hasStopArea ? 'area TEXT,' : ''}
      ${hasStopNote ? 'note TEXT,' : ''}
      added_by TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      updated_by TEXT,
      deleted_at INTEGER,
      sync_status INTEGER NOT NULL DEFAULT 0
    );
    CREATE TABLE stop_labels (
      stop_id TEXT NOT NULL REFERENCES stops(id) ON DELETE CASCADE,
      label_id TEXT NOT NULL REFERENCES labels(id) ON DELETE CASCADE,
      PRIMARY KEY (stop_id, label_id)
    );
    CREATE TABLE schedule_items (
      id TEXT PRIMARY KEY,
      trip_id TEXT NOT NULL REFERENCES trips(id) ON DELETE CASCADE,
      stop_id TEXT NOT NULL REFERENCES stops(id) ON DELETE CASCADE,
      day_id TEXT NOT NULL REFERENCES trip_days(id) ON DELETE CASCADE,
      sort_key TEXT NOT NULL,
      stay_minutes INTEGER NOT NULL DEFAULT 60,
      transit_minutes INTEGER NOT NULL DEFAULT 0,
      fixed_time INTEGER,
      status TEXT NOT NULL DEFAULT 'planned',
      updated_at INTEGER NOT NULL,
      updated_by TEXT,
      deleted_at INTEGER,
      sync_status INTEGER NOT NULL DEFAULT 0
    );
  ''');
}

Future<Set<String>> _tableNames(AppDatabase db) async => {
      for (final r in await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'table'").get())
        r.read<String>('name'),
    };

Future<Set<String>> _columnsOf(AppDatabase db, String table) async => {
      for (final r in await db.customSelect('PRAGMA table_info($table)').get()) r.read<String>('name'),
    };

Future<void> _assertHealthyV16(AppDatabase db) async {
  expect(db.schemaVersion, 16);
  final userVersion = (await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version');
  expect(userVersion, 16);

  final tables = await _tableNames(db);
  for (final name in _currentTableNames) {
    expect(tables, contains(name), reason: 'table $name must exist at schema 16');
  }
  for (final legacy in _legacyTableNames) {
    expect(tables, isNot(contains(legacy)), reason: 'legacy table $legacy must be dropped by schema 16');
  }

  expect(await _columnsOf(db, 'places'), contains('chinese_name'));
  expect(await _columnsOf(db, 'photos'), contains('keep_as_is'));
  expect(await _columnsOf(db, 'stops'), containsAll(['area', 'note', 'merged_into']));
  expect(await _columnsOf(db, 'v10_reference_images'), containsAll(['lat', 'lng', 'note', 'heading']));

  final indexes = {
    for (final r in await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'index'").get())
      r.read<String>('name'),
  };
  expect(indexes, contains('idx_trip_activities_trip_created'));

  final fkErrors = await db.customSelect('PRAGMA foreign_key_check').get();
  expect(fkErrors, isEmpty, reason: 'PRAGMA foreign_key_check must report zero violations');

  final integrity = (await db.customSelect('PRAGMA integrity_check').getSingle()).read<String>('integrity_check');
  expect(integrity, 'ok');
}

Future<File> _tempDbFile(String prefix) async {
  final dir = await Directory.systemTemp.createTemp(prefix);
  addTearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });
  return File('${dir.path}/test.sqlite');
}

void main() {
  group('Historical release SQLite migration matrix -> v16', () {
    test('v0.1.0 (schema 5) upgrades cleanly to schema 16', () async {
      final dbFile = await _tempDbFile('tp_mig_v5_');
      final nowMs = DateTime.utc(2026, 3, 10, 9).millisecondsSinceEpoch;

      final raw = sqlite.sqlite3.open(dbFile.path);
      _createSchema5Tables(raw);
      raw.execute('''
        INSERT INTO rois (id, name, created_at) VALUES
          ('roi_1', 'Uji', $nowMs),
          ('roi_2', 'Uji', ${nowMs + 1000});
        INSERT INTO animes (id, name, bangumi_id, created_at) VALUES
          ('a_bgm', 'Hibike! Euphonium', '115908', $nowMs),
          ('a_dup_name', 'Hibike! Euphonium', NULL, ${nowMs + 1000});
        INSERT INTO tags (id, name, created_at) VALUES
          ('t_1', 'Station', $nowMs);
        INSERT INTO pois (id, roi_id, name, lat, lng, cover_image_uri, created_at) VALUES
          ('anitabi:1001', 'roi_1', 'Obaku Station', 34.9292, 135.8029, '/v5/cover_obaku.jpg', $nowMs),
          ('custom_1', 'roi_2', 'Custom Cafe', 34.8921, 135.8075, '/v5/cover_cafe.jpg', $nowMs);
        INSERT INTO poi_animes (poi_id, anime_id) VALUES
          ('anitabi:1001', 'a_bgm'),
          ('custom_1', 'a_dup_name');
        INSERT INTO poi_tags (poi_id, tag_id) VALUES
          ('anitabi:1001', 't_1');
        INSERT INTO reference_images (id, poi_id, local_uri, remote_url, metadata, created_at) VALUES
          ('r_json', 'anitabi:1001', '/v5/ref1.jpg', 'https://example.com/r1.jpg', '{"source":"anitabi","ep":7,"s":120}', $nowMs),
          ('r_plain', 'custom_1', '/v5/ref2.jpg', NULL, 'OP', $nowMs);
        INSERT INTO media_assets (id, poi_id, type, local_uri, remote_url, metadata, reference_image_id, created_at) VALUES
          ('m_photo', 'anitabi:1001', 'user_photo', '/v5/p1.jpg', NULL, NULL, 'r_json', $nowMs),
          ('m_cmp', 'anitabi:1001', 'comparison_image', '/v5/cmp.jpg', NULL, NULL, 'r_json', $nowMs),
          ('m_frame', 'custom_1', 'reference_frame', '/v5/frame.jpg', 'https://example.com/f.jpg', '{"ep":2,"s":45}', NULL, $nowMs),
          ('m_empty', 'custom_1', 'user_photo', '', NULL, NULL, NULL, $nowMs),
          ('m_ticket', 'anitabi:1001', 'ticket_qr', '/v5/qr.png', NULL, NULL, NULL, $nowMs),
          ('m_bgm', 'anitabi:1001', 'audio_bgm', '/v5/a.mp3', NULL, NULL, NULL, $nowMs);
        INSERT INTO time_chunks (id, poi_id, date, status) VALUES
          ('tc_1', 'anitabi:1001', '2026-03-10', 'planned');
        PRAGMA user_version = 5;
      ''');
      raw.dispose();

      final db = AppDatabase.forTesting(NativeDatabase(dbFile));
      addTearDown(db.close);
      await _assertHealthyV16(db);

      final places = {for (final p in await db.select(db.places).get()) p.placeKey: p};
      expect(places.keys, unorderedEquals(['anitabi:1001', 'custom_1']));
      expect(places['anitabi:1001']!.coverLocalPath, '/v5/cover_obaku.jpg');
      expect(places['anitabi:1001']!.source, 'Anitabi');
      expect(places['custom_1']!.coverLocalPath, '/v5/cover_cafe.jpg');
      expect(places['custom_1']!.source, isNull);

      final labels = await db.select(db.labels).get();
      expect(labels.where((l) => l.kind == 'region' && l.name == 'Uji'), hasLength(1));
      expect(labels.where((l) => l.kind == 'anime' && l.name == 'Hibike! Euphonium'), hasLength(1));
      expect(labels.singleWhere((l) => l.kind == 'anime').bangumiId, '115908');
      expect(labels.where((l) => l.kind == 'tag' && l.name == 'Station'), hasLength(1));

      final placeLabels = await db.select(db.placeLabels).get();
      expect(placeLabels.where((pl) => pl.placeKey == 'anitabi:1001'), hasLength(3));
      expect(placeLabels.where((pl) => pl.placeKey == 'custom_1'), hasLength(2));

      final frames = {for (final f in await db.select(db.newReferenceImages).get()) f.id: f};
      expect(frames.keys, unorderedEquals(['r_json', 'r_plain', 'm_frame']));
      expect(frames['r_json']!.localPath, '/v5/ref1.jpg');
      expect(frames['r_json']!.episode, '7');
      expect(frames['r_json']!.timestampS, 120);
      expect(frames['r_json']!.source, 'anitabi');
      expect(frames['r_plain']!.episode, 'OP');
      expect(frames['m_frame']!.episode, '2');
      expect(frames['m_frame']!.timestampS, 45);

      final photos = {for (final p in await db.select(db.photos).get()) p.id: p};
      expect(photos.keys, unorderedEquals(['m_photo', 'm_cmp']));
      expect(photos['m_photo']!.kind, 'original');
      expect(photos['m_photo']!.keepAsIs, isTrue);
      expect(photos['m_cmp']!.kind, 'comparison');
      expect(photos['m_cmp']!.keepAsIs, isTrue);

      // Post-upgrade writes to v14-v16 columns and tables succeed.
      await (db.update(db.places)..where((p) => p.placeKey.equals('anitabi:1001')))
          .write(const PlacesCompanion(chineseName: Value('黃檗站')));
      await (db.update(db.newReferenceImages)..where((f) => f.id.equals('r_json'))).write(
        const NewReferenceImagesCompanion(lat: Value(34.9292), lng: Value(135.8029), note: Value('月台'), heading: Value(90)),
      );
      await db.into(db.trips).insert(TripsCompanion.insert(id: 't_post', title: 'Post Upgrade', ownerId: 'u1'));
      await db.into(db.stops).insert(StopsCompanion.insert(
            id: 's_post',
            tripId: 't_post',
            placeKey: 'anitabi:1001',
            name: 'Obaku Station',
            lat: 34.9292,
            lng: 135.8029,
            mergedInto: const Value('s_target'),
            addedBy: 'u1',
          ));
      await db.into(db.tripActivities).insert(TripActivitiesCompanion.insert(
            id: 'act_1',
            tripId: 't_post',
            actorId: 'u1',
            action: 'add_stop',
            entityType: 'stop',
            entityId: 's_post',
            summary: 'added Obaku Station',
            createdAt: DateTime.utc(2026, 12, 1),
          ));
      await db.into(db.tripViews).insert(TripViewsCompanion.insert(
            tripId: 't_post',
            userId: 'u1',
            viewedAt: DateTime.utc(2026, 12, 1),
          ));
      expect((await db.select(db.tripActivities).get()).single.id, 'act_1');
      expect((await db.select(db.tripViews).get()).single.userId, 'u1');
    });

    test('v0.1.1 / v0.1.2 (schema 8) upgrades cleanly to schema 16', () async {
      final dbFile = await _tempDbFile('tp_mig_v8_');
      final nowMs = DateTime.utc(2026, 4, 15).millisecondsSinceEpoch;

      final raw = sqlite.sqlite3.open(dbFile.path);
      _createSchema8Tables(raw);
      raw.execute('''
        INSERT INTO rois (id, name, author_id, created_at) VALUES ('roi_uji', 'Uji City', 'u1', $nowMs);
        INSERT INTO pois (id, roi_id, author_id, name, lat, lng, local_cover_image_path, remote_cover_image_url, created_at)
        VALUES ('anitabi:2002', 'roi_uji', 'u1', 'Uji Bridge', 34.8921, 135.8075, '/v8/bridge.jpg', 'https://example.com/bridge.jpg', $nowMs);
        INSERT INTO media_assets (id, poi_id, author_id, type, local_path, created_at)
        VALUES ('p_v8', 'anitabi:2002', 'u1', 'user_photo', '/v8/p.jpg', $nowMs);
        PRAGMA user_version = 8;
      ''');
      raw.dispose();

      final db = AppDatabase.forTesting(NativeDatabase(dbFile));
      addTearDown(db.close);
      await _assertHealthyV16(db);

      final place = (await db.select(db.places).get()).single;
      expect(place.placeKey, 'anitabi:2002');
      expect(place.coverLocalPath, '/v8/bridge.jpg');
      expect(place.coverRemoteUrl, 'https://example.com/bridge.jpg');

      final photo = (await db.select(db.photos).get()).single;
      expect(photo.id, 'p_v8');
      expect(photo.keepAsIs, isTrue);
    });

    test('v0.1.3 (schema 9) upgrades cleanly to schema 16 and drops tombstones', () async {
      final dbFile = await _tempDbFile('tp_mig_v9_');
      final nowMs = DateTime.utc(2026, 5, 20).millisecondsSinceEpoch;
      final lastModifiedSec = DateTime.utc(2026, 5, 25, 12).millisecondsSinceEpoch ~/ 1000;

      final raw = sqlite.sqlite3.open(dbFile.path);
      _createSchema9Tables(raw);
      raw.execute('''
        INSERT INTO rois (id, name, author_id, created_at) VALUES ('roi_kyoto', 'Kyoto', 'u1', $nowMs);
        INSERT INTO animes (id, name, bangumi_id, author_id, created_at) VALUES ('a_kon', 'K-ON!', '1424', 'u1', $nowMs);
        INSERT INTO pois (id, roi_id, author_id, name, lat, lng, created_at, is_deleted, last_modified_at)
        VALUES
          ('poi_live', 'roi_kyoto', 'u1', 'Toyosato School', 35.199, 136.229, $nowMs, 0, $lastModifiedSec),
          ('poi_dead', 'roi_kyoto', 'u1', 'Deleted Spot', 0, 0, $nowMs, 1, $lastModifiedSec);
        INSERT INTO poi_animes (poi_id, anime_id) VALUES
          ('poi_live', 'a_kon'),
          ('poi_dead', 'a_kon');
        INSERT INTO reference_images (id, poi_id, author_id, local_path, metadata, created_at) VALUES
          ('r_live', 'poi_live', 'u1', '/v9/live.jpg', '{"ep":1,"s":60}', $nowMs),
          ('r_dead', 'poi_dead', 'u1', '/v9/dead.jpg', '{"ep":1,"s":90}', $nowMs);
        INSERT INTO media_assets (id, poi_id, author_id, type, local_path, created_at) VALUES
          ('p_live', 'poi_live', 'u1', 'user_photo', '/v9/p_live.jpg', $nowMs),
          ('p_dead', 'poi_dead', 'u1', 'user_photo', '/v9/p_dead.jpg', $nowMs);
        PRAGMA user_version = 9;
      ''');
      raw.dispose();

      final db = AppDatabase.forTesting(NativeDatabase(dbFile));
      addTearDown(db.close);
      await _assertHealthyV16(db);

      final places = await db.select(db.places).get();
      expect(places, hasLength(1));
      expect(places.single.placeKey, 'poi_live');
      expect(places.single.updatedAt, DateTime.fromMillisecondsSinceEpoch(lastModifiedSec * 1000));

      final frames = await db.select(db.newReferenceImages).get();
      expect(frames.map((f) => f.id), ['r_live']);

      final photos = await db.select(db.photos).get();
      expect(photos.map((p) => p.id), ['p_live']);
      expect(photos.single.keepAsIs, isTrue);
    });

    test('v0.2.0 (schema 13) upgrades cleanly to schema 16 without losing edited photo metadata', () async {
      final dbFile = await _tempDbFile('tp_mig_v13_');
      final nowMs = DateTime.utc(2026, 10, 20).millisecondsSinceEpoch;

      final raw = sqlite.sqlite3.open(dbFile.path);
      _createV10FamilyTables(raw, 13);
      raw.execute('''
        INSERT INTO places (place_key, name, lat, lng, created_at, updated_at)
        VALUES ('p1', 'Uji Bridge', 34.8921, 135.8075, $nowMs, $nowMs);
        INSERT INTO photos (id, place_key, kind, derived_from_id, local_path, created_at)
        VALUES
          ('ph_orig', 'p1', 'original', NULL, '/v13/orig.jpg', $nowMs),
          ('ph_edit', 'p1', 'edited', 'ph_orig', '/v13/edit.jpg', $nowMs);
        INSERT INTO trips (id, title, owner_id, created_at, updated_at)
        VALUES ('t1', 'Kansai', 'u1', $nowMs, $nowMs);
        INSERT INTO stops (id, trip_id, place_key, name, lat, lng, area, note, added_by, created_at, updated_at)
        VALUES ('s1', 't1', 'p1', 'Uji Bridge', 34.8921, 135.8075, 'Uji', 'East side', 'u1', $nowMs, $nowMs);
        PRAGMA user_version = 13;
      ''');
      raw.dispose();

      final db = AppDatabase.forTesting(NativeDatabase(dbFile));
      addTearDown(db.close);
      await _assertHealthyV16(db);

      final photos = {for (final p in await db.select(db.photos).get()) p.id: p};
      expect(photos['ph_orig']!.keepAsIs, isTrue);
      expect(photos['ph_edit']!.keepAsIs, isTrue);
      expect(photos['ph_edit']!.kind, 'edited');
      expect(photos['ph_edit']!.derivedFromId, 'ph_orig');

      final stop = (await db.select(db.stops).get()).single;
      expect(stop.area, 'Uji');
      expect(stop.note, 'East side');
      expect(stop.mergedInto, isNull);
    });

    test('v0.3.0 (schema 14) preserves keep_as_is = 0 and chinese_name when upgrading to schema 16', () async {
      final dbFile = await _tempDbFile('tp_mig_v14_');
      final nowMs = DateTime.utc(2026, 11, 10).millisecondsSinceEpoch;

      final raw = sqlite.sqlite3.open(dbFile.path);
      _createV10FamilyTables(raw, 14);
      raw.execute('''
        INSERT INTO places (place_key, name, chinese_name, lat, lng, created_at, updated_at)
        VALUES ('p1', '宇治橋', '宇治橋', 34.8921, 135.8075, $nowMs, $nowMs);
        INSERT INTO photos (id, place_key, kind, local_path, keep_as_is, created_at)
        VALUES
          ('ph_waiting', 'p1', 'original', '/v14/wait.jpg', 0, $nowMs),
          ('ph_kept', 'p1', 'original', '/v14/kept.jpg', 1, $nowMs);
        PRAGMA user_version = 14;
      ''');
      raw.dispose();

      final db = AppDatabase.forTesting(NativeDatabase(dbFile));
      addTearDown(db.close);
      await _assertHealthyV16(db);

      final place = (await db.select(db.places).get()).single;
      expect(place.chineseName, '宇治橋');

      final photos = {for (final p in await db.select(db.photos).get()) p.id: p};
      expect(photos['ph_waiting']!.keepAsIs, isFalse);
      expect(photos['ph_kept']!.keepAsIs, isTrue);
    });
  });

  group('Adversarial dirty-state matrix (overwrites & resurrections) -> v16', () {
    for (final fromVersion in [10, 11, 12]) {
      test('from schema $fromVersion with orphaned legacy twins does not overwrite or resurrect', () async {
        final dbFile = await _tempDbFile('tp_dirty_v${fromVersion}_');
        final nowMs = DateTime.utc(2026, 10, 1).millisecondsSinceEpoch;

        final raw = sqlite.sqlite3.open(dbFile.path);
        _createV10FamilyTables(raw, fromVersion);
        _createSchema9Tables(raw);

        final stopCols = fromVersion == 10
            ? 'id, trip_id, place_key, name, lat, lng, added_by, created_at, updated_at'
            : fromVersion == 11
                ? 'id, trip_id, place_key, name, lat, lng, area, added_by, created_at, updated_at'
                : 'id, trip_id, place_key, name, lat, lng, area, note, added_by, created_at, updated_at';
        final stopVals = fromVersion == 10
            ? "'s1', 't1', 'poi_renamed', '宇治橋 (Edited)', 34.89, 135.80, 'u1', $nowMs, $nowMs"
            : fromVersion == 11
                ? "'s1', 't1', 'poi_renamed', '宇治橋 (Edited)', 34.89, 135.80, 'Uji Area', 'u1', $nowMs, $nowMs"
                : "'s1', 't1', 'poi_renamed', '宇治橋 (Edited)', 34.89, 135.80, 'Uji Area', 'Morning light', 'u1', $nowMs, $nowMs";

        raw.execute('''
          INSERT INTO places (place_key, name, lat, lng, created_at, updated_at)
          VALUES ('poi_renamed', '宇治橋 (Edited)', 34.89, 135.80, $nowMs, $nowMs);
          INSERT INTO photos (id, place_key, kind, local_path, created_at)
          VALUES ('p_edited', 'poi_renamed', 'edited', '/edited/p.jpg', $nowMs);
          INSERT INTO trips (id, title, owner_id, created_at, updated_at)
          VALUES ('t1', 'Uji', 'u1', $nowMs, $nowMs);
          INSERT INTO stops ($stopCols) VALUES ($stopVals);

          -- Orphaned legacy v9 twins that must NOT overwrite or resurrect v10 rows:
          INSERT INTO pois (id, author_id, name, lat, lng, created_at)
          VALUES
            ('poi_renamed', 'u1', 'Old Uji Bridge', 34.89, 135.80, $nowMs),
            ('poi_deleted_in_v10', 'u1', 'Zombie Deleted Spot', 34.90, 135.81, $nowMs);
          INSERT INTO tags (id, name, author_id, created_at)
          VALUES ('tag_deleted_in_v10', 'Zombie Tag', 'u1', $nowMs);
          INSERT INTO media_assets (id, poi_id, author_id, type, local_path, created_at)
          VALUES ('p_edited', 'poi_renamed', 'u1', 'user_photo', '/orig/p.jpg', $nowMs);

          PRAGMA user_version = $fromVersion;
        ''');
        raw.dispose();

        final db = AppDatabase.forTesting(NativeDatabase(dbFile));
        addTearDown(db.close);
        await _assertHealthyV16(db);

        // No overwrites of mutated v10 rows.
        final place = (await db.select(db.places).get()).single;
        expect(place.placeKey, 'poi_renamed');
        expect(place.name, '宇治橋 (Edited)');

        final photo = (await db.select(db.photos).get()).single;
        expect(photo.id, 'p_edited');
        expect(photo.kind, 'edited');
        expect(photo.localPath, '/edited/p.jpg');
        expect(photo.keepAsIs, isTrue);

        // No resurrections of deleted places or tags.
        expect(await (db.select(db.places)..where((p) => p.placeKey.equals('poi_deleted_in_v10'))).getSingleOrNull(),
            isNull);
        expect(await (db.select(db.labels)..where((l) => l.name.equals('Zombie Tag'))).getSingleOrNull(), isNull);

        // Preserved stop metadata across v10/v11/v12.
        final stop = (await db.select(db.stops).get()).single;
        expect(stop.area, fromVersion >= 11 ? 'Uji Area' : isNull);
        expect(stop.note, fromVersion >= 12 ? 'Morning light' : isNull);
        expect(stop.mergedInto, isNull);
      });
    }
  });
}
