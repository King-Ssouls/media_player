import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

import '../constants/app_constants.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static bool _ffiInitialized = false;

  sqflite.Database? _database;
  Future<sqflite.Database>? _opening;
  Future<void>? _closing;

  Future<sqflite.Database> get database async {
    final closing = _closing;
    if (closing != null) await closing;

    final current = _database;
    if (current != null && current.isOpen) return current;

    return _opening ??= _open()
        .then((opened) {
          _database = opened;
          return opened;
        })
        .whenComplete(() {
          _opening = null;
        });
  }

  Future<sqflite.Database> _open() async {
    final sqflite.DatabaseFactory factory;
    if (Platform.isWindows) {
      if (!_ffiInitialized) {
        ffi.sqfliteFfiInit();
        _ffiInitialized = true;
      }
      factory = ffi.databaseFactoryFfi;
    } else if (Platform.isAndroid) {
      factory = sqflite.databaseFactory;
    } else {
      throw UnsupportedError(
        'SQLite поддерживается только в Windows и Android',
      );
    }

    final directory = await getApplicationSupportDirectory();
    await directory.create(recursive: true);
    final databasePath = path.join(directory.path, AppConstants.databaseName);

    return factory.openDatabase(
      databasePath,
      options: sqflite.OpenDatabaseOptions(
        version: AppConstants.databaseVersion,
        onConfigure: configure,
        onCreate: createSchema,
        onUpgrade: upgradeSchema,
      ),
    );
  }

  static Future<void> configure(sqflite.Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> createSchema(sqflite.Database db, int version) async {
    await db.execute('''
      CREATE TABLE genres (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE tracks (
        id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        artist TEXT NOT NULL,
        album TEXT,
        genre_id INTEGER REFERENCES genres(id) ON DELETE SET NULL,
        release_year INTEGER
          CHECK (release_year IS NULL OR release_year BETWEEN 1 AND 9999),
        duration INTEGER NOT NULL CHECK (duration >= 0),
        file_path TEXT NOT NULL UNIQUE,
        cover_path TEXT,
        file_size INTEGER NOT NULL
          CHECK (file_size BETWEEN 0 AND ${AppConstants.maxAudioFileSize}),
        is_favorite INTEGER NOT NULL DEFAULT 0
          CHECK (is_favorite IN (0, 1)),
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
        updated_at TEXT NOT NULL,
        favorite_priority_enabled INTEGER NOT NULL DEFAULT 0
          CHECK (favorite_priority_enabled IN (0, 1)),
        favorite_weight REAL NOT NULL DEFAULT 3.0
          CHECK (favorite_weight BETWEEN 1.0 AND 5.0)
      )
    ''');

    await db.execute('''
      CREATE TABLE playlist_tracks (
        playlist_id INTEGER NOT NULL
          REFERENCES playlists(id) ON DELETE CASCADE,
        track_id INTEGER NOT NULL
          REFERENCES tracks(id) ON DELETE CASCADE,
        position INTEGER NOT NULL CHECK (position >= 0),
        last_reviewed_at TEXT,
        PRIMARY KEY (playlist_id, track_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        theme_mode TEXT NOT NULL DEFAULT 'system'
          CHECK (theme_mode IN ('light', 'dark', 'system')),
        volume REAL NOT NULL DEFAULT 1.0
          CHECK (volume BETWEEN 0.0 AND 1.0),
        shuffle_enabled INTEGER NOT NULL DEFAULT 0
          CHECK (shuffle_enabled IN (0, 1)),
        repeat_mode TEXT NOT NULL DEFAULT 'off'
          CHECK (repeat_mode IN ('off', 'one', 'all')),
        animations_enabled INTEGER NOT NULL DEFAULT 1
          CHECK (animations_enabled IN (0, 1)),
        favorite_priority_enabled INTEGER NOT NULL DEFAULT 1
          CHECK (favorite_priority_enabled IN (0, 1)),
        playlist_review_enabled INTEGER NOT NULL DEFAULT 1
          CHECK (playlist_review_enabled IN (0, 1)),
        playlist_review_period TEXT NOT NULL DEFAULT 'month'
          CHECK (playlist_review_period IN ('week', 'month')),
        playlist_review_last_prompt_period TEXT
      )
    ''');

    await _createNewTables(db);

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
    await _createNewIndexes(db);

    await db.execute('INSERT INTO settings (id) VALUES (1)');
  }

  static Future<void> upgradeSchema(
    sqflite.Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion >= 2) return;

    await db.execute('''
      ALTER TABLE tracks ADD COLUMN release_year INTEGER
      CHECK (release_year IS NULL OR release_year BETWEEN 1 AND 9999)
    ''');
    await db.execute('''
      ALTER TABLE playlists ADD COLUMN favorite_priority_enabled INTEGER
      NOT NULL DEFAULT 0 CHECK (favorite_priority_enabled IN (0, 1))
    ''');
    await db.execute('''
      ALTER TABLE playlists ADD COLUMN favorite_weight REAL
      NOT NULL DEFAULT 3.0 CHECK (favorite_weight BETWEEN 1.0 AND 5.0)
    ''');
    await db.execute(
      'ALTER TABLE playlist_tracks ADD COLUMN last_reviewed_at TEXT',
    );
    await db.execute('''
      ALTER TABLE settings ADD COLUMN favorite_priority_enabled INTEGER
      NOT NULL DEFAULT 1 CHECK (favorite_priority_enabled IN (0, 1))
    ''');
    await db.execute('''
      ALTER TABLE settings ADD COLUMN playlist_review_enabled INTEGER
      NOT NULL DEFAULT 1 CHECK (playlist_review_enabled IN (0, 1))
    ''');
    await db.execute('''
      ALTER TABLE settings ADD COLUMN playlist_review_period TEXT
      NOT NULL DEFAULT 'month' CHECK (playlist_review_period IN ('week', 'month'))
    ''');
    await db.execute('''
      ALTER TABLE settings ADD COLUMN playlist_review_last_prompt_period TEXT
    ''');

    await _createNewTables(db);
    await _createNewIndexes(db);
    await db.execute('INSERT OR IGNORE INTO settings (id) VALUES (1)');
  }

  static Future<void> _createNewTables(sqflite.Database db) async {
    await db.execute('''
      CREATE TABLE moods (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL UNIQUE CHECK (length(trim(name)) > 0)
      )
    ''');
    await db.execute('''
      CREATE TABLE track_moods (
        track_id INTEGER NOT NULL REFERENCES tracks(id) ON DELETE CASCADE,
        mood_id INTEGER NOT NULL REFERENCES moods(id) ON DELETE CASCADE,
        PRIMARY KEY (track_id, mood_id)
      )
    ''');
    await db.execute('''
      CREATE TABLE playback_history (
        id INTEGER PRIMARY KEY,
        track_id INTEGER NOT NULL REFERENCES tracks(id) ON DELETE CASCADE,
        playlist_id INTEGER REFERENCES playlists(id) ON DELETE SET NULL,
        started_at TEXT NOT NULL,
        listened_ms INTEGER NOT NULL CHECK (listened_ms >= 0),
        duration_ms INTEGER
          CHECK (duration_ms IS NULL OR duration_ms >= 0),
        outcome TEXT NOT NULL
          CHECK (outcome IN ('completed', 'skipped', 'stopped'))
      )
    ''');
  }

  static Future<void> _createNewIndexes(sqflite.Database db) async {
    await db.execute('CREATE INDEX idx_tracks_artist ON tracks(artist)');
    await db.execute(
      'CREATE INDEX idx_tracks_release_year ON tracks(release_year)',
    );
    await db.execute('''
      CREATE INDEX idx_playlist_tracks_playlist_reviewed
      ON playlist_tracks(playlist_id, last_reviewed_at)
    ''');
    await db.execute('''
      CREATE INDEX idx_track_moods_mood_track
      ON track_moods(mood_id, track_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_playback_history_playlist_started
      ON playback_history(playlist_id, started_at)
    ''');
    await db.execute('''
      CREATE INDEX idx_playback_history_track_started
      ON playback_history(track_id, started_at)
    ''');
    await db.execute('''
      CREATE INDEX idx_playback_history_started
      ON playback_history(started_at)
    ''');
  }

  Future<void> close() {
    return _closing ??= _close().whenComplete(() {
      _closing = null;
    });
  }

  Future<void> _close() async {
    final opening = _opening;
    if (opening != null) await opening;

    final current = _database;
    _database = null;
    if (current != null && current.isOpen) await current.close();
  }
}