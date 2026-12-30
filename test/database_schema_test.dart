import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

import 'package:media_player/core/database/app_database.dart';
import 'package:media_player/models/mood.dart';
import 'package:media_player/models/playback_history.dart';
import 'package:media_player/models/playlist.dart';
import 'package:media_player/models/settings.dart';
import 'package:media_player/models/track.dart';

void main() {
  setUpAll(ffi.sqfliteFfiInit);

  test('new database stores independent playlist settings and moods', () async {
    final db = await ffi.databaseFactoryFfi.openDatabase(
      ffi.inMemoryDatabasePath,
      options: ffi.OpenDatabaseOptions(
        version: 2,
        singleInstance: false,
        onConfigure: AppDatabase.configure,
        onCreate: AppDatabase.createSchema,
      ),
    );
    addTearDown(db.close);

    expect(await db.getVersion(), 2);
    expect(
      (await db.rawQuery('PRAGMA foreign_keys')).single['foreign_keys'],
      1,
    );
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    expect(
      tables.map((row) => row['name']),
      containsAll(<String>[
        'genres',
        'tracks',
        'playlists',
        'playlist_tracks',
        'settings',
        'moods',
        'track_moods',
        'playback_history',
      ]),
    );

    final settings = Settings.fromMap((await db.query('settings')).single);
    expect(settings.favoritePriorityEnabled, isTrue);
    expect(settings.playlistReviewEnabled, isTrue);
    expect(settings.playlistReviewPeriod, 'month');
    expect(settings.playlistReviewLastPromptPeriod, isNull);
    expect(Settings.fromMap(settings.toMap()).playlistReviewPeriod, 'month');

    final genreId = await db.insert('genres', {'name': 'Rock'});
    final trackData = <String, Object?>{
      'title': 'First',
      'artist': 'Artist',
      'genre_id': genreId,
      'duration': 1000,
      'file_path': 'music/first.mp3',
      'file_size': 100,
      'created_at': DateTime.utc(2027, 1, 1).toIso8601String(),
    };
    final trackId = await db.insert('tracks', trackData);
    final track = Track.fromMap((await db.query('tracks')).single);
    expect(track.releaseYear, isNull);
    expect(
      track.copyWith(releaseYear: 2020).copyWith(releaseYear: null).releaseYear,
      isNull,
    );

    final createdAt = DateTime.utc(2027, 1, 1).toIso8601String();
    final firstPlaylistId = await db.insert('playlists', {
      'name': 'First playlist',
      'created_at': createdAt,
      'updated_at': createdAt,
      'favorite_priority_enabled': 1,
      'favorite_weight': 4.5,
    });
    final secondPlaylistId = await db.insert('playlists', {
      'name': 'Second playlist',
      'created_at': createdAt,
      'updated_at': createdAt,
      'favorite_priority_enabled': 0,
      'favorite_weight': 1.5,
    });
    final playlists = (await db.query(
      'playlists',
      orderBy: 'id',
    )).map(Playlist.fromMap).toList();
    expect(playlists[0].favoritePriorityEnabled, isTrue);
    expect(playlists[0].favoriteWeight, 4.5);
    expect(playlists[1].favoritePriorityEnabled, isFalse);
    expect(playlists[1].favoriteWeight, 1.5);

    await db.insert('playlist_tracks', {
      'playlist_id': firstPlaylistId,
      'track_id': trackId,
      'position': 0,
    });
    await db.insert('playlist_tracks', {
      'playlist_id': secondPlaylistId,
      'track_id': trackId,
      'position': 0,
    });
    final reviewedAt = DateTime.utc(2027, 1, 3).toIso8601String();
    await db.update(
      'playlist_tracks',
      {'last_reviewed_at': reviewedAt},
      where: 'playlist_id = ? AND track_id = ?',
      whereArgs: [firstPlaylistId, trackId],
    );
    expect(
      (await db.query(
        'playlist_tracks',
        where: 'playlist_id = ?',
        whereArgs: [firstPlaylistId],
      )).single['last_reviewed_at'],
      reviewedAt,
    );
    final firstMoodId = await db.insert('moods', {'name': 'Спокойное'});
    final secondMoodId = await db.insert('moods', {'name': 'Весёлое'});
    await db.insert('track_moods', {
      'track_id': trackId,
      'mood_id': firstMoodId,
    });
    await db.insert('track_moods', {
      'track_id': trackId,
      'mood_id': secondMoodId,
    });
    expect(await db.query('track_moods'), hasLength(2));
    expect(Mood.fromMap((await db.query('moods')).first).name, 'Спокойное');

    for (final outcome in ['completed', 'skipped', 'stopped']) {
      await db.insert(
        'playback_history',
        PlaybackHistory(
          trackId: trackId,
          playlistId: firstPlaylistId,
          startedAt: DateTime.utc(2027, 1, 2),
          listenedMs: 500,
          outcome: outcome,
        ).toMap(),
      );
    }
    expect(await db.query('playback_history'), hasLength(3));
    expect(
      PlaybackHistory.fromMap((await db.query('playback_history')).first)
          .startedAt
          .isUtc,
      isTrue,
    );

    await expectLater(
      db.insert('tracks', {
        ...trackData,
        'file_path': 'music/invalid.mp3',
        'release_year': 0,
      }),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      db.update(
        'playlists',
        {'favorite_weight': 6.0},
        where: 'id = ?',
        whereArgs: [firstPlaylistId],
      ),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      db.insert('moods', {'name': '   '}),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      db.update('settings', {'playlist_review_period': 'year'}),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      db.insert('playback_history', {
        'track_id': trackId,
        'started_at': createdAt,
        'listened_ms': -1,
        'outcome': 'skipped',
      }),
      throwsA(isA<Exception>()),
    );

    await db.delete('playlists', where: 'id = ?', whereArgs: [firstPlaylistId]);
    expect(
      (await db.query('playlist_tracks')).single['playlist_id'],
      secondPlaylistId,
    );
    expect(
      (await db.query('playback_history'))
          .every((row) => row['playlist_id'] == null),
      isTrue,
    );
    await db.delete('tracks', where: 'id = ?', whereArgs: [trackId]);
    expect(await db.query('playback_history'), isEmpty);
    expect(await db.query('track_moods'), isEmpty);
  });

  test('version 1 data survives migration to version 2', () async {
    final directory = await Directory.systemTemp.createTemp('media_player_db_');
    final databasePath = path.join(directory.path, 'legacy.db');
    ffi.Database? db;
    addTearDown(() async {
      if (db != null && db.isOpen) await db.close();
      if (!path.isWithin(Directory.systemTemp.path, directory.path)) {
        throw StateError('Unexpected temporary directory');
      }
      await directory.delete(recursive: true);
    });

    db = await ffi.databaseFactoryFfi.openDatabase(
      databasePath,
      options: ffi.OpenDatabaseOptions(
        version: 1,
        onConfigure: AppDatabase.configure,
        onCreate: _createVersion1Schema,
      ),
    );
    final genreId = await db.insert('genres', {'name': 'Jazz'});
    final trackId = await db.insert('tracks', {
      'title': 'Old track',
      'artist': 'Old artist',
      'genre_id': genreId,
      'duration': 2000,
      'file_path': 'music/old.mp3',
      'file_size': 200,
      'is_favorite': 1,
      'created_at': DateTime.utc(2026, 12, 1).toIso8601String(),
    });
    final firstPlaylistId = await db.insert('playlists', {
      'name': 'Old playlist',
      'created_at': DateTime.utc(2026, 12, 1).toIso8601String(),
      'updated_at': DateTime.utc(2026, 12, 2).toIso8601String(),
    });
    await db.insert('playlist_tracks', {
      'playlist_id': firstPlaylistId,
      'track_id': trackId,
      'position': 0,
    });
    await db.update('settings', {
      'theme_mode': 'dark',
      'volume': 0.4,
      'shuffle_enabled': 1,
      'repeat_mode': 'all',
      'animations_enabled': 0,
    });
    await db.close();

    db = await ffi.databaseFactoryFfi.openDatabase(
      databasePath,
      options: ffi.OpenDatabaseOptions(
        version: 2,
        onConfigure: AppDatabase.configure,
        onUpgrade: AppDatabase.upgradeSchema,
      ),
    );
    expect(await db.getVersion(), 2);
    expect(
      Track.fromMap((await db.query('tracks')).single).releaseYear,
      isNull,
    );
    expect((await db.query('genres')).single['name'], 'Jazz');
    expect((await db.query('playlist_tracks')).single['track_id'], trackId);
    final playlist = Playlist.fromMap((await db.query('playlists')).single);
    expect(playlist.favoritePriorityEnabled, isFalse);
    expect(playlist.favoriteWeight, 3.0);
    expect(
      (await db.query('playlist_tracks')).single['last_reviewed_at'],
      isNull,
    );
    final settings = Settings.fromMap((await db.query('settings')).single);
    expect(settings.themeMode, 'dark');
    expect(settings.volume, 0.4);
    expect(settings.shuffleEnabled, isTrue);
    expect(settings.repeatMode, 'all');
    expect(settings.animationsEnabled, isFalse);
    expect(settings.favoritePriorityEnabled, isTrue);
    expect(settings.playlistReviewEnabled, isTrue);
    expect(settings.playlistReviewPeriod, 'month');
    expect(settings.playlistReviewLastPromptPeriod, isNull);
    expect(await db.query('moods'), isEmpty);
    expect(await db.query('playback_history'), isEmpty);
  });
}

