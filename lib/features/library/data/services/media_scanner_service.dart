import 'dart:async';

import '../../domain/entities/media_file.dart';
import '../../domain/entities/media_source.dart';
import '../../domain/entities/media_title.dart';
import '../../domain/services/media_source_gateway.dart';
import '../../domain/utils/filename_parser.dart';
import '../../domain/utils/match_evaluator.dart';
import '../datasources/library_local_datasource.dart';
import '../datasources/tmdb_remote_datasource.dart';
import '../models/tmdb_models.dart';
import 'local_library_organizer.dart';

class ScanProgress {
  const ScanProgress({
    required this.sourceName,
    required this.scanned,
    required this.matched,
    required this.needsReview,
    required this.unmatched,
    this.currentFile,
  });

  final String sourceName;
  final int scanned;
  final int matched;
  final int needsReview;
  final int unmatched;
  final String? currentFile;
}

class ScanSummary {
  const ScanSummary({
    required this.sourceName,
    this.added = 0,
    this.updated = 0,
    this.relocated = 0,
    this.removed = 0,
    this.autoMatched = 0,
    this.needsReview = 0,
    this.unmatched = 0,
    this.totalSeen = 0,
    this.error,
  });

  final String sourceName;
  final int added;
  final int updated;
  final int relocated;
  final int removed;
  final int autoMatched;
  final int needsReview;
  final int unmatched;
  final int totalSeen;
  final String? error;

  bool get hasError => error != null && error!.isNotEmpty;
}

class MediaScannerService {
  MediaScannerService({
    required this._database,
    required this._gateway,
    required this._tmdb,
  });

  final LibraryDatabase _database;
  final MediaSourceGateway _gateway;
  final TmdbRemoteDataSource _tmdb;

