import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../domain/entities/media_file.dart';
import '../../domain/entities/media_title.dart';
import '../../domain/usecases/link_file_to_title.dart';
import '../../domain/usecases/save_media_file.dart';
import '../../domain/usecases/save_title.dart';
import '../../domain/utils/filename_parser.dart';
import '../../data/datasources/tmdb_remote_datasource.dart';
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

  ImportedFileEntry copyWith({bool? matched, MediaTitle? matchedTitle}) {
    return ImportedFileEntry(
      file: file,
      parsed: parsed,
      matched: matched ?? this.matched,
      matchedTitle: matchedTitle ?? this.matchedTitle,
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
  });

  final bool running;
  final int scanned;
  final int total;
  final int matched;
  final List<ImportedFileEntry> files;

  ImportState copyWith({
    bool? running,
    int? scanned,
    int? total,
    int? matched,
    List<ImportedFileEntry>? files,
  }) {
    return ImportState(
      running: running ?? this.running,
      scanned: scanned ?? this.scanned,
      total: total ?? this.total,
      matched: matched ?? this.matched,
      files: files ?? this.files,
    );
  }
}

class ImportNotifier extends Notifier<ImportState> {
  @override
  ImportState build() => const ImportState();

  Future<void> loadExisting() async {
    try {
      final List<MediaFile> files =
          await ref.read(libraryRepositoryProvider).getMediaFiles();
      final List<MediaTitle> titles =
          await ref.read(libraryRepositoryProvider).getLibraryTitles();
      final Map<int?, MediaTitle> byDbId = <int?, MediaTitle>{
        for (final MediaTitle title in titles) title.dbId: title,
      };
      state = ImportState(
        files: files
            .map(
              (MediaFile file) => ImportedFileEntry(
                file: file,
                parsed: parseFilename(file.fileName),
                matched: file.titleId != null,
                matchedTitle:
                    file.titleId == null ? null : byDbId[file.titleId],
              ),
            )
            .toList(),
      );
    } catch (_) {
      state = const ImportState();
    }
  }

  Future<void> importPickedFiles() async {
    final List<PlatformFile> picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const <String>['mp4', 'mkv', 'avi', 'mov', 'webm'],
    );
    if (picked.isEmpty) {
      return;
    }
    final List<String> paths = picked
        .map((PlatformFile file) => file.path)
        .whereType<String>()
        .toList();
    await _importPaths(paths);
  }

  Future<void> scanFolder() async {
    final String? dir = await FilePicker.getDirectoryPath();
    if (dir == null) {
      return;
    }
    final List<String> paths = <String>[];
    await for (final FileSystemEntity entity
        in Directory(dir).list(recursive: true, followLinks: false)) {
      if (entity is File && isVideoFile(entity.path)) {
        paths.add(entity.path);
      }
    }
    await _importPaths(paths);
  }

  Future<void> _importPaths(List<String> paths) async {
    final Set<String> known =
        state.files.map((ImportedFileEntry e) => e.file.filePath).toSet();
    final List<String> fresh =
        paths.where((String path) => !known.contains(path)).toList();
    if (fresh.isEmpty) {
      return;
    }
    final TmdbRemoteDataSource tmdb = ref.read(tmdbDataSourceProvider);
    final SaveTitle saveTitle = ref.read(saveTitleProvider);
    final SaveMediaFile saveMediaFile = ref.read(saveMediaFileProvider);
    final LinkFileToTitle linkFile = ref.read(linkFileToTitleProvider);
    state = state.copyWith(
      running: true,
      total: fresh.length,
      scanned: 0,
      matched: 0,
    );
    final List<ImportedFileEntry> entries = List<ImportedFileEntry>.of(
      state.files,
    );
    for (final String path in fresh) {
      final String fileName = p.basename(path);
      final ParsedFilename parsed = parseFilename(fileName);
      int size = 0;
      try {
        size = await File(path).length();
      } catch (_) {
        size = 0;
      }
      MediaFile saved = await saveMediaFile(
        MediaFile(
          filePath: path,
          fileName: fileName,
          sizeBytes: size,
          quality: parsed.quality,
          season: parsed.season,
          episode: parsed.episode,
          createdAt: DateTime.now(),
        ),
      );
      MediaTitle? matchedTitle;
      bool matched = false;
      if (tmdb.hasKey) {
        try {
          final MediaTitle? found = await tmdb.bestMatch(
            parsed.title,
            year: parsed.year,
            isTv: parsed.isTv,
          );
          if (found != null) {
            final MediaTitle stored = await saveTitle(found);
            if (stored.dbId != null && saved.id != null) {
              await linkFile(saved.id!, stored.dbId!);
              saved = saved.copyWith(titleId: stored.dbId);
              matchedTitle = stored;
              matched = true;
            }
          }
        } catch (_) {
          matched = false;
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
    state = state.copyWith(running: false);
    ref.invalidate(libraryTitlesProvider);
  }

  Future<void> manualMatch(int fileId, MediaTitle title) async {
    final SaveTitle saveTitle = ref.read(saveTitleProvider);
    final LinkFileToTitle linkFile = ref.read(linkFileToTitleProvider);
    final MediaTitle stored = await saveTitle(title);
    if (stored.dbId == null) {
      return;
    }
    await linkFile(fileId, stored.dbId!);
    final List<ImportedFileEntry> entries = state.files
        .map(
          (ImportedFileEntry entry) => entry.file.id == fileId
              ? entry.copyWith(matched: true, matchedTitle: stored)
              : entry,
        )
        .toList();
    state = state.copyWith(
      files: entries,
      matched: entries.where((ImportedFileEntry e) => e.matched).length,
    );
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
    manualMatchQueryProvider =
    NotifierProvider<ManualMatchQueryNotifier, String>(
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
