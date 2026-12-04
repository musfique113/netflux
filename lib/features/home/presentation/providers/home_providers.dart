import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/domain/usecases/get_recommendations.dart';
import '../../../library/domain/utils/filename_parser.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../playback/domain/entities/history_item.dart';
import '../../../playback/presentation/providers/player_providers.dart';

typedef FeaturedLocalFile = ({MediaFile file, MediaTitle title});

final FutureProvider<List<FeaturedLocalFile>> localFeaturedFilesProvider =
    FutureProvider<List<FeaturedLocalFile>>((Ref ref) async {
      final List<MediaTitle> titles = await ref.watch(
        libraryTitlesProvider.future,
      );
      final List<MediaFile> files =
          List<MediaFile>.of(
            await ref.watch(libraryRepositoryProvider).getMediaFiles(),
          )..sort((MediaFile a, MediaFile b) {
            final int date = b.createdAt.compareTo(a.createdAt);
            return date == 0 ? a.filePath.compareTo(b.filePath) : date;
          });
      final List<FeaturedLocalFile> featured = <FeaturedLocalFile>[];
      for (final MediaFile file in files) {
        if (!file.isAvailable) continue;
        if (!file.filePath.startsWith('content://') &&
            !await File(file.filePath).exists()) {
          continue;
        }
        final MediaTitle? matched = titles
            .where(
              (MediaTitle title) =>
                  title.dbId != null && title.dbId == file.titleId,
            )
            .firstOrNull;
        final ParsedFilename parsed = parseMediaPath(
          file.relativePath ?? file.fileName,
        );
        featured.add((
          file: file,
          title:
              matched ??
              MediaTitle(
                id: 'file:${file.id ?? file.filePath}',
                title: parsed.title.isEmpty ? file.fileName : parsed.title,
                mediaType: parsed.isTv ? MediaType.tv : MediaType.movie,
                year: parsed.year,
              ),
        ));
      }
      return featured;
    });

final FutureProvider<List<MediaTitle>> recentlyAddedTitlesProvider =
    FutureProvider<List<MediaTitle>>((Ref ref) async {
      final List<MediaTitle> titles = await ref.watch(
        libraryTitlesProvider.future,
      );
      final List<MediaFile> files = List<MediaFile>.of(
        await ref.watch(libraryRepositoryProvider).getMediaFiles(),
      )..sort((MediaFile a, MediaFile b) => b.createdAt.compareTo(a.createdAt));
      final Map<int, MediaTitle> titlesById = <int, MediaTitle>{
        for (final MediaTitle t in titles)
          if (t.dbId != null) t.dbId!: t,
      };
      final List<MediaTitle> added = <MediaTitle>[];
      final Set<int> seen = <int>{};
      for (final MediaFile file in files) {
        if (!file.isAvailable || file.titleId == null) continue;
        if (!seen.add(file.titleId!)) continue;
        final MediaTitle? title = titlesById[file.titleId!];
        if (title != null) {
          added.add(title);
          if (added.length >= 12) break;
        }
      }
      return added;
    });

final FutureProvider<List<MediaTitle>> recommendationsProvider =
    FutureProvider<List<MediaTitle>>((Ref ref) async {
      final List<HistoryItem> history = await ref.watch(
        playbackHistoryProvider.future,
      );
      if (history.isEmpty) return <MediaTitle>[];
      final List<MediaTitle> watchedTitles = <MediaTitle>[
        for (final HistoryItem item in history)
          if (item.title != null) item.title!,
      ];
      final List<MediaTitle> library = await ref.watch(
        libraryTitlesProvider.future,
      );
      final Set<String> watched = watchedTitles
          .map((MediaTitle title) => title.id)
          .toSet();
      final List<MediaTitle> fallback = library
          .where((MediaTitle title) => !watched.contains(title.id))
          .toList();
      return GetRecommendations(ref.watch(tmdbDataSourceProvider))(
        watchedTitles: watchedTitles,
        fallback: fallback,
      );
    });