  Future<ScanSummary> scanSource(
    MediaSource source, {
    void Function(ScanProgress progress)? onProgress,
  }) async {
    final int? sourceId = source.id;
    if (sourceId == null) {
      return ScanSummary(
        sourceName: source.name,
        error: 'Media source must be saved before scanning.',
      );
    }

    final SourceAccessResult access = await _gateway.ensureAccess(source);
    if (access.refreshedBookmark != null) {
      await _database.updateSourceStatus(
        sourceId,
        status: access.status,
        bookmarkData: access.refreshedBookmark,
      );
    }
    if (access.status != MediaSourceStatus.accessible) {
      await _database.updateSourceStatus(
        sourceId,
        status: access.status,
        error: access.error,
      );
      final List<MediaFile> existing = await _database.filesForSource(sourceId);
      final MediaFileStatus targetStatus =
          access.status == MediaSourceStatus.permissionDenied
          ? MediaFileStatus.inaccessible
          : MediaFileStatus.missing;
      for (final MediaFile file in existing) {
        if (file.fileStatus != targetStatus) {
          await _database.updateMediaFile(
            file.copyWith(fileStatus: targetStatus),
          );
        }
      }
      return ScanSummary(
        sourceName: source.name,
        error: access.error ?? 'Folder is inaccessible.',
      );
    }

    final List<MediaFile> existingForSource = await _database.filesForSource(
      sourceId,
    );
    final Map<String, MediaFile> existingByPath = <String, MediaFile>{
      for (final MediaFile f in existingForSource) f.filePath: f,
    };
    final List<MediaFile> relocationPool = List<MediaFile>.of(
      existingForSource,
    );

    final Set<String> seenPaths = <String>{};
    final Map<String, MatchEvaluation> queryCache = <String, MatchEvaluation>{};
    final Set<int> enrichedTitleIds = <int>{};

    int added = 0;
    int updated = 0;
    int relocated = 0;
    int autoMatched = 0;
    int needsReview = 0;
    int unmatched = 0;
    int scanned = 0;

    try {
      await for (final DiscoveredVideoFile discovered in _gateway.scanFiles(
        source,
        resolvedPath: access.resolvedPath,
      )) {
        seenPaths.add(discovered.uri);
        scanned++;

        final ParsedFilename parsed = parseMediaPath(discovered.relativePath);
        final String ext = fileExtension(discovered.fileName);

        MediaFile? existing = existingByPath[discovered.uri];
        existing ??= await _database.fileByPath(discovered.uri);

        if (existing != null) {
          final bool metadataChanged =
              existing.sizeBytes != discovered.sizeBytes ||
              !_sameModifiedAt(existing.modifiedAt, discovered.modifiedAt) ||
              existing.fileStatus != MediaFileStatus.available ||
              existing.sourceId != sourceId;

          if (metadataChanged) {
            MediaFile next = existing.copyWith(
              sourceId: sourceId,
              relativePath: discovered.relativePath,
              extension: ext,
              sizeBytes: discovered.sizeBytes,
              modifiedAt: discovered.modifiedAt,
              fileStatus: MediaFileStatus.available,
              quality: existing.quality ?? parsed.quality,
              resolution: existing.resolution ?? parsed.resolution,
              normalizedTitle: parsed.normalizedTitle,
              parsedYear: parsed.year,
            );
            if (!existing.isManualMatch &&
                existing.titleId == null &&
                _tmdb.hasKey) {
              next = await _attemptAutoMatch(
                next,
                parsed,
                queryCache,
                enrichedTitleIds,
              );
            }
            if (next.titleId == null) {
              next = await LocalLibraryOrganizer.groupLocally(
                _database,
                next,
                parsed,
              );
            }
            await _database.updateMediaFile(next);
            updated++;
            if (next.matchStatus == MatchStatus.autoMatched) {
              autoMatched++;
            } else if (next.matchStatus == MatchStatus.needsReview) {
              needsReview++;
            } else if (next.matchStatus == MatchStatus.unmatched) {
              unmatched++;
            }
          }
        } else {
          final MediaFile? movedFrom = await _findMovedCandidate(
            relocationPool,
            seenPaths,
            discovered,
          );
          if (movedFrom != null) {
            relocationPool.remove(movedFrom);
            seenPaths.add(movedFrom.filePath);
            final MediaFile moved = movedFrom.copyWith(
              filePath: discovered.uri,
              fileName: discovered.fileName,
              relativePath: discovered.relativePath,
              extension: ext,
              modifiedAt: discovered.modifiedAt,
              fileStatus: MediaFileStatus.available,
            );
            await _database.updateMediaFile(moved);
            relocated++;
          } else {
            MediaFile fresh = MediaFile(
              sourceId: sourceId,
              filePath: discovered.uri,
              fileName: discovered.fileName,
              relativePath: discovered.relativePath,
              extension: ext,
              sizeBytes: discovered.sizeBytes,
              modifiedAt: discovered.modifiedAt,
              quality: parsed.quality,
              resolution: parsed.resolution,
              season: parsed.season,
              episode: parsed.episode,
              fileStatus: MediaFileStatus.available,
              matchStatus: MatchStatus.unmatched,
              normalizedTitle: parsed.normalizedTitle,
              parsedYear: parsed.year,
              createdAt: DateTime.now(),
            );
            if (_tmdb.hasKey) {
              fresh = await _attemptAutoMatch(
                fresh,
                parsed,
                queryCache,
                enrichedTitleIds,
              );
            }
            fresh = await _database.insertMediaFile(fresh);
            if (fresh.titleId == null) {
              fresh = await LocalLibraryOrganizer.groupLocally(
                _database,
                fresh,
                parsed,
              );
            }
            added++;
            if (fresh.matchStatus == MatchStatus.autoMatched) {
              autoMatched++;
            } else if (fresh.matchStatus == MatchStatus.needsReview) {
              needsReview++;
            } else if (fresh.matchStatus == MatchStatus.unmatched) {
              unmatched++;
            }
          }
        }

        if (scanned % 10 == 0) {
          onProgress?.call(
            ScanProgress(
              sourceName: source.name,
              scanned: scanned,
              matched: autoMatched,
              needsReview: needsReview,
              unmatched: unmatched,
              currentFile: discovered.fileName,
            ),
          );
          await Future<void>.delayed(Duration.zero);
        }
      }

      int removed = 0;
      for (final MediaFile existing in existingForSource) {
        if (!seenPaths.contains(existing.filePath) &&
            existing.fileStatus == MediaFileStatus.available) {
          await _database.updateMediaFile(
            existing.copyWith(fileStatus: MediaFileStatus.missing),
          );
          removed++;
        }
      }

      final int activeCount = seenPaths.length;
      await _database.updateSourceStatus(
        sourceId,
        status: MediaSourceStatus.accessible,
        error: null,
        lastScannedAt: DateTime.now(),
        fileCount: activeCount,
      );

      onProgress?.call(
        ScanProgress(
          sourceName: source.name,
          scanned: scanned,
          matched: autoMatched,
          needsReview: needsReview,
          unmatched: unmatched,
        ),
      );

      return ScanSummary(
        sourceName: source.name,
        added: added,
        updated: updated,
        relocated: relocated,
        removed: removed,
        autoMatched: autoMatched,
        needsReview: needsReview,
        unmatched: unmatched,
        totalSeen: scanned,
      );
    } catch (e) {
      await _database.updateSourceStatus(
        sourceId,
        status: MediaSourceStatus.permissionDenied,
        error: e.toString(),
      );
      return ScanSummary(
        sourceName: source.name,
        added: added,
        updated: updated,
        relocated: relocated,
        totalSeen: scanned,
        error: 'Scan failed: $e',
      );
    }
  }

