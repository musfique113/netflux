import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/features/library/data/datasources/library_local_datasource.dart';
import 'package:netflux/features/library/domain/entities/media_file.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/playback/domain/entities/playback_progress.dart';
import 'package:netflux/features/profiles/domain/entities/user_profile.dart';

void main() {
  test(
    'migrates v4 database to v5 preserving all records into default profile',
    () async {
      final LibraryDatabase migrated = LibraryDatabase.forTesting(
        NativeDatabase.memory(
          setup: (dynamic raw) {
            raw.execute('''
              CREATE TABLE titles (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                tmdb_id INTEGER NULL,
                media_type TEXT NOT NULL,
                title TEXT NOT NULL,
                overview TEXT NULL,
                poster_url TEXT NULL,
                backdrop_url TEXT NULL,
                release_date TEXT NULL,
                vote_average REAL NOT NULL DEFAULT 0.0,
                genres TEXT NOT NULL DEFAULT '[]'
              );
              CREATE TABLE media_files (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                title_id INTEGER NULL REFERENCES titles(id),
                file_path TEXT NOT NULL,
                file_name TEXT NOT NULL,
                size_bytes INTEGER NOT NULL DEFAULT 0,
                quality TEXT NULL,
                season INTEGER NULL,
                episode INTEGER NULL,
                created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER))
              );
              CREATE TABLE playback_progress_rows (
                media_file_id INTEGER NOT NULL PRIMARY KEY,
                position_ms INTEGER NOT NULL DEFAULT 0,
                duration_ms INTEGER NOT NULL DEFAULT 0,
                completed INTEGER NOT NULL DEFAULT 0,
                updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER))
              );
              CREATE TABLE watchlist_rows (
                tmdb_id INTEGER NOT NULL,
                media_type TEXT NOT NULL,
                title TEXT NOT NULL,
                poster_url TEXT NULL,
                added_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER)),
                PRIMARY KEY (tmdb_id, media_type)
              );
              CREATE TABLE pending_sync_ops (
                key TEXT NOT NULL PRIMARY KEY,
                kind TEXT NOT NULL,
                payload TEXT NOT NULL,
                created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER))
              );
              PRAGMA user_version = 4;
            ''');
            raw.execute('''
              INSERT INTO titles (id, tmdb_id, media_type, title, release_date, vote_average, genres)
              VALUES (10, 550, 'movie', 'Fight Club', '1999', 8.8, '["Drama"]');
              INSERT INTO media_files (id, title_id, file_path, file_name, size_bytes, quality)
              VALUES (20, 10, '/movies/Fight.Club.1999.mkv', 'Fight.Club.1999.mkv', 123456, '1080p');
              INSERT INTO media_files (id, title_id, file_path, file_name, size_bytes, quality)
              VALUES (21, 10, '/movies/Fight.Club.1999.mkv', 'Fight.Club.1999.mkv', 123456, '1080p');
              INSERT INTO playback_progress_rows (media_file_id, position_ms, duration_ms, completed)
              VALUES (20, 45000, 120000, 0);
              INSERT INTO watchlist_rows (tmdb_id, media_type, title)
              VALUES (550, 'movie', 'Fight Club');
            ''');
          },
        ),
      );
      addTearDown(migrated.close);

      final List<UserProfile> profiles = await migrated.allProfiles();
      expect(profiles, hasLength(1));
      expect(profiles.first.id, 1);
      expect(profiles.first.isDefault, isTrue);

      final List<MediaTitle> titles = await migrated.allTitles();
      expect(titles, hasLength(1));
      expect(titles.first.title, 'Fight Club');

      final List<MediaFile> files = await migrated.allMediaFiles();
      expect(files, hasLength(1));
      expect(files.first.id, 20);
      expect(files.first.matchStatus, MatchStatus.autoMatched);
      expect(files.first.fileStatus, MediaFileStatus.available);

      final PlaybackProgress? progress = await migrated.progressForFile(
        20,
        profileId: 1,
      );
      expect(progress, isNotNull);
      expect(progress!.positionMs, 45000);
      expect(progress.profileId, 1);

      final List<DbWatchlistEntry> watchlist = await migrated
          .allWatchlistEntries(profileId: 1);
      expect(watchlist, hasLength(1));
      expect(watchlist.first.tmdbId, 550);
      expect(watchlist.first.profileId, 1);
    },
  );
}
