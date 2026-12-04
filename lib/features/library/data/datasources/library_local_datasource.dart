import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/entities/media_file.dart';
import '../../domain/entities/media_source.dart';
import '../../domain/entities/media_title.dart';
import '../models/tmdb_models.dart';
import '../../../playback/domain/entities/playback_progress.dart';
import '../../../profiles/domain/entities/user_profile.dart';

part 'library_local_datasource.g.dart';

@DataClassName('DbProfile')
class Profiles extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  IntColumn get colorHex => integer().withDefault(const Constant(0xFFE50914))();

  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('DbMediaSource')
class MediaSources extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  TextColumn get rootUri => text()();

  TextColumn get platformKind => text()();

  TextColumn get bookmarkData => text().nullable()();

  TextColumn get status => text().withDefault(const Constant('accessible'))();

  DateTimeColumn get lastScannedAt => dateTime().nullable()();

  TextColumn get lastError => text().nullable()();

  IntColumn get fileCount => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Titles extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get tmdbId => integer().nullable()();

  TextColumn get mediaType => text()();

  TextColumn get title => text()();

  TextColumn get overview => text().nullable()();

  TextColumn get posterUrl => text().nullable()();

  TextColumn get backdropUrl => text().nullable()();

  TextColumn get releaseDate => text().nullable()();

  RealColumn get voteAverage => real().withDefault(const Constant(0))();

  TextColumn get genres => text().withDefault(const Constant('[]'))();

  IntColumn get voteCount => integer().withDefault(const Constant(0))();

  IntColumn get runtimeMinutes => integer().nullable()();

  IntColumn get seasonCount => integer().nullable()();

  TextColumn get castJson => text().withDefault(const Constant('[]'))();

  TextColumn get status => text().nullable()();

  DateTimeColumn get metadataUpdatedAt => dateTime().nullable()();
}

