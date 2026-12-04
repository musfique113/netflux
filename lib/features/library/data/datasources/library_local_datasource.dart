import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/entities/media_file.dart';
import '../../domain/entities/media_title.dart';
import '../../../playback/domain/entities/playback_progress.dart';

part 'library_local_datasource.g.dart';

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
}

@DataClassName('DbMediaFile')
class MediaFiles extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get titleId => integer().nullable().references(Titles, #id)();

  TextColumn get filePath => text()();

  TextColumn get fileName => text()();

  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();

  TextColumn get quality => text().nullable()();

  IntColumn get season => integer().nullable()();

  IntColumn get episode => integer().nullable()();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('DbPlaybackProgress')
class PlaybackProgressRows extends Table {
  IntColumn get mediaFileId => integer()();

  IntColumn get positionMs => integer().withDefault(const Constant(0))();

  IntColumn get durationMs => integer().withDefault(const Constant(0))();

  BoolColumn get completed => boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => <Column>{mediaFileId};
}

@DataClassName('DbWatchlistEntry')
class WatchlistRows extends Table {
  IntColumn get tmdbId => integer()();

  TextColumn get mediaType => text()();

  TextColumn get title => text()();

  TextColumn get posterUrl => text().nullable()();

  DateTimeColumn get addedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => <Column>{tmdbId, mediaType};
}

@DataClassName('DbSyncOp')
class PendingSyncOps extends Table {
  TextColumn get key => text()();

  TextColumn get kind => text()();

  TextColumn get payload => text()();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => <Column>{key};
}

MediaTitle _rowToTitle(Title row) {
  final List<dynamic> genreJson =
      jsonDecode(row.genres) as List<dynamic>? ?? <dynamic>[];
  final List<String> genres =
      genreJson.map((dynamic g) => g.toString()).toList();
  final String? releaseDate = row.releaseDate;
  final int? year = releaseDate != null && releaseDate.length >= 4
      ? int.tryParse(releaseDate.substring(0, 4))
      : null;
  return MediaTitle(
    id: 'db:${row.id}',
    dbId: row.id,
    tmdbId: row.tmdbId,
    mediaType:
        row.mediaType == 'tv' ? MediaType.tv : MediaType.movie,
    title: row.title,
    year: year,
    genre: genres.isEmpty ? '' : genres.first,
    genres: genres,
    rating: row.voteAverage,
    overview: row.overview ?? '',
    posterUrl: row.posterUrl,
    backdropUrl: row.backdropUrl,
  );
}

MediaFile _rowToFile(DbMediaFile row) {
  return MediaFile(
    id: row.id,
    titleId: row.titleId,
    filePath: row.filePath,
    fileName: row.fileName,
    sizeBytes: row.sizeBytes,
    quality: row.quality,
    season: row.season,
    episode: row.episode,
    createdAt: row.createdAt,
  );
}

@DriftDatabase(
  tables: <Type>[
    Titles,
    MediaFiles,
    PlaybackProgressRows,
    WatchlistRows,
    PendingSyncOps,
  ],
)
class LibraryDatabase extends _$LibraryDatabase {
  LibraryDatabase() : super(driftDatabase(name: 'netflux-library'));

  LibraryDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async => m.createAll(),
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
        },
      );

  Future<List<MediaTitle>> allTitles() async {
    final List<Title> rows =
        await (select(titles)..orderBy(<OrderClauseGenerator<Titles>>[
              (Titles t) => OrderingTerm.desc(t.id),
            ])).get();
    return rows.map(_rowToTitle).toList();
  }

  Future<MediaTitle?> titleByTmdb(int tmdbId, String mediaType) async {
    final Title? row = await (select(titles)
          ..where(
            (Titles t) =>
                t.tmdbId.equals(tmdbId) & t.mediaType.equals(mediaType),
          )
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : _rowToTitle(row);
  }

  Future<MediaTitle> upsertTitle(MediaTitle title) async {
    final TitlesCompanion companion = TitlesCompanion(
      tmdbId: Value<int?>(title.tmdbId),
      mediaType: Value<String>(
        title.mediaType == MediaType.tv ? 'tv' : 'movie',
      ),
      title: Value<String>(title.title),
      overview: Value<String?>(title.overview),
      posterUrl: Value<String?>(title.posterUrl),
      backdropUrl: Value<String?>(title.backdropUrl),
      releaseDate: Value<String?>(title.year?.toString()),
      voteAverage: Value<double>(title.rating),
      genres: Value<String>(jsonEncode(title.genres)),
    );
    if (title.tmdbId != null) {
      final MediaTitle? existing = await titleByTmdb(
        title.tmdbId!,
        title.mediaType == MediaType.tv ? 'tv' : 'movie',
      );
      if (existing != null && existing.dbId != null) {
        await (update(titles)..where((Titles t) => t.id.equals(existing.dbId!)))
            .write(companion);
        final MediaTitle? updated = await titleByTmdb(
          title.tmdbId!,
          title.mediaType == MediaType.tv ? 'tv' : 'movie',
        );
        return updated ?? title;
      }
    }
    final int id = await into(titles).insert(companion);
    final Title row =
        await (select(titles)..where((Titles t) => t.id.equals(id)))
            .getSingle();
    return _rowToTitle(row);
  }

  Future<MediaFile> insertMediaFile(MediaFile file) async {
    final int id = await into(mediaFiles).insert(
      MediaFilesCompanion(
        titleId: Value<int?>(file.titleId),
        filePath: Value<String>(file.filePath),
        fileName: Value<String>(file.fileName),
        sizeBytes: Value<int>(file.sizeBytes),
        quality: Value<String?>(file.quality),
        season: Value<int?>(file.season),
        episode: Value<int?>(file.episode),
        createdAt: Value<DateTime>(file.createdAt),
      ),
    );
    final DbMediaFile row = await (select(mediaFiles)
          ..where((MediaFiles f) => f.id.equals(id)))
        .getSingle();
    return _rowToFile(row);
  }

  Future<List<MediaFile>> allMediaFiles() async {
    final List<DbMediaFile> rows =
        await (select(mediaFiles)..orderBy(<OrderClauseGenerator<MediaFiles>>[
              (MediaFiles f) => OrderingTerm.desc(f.id),
            ])).get();
    return rows.map(_rowToFile).toList();
  }

  Future<List<MediaFile>> unmatchedMediaFiles() async {
    final List<DbMediaFile> rows = await (select(mediaFiles)
          ..where((MediaFiles f) => f.titleId.isNull()))
        .get();
    return rows.map(_rowToFile).toList();
  }

  Future<void> linkFile(int fileId, int titleId) async {
    await (update(mediaFiles)..where((MediaFiles f) => f.id.equals(fileId)))
        .write(MediaFilesCompanion(titleId: Value<int?>(titleId)));
  }

  Future<void> upsertProgress(PlaybackProgress progress) async {
    await into(playbackProgressRows).insertOnConflictUpdate(
      PlaybackProgressRowsCompanion(
        mediaFileId: Value<int>(progress.mediaFileId),
        positionMs: Value<int>(progress.positionMs),
        durationMs: Value<int>(progress.durationMs),
        completed: Value<bool>(progress.completed),
        updatedAt: Value<DateTime>(progress.updatedAt),
      ),
    );
  }

  Future<PlaybackProgress?> progressForFile(int mediaFileId) async {
    final DbPlaybackProgress? row =
        await (select(playbackProgressRows)..where(
              (PlaybackProgressRows t) =>
                  t.mediaFileId.equals(mediaFileId),
            ))
            .getSingleOrNull();
    return row == null ? null : _rowToProgress(row);
  }

  Future<List<PlaybackProgress>> allProgressRows() async {
    final List<DbPlaybackProgress> rows =
        await (select(playbackProgressRows)
              ..orderBy(<OrderClauseGenerator<PlaybackProgressRows>>[
                (PlaybackProgressRows t) =>
                    OrderingTerm.desc(t.updatedAt),
              ]))
            .get();
    return rows.map(_rowToProgress).toList();
  }

  Future<List<PlaybackProgress>> inProgressRows() async {    final List<DbPlaybackProgress> rows =
        await (select(playbackProgressRows)
              ..where(
                (PlaybackProgressRows t) =>
                    t.completed.equals(false) &
                    t.positionMs.isBiggerThanValue(0),
              )
              ..orderBy(<OrderClauseGenerator<PlaybackProgressRows>>[
                (PlaybackProgressRows t) =>
                    OrderingTerm.desc(t.updatedAt),
              ]))
            .get();
    return rows.map(_rowToProgress).toList();
  }

  Future<void> deleteProgress(int mediaFileId) async {
    await (delete(playbackProgressRows)..where(
          (PlaybackProgressRows t) => t.mediaFileId.equals(mediaFileId),
        ))
        .go();
  }

  Future<List<DbWatchlistEntry>> allWatchlistEntries() async {
    final List<DbWatchlistEntry> rows = await (select(watchlistRows)
          ..orderBy(<OrderClauseGenerator<WatchlistRows>>[
            (WatchlistRows t) => OrderingTerm.desc(t.addedAt),
          ]))
        .get();
    return rows;
  }

  Future<void> upsertWatchlistEntry(
    WatchlistRowsCompanion companion,
  ) async {
    await into(watchlistRows).insertOnConflictUpdate(companion);
  }

  Future<void> removeWatchlistEntry(int tmdbId, String mediaType) async {
    await (delete(watchlistRows)..where(
          (WatchlistRows t) =>
              t.tmdbId.equals(tmdbId) & t.mediaType.equals(mediaType),
        ))
        .go();
  }

  Future<bool> isWatchlisted(int tmdbId, String mediaType) async {
    final DbWatchlistEntry? row = await (select(watchlistRows)
          ..where(
            (WatchlistRows t) =>
                t.tmdbId.equals(tmdbId) & t.mediaType.equals(mediaType),
          )
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  Future<void> enqueueSyncOp(
    String key,
    String kind,
    String payload,
  ) async {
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
    await (delete(pendingSyncOps)..where(
          (PendingSyncOps t) => t.key.equals(key),
        ))
        .go();
  }

  Future<void> clearSyncOps() async {
    await delete(pendingSyncOps).go();
  }
}

PlaybackProgress _rowToProgress(DbPlaybackProgress row) {
  return PlaybackProgress(
    mediaFileId: row.mediaFileId,
    positionMs: row.positionMs,
    durationMs: row.durationMs,
    completed: row.completed,
    updatedAt: row.updatedAt,
  );
}
