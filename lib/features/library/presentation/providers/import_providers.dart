import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../data/datasources/library_local_datasource.dart';
import '../../data/datasources/tmdb_remote_datasource.dart';
import '../../data/services/local_library_organizer.dart';
import '../../data/services/media_scanner_service.dart';
import '../../domain/entities/media_file.dart';
import '../../domain/entities/media_source.dart';
import '../../domain/entities/media_title.dart';
import '../../domain/services/media_source_gateway.dart';
import '../../domain/usecases/link_file_to_title.dart';
import '../../domain/usecases/save_media_file.dart';
import '../../domain/usecases/save_title.dart';
import '../../domain/utils/filename_parser.dart';
import '../../domain/utils/match_evaluator.dart';
import '../../../playback/presentation/providers/player_providers.dart';
import 'library_providers.dart';

class ImportedFileEntry {
  const ImportedFileEntry({
    required this.file,
    required this.parsed,
    required this.matched,
    this.matchedTitle,
  });

  final MediaFile file;
  final ParsedFilename parsed;
  final bool matched;
  final MediaTitle? matchedTitle;

  ImportedFileEntry copyWith({
    MediaFile? file,
    bool? matched,
    MediaTitle? matchedTitle,
    bool clearTitle = false,
  }) {
    return ImportedFileEntry(
      file: file ?? this.file,
      parsed: parsed,
      matched: matched ?? this.matched,
      matchedTitle: clearTitle ? null : (matchedTitle ?? this.matchedTitle),
    );
  }
}

class ImportState {
  const ImportState({
    this.running = false,
    this.scanned = 0,
    this.total = 0,
    this.matched = 0,
    this.files = const <ImportedFileEntry>[],
    this.sources = const <MediaSource>[],
    this.lastSummary,
    this.errorMessage,
    this.activeSourceName,
  });

  final bool running;
  final int scanned;
  final int total;
  final int matched;
  final List<ImportedFileEntry> files;
  final List<MediaSource> sources;
  final ScanSummary? lastSummary;
  final String? errorMessage;
  final String? activeSourceName;

  ImportState copyWith({
    bool? running,
    int? scanned,
    int? total,
    int? matched,
    List<ImportedFileEntry>? files,
    List<MediaSource>? sources,
    ScanSummary? lastSummary,
    bool clearSummary = false,
    String? errorMessage,
    bool clearError = false,
    String? activeSourceName,
    bool clearActiveSource = false,
  }) {
    return ImportState(
      running: running ?? this.running,
      scanned: scanned ?? this.scanned,
      total: total ?? this.total,
      matched: matched ?? this.matched,
      files: files ?? this.files,
      sources: sources ?? this.sources,
      lastSummary: clearSummary ? null : (lastSummary ?? this.lastSummary),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      activeSourceName: clearActiveSource
          ? null
          : (activeSourceName ?? this.activeSourceName),
    );
  }
}

class ImportNotifier extends Notifier<ImportState> {
  @override
  ImportState build() => const ImportState();

  Future<void> loadExisting() async {
    try {
      final LibraryDatabase db = ref.read(libraryDatabaseProvider);
      final int organized = await LocalLibraryOrganizer.organizeUnlinkedFiles(
        db,
      );
      final List<MediaFile> files = await ref
          .read(libraryRepositoryProvider)
          .getMediaFiles();
      final List<MediaTitle> titles = await ref
          .read(libraryRepositoryProvider)
          .getLibraryTitles();
      final List<MediaSource> sources = await db.allSources();
      final Map<int?, MediaTitle> byDbId = <int?, MediaTitle>{
        for (final MediaTitle title in titles) title.dbId: title,
      };
      state = state.copyWith(
        sources: sources,
        files: files
            .map(
              (MediaFile file) => ImportedFileEntry(
                file: file,
                parsed: parseMediaPath(file.relativePath ?? file.fileName),
                matched:
                    file.matchStatus == MatchStatus.autoMatched ||
                    file.matchStatus == MatchStatus.manualMatched,
                matchedTitle: file.titleId == null
                    ? null
                    : byDbId[file.titleId],
              ),
            )
            .toList(),
      );
      if (organized > 0) {
        ref.invalidate(libraryTitlesProvider);
        ref.invalidate(allMediaFilesProvider);
      }
    } catch (_) {
      state = const ImportState();
    }
  }

