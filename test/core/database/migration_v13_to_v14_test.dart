import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:trip_planner/core/database/database.dart';

void main() {
  group('Schema v14 Migration Tests', () {
    test('fresh database starts at schema version 14 with chinese_name and keep_as_is', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      expect(db.schemaVersion, greaterThanOrEqualTo(14));

      final rawColsPlaces = await db.customSelect('PRAGMA table_info(places)').get();
      final colNamesPlaces = rawColsPlaces.map((c) => c.read<String>('name')).toSet();
      expect(colNamesPlaces.contains('chinese_name'), isTrue);

      final rawColsPhotos = await db.customSelect('PRAGMA table_info(photos)').get();
      final colNamesPhotos = rawColsPhotos.map((c) => c.read<String>('name')).toSet();
      expect(colNamesPhotos.contains('keep_as_is'), isTrue);
    });

    test('real onUpgrade from v13 database file adds chinese_name and keep_as_is and preserves existing rows', () async {
      final tempDir = await Directory.systemTemp.createTemp('tp_migration_v14_');
      final dbFile = File('${tempDir.path}/v13_test.sqlite');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      // 1. Create a schema 13 database using raw SQLite DDL
      final raw = sqlite.sqlite3.open(dbFile.path);
      raw.execute('''
        PRAGMA user_version = 13;
        CREATE TABLE places (
          place_key TEXT NOT NULL PRIMARY KEY,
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
          private_note TEXT,
          visibility TEXT NOT NULL DEFAULT 'saved',
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL
        );

        CREATE TABLE photos (
          id TEXT NOT NULL PRIMARY KEY,
          place_key TEXT NOT NULL,
          trip_id TEXT,
          kind TEXT NOT NULL DEFAULT 'original',
          derived_from_id TEXT,
          reference_image_id TEXT,
          local_path TEXT NOT NULL,
          remote_url TEXT,
          is_shared INTEGER NOT NULL DEFAULT 0,
          taken_at INTEGER,
          created_at INTEGER NOT NULL
        );

        INSERT INTO places (place_key, name, lat, lng, created_at, updated_at)
        VALUES ('place_uji', '宇治橋', 34.89, 135.80, 1000, 1000);

        INSERT INTO photos (id, place_key, local_path, created_at)
        VALUES ('p1', 'place_uji', '/local/p1.jpg', 1000);
      ''');
      raw.dispose();

      // 2. Open with Drift AppDatabase, triggering onUpgrade from 13 to 14
      final db = AppDatabase.forTesting(NativeDatabase(dbFile));
      addTearDown(db.close);

      // Verify schema version bumped
      final versionResult = await db.customSelect('PRAGMA user_version').getSingle();
      expect(versionResult.read<int>('user_version'), greaterThanOrEqualTo(14));

      // Verify columns added
      final rawColsPlaces = await db.customSelect('PRAGMA table_info(places)').get();
      final colNamesPlaces = rawColsPlaces.map((c) => c.read<String>('name')).toSet();
      expect(colNamesPlaces.contains('chinese_name'), isTrue);

      final rawColsPhotos = await db.customSelect('PRAGMA table_info(photos)').get();
      final colNamesPhotos = rawColsPhotos.map((c) => c.read<String>('name')).toSet();
      expect(colNamesPhotos.contains('keep_as_is'), isTrue);

      // Verify existing rows preserved
      final place = await (db.select(db.places)..where((p) => p.placeKey.equals('place_uji'))).getSingle();
      expect(place.name, equals('宇治橋'));
      expect(place.chineseName, isNull);

      final photo = await (db.select(db.photos)..where((p) => p.id.equals('p1'))).getSingle();
      expect(photo.localPath, equals('/local/p1.jpg'));
      expect(photo.keepAsIs, isTrue);
    });

    test('real onUpgrade from v9 database file backfills keep_as_is = true on migrated user photos', () async {
      final tempDir = await Directory.systemTemp.createTemp('tp_migration_v9_to_v16_');
      final dbFile = File('${tempDir.path}/v9_test.sqlite');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final raw = sqlite.sqlite3.open(dbFile.path);
      raw.execute('''
        PRAGMA user_version = 9;
        CREATE TABLE rois (
          id TEXT PRIMARY KEY, name TEXT NOT NULL, description TEXT,
          author_id TEXT NOT NULL, is_shared INTEGER DEFAULT 0,
          is_offline_cached INTEGER DEFAULT 0, created_at INTEGER DEFAULT 0,
          cloud_version INTEGER DEFAULT 0, sync_lock_expires_at INTEGER
        );
        CREATE TABLE animes (
          id TEXT PRIMARY KEY, name TEXT NOT NULL, description TEXT,
          bangumi_id TEXT, author_id TEXT NOT NULL,
          is_shared INTEGER DEFAULT 0, created_at INTEGER DEFAULT 0
        );
        CREATE TABLE tags (
          id TEXT PRIMARY KEY, name TEXT NOT NULL, description TEXT,
          author_id TEXT NOT NULL, is_shared INTEGER DEFAULT 0, created_at INTEGER DEFAULT 0
        );
        CREATE TABLE pois (
          id TEXT PRIMARY KEY, roi_id TEXT, name TEXT NOT NULL, description TEXT,
          address TEXT, lat REAL NOT NULL, lng REAL NOT NULL,
          business_hours TEXT, contact_info TEXT,
          local_cover_image_path TEXT, remote_cover_image_url TEXT,
          sort_order INTEGER DEFAULT 0, created_at INTEGER DEFAULT 0,
          sync_status INTEGER DEFAULT 0, is_deleted INTEGER DEFAULT 0,
          has_ever_synced INTEGER DEFAULT 0, last_modified_at INTEGER,
          author_id TEXT NOT NULL, is_shared INTEGER DEFAULT 0
        );
        CREATE TABLE poi_animes (poi_id TEXT, anime_id TEXT, PRIMARY KEY (poi_id, anime_id));
        CREATE TABLE poi_tags (poi_id TEXT, tag_id TEXT, PRIMARY KEY (poi_id, tag_id));
        CREATE TABLE reference_images (
          id TEXT PRIMARY KEY, poi_id TEXT, author_id TEXT,
          local_path TEXT, remote_url TEXT, metadata TEXT, created_at INTEGER
        );
        CREATE TABLE media_assets (
          id TEXT PRIMARY KEY, poi_id TEXT, author_id TEXT, type TEXT,
          local_path TEXT, remote_url TEXT, metadata TEXT,
          reference_image_id TEXT, created_at INTEGER
        );
        CREATE TABLE time_chunks (
          id TEXT PRIMARY KEY, poi_id TEXT, date TEXT, start_time TEXT, end_time TEXT,
          status TEXT, sort_order INTEGER, duration INTEGER, transit_duration INTEGER,
          is_fixed_time INTEGER, author_id TEXT, is_shared INTEGER, created_at INTEGER,
          sync_status INTEGER, is_deleted INTEGER, has_ever_synced INTEGER, last_modified_at INTEGER
        );

        INSERT INTO pois (id, name, lat, lng, author_id, created_at)
        VALUES ('poi_uji', '宇治橋', 34.89, 135.80, 'u1', 1000);

        INSERT INTO media_assets (id, poi_id, author_id, type, local_path, created_at)
        VALUES ('legacy_photo_1', 'poi_uji', 'u1', 'user_photo', '/local/legacy.jpg', 1000);
      ''');
      raw.dispose();

      final db = AppDatabase.forTesting(NativeDatabase(dbFile));
      addTearDown(db.close);

      final versionResult = await db.customSelect('PRAGMA user_version').getSingle();
      expect(versionResult.read<int>('user_version'), greaterThanOrEqualTo(16));

      final photo = await (db.select(db.photos)..where((p) => p.id.equals('legacy_photo_1'))).getSingle();
      expect(photo.placeKey, equals('poi_uji'));
      expect(photo.localPath, equals('/local/legacy.jpg'));
      expect(photo.keepAsIs, isTrue);
    });
  });
}