@DataClassName('DbTvSeason')
class TvSeasons extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get titleId =>
      integer().references(Titles, #id, onDelete: KeyAction.cascade)();

  IntColumn get seasonNumber => integer()();

  TextColumn get name => text()();

  IntColumn get episodeCount => integer().withDefault(const Constant(0))();

  TextColumn get overview => text().withDefault(const Constant(''))();

  TextColumn get posterUrl => text().nullable()();

  TextColumn get airDate => text().nullable()();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('DbTvEpisode')
class TvEpisodes extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get titleId =>
      integer().references(Titles, #id, onDelete: KeyAction.cascade)();

  IntColumn get seasonNumber => integer()();

  IntColumn get episodeNumber => integer()();

  TextColumn get name => text()();

  TextColumn get overview => text().withDefault(const Constant(''))();

  IntColumn get runtimeMinutes => integer().nullable()();

  TextColumn get airDate => text().nullable()();

  TextColumn get stillUrl => text().nullable()();

  RealColumn get voteAverage => real().withDefault(const Constant(0))();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('DbMediaFile')
class MediaFiles extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get titleId => integer().nullable().references(Titles, #id)();

  IntColumn get sourceId => integer().nullable().references(
    MediaSources,
    #id,
    onDelete: KeyAction.setNull,
  )();

  TextColumn get filePath => text()();

  TextColumn get fileName => text()();

  TextColumn get relativePath => text().nullable()();

  TextColumn get extension => text().nullable()();

  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();

  DateTimeColumn get modifiedAt => dateTime().nullable()();

  IntColumn get durationMs => integer().nullable()();

  TextColumn get resolution => text().nullable()();

  TextColumn get quality => text().nullable()();

  IntColumn get season => integer().nullable()();

  IntColumn get episode => integer().nullable()();

  TextColumn get fileStatus =>
      text().withDefault(const Constant('available'))();

  TextColumn get matchStatus =>
      text().withDefault(const Constant('unmatched'))();

  RealColumn get matchConfidence => real().withDefault(const Constant(0.0))();

  BoolColumn get isManualMatch =>
      boolean().withDefault(const Constant(false))();

  TextColumn get normalizedTitle => text().nullable()();

  IntColumn get parsedYear => integer().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('DbPlaybackProgress')
class PlaybackProgressRows extends Table {
  IntColumn get profileId => integer().withDefault(const Constant(1))();

  IntColumn get mediaFileId => integer()();

  IntColumn get positionMs => integer().withDefault(const Constant(0))();

  IntColumn get durationMs => integer().withDefault(const Constant(0))();

  BoolColumn get completed => boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => <Column>{profileId, mediaFileId};
}

@DataClassName('DbWatchHistoryRow')
class WatchHistoryRows extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get profileId => integer().withDefault(const Constant(1))();

  IntColumn get mediaFileId => integer().nullable()();

  IntColumn get titleId => integer().nullable()();

  IntColumn get tmdbId => integer().nullable()();

  TextColumn get mediaType => text().nullable()();

  TextColumn get displayTitle => text()();

  IntColumn get season => integer().nullable()();

  IntColumn get episode => integer().nullable()();

  IntColumn get positionMs => integer().withDefault(const Constant(0))();

  IntColumn get durationMs => integer().withDefault(const Constant(0))();

  BoolColumn get completed => boolean().withDefault(const Constant(false))();

  DateTimeColumn get watchedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('DbPersonalRating')
class PersonalRatings extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get profileId => integer().withDefault(const Constant(1))();

  IntColumn get titleId => integer().nullable()();

  IntColumn get tmdbId => integer().nullable()();

  TextColumn get mediaType => text()();

  RealColumn get rating => real()();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('DbWatchlistEntry')
class WatchlistRows extends Table {
  IntColumn get profileId => integer().withDefault(const Constant(1))();

  IntColumn get tmdbId => integer()();

  TextColumn get mediaType => text()();

  TextColumn get title => text()();

  TextColumn get posterUrl => text().nullable()();

  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => <Column>{profileId, tmdbId, mediaType};
}

@DataClassName('DbSyncOp')
class PendingSyncOps extends Table {
  TextColumn get key => text()();

  TextColumn get kind => text()();

  TextColumn get payload => text()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => <Column>{key};
}

MediaTitle _rowToTitle(Title row) {
  final List<dynamic> genreJson =
      jsonDecode(row.genres) as List<dynamic>? ?? <dynamic>[];
  final List<String> genres = genreJson
      .map((dynamic g) => g.toString())
      .toList();
  final List<dynamic> castJson =
      jsonDecode(row.castJson) as List<dynamic>? ?? <dynamic>[];
  final List<String> cast = castJson.map((dynamic c) => c.toString()).toList();
  final String? releaseDate = row.releaseDate;
  final int? year = releaseDate != null && releaseDate.length >= 4
      ? int.tryParse(releaseDate.substring(0, 4))
      : null;
  String durationLabel = '';
  if (row.mediaType == 'movie' &&
      row.runtimeMinutes != null &&
      row.runtimeMinutes! > 0) {
    final int hours = row.runtimeMinutes! ~/ 60;
    final int minutes = row.runtimeMinutes! % 60;
    durationLabel = hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
  } else if (row.mediaType == 'tv' &&
      row.seasonCount != null &&
      row.seasonCount! > 0) {
    durationLabel = row.seasonCount == 1
        ? '1 Season'
        : '${row.seasonCount} Seasons';
  }
  return MediaTitle(
    id: 'db:${row.id}',
    dbId: row.id,
    tmdbId: row.tmdbId,
    mediaType: row.mediaType == 'tv' ? MediaType.tv : MediaType.movie,
    title: row.title,
    year: year,
    releaseDate: releaseDate,
    genre: genres.isEmpty ? '' : genres.first,
    genres: genres,
    durationLabel: durationLabel,
    rating: row.voteAverage,
    voteCount: row.voteCount,
    overview: row.overview ?? '',
    posterUrl: row.posterUrl,
    backdropUrl: row.backdropUrl,
    cast: cast,
    runtimeMinutes: row.runtimeMinutes,
    seasonCount: row.seasonCount,
    status: row.status,
    metadataUpdatedAt: row.metadataUpdatedAt,
  );
}

MediaFileStatus _parseFileStatus(String value) {
  for (final MediaFileStatus status in MediaFileStatus.values) {
    if (status.name == value) {
      return status;
    }
  }
  return MediaFileStatus.available;
}

MatchStatus _parseMatchStatus(String value) {
  for (final MatchStatus status in MatchStatus.values) {
    if (status.name == value) {
      return status;
    }
  }
  return MatchStatus.unmatched;
}

MediaSourceStatus _parseSourceStatus(String value) {
  for (final MediaSourceStatus status in MediaSourceStatus.values) {
    if (status.name == value) {
      return status;
    }
  }
  return MediaSourceStatus.accessible;
}

MediaSourcePlatformKind _parseSourcePlatformKind(String value) {
  for (final MediaSourcePlatformKind kind in MediaSourcePlatformKind.values) {
    if (kind.name == value) {
      return kind;
    }
  }
  return MediaSourcePlatformKind.filesystem;
}

MediaFile _rowToFile(DbMediaFile row) {
  return MediaFile(
    id: row.id,
    titleId: row.titleId,
    sourceId: row.sourceId,
    filePath: row.filePath,
    fileName: row.fileName,
    relativePath: row.relativePath,
    extension: row.extension,
    sizeBytes: row.sizeBytes,
    modifiedAt: row.modifiedAt,
    durationMs: row.durationMs,
    resolution: row.resolution,
    quality: row.quality,
    season: row.season,
    episode: row.episode,
    fileStatus: _parseFileStatus(row.fileStatus),
    matchStatus: _parseMatchStatus(row.matchStatus),
    matchConfidence: row.matchConfidence,
    isManualMatch: row.isManualMatch,
    normalizedTitle: row.normalizedTitle,
    parsedYear: row.parsedYear,
    createdAt: row.createdAt,
  );
}

MediaSource _rowToSource(DbMediaSource row) {
  return MediaSource(
    id: row.id,
    name: row.name,
    rootUri: row.rootUri,
    platformKind: _parseSourcePlatformKind(row.platformKind),
    bookmarkData: row.bookmarkData,
    status: _parseSourceStatus(row.status),
    lastScannedAt: row.lastScannedAt,
    lastError: row.lastError,
    fileCount: row.fileCount,
    createdAt: row.createdAt,
  );
}

UserProfile _rowToProfile(DbProfile row) {
  return UserProfile(
    id: row.id,
    name: row.name,
    colorHex: row.colorHex,
    isDefault: row.isDefault,
    createdAt: row.createdAt,
  );
}

PersonalRating _rowToRating(DbPersonalRating row) {
  return PersonalRating(
    id: row.id,
    profileId: row.profileId,
    titleId: row.titleId,
    tmdbId: row.tmdbId,
    mediaType: row.mediaType == 'tv' ? MediaType.tv : MediaType.movie,
    rating: row.rating,
    updatedAt: row.updatedAt,
  );
}

@DriftDatabase(
  tables: <Type>[
    Profiles,
    MediaSources,
    Titles,
    TvSeasons,
    TvEpisodes,
    MediaFiles,
    PlaybackProgressRows,
    WatchHistoryRows,
    PersonalRatings,
    WatchlistRows,
    PendingSyncOps,
  ],
)
class LibraryDatabase extends _$LibraryDatabase {
  LibraryDatabase() : super(driftDatabase(name: 'netflux-library'));

  LibraryDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _createIndexes();
      await _seedDefaultProfile();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(playbackProgressRows);
      }
      if (from < 3) {
        await m.createTable(watchlistRows);
      }
      if (from < 4) {
        await m.createTable(pendingSyncOps);
      }
      if (from < 5) {
        await _migrateV4ToV5(m);
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await _seedDefaultProfile();
    },
  );

  Future<void> _seedDefaultProfile() async {
    await customStatement(
      "INSERT OR IGNORE INTO profiles (id, name, color_hex, is_default) "
      "VALUES (1, 'Default', 4293200148, 1)",
    );
  }

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_media_sources_uri '
      'ON media_sources (root_uri)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_titles_tmdb '
      'ON titles (tmdb_id, media_type) WHERE tmdb_id IS NOT NULL',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_media_files_path '
      'ON media_files (file_path)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_media_files_source '
      'ON media_files (source_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_media_files_title '
      'ON media_files (title_id)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_tv_seasons_title_num '
      'ON tv_seasons (title_id, season_number)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_tv_episodes_title_num '
      'ON tv_episodes (title_id, season_number, episode_number)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_watch_history_profile_date '
      'ON watch_history_rows (profile_id, watched_at DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_personal_ratings_profile '
      'ON personal_ratings (profile_id, tmdb_id, media_type)',
    );
  }

  Future<void> _migrateV4ToV5(Migrator m) async {
    await m.createTable(profiles);
    await _seedDefaultProfile();
    await m.createTable(mediaSources);
    await m.createTable(tvSeasons);
    await m.createTable(tvEpisodes);
    await m.createTable(watchHistoryRows);
    await m.createTable(personalRatings);

    await customStatement(
      'ALTER TABLE titles ADD COLUMN vote_count INTEGER NOT NULL DEFAULT 0',
    );
    await customStatement(
      'ALTER TABLE titles ADD COLUMN runtime_minutes INTEGER',
    );
    await customStatement('ALTER TABLE titles ADD COLUMN season_count INTEGER');
    await customStatement(
      "ALTER TABLE titles ADD COLUMN cast_json TEXT NOT NULL DEFAULT '[]'",
    );
    await customStatement('ALTER TABLE titles ADD COLUMN status TEXT');
    await customStatement(
      'ALTER TABLE titles ADD COLUMN metadata_updated_at INTEGER',
    );

    await customStatement(
      'ALTER TABLE media_files ADD COLUMN source_id INTEGER '
      'REFERENCES media_sources(id) ON DELETE SET NULL',
    );
    await customStatement(
      'ALTER TABLE media_files ADD COLUMN relative_path TEXT',
    );
    await customStatement('ALTER TABLE media_files ADD COLUMN extension TEXT');
    await customStatement(
      'ALTER TABLE media_files ADD COLUMN modified_at INTEGER',
    );
    await customStatement(
      'ALTER TABLE media_files ADD COLUMN duration_ms INTEGER',
    );
    await customStatement('ALTER TABLE media_files ADD COLUMN resolution TEXT');
    await customStatement(
      "ALTER TABLE media_files ADD COLUMN file_status TEXT NOT NULL DEFAULT 'available'",
    );
    await customStatement(
      "ALTER TABLE media_files ADD COLUMN match_status TEXT NOT NULL DEFAULT 'unmatched'",
    );
    await customStatement(
      'ALTER TABLE media_files ADD COLUMN match_confidence REAL NOT NULL DEFAULT 0.0',
    );
    await customStatement(
      'ALTER TABLE media_files ADD COLUMN is_manual_match INTEGER NOT NULL DEFAULT 0',
    );
    await customStatement(
      'ALTER TABLE media_files ADD COLUMN normalized_title TEXT',
    );
    await customStatement(
      'ALTER TABLE media_files ADD COLUMN parsed_year INTEGER',
    );
    await customStatement(
      "UPDATE media_files SET match_status = 'autoMatched', match_confidence = 1.0 "
      'WHERE title_id IS NOT NULL',
    );

    // Deduplicate any pre-existing duplicate media_files rows by file_path
    // before applying the unique index.
    await customStatement(
      'DELETE FROM media_files WHERE id NOT IN '
      '(SELECT MIN(id) FROM media_files GROUP BY file_path)',
    );
    await customStatement(
      'DELETE FROM titles WHERE tmdb_id IS NOT NULL AND id NOT IN '
      '(SELECT MIN(id) FROM titles WHERE tmdb_id IS NOT NULL GROUP BY tmdb_id, media_type)',
    );

    await customStatement(
      'ALTER TABLE playback_progress_rows RENAME TO playback_progress_rows_old',
    );
    await m.createTable(playbackProgressRows);
    await customStatement(
      'INSERT OR IGNORE INTO playback_progress_rows '
      '(profile_id, media_file_id, position_ms, duration_ms, completed, updated_at) '
      'SELECT 1, media_file_id, position_ms, duration_ms, completed, updated_at '
      'FROM playback_progress_rows_old',
    );
    await customStatement('DROP TABLE playback_progress_rows_old');

    await customStatement(
      'ALTER TABLE watchlist_rows RENAME TO watchlist_rows_old',
    );
    await m.createTable(watchlistRows);
    await customStatement(
      'INSERT OR IGNORE INTO watchlist_rows '
      '(profile_id, tmdb_id, media_type, title, poster_url, added_at) '
      'SELECT 1, tmdb_id, media_type, title, poster_url, added_at '
      'FROM watchlist_rows_old',
    );
    await customStatement('DROP TABLE watchlist_rows_old');

    await _createIndexes();
  }

  // --- Profiles ---

  Future<List<UserProfile>> allProfiles() async {
    final List<DbProfile> rows =
        await (select(profiles)..orderBy(<OrderClauseGenerator<Profiles>>[
              (Profiles p) => OrderingTerm.asc(p.id),
            ]))
            .get();
    return rows.map(_rowToProfile).toList();
  }

  Future<UserProfile> createProfile(
    String name, {
    int colorHex = 0xFFE50914,
  }) async {
    final int id = await into(profiles).insert(
      ProfilesCompanion(
        name: Value<String>(name.trim()),
        colorHex: Value<int>(colorHex),
        isDefault: const Value<bool>(false),
      ),
    );
    final DbProfile row = await (select(
      profiles,
    )..where((Profiles p) => p.id.equals(id))).getSingle();
    return _rowToProfile(row);
  }

  Future<void> renameProfile(int id, String name) async {
    await (update(profiles)..where((Profiles p) => p.id.equals(id))).write(
      ProfilesCompanion(name: Value<String>(name.trim())),
    );
  }

  Future<void> deleteProfile(int id) async {
    if (id == 1) return;
    await transaction(() async {
      await (delete(
        playbackProgressRows,
      )..where((PlaybackProgressRows r) => r.profileId.equals(id))).go();
      await (delete(
        watchHistoryRows,
      )..where((WatchHistoryRows r) => r.profileId.equals(id))).go();
      await (delete(
        personalRatings,
      )..where((PersonalRatings r) => r.profileId.equals(id))).go();
      await (delete(
        watchlistRows,
      )..where((WatchlistRows r) => r.profileId.equals(id))).go();
      await (delete(profiles)..where((Profiles p) => p.id.equals(id))).go();
    });
  }

  // --- Media Sources ---

  Future<List<MediaSource>> allSources() async {
    final List<DbMediaSource> rows =
        await (select(mediaSources)
              ..orderBy(<OrderClauseGenerator<MediaSources>>[
                (MediaSources s) => OrderingTerm.desc(s.createdAt),
              ]))
            .get();
    return rows.map(_rowToSource).toList();
  }

  Future<MediaSource> upsertSource(MediaSource source) async {
    final DbMediaSource? existing =
        await (select(mediaSources)
              ..where((MediaSources s) => s.rootUri.equals(source.rootUri))
              ..limit(1))
            .getSingleOrNull();
    final MediaSourcesCompanion companion = MediaSourcesCompanion(
      name: Value<String>(source.name),
      rootUri: Value<String>(source.rootUri),
      platformKind: Value<String>(source.platformKind.name),
      bookmarkData: Value<String?>(source.bookmarkData),
      status: Value<String>(source.status.name),
      lastScannedAt: Value<DateTime?>(source.lastScannedAt),
      lastError: Value<String?>(source.lastError),
      fileCount: Value<int>(source.fileCount),
      createdAt: Value<DateTime>(source.createdAt),
    );
    if (existing != null) {
      await (update(
        mediaSources,
      )..where((MediaSources s) => s.id.equals(existing.id))).write(companion);
      final DbMediaSource updated = await (select(
        mediaSources,
      )..where((MediaSources s) => s.id.equals(existing.id))).getSingle();
      return _rowToSource(updated);
    }
    final int id = await into(mediaSources).insert(companion);
    final DbMediaSource created = await (select(
      mediaSources,
    )..where((MediaSources s) => s.id.equals(id))).getSingle();
    return _rowToSource(created);
  }

  Future<void> updateSourceStatus(
    int sourceId, {
    required MediaSourceStatus status,
    String? error,
    DateTime? lastScannedAt,
    int? fileCount,
    String? bookmarkData,
  }) async {
    await (update(
      mediaSources,
    )..where((MediaSources s) => s.id.equals(sourceId))).write(
      MediaSourcesCompanion(
        status: Value<String>(status.name),
        lastError: Value<String?>(error),
        lastScannedAt: lastScannedAt == null
            ? const Value<DateTime?>.absent()
            : Value<DateTime?>(lastScannedAt),
        fileCount: fileCount == null
            ? const Value<int>.absent()
            : Value<int>(fileCount),
        bookmarkData: bookmarkData == null
            ? const Value<String?>.absent()
            : Value<String?>(bookmarkData),
      ),
    );
  }

  Future<void> deleteSource(int sourceId) async {
    await (delete(
      mediaSources,
    )..where((MediaSources s) => s.id.equals(sourceId))).go();
  }

  // --- Titles & Cached TV Metadata ---

  Future<List<MediaTitle>> allTitles() async {
    final List<Title> rows =
        await (select(titles)..orderBy(<OrderClauseGenerator<Titles>>[
              (Titles t) => OrderingTerm.desc(t.id),
            ]))
            .get();
    return rows.map(_rowToTitle).toList();
  }

  Future<MediaTitle?> titleById(int id) async {
    final Title? row =
        await (select(titles)
              ..where((Titles t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _rowToTitle(row);
  }

  Future<MediaTitle?> titleByTmdb(int tmdbId, String mediaType) async {
    final Title? row =
        await (select(titles)
              ..where(
                (Titles t) =>
                    t.tmdbId.equals(tmdbId) & t.mediaType.equals(mediaType),
              )
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _rowToTitle(row);
  }

  Future<MediaTitle?> findTitleByNormalizedName(
    String name,
    MediaType mediaType,
  ) async {
    final String typeStr = mediaType == MediaType.tv ? 'tv' : 'movie';
    final String target = name.trim().toLowerCase();
    if (target.isEmpty) return null;
    final List<Title> rows = await (select(
      titles,
    )..where((Titles t) => t.mediaType.equals(typeStr))).get();
    for (final Title row in rows) {
      if (row.title.trim().toLowerCase() == target) {
        return _rowToTitle(row);
      }
    }
    return null;
  }

  Future<void> updateTitleSeasonCount(int titleId, int seasonCount) async {
    await (update(titles)..where((Titles t) => t.id.equals(titleId))).write(
      TitlesCompanion(seasonCount: Value<int?>(seasonCount)),
    );
  }

  Future<MediaTitle> upsertTitle(MediaTitle title) async {
    final String mediaTypeStr = title.mediaType == MediaType.tv
        ? 'tv'
        : 'movie';
    final String? effectiveReleaseDate =
        title.releaseDate ?? title.year?.toString();
    final TitlesCompanion companion = TitlesCompanion(
      tmdbId: Value<int?>(title.tmdbId),
      mediaType: Value<String>(mediaTypeStr),
      title: Value<String>(title.title),
      overview: Value<String?>(title.overview),
      posterUrl: Value<String?>(title.posterUrl),
      backdropUrl: Value<String?>(title.backdropUrl),
      releaseDate: Value<String?>(effectiveReleaseDate),
      voteAverage: Value<double>(title.rating),
      voteCount: Value<int>(title.voteCount),
      genres: Value<String>(jsonEncode(title.genres)),
      runtimeMinutes: Value<int?>(title.runtimeMinutes),
      seasonCount: Value<int?>(title.seasonCount),
      castJson: Value<String>(jsonEncode(title.cast)),
      status: Value<String?>(title.status),
      metadataUpdatedAt: Value<DateTime?>(
        title.metadataUpdatedAt ?? DateTime.now(),
      ),
    );
    if (title.tmdbId != null) {
      final MediaTitle? existing = await titleByTmdb(
        title.tmdbId!,
        mediaTypeStr,
      );
      if (existing != null && existing.dbId != null) {
        final TitlesCompanion mergeCompanion = TitlesCompanion(
          tmdbId: Value<int?>(title.tmdbId),
          mediaType: Value<String>(mediaTypeStr),
          title: Value<String>(title.title),
          overview: Value<String?>(
            title.overview.isNotEmpty ? title.overview : existing.overview,
          ),
          posterUrl: Value<String?>(title.posterUrl ?? existing.posterUrl),
          backdropUrl: Value<String?>(
            title.backdropUrl ?? existing.backdropUrl,
          ),
          releaseDate: Value<String?>(
            title.releaseDate ??
                existing.releaseDate ??
                title.year?.toString() ??
                existing.year?.toString(),
          ),
          voteAverage: Value<double>(
            title.rating > 0 ? title.rating : existing.rating,
          ),
          voteCount: Value<int>(
            title.voteCount > 0 ? title.voteCount : existing.voteCount,
          ),
          genres: Value<String>(
            jsonEncode(
              title.genres.isNotEmpty ? title.genres : existing.genres,
            ),
          ),
          runtimeMinutes: Value<int?>(
            title.runtimeMinutes ?? existing.runtimeMinutes,
          ),
          seasonCount: Value<int?>(title.seasonCount ?? existing.seasonCount),
          castJson: Value<String>(
            jsonEncode(title.cast.isNotEmpty ? title.cast : existing.cast),
          ),
          status: Value<String?>(title.status ?? existing.status),
          metadataUpdatedAt: Value<DateTime?>(
            title.metadataUpdatedAt ?? DateTime.now(),
          ),
        );
        await (update(titles)..where((Titles t) => t.id.equals(existing.dbId!)))
            .write(mergeCompanion);
        final MediaTitle? updated = await titleByTmdb(
          title.tmdbId!,
          mediaTypeStr,
        );
        return updated ?? title;
      }
    }
    final int id = await into(titles).insert(companion);
    final Title row = await (select(
      titles,
    )..where((Titles t) => t.id.equals(id))).getSingle();
    return _rowToTitle(row);
  }

  Future<void> cacheSeasons(int titleId, List<TmdbSeason> seasons) async {
    await transaction(() async {
      for (final TmdbSeason season in seasons) {
        final DbTvSeason? existing =
            await (select(tvSeasons)
                  ..where(
                    (TvSeasons s) =>
                        s.titleId.equals(titleId) &
                        s.seasonNumber.equals(season.seasonNumber),
                  )
                  ..limit(1))
                .getSingleOrNull();
        final TvSeasonsCompanion companion = TvSeasonsCompanion(
          titleId: Value<int>(titleId),
          seasonNumber: Value<int>(season.seasonNumber),
          name: Value<String>(season.name),
          episodeCount: Value<int>(season.episodeCount),
          overview: Value<String>(season.overview),
          posterUrl: Value<String?>(season.posterUrl),
          airDate: Value<String?>(season.airDate),
          updatedAt: Value<DateTime>(DateTime.now()),
        );
        if (existing != null) {
          await (update(
            tvSeasons,
          )..where((TvSeasons s) => s.id.equals(existing.id))).write(companion);
        } else {
          await into(tvSeasons).insert(companion);
        }
      }
    });
  }

  Future<List<TmdbSeason>> cachedSeasons(int titleId) async {
    final List<DbTvSeason> rows =
        await (select(tvSeasons)
              ..where((TvSeasons s) => s.titleId.equals(titleId))
              ..orderBy(<OrderClauseGenerator<TvSeasons>>[
                (TvSeasons s) => OrderingTerm.asc(s.seasonNumber),
              ]))
            .get();
    return rows
        .map(
          (DbTvSeason r) => TmdbSeason(
            seasonNumber: r.seasonNumber,
            name: r.name,
            episodeCount: r.episodeCount,
            overview: r.overview,
            posterUrl: r.posterUrl,
            airDate: r.airDate,
          ),
        )
        .toList();
  }

  Future<void> cacheSeasonEpisodes(
    int titleId,
    int seasonNumber,
    List<TmdbEpisode> episodes,
  ) async {
    await transaction(() async {
      for (final TmdbEpisode ep in episodes) {
        final DbTvEpisode? existing =
            await (select(tvEpisodes)
                  ..where(
                    (TvEpisodes e) =>
                        e.titleId.equals(titleId) &
                        e.seasonNumber.equals(seasonNumber) &
                        e.episodeNumber.equals(ep.episodeNumber),
                  )
                  ..limit(1))
                .getSingleOrNull();
        final TvEpisodesCompanion companion = TvEpisodesCompanion(
          titleId: Value<int>(titleId),
          seasonNumber: Value<int>(seasonNumber),
          episodeNumber: Value<int>(ep.episodeNumber),
          name: Value<String>(ep.name),
          overview: Value<String>(ep.overview),
          runtimeMinutes: Value<int?>(ep.runtimeMinutes),
          airDate: Value<String?>(ep.airDate),
          stillUrl: Value<String?>(ep.stillUrl),
          voteAverage: Value<double>(ep.voteAverage),
          updatedAt: Value<DateTime>(DateTime.now()),
        );
        if (existing != null) {
          await (update(tvEpisodes)
                ..where((TvEpisodes e) => e.id.equals(existing.id)))
              .write(companion);
        } else {
          await into(tvEpisodes).insert(companion);
        }
      }
    });
  }

  Future<List<TmdbEpisode>> cachedSeasonEpisodes(
    int titleId,
    int seasonNumber,
  ) async {
    final List<DbTvEpisode> rows =
        await (select(tvEpisodes)
              ..where(
                (TvEpisodes e) =>
                    e.titleId.equals(titleId) &
                    e.seasonNumber.equals(seasonNumber),
              )
              ..orderBy(<OrderClauseGenerator<TvEpisodes>>[
                (TvEpisodes e) => OrderingTerm.asc(e.episodeNumber),
              ]))
            .get();
    return rows
        .map(
          (DbTvEpisode r) => TmdbEpisode(
            episodeNumber: r.episodeNumber,
            name: r.name,
            overview: r.overview,
            runtimeMinutes: r.runtimeMinutes,
            stillUrl: r.stillUrl,
            airDate: r.airDate,
            voteAverage: r.voteAverage,
          ),
        )
        .toList();
  }

  Future<List<DbTvEpisode>> searchCachedEpisodes(String query) async {
    final String lower = '%${query.toLowerCase()}%';
    return (select(
      tvEpisodes,
    )..where((TvEpisodes e) => e.name.lower().like(lower))).get();
  }

  Future<List<DbTvEpisode>> allCachedEpisodesForTitle(int titleId) async {
    return (select(tvEpisodes)
          ..where((TvEpisodes e) => e.titleId.equals(titleId))
          ..orderBy(<OrderClauseGenerator<TvEpisodes>>[
            (TvEpisodes e) => OrderingTerm.asc(e.seasonNumber),
            (TvEpisodes e) => OrderingTerm.asc(e.episodeNumber),
          ]))
        .get();
  }

  // --- Media Files ---

  Future<MediaFile> insertMediaFile(MediaFile file) async {
    final DbMediaFile? existing =
        await (select(mediaFiles)
              ..where((MediaFiles f) => f.filePath.equals(file.filePath))
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) {
      await updateMediaFile(file.copyWith(id: existing.id));
      final DbMediaFile updated = await (select(
        mediaFiles,
      )..where((MediaFiles f) => f.id.equals(existing.id))).getSingle();
      return _rowToFile(updated);
    }
    final int id = await into(mediaFiles).insert(
      MediaFilesCompanion(
        titleId: Value<int?>(file.titleId),
        sourceId: Value<int?>(file.sourceId),
        filePath: Value<String>(file.filePath),
        fileName: Value<String>(file.fileName),
        relativePath: Value<String?>(file.relativePath),
        extension: Value<String?>(file.extension),
        sizeBytes: Value<int>(file.sizeBytes),
        modifiedAt: Value<DateTime?>(file.modifiedAt),
        durationMs: Value<int?>(file.durationMs),
        resolution: Value<String?>(file.resolution),
        quality: Value<String?>(file.quality),
        season: Value<int?>(file.season),
        episode: Value<int?>(file.episode),
        fileStatus: Value<String>(file.fileStatus.name),
        matchStatus: Value<String>(file.matchStatus.name),
        matchConfidence: Value<double>(file.matchConfidence),
        isManualMatch: Value<bool>(file.isManualMatch),
        normalizedTitle: Value<String?>(file.normalizedTitle),
        parsedYear: Value<int?>(file.parsedYear),
        createdAt: Value<DateTime>(file.createdAt),
      ),
    );
    final DbMediaFile row = await (select(
      mediaFiles,
    )..where((MediaFiles f) => f.id.equals(id))).getSingle();
    return _rowToFile(row);
  }

  Future<void> updateMediaFile(MediaFile file) async {
    final int? id = file.id;
    if (id == null) return;
    await (update(mediaFiles)..where((MediaFiles f) => f.id.equals(id))).write(
      MediaFilesCompanion(
        titleId: Value<int?>(file.titleId),
        sourceId: Value<int?>(file.sourceId),
        filePath: Value<String>(file.filePath),
        fileName: Value<String>(file.fileName),
        relativePath: Value<String?>(file.relativePath),
        extension: Value<String?>(file.extension),
        sizeBytes: Value<int>(file.sizeBytes),
        modifiedAt: Value<DateTime?>(file.modifiedAt),
        durationMs: Value<int?>(file.durationMs),
        resolution: Value<String?>(file.resolution),
        quality: Value<String?>(file.quality),
        season: Value<int?>(file.season),
        episode: Value<int?>(file.episode),
        fileStatus: Value<String>(file.fileStatus.name),
        matchStatus: Value<String>(file.matchStatus.name),
        matchConfidence: Value<double>(file.matchConfidence),
        isManualMatch: Value<bool>(file.isManualMatch),
        normalizedTitle: Value<String?>(file.normalizedTitle),
        parsedYear: Value<int?>(file.parsedYear),
      ),
    );
  }

  Future<List<MediaFile>> allMediaFiles() async {
    final List<DbMediaFile> rows =
        await (select(mediaFiles)..orderBy(<OrderClauseGenerator<MediaFiles>>[
              (MediaFiles f) => OrderingTerm.desc(f.id),
            ]))
            .get();
    return rows.map(_rowToFile).toList();
  }

  Future<List<MediaFile>> filesForSource(int sourceId) async {
    final List<DbMediaFile> rows = await (select(
      mediaFiles,
    )..where((MediaFiles f) => f.sourceId.equals(sourceId))).get();
    return rows.map(_rowToFile).toList();
  }

  Future<MediaFile?> fileByPath(String filePath) async {
    final DbMediaFile? row =
        await (select(mediaFiles)
              ..where((MediaFiles f) => f.filePath.equals(filePath))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _rowToFile(row);
  }

  Future<List<MediaFile>> unmatchedMediaFiles() async {
    final List<DbMediaFile> rows = await (select(
      mediaFiles,
    )..where((MediaFiles f) => f.titleId.isNull())).get();
    return rows.map(_rowToFile).toList();
  }

  Future<void> linkFile(
    int fileId,
    int titleId, {
    MatchStatus matchStatus = MatchStatus.manualMatched,
    double matchConfidence = 1.0,
    bool isManualMatch = true,
    int? season,
    int? episode,
    bool updateEpisode = false,
  }) async {
    await (update(
      mediaFiles,
    )..where((MediaFiles f) => f.id.equals(fileId))).write(
      MediaFilesCompanion(
        titleId: Value<int?>(titleId),
        matchStatus: Value<String>(matchStatus.name),
        matchConfidence: Value<double>(matchConfidence),
        isManualMatch: Value<bool>(isManualMatch),
        season: updateEpisode
            ? Value<int?>(season)
            : const Value<int?>.absent(),
        episode: updateEpisode
            ? Value<int?>(episode)
            : const Value<int?>.absent(),
      ),
    );
  }

  Future<void> unlinkFile(int fileId) async {
    await (update(
      mediaFiles,
    )..where((MediaFiles f) => f.id.equals(fileId))).write(
      const MediaFilesCompanion(
        titleId: Value<int?>(null),
        matchStatus: Value<String>('unmatched'),
        matchConfidence: Value<double>(0.0),
        isManualMatch: Value<bool>(false),
      ),
    );
  }

  Future<void> deleteMediaFile(int fileId) async {
    await (delete(
      mediaFiles,
    )..where((MediaFiles f) => f.id.equals(fileId))).go();
  }

  // --- Profile-scoped Playback Progress & Watch History ---

  Future<void> upsertProgress(
    PlaybackProgress progress, {
    int? profileId,
  }) async {
    final int pid = profileId ?? progress.profileId;
    await into(playbackProgressRows).insertOnConflictUpdate(
      PlaybackProgressRowsCompanion(
        profileId: Value<int>(pid),
        mediaFileId: Value<int>(progress.mediaFileId),
        positionMs: Value<int>(progress.positionMs),
        durationMs: Value<int>(progress.durationMs),
        completed: Value<bool>(progress.completed),
        updatedAt: Value<DateTime>(progress.updatedAt),
      ),
    );
    if (progress.positionMs > 5000 || progress.completed) {
      final DbMediaFile? file =
          await (select(mediaFiles)
                ..where((MediaFiles f) => f.id.equals(progress.mediaFileId))
                ..limit(1))
              .getSingleOrNull();
      if (file != null) {
        final MediaTitle? title = file.titleId == null
            ? null
            : await titleById(file.titleId!);
        await recordWatchHistory(
          profileId: pid,
          mediaFileId: file.id,
          titleId: title?.dbId,
          tmdbId: title?.tmdbId,
          mediaType: title == null
              ? null
              : (title.mediaType == MediaType.tv ? 'tv' : 'movie'),
          displayTitle: title?.title ?? file.fileName,
          season: file.season,
          episode: file.episode,
          positionMs: progress.positionMs,
          durationMs: progress.durationMs,
          completed: progress.completed,
          watchedAt: progress.updatedAt,
        );
      }
    }
  }

  Future<PlaybackProgress?> progressForFile(
    int mediaFileId, {
    int profileId = 1,
  }) async {
    final DbPlaybackProgress? row =
        await (select(playbackProgressRows)..where(
              (PlaybackProgressRows t) =>
                  t.profileId.equals(profileId) &
                  t.mediaFileId.equals(mediaFileId),
            ))
            .getSingleOrNull();
    return row == null ? null : _rowToProgress(row);
  }

  Future<List<PlaybackProgress>> allProgressRows({int profileId = 1}) async {
    final List<DbPlaybackProgress> rows =
        await (select(playbackProgressRows)
              ..where((PlaybackProgressRows t) => t.profileId.equals(profileId))
              ..orderBy(<OrderClauseGenerator<PlaybackProgressRows>>[
                (PlaybackProgressRows t) => OrderingTerm.desc(t.updatedAt),
              ]))
            .get();
    return rows.map(_rowToProgress).toList();
  }

  Future<List<PlaybackProgress>> inProgressRows({int profileId = 1}) async {
    final List<DbPlaybackProgress> rows =
        await (select(playbackProgressRows)
              ..where(
                (PlaybackProgressRows t) =>
                    t.profileId.equals(profileId) &
                    t.completed.equals(false) &
                    t.positionMs.isBiggerThanValue(0),
              )
              ..orderBy(<OrderClauseGenerator<PlaybackProgressRows>>[
                (PlaybackProgressRows t) => OrderingTerm.desc(t.updatedAt),
              ]))
            .get();
    return rows.map(_rowToProgress).toList();
  }

  Future<void> deleteProgress(int mediaFileId, {int profileId = 1}) async {
    await (delete(playbackProgressRows)..where(
          (PlaybackProgressRows t) =>
              t.profileId.equals(profileId) & t.mediaFileId.equals(mediaFileId),
        ))
        .go();
  }

  Future<void> recordWatchHistory({
    required int profileId,
    int? mediaFileId,
    int? titleId,
    int? tmdbId,
    String? mediaType,
    required String displayTitle,
    int? season,
    int? episode,
    required int positionMs,
    required int durationMs,
    required bool completed,
    required DateTime watchedAt,
  }) async {
    final DbWatchHistoryRow? existing = mediaFileId == null
        ? null
        : await (select(watchHistoryRows)
                ..where(
                  (WatchHistoryRows r) =>
                      r.profileId.equals(profileId) &
                      r.mediaFileId.equals(mediaFileId),
                )
                ..limit(1))
              .getSingleOrNull();
    final WatchHistoryRowsCompanion companion = WatchHistoryRowsCompanion(
      profileId: Value<int>(profileId),
      mediaFileId: Value<int?>(mediaFileId),
      titleId: Value<int?>(titleId),
      tmdbId: Value<int?>(tmdbId),
      mediaType: Value<String?>(mediaType),
      displayTitle: Value<String>(displayTitle),
      season: Value<int?>(season),
      episode: Value<int?>(episode),
      positionMs: Value<int>(positionMs),
      durationMs: Value<int>(durationMs),
      completed: Value<bool>(completed),
      watchedAt: Value<DateTime>(watchedAt),
    );
    if (existing != null) {
      await (update(watchHistoryRows)
            ..where((WatchHistoryRows r) => r.id.equals(existing.id)))
          .write(companion);
    } else {
      await into(watchHistoryRows).insert(companion);
    }
  }

  Future<List<DbWatchHistoryRow>> watchHistoryForProfile(int profileId) async {
    return (select(watchHistoryRows)
          ..where((WatchHistoryRows r) => r.profileId.equals(profileId))
          ..orderBy(<OrderClauseGenerator<WatchHistoryRows>>[
            (WatchHistoryRows r) => OrderingTerm.desc(r.watchedAt),
          ]))
        .get();
  }

  // --- Profile-scoped Personal Ratings ---

  Future<void> upsertRating({
    required int profileId,
    int? titleId,
    int? tmdbId,
    required MediaType mediaType,
    required double rating,
  }) async {
    final String typeStr = mediaType == MediaType.tv ? 'tv' : 'movie';
    DbPersonalRating? existing;
    if (tmdbId != null) {
      existing =
          await (select(personalRatings)
                ..where(
                  (PersonalRatings r) =>
                      r.profileId.equals(profileId) &
                      r.tmdbId.equals(tmdbId) &
                      r.mediaType.equals(typeStr),
                )
                ..limit(1))
              .getSingleOrNull();
    } else if (titleId != null) {
      existing =
          await (select(personalRatings)
                ..where(
                  (PersonalRatings r) =>
                      r.profileId.equals(profileId) & r.titleId.equals(titleId),
                )
                ..limit(1))
              .getSingleOrNull();
    }
    final PersonalRatingsCompanion companion = PersonalRatingsCompanion(
      profileId: Value<int>(profileId),
      titleId: Value<int?>(titleId),
      tmdbId: Value<int?>(tmdbId),
      mediaType: Value<String>(typeStr),
      rating: Value<double>(rating),
      updatedAt: Value<DateTime>(DateTime.now()),
    );
    if (existing != null) {
      await (update(personalRatings)
            ..where((PersonalRatings r) => r.id.equals(existing!.id)))
          .write(companion);
    } else {
      await into(personalRatings).insert(companion);
    }
  }

  Future<void> deleteRating({
    required int profileId,
    int? titleId,
    int? tmdbId,
    required MediaType mediaType,
  }) async {
    final String typeStr = mediaType == MediaType.tv ? 'tv' : 'movie';
    if (tmdbId != null) {
      await (delete(personalRatings)..where(
            (PersonalRatings r) =>
                r.profileId.equals(profileId) &
                r.tmdbId.equals(tmdbId) &
                r.mediaType.equals(typeStr),
          ))
          .go();
    } else if (titleId != null) {
      await (delete(personalRatings)..where(
            (PersonalRatings r) =>
                r.profileId.equals(profileId) & r.titleId.equals(titleId),
          ))
          .go();
    }
  }

  Future<PersonalRating?> ratingForTitle({
    required int profileId,
    int? titleId,
    int? tmdbId,
    required MediaType mediaType,
  }) async {
    final String typeStr = mediaType == MediaType.tv ? 'tv' : 'movie';
    DbPersonalRating? row;
    if (tmdbId != null) {
      row =
          await (select(personalRatings)
                ..where(
                  (PersonalRatings r) =>
                      r.profileId.equals(profileId) &
                      r.tmdbId.equals(tmdbId) &
                      r.mediaType.equals(typeStr),
                )
                ..limit(1))
              .getSingleOrNull();
    }
    if (row == null && titleId != null) {
      row =
          await (select(personalRatings)
                ..where(
                  (PersonalRatings r) =>
                      r.profileId.equals(profileId) & r.titleId.equals(titleId),
                )
                ..limit(1))
              .getSingleOrNull();
    }
    return row == null ? null : _rowToRating(row);
  }

  Future<List<PersonalRating>> allRatingsForProfile(int profileId) async {
    final List<DbPersonalRating> rows =
        await (select(personalRatings)
              ..where((PersonalRatings r) => r.profileId.equals(profileId))
              ..orderBy(<OrderClauseGenerator<PersonalRatings>>[
                (PersonalRatings r) => OrderingTerm.desc(r.updatedAt),
              ]))
            .get();
    return rows.map(_rowToRating).toList();
  }

  // --- Profile-scoped Watchlist ---

  Future<List<DbWatchlistEntry>> allWatchlistEntries({
    int profileId = 1,
  }) async {
    final List<DbWatchlistEntry> rows =
        await (select(watchlistRows)
              ..where((WatchlistRows t) => t.profileId.equals(profileId))
              ..orderBy(<OrderClauseGenerator<WatchlistRows>>[
                (WatchlistRows t) => OrderingTerm.desc(t.addedAt),
              ]))
            .get();
    return rows;
  }

  Future<void> upsertWatchlistEntry(WatchlistRowsCompanion companion) async {
    await into(watchlistRows).insertOnConflictUpdate(companion);
  }

  Future<void> removeWatchlistEntry(
    int tmdbId,
    String mediaType, {
    int profileId = 1,
  }) async {
    await (delete(watchlistRows)..where(
          (WatchlistRows t) =>
              t.profileId.equals(profileId) &
              t.tmdbId.equals(tmdbId) &
              t.mediaType.equals(mediaType),
        ))
        .go();
  }

  Future<bool> isWatchlisted(
    int tmdbId,
    String mediaType, {
    int profileId = 1,
  }) async {
    final DbWatchlistEntry? row =
        await (select(watchlistRows)
              ..where(
                (WatchlistRows t) =>
                    t.profileId.equals(profileId) &
                    t.tmdbId.equals(tmdbId) &
                    t.mediaType.equals(mediaType),
              )
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  // --- Sync Queue ---

  Future<void> enqueueSyncOp(String key, String kind, String payload) async {
    await into(pendingSyncOps).insertOnConflictUpdate(
      PendingSyncOpsCompanion(
        key: Value<String>(key),
        kind: Value<String>(kind),
        payload: Value<String>(payload),
        createdAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  Future<List<DbSyncOp>> queuedSyncOps() async {
    return (select(pendingSyncOps)
          ..orderBy(<OrderClauseGenerator<PendingSyncOps>>[
            (PendingSyncOps t) => OrderingTerm.asc(t.createdAt),
          ]))
        .get();
  }

  Future<void> deleteSyncOp(String key) async {
    await (delete(
      pendingSyncOps,
    )..where((PendingSyncOps t) => t.key.equals(key))).go();
  }

  Future<void> clearSyncOps() async {
    await delete(pendingSyncOps).go();
  }
}

PlaybackProgress _rowToProgress(DbPlaybackProgress row) {
  return PlaybackProgress(
    profileId: row.profileId,
    mediaFileId: row.mediaFileId,
    positionMs: row.positionMs,
    durationMs: row.durationMs,
    completed: row.completed,
    updatedAt: row.updatedAt,
  );
}