  Future<void> importPickedFiles() async {
    final List<PlatformFile> picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const <String>[
        'mp4',
        'mkv',
        'avi',
        'mov',
        'webm',
        'm4v',
        'wmv',
        'flv',
      ],
    );
    if (picked.isEmpty) {
      return;
    }
    final List<({String path, String name, int size})> targets =
        <({String path, String name, int size})>[];
    for (final PlatformFile file in picked) {
      final String path = file.path ?? file.uri.toString();
      if (path.isEmpty) continue;
      targets.add((path: path, name: file.name, size: file.lengthSync() ?? 0));
    }
    await _importPickedTargets(targets);
  }

  Future<void> scanFolder() => addAndScanFolder();

  Future<void> addAndScanFolder() async {
    final MediaSourceGateway gateway = ref.read(mediaSourceGatewayProvider);
    final MediaSource? picked = await gateway.pickFolder();
    if (picked == null) {
      return;
    }
    final LibraryDatabase db = ref.read(libraryDatabaseProvider);
    final MediaSource saved = await db.upsertSource(picked);
    await rescanSource(saved);
  }

  Future<void> reauthorizeSource(MediaSource source) async {
    final MediaSourceGateway gateway = ref.read(mediaSourceGatewayProvider);
    final MediaSource? reauth = await gateway.reauthorizeFolder(source);
    if (reauth == null) return;
    final LibraryDatabase db = ref.read(libraryDatabaseProvider);
    final MediaSource saved = await db.upsertSource(
      reauth.copyWith(status: MediaSourceStatus.accessible, clearError: true),
    );
    await rescanSource(saved);
  }

  Future<void> removeSource(
    MediaSource source, {
    bool deleteIndexedFiles = true,
  }) async {
    final int? sourceId = source.id;
    if (sourceId == null) return;
    final MediaSourceGateway gateway = ref.read(mediaSourceGatewayProvider);
    await gateway.releaseAccess(source);
    final LibraryDatabase db = ref.read(libraryDatabaseProvider);
    if (deleteIndexedFiles) {
      final List<MediaFile> files = await db.filesForSource(sourceId);
      for (final MediaFile file in files) {
        if (file.id != null) {
          await db.deleteMediaFile(file.id!);
        }
      }
    }
    await db.deleteSource(sourceId);
    await loadExisting();
    ref.invalidate(mediaSourcesProvider);
    ref.invalidate(allMediaFilesProvider);
    ref.invalidate(libraryTitlesProvider);
  }

  Future<void> rescanSource(MediaSource source) async {
    if (state.running) return;
    state = state.copyWith(
      running: true,
      scanned: 0,
      total: 0,
      matched: 0,
      activeSourceName: source.name,
      clearError: true,
      clearSummary: true,
    );
    final MediaScannerService scanner = ref.read(mediaScannerServiceProvider);
    final ScanSummary summary = await scanner.scanSource(
      source,
      onProgress: (ScanProgress progress) {
        if (!ref.mounted) return;
        state = state.copyWith(
          scanned: progress.scanned,
          matched: progress.matched,
        );
      },
    );
    await loadExisting();
    state = state.copyWith(
      running: false,
      lastSummary: summary,
      errorMessage: summary.error,
      clearActiveSource: true,
    );
    ref.invalidate(mediaSourcesProvider);
    ref.invalidate(allMediaFilesProvider);
    ref.invalidate(libraryTitlesProvider);
  }

  Future<void> rescanAllSources() async {
    if (state.running) return;
    final LibraryDatabase db = ref.read(libraryDatabaseProvider);
    final List<MediaSource> sources = await db.allSources();
    if (sources.isEmpty) return;
    int added = 0;
    int updated = 0;
    int relocated = 0;
    int removed = 0;
    int autoMatched = 0;
    int needsReview = 0;
    int unmatched = 0;
    int totalSeen = 0;
    String? firstError;

    state = state.copyWith(
      running: true,
      scanned: 0,
      total: 0,
      matched: 0,
      clearError: true,
      clearSummary: true,
    );

    final MediaScannerService scanner = ref.read(mediaScannerServiceProvider);
    for (final MediaSource source in sources) {
      state = state.copyWith(activeSourceName: source.name);
      final ScanSummary s = await scanner.scanSource(
        source,
        onProgress: (ScanProgress progress) {
          if (!ref.mounted) return;
          state = state.copyWith(
            scanned: progress.scanned,
            matched: progress.matched,
          );
        },
      );
      added += s.added;
      updated += s.updated;
      relocated += s.relocated;
      removed += s.removed;
      autoMatched += s.autoMatched;
      needsReview += s.needsReview;
      unmatched += s.unmatched;
      totalSeen += s.totalSeen;
      if (s.hasError && firstError == null) {
        firstError = '${source.name}: ${s.error}';
      }
    }

    await loadExisting();
    state = state.copyWith(
      running: false,
      clearActiveSource: true,
      errorMessage: firstError,
      lastSummary: ScanSummary(
        sourceName: '${sources.length} folders',
        added: added,
        updated: updated,
        relocated: relocated,
        removed: removed,
        autoMatched: autoMatched,
        needsReview: needsReview,
        unmatched: unmatched,
        totalSeen: totalSeen,
        error: firstError,
      ),
    );
    ref.invalidate(mediaSourcesProvider);
    ref.invalidate(allMediaFilesProvider);
    ref.invalidate(libraryTitlesProvider);
  }

  Future<void> _importPickedTargets(
    List<({String path, String name, int size})> targets,
  ) async {
    final Set<String> known = state.files
        .map((ImportedFileEntry e) => e.file.filePath)
        .toSet();
    final List<({String path, String name, int size})> fresh = targets
        .where(
          (({String path, String name, int size}) t) => !known.contains(t.path),
        )
        .toList();
    if (fresh.isEmpty) {
      return;
    }
    final TmdbRemoteDataSource tmdb = ref.read(tmdbDataSourceProvider);
    final SaveTitle saveTitle = ref.read(saveTitleProvider);
    final SaveMediaFile saveMediaFile = ref.read(saveMediaFileProvider);
    final LinkFileToTitle linkFile = ref.read(linkFileToTitleProvider);
    final LibraryDatabase db = ref.read(libraryDatabaseProvider);
    final MediaScannerService scanner = ref.read(mediaScannerServiceProvider);

    state = state.copyWith(
      running: true,
      total: fresh.length,
      scanned: 0,
      matched: 0,
      clearError: true,
      clearSummary: true,
    );
    final List<ImportedFileEntry> entries = List<ImportedFileEntry>.of(
      state.files,
    );
    int autoMatched = 0;
    int needsReview = 0;
    int unmatched = 0;

    for (final ({String path, String name, int size}) target in fresh) {
      final String fileName = target.name.isEmpty
          ? p.basename(target.path)
          : target.name;
      final ParsedFilename parsed = parseFilename(fileName);
      int size = target.size;
      DateTime? modifiedAt;
      if (!target.path.startsWith('content://')) {
        try {
          final FileStat stat = await File(target.path).stat();
          if (stat.size > 0) size = stat.size;
          modifiedAt = stat.modified;
        } catch (_) {}
      }

      MediaFile saved = await saveMediaFile(
        MediaFile(
          filePath: target.path,
          fileName: fileName,
          extension: fileExtension(fileName),
          sizeBytes: size,
          modifiedAt: modifiedAt,
          quality: parsed.quality,
          resolution: parsed.resolution,
          season: parsed.season,
          episode: parsed.episode,
          normalizedTitle: parsed.normalizedTitle,
          parsedYear: parsed.year,
          createdAt: DateTime.now(),
        ),
      );
      MediaTitle? matchedTitle;
      bool matched = false;
      if (tmdb.hasKey &&
          parsed.classification != MediaClassification.unknown &&
          parsed.title.isNotEmpty) {
        try {
          final List<MediaTitle> candidates = await tmdb.search(
            parsed.title,
            year: parsed.year,
            mediaType: parsed.isTv ? MediaType.tv : MediaType.movie,
          );
          final MatchEvaluation evaluation = MatchEvaluator.evaluate(
            parsed,
            candidates,
          );
          if (evaluation.isAutoAccepted && evaluation.candidate != null) {
            MediaTitle detail = evaluation.candidate!;
            if (detail.tmdbId != null) {
              try {
                detail = detail.mediaType == MediaType.tv
                    ? await tmdb.tvDetails(detail.tmdbId!)
                    : await tmdb.movieDetails(detail.tmdbId!);
              } catch (_) {}
            }
            final MediaTitle stored = await saveTitle(detail);
            if (stored.dbId != null && saved.id != null) {
              await db.linkFile(
                saved.id!,
                stored.dbId!,
                matchStatus: MatchStatus.autoMatched,
                matchConfidence: evaluation.confidence,
                isManualMatch: false,
              );
              await linkFile(saved.id!, stored.dbId!);
              if (stored.tmdbId != null && stored.mediaType == MediaType.tv) {
                await scanner.cacheTvShowMetadata(
                  stored.dbId!,
                  stored.tmdbId!,
                  saved.season,
                );
              }
              saved = saved.copyWith(
                titleId: stored.dbId,
                matchStatus: MatchStatus.autoMatched,
                matchConfidence: evaluation.confidence,
              );
              matchedTitle = stored;
              matched = true;
              autoMatched++;
            }
          } else {
            saved = saved.copyWith(
              matchStatus: evaluation.status,
              matchConfidence: evaluation.confidence,
            );
            await db.updateMediaFile(saved);
            if (evaluation.status == MatchStatus.needsReview) {
              needsReview++;
            } else {
              unmatched++;
            }
          }
        } catch (_) {
          unmatched++;
        }
      } else {
        unmatched++;
      }

      if (!matched && saved.titleId == null) {
        saved = await LocalLibraryOrganizer.groupLocally(db, saved, parsed);
        if (saved.titleId != null) {
          matchedTitle = await db.titleById(saved.titleId!);
        }
      }

      entries.insert(
        0,
        ImportedFileEntry(
          file: saved,
          parsed: parsed,
          matched: matched,
          matchedTitle: matchedTitle,
        ),
      );
      state = state.copyWith(
        scanned: state.scanned + 1,
        matched: matched ? state.matched + 1 : state.matched,
        files: List<ImportedFileEntry>.of(entries),
      );
    }
    state = state.copyWith(
      running: false,
      lastSummary: ScanSummary(
        sourceName: 'Imported files',
        added: fresh.length,
        autoMatched: autoMatched,
        needsReview: needsReview,
        unmatched: unmatched,
        totalSeen: fresh.length,
      ),
    );
    ref.invalidate(allMediaFilesProvider);
    ref.invalidate(libraryTitlesProvider);
  }

  Future<void> manualMatch(
    int fileId,
    MediaTitle title, {
    int? season,
    int? episode,
    bool updateEpisode = false,
  }) async {
    final TmdbRemoteDataSource tmdb = ref.read(tmdbDataSourceProvider);
    final SaveTitle saveTitle = ref.read(saveTitleProvider);
    final LibraryDatabase db = ref.read(libraryDatabaseProvider);
    final MediaScannerService scanner = ref.read(mediaScannerServiceProvider);

    MediaTitle enriched = title;
    if (tmdb.hasKey && title.tmdbId != null) {
      try {
        enriched = title.mediaType == MediaType.tv
            ? await tmdb.tvDetails(title.tmdbId!)
            : await tmdb.movieDetails(title.tmdbId!);
      } catch (_) {}
    }

    final MediaTitle stored = await saveTitle(enriched);
    if (stored.dbId == null) {
      return;
    }
    await db.linkFile(
      fileId,
      stored.dbId!,
      matchStatus: MatchStatus.manualMatched,
      matchConfidence: 1.0,
      isManualMatch: true,
      season: season,
      episode: episode,
      updateEpisode: updateEpisode,
    );
    if (stored.tmdbId != null && stored.mediaType == MediaType.tv) {
      await scanner.cacheTvShowMetadata(stored.dbId!, stored.tmdbId!, season);
    }
    final List<ImportedFileEntry> entries = state.files.map((
      ImportedFileEntry entry,
    ) {
      if (entry.file.id != fileId) return entry;
      final MediaFile updatedFile = entry.file.copyWith(
        titleId: stored.dbId,
        matchStatus: MatchStatus.manualMatched,
        matchConfidence: 1.0,
        isManualMatch: true,
        season: updateEpisode ? season : entry.file.season,
        episode: updateEpisode ? episode : entry.file.episode,
        clearEpisode: updateEpisode && season == null && episode == null,
      );
      return entry.copyWith(
        file: updatedFile,
        matched: true,
        matchedTitle: stored,
      );
    }).toList();
    state = state.copyWith(
      files: entries,
      matched: entries.where((ImportedFileEntry e) => e.matched).length,
    );
    ref.invalidate(allMediaFilesProvider);
    ref.invalidate(libraryTitlesProvider);
    ref.invalidate(filesForTitleProvider(stored.dbId!));
  }

  Future<void> unlinkMatch(int fileId) async {
    final LibraryDatabase db = ref.read(libraryDatabaseProvider);
    await db.unlinkFile(fileId);
    final List<ImportedFileEntry> entries = state.files.map((
      ImportedFileEntry entry,
    ) {
      if (entry.file.id != fileId) return entry;
      return entry.copyWith(
        file: entry.file.copyWith(
          clearTitleId: true,
          matchStatus: MatchStatus.unmatched,
          matchConfidence: 0.0,
          isManualMatch: false,
        ),
        matched: false,
        clearTitle: true,
      );
    }).toList();
    state = state.copyWith(
      files: entries,
      matched: entries.where((ImportedFileEntry e) => e.matched).length,
    );
    ref.invalidate(allMediaFilesProvider);
    ref.invalidate(libraryTitlesProvider);
  }

  Future<void> removeFileRecord(int fileId) async {
    final LibraryDatabase db = ref.read(libraryDatabaseProvider);
    await db.deleteMediaFile(fileId);
    final List<ImportedFileEntry> entries = state.files
        .where((ImportedFileEntry e) => e.file.id != fileId)
        .toList();
    state = state.copyWith(
      files: entries,
      matched: entries.where((ImportedFileEntry e) => e.matched).length,
    );
    ref.invalidate(allMediaFilesProvider);
    ref.invalidate(libraryTitlesProvider);
  }
}

final NotifierProvider<ImportNotifier, ImportState> importProvider =
    NotifierProvider<ImportNotifier, ImportState>(ImportNotifier.new);

class ManualMatchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) {
    state = value;
  }
}

final NotifierProvider<ManualMatchQueryNotifier, String>
manualMatchQueryProvider = NotifierProvider<ManualMatchQueryNotifier, String>(
  ManualMatchQueryNotifier.new,
);

final FutureProvider<List<MediaTitle>> manualMatchResultsProvider =
    FutureProvider<List<MediaTitle>>((Ref ref) async {
      final String query = ref.watch(manualMatchQueryProvider).trim();
      if (query.length < 2) {
        return <MediaTitle>[];
      }
      final TmdbRemoteDataSource tmdb = ref.watch(tmdbDataSourceProvider);
      if (!tmdb.hasKey) {
        return <MediaTitle>[];
      }
      await Future<void>.delayed(const Duration(milliseconds: 350));
      try {
        return await tmdb.search(query);
      } catch (_) {
        return <MediaTitle>[];
      }
    });