Future<void> _createVersion1Schema(ffi.Database db, int version) async {
  await db.execute(
    'CREATE TABLE genres (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE)',
  );
  await db.execute('''
    CREATE TABLE tracks (
      id INTEGER PRIMARY KEY,
      title TEXT NOT NULL,
      artist TEXT NOT NULL,
      album TEXT,
      genre_id INTEGER REFERENCES genres(id) ON DELETE SET NULL,
      duration INTEGER NOT NULL CHECK (duration >= 0),
      file_path TEXT NOT NULL UNIQUE,
      cover_path TEXT,
      file_size INTEGER NOT NULL CHECK (file_size BETWEEN 0 AND 31457280),
      is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
      created_at TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE playlists (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      description TEXT,
      cover_path TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE playlist_tracks (
      playlist_id INTEGER NOT NULL REFERENCES playlists(id) ON DELETE CASCADE,
      track_id INTEGER NOT NULL REFERENCES tracks(id) ON DELETE CASCADE,
      position INTEGER NOT NULL CHECK (position >= 0),
      PRIMARY KEY (playlist_id, track_id)
    )
  ''');
  await db.execute('''
    CREATE TABLE settings (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      theme_mode TEXT NOT NULL DEFAULT 'system'
        CHECK (theme_mode IN ('light', 'dark', 'system')),
      volume REAL NOT NULL DEFAULT 1.0 CHECK (volume BETWEEN 0.0 AND 1.0),
      shuffle_enabled INTEGER NOT NULL DEFAULT 0
        CHECK (shuffle_enabled IN (0, 1)),
      repeat_mode TEXT NOT NULL DEFAULT 'off'
        CHECK (repeat_mode IN ('off', 'one', 'all')),
      animations_enabled INTEGER NOT NULL DEFAULT 1
        CHECK (animations_enabled IN (0, 1))
    )
  ''');
  await db.execute('CREATE INDEX idx_tracks_genre_id ON tracks(genre_id)');
  await db.execute(
    'CREATE INDEX idx_tracks_is_favorite ON tracks(is_favorite)',
  );
  await db.execute('''
    CREATE INDEX idx_playlist_tracks_playlist_position
    ON playlist_tracks(playlist_id, position)
  ''');
  await db.execute('''
    CREATE INDEX idx_playlist_tracks_track_id
    ON playlist_tracks(track_id)
  ''');
  await db.execute('INSERT INTO settings (id) VALUES (1)');
}