  Future<MediaFile> _attemptAutoMatch(
    MediaFile file,
    ParsedFilename parsed,
    Map<String, MatchEvaluation> queryCache,
    Set<int> enrichedTitleIds,
  ) async {
    if (parsed.classification == MediaClassification.unknown ||
        parsed.title.trim().isEmpty) {
      return file.copyWith(
        matchStatus: MatchStatus.unmatched,
        matchConfidence: parsed.confidence,
      );
    }
    final String cacheKey =
        '${parsed.isTv ? 'tv' : 'movie'}:${parsed.normalizedTitle}:${parsed.year ?? ''}';
    MatchEvaluation? evaluation = queryCache[cacheKey];
    if (evaluation == null) {
      try {
        final List<MediaTitle> candidates = await _tmdb.search(
          parsed.title,
          year: parsed.year,
          mediaType: parsed.isTv ? MediaType.tv : MediaType.movie,
        );
        evaluation = MatchEvaluator.evaluate(parsed, candidates);
        queryCache[cacheKey] = evaluation;
      } catch (_) {
        return file;
      }
    }

    if (!evaluation.isAutoAccepted || evaluation.candidate == null) {
      return file.copyWith(
        matchStatus: evaluation.status,
        matchConfidence: evaluation.confidence,
      );
    }

    MediaTitle candidate = evaluation.candidate!;
    if (candidate.tmdbId != null) {
      try {
        final MediaTitle? alreadyCached = await _database.titleByTmdb(
          candidate.tmdbId!,
          candidate.mediaType == MediaType.tv ? 'tv' : 'movie',
        );
        if (alreadyCached != null &&
            alreadyCached.metadataUpdatedAt != null &&
            DateTime.now()
                    .difference(alreadyCached.metadataUpdatedAt!)
                    .inHours <
                24) {
          candidate = alreadyCached;
        } else {
          candidate = candidate.mediaType == MediaType.tv
              ? await _tmdb.tvDetails(candidate.tmdbId!)
              : await _tmdb.movieDetails(candidate.tmdbId!);
        }
      } catch (_) {
        // Keep summary candidate when detail request fails.
      }
    }

    final MediaTitle stored = await _database.upsertTitle(candidate);
    if (stored.dbId != null &&
        stored.tmdbId != null &&
        stored.mediaType == MediaType.tv &&
        !enrichedTitleIds.contains(stored.dbId!)) {
      enrichedTitleIds.add(stored.dbId!);
      await cacheTvShowMetadata(stored.dbId!, stored.tmdbId!, file.season);
    }

    return file.copyWith(
      titleId: stored.dbId,
      matchStatus: MatchStatus.autoMatched,
      matchConfidence: evaluation.confidence,
    );
  }

  Future<void> cacheTvShowMetadata(
    int titleDbId,
    int tmdbId,
    int? seasonNumber,
  ) async {
    try {
      final List<TmdbSeason> seasons = await _tmdb.tvSeasons(tmdbId);
      await _database.cacheSeasons(titleDbId, seasons);
      if (seasonNumber != null && seasonNumber > 0) {
        final List<TmdbEpisode> episodes = await _tmdb.seasonEpisodes(
          tmdbId,
          seasonNumber,
        );
        await _database.cacheSeasonEpisodes(titleDbId, seasonNumber, episodes);
      }
    } catch (_) {
      // Metadata caching is best-effort; playback and browsing still work.
    }
  }

  Future<MediaFile?> _findMovedCandidate(
    List<MediaFile> candidates,
    Set<String> seenPaths,
    DiscoveredVideoFile discovered,
  ) async {
    if (discovered.sizeBytes <= 0) return null;
    for (final MediaFile candidate in candidates) {
      if (candidate.fileName == discovered.fileName &&
          candidate.sizeBytes == discovered.sizeBytes &&
          !seenPaths.contains(candidate.filePath)) {
        if (candidate.fileStatus != MediaFileStatus.available ||
            !await _gateway.fileExists(candidate.filePath)) {
          return candidate;
        }
      }
    }
    return null;
  }

  bool _sameModifiedAt(DateTime? a, DateTime? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    return a.difference(b).inSeconds.abs() <= 2;
  }
}
