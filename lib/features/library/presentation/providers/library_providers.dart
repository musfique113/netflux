import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../../core/constants/demo_titles.dart';
import '../../../playback/presentation/providers/player_providers.dart';
import '../../data/datasources/library_local_datasource.dart';
import '../../data/datasources/tmdb_remote_datasource.dart';
import '../../data/models/demo_title_mapper.dart';
import '../../data/models/tmdb_models.dart';
import '../../data/repositories/library_repository_impl.dart';
import '../../data/services/media_scanner_service.dart';
import '../../data/services/platform_media_source_gateway.dart';
import '../../domain/entities/media_file.dart';
import '../../domain/entities/media_source.dart';
import '../../domain/entities/media_title.dart';
import '../../domain/entities/show_episode_item.dart';
import '../../domain/entities/upcoming_item.dart';
import '../../domain/repositories/library_repository.dart';
import '../../domain/services/media_source_gateway.dart';
import '../../domain/usecases/get_library_titles.dart';
import '../../domain/usecases/link_file_to_title.dart';
import '../../domain/usecases/save_media_file.dart';
import '../../domain/usecases/save_title.dart';
import 'tmdb_key_providers.dart';

final Provider<TmdbRemoteDataSource> tmdbDataSourceProvider =
    Provider<TmdbRemoteDataSource>((Ref ref) {
      final String? savedKey = ref.watch(tmdbKeyProvider).value;
      final String buildKey = ref.watch(buildTimeTmdbKeyProvider);
      return ref.watch(tmdbClientFactoryProvider)(savedKey ?? buildKey);
    });

final Provider<LibraryDatabase> libraryDatabaseProvider =
    Provider<LibraryDatabase>((Ref ref) => LibraryDatabase());

final Provider<LibraryRepository> libraryRepositoryProvider =
    Provider<LibraryRepository>(
      (Ref ref) => LibraryRepositoryImpl(ref.watch(libraryDatabaseProvider)),
    );

final Provider<MediaSourceGateway> mediaSourceGatewayProvider =
    Provider<MediaSourceGateway>((Ref ref) => PlatformMediaSourceGateway());

final Provider<MediaScannerService> mediaScannerServiceProvider =
    Provider<MediaScannerService>(
      (Ref ref) => MediaScannerService(
        database: ref.watch(libraryDatabaseProvider),
        gateway: ref.watch(mediaSourceGatewayProvider),
        tmdb: ref.watch(tmdbDataSourceProvider),
      ),
    );

final Provider<SaveTitle> saveTitleProvider = Provider<SaveTitle>(
  (Ref ref) => SaveTitle(ref.watch(libraryRepositoryProvider)),
);

final Provider<GetLibraryTitles> getLibraryTitlesProvider =
    Provider<GetLibraryTitles>(
      (Ref ref) => GetLibraryTitles(ref.watch(libraryRepositoryProvider)),
    );

final Provider<SaveMediaFile> saveMediaFileProvider = Provider<SaveMediaFile>(
  (Ref ref) => SaveMediaFile(ref.watch(libraryRepositoryProvider)),
);

final Provider<LinkFileToTitle> linkFileToTitleProvider =
    Provider<LinkFileToTitle>(
      (Ref ref) => LinkFileToTitle(ref.watch(libraryRepositoryProvider)),
    );

final FutureProvider<List<MediaSource>> mediaSourcesProvider =
    FutureProvider<List<MediaSource>>((Ref ref) async {
      return ref.watch(libraryDatabaseProvider).allSources();
    });

final FutureProvider<List<MediaFile>> allMediaFilesProvider =
    FutureProvider<List<MediaFile>>((Ref ref) async {
      return ref.watch(libraryRepositoryProvider).getMediaFiles();
    });

final FutureProvider<List<MediaTitle>> trendingProvider =
    FutureProvider<List<MediaTitle>>((Ref ref) async {
      final TmdbRemoteDataSource tmdb = ref.watch(tmdbDataSourceProvider);
      final List<MediaTitle> demo = trendingTitles
          .map((DemoTitle d) => d.toMediaTitle())
          .toList();
      if (!tmdb.hasKey) {
        return demo;
      }
      try {
        final List<MediaTitle> titles = await tmdb.trendingAll();
        return titles.isEmpty ? demo : titles;
      } catch (_) {
        return demo;
      }
    });

final FutureProvider<List<MediaTitle>> libraryTitlesProvider =
    FutureProvider<List<MediaTitle>>((Ref ref) async {
      final GetLibraryTitles getLibraryTitles = ref.watch(
        getLibraryTitlesProvider,
      );
      return getLibraryTitles();
    });

final titleDetailsProvider =
    FutureProvider.family<MediaTitle, ({int tmdbId, MediaType type})>((
      Ref ref,
      ({int tmdbId, MediaType type}) key,
    ) async {
      final LibraryDatabase db = ref.watch(libraryDatabaseProvider);
      final TmdbRemoteDataSource tmdb = ref.watch(tmdbDataSourceProvider);
      final String mediaTypeStr = key.type == MediaType.tv ? 'tv' : 'movie';
      final MediaTitle? cached = await db.titleByTmdb(key.tmdbId, mediaTypeStr);
      if (cached != null &&
          cached.metadataUpdatedAt != null &&
          cached.cast.isNotEmpty &&
          DateTime.now().difference(cached.metadataUpdatedAt!).inHours < 24) {
        return cached;
      }
      if (!tmdb.hasKey) {
        if (cached != null) return cached;
        throw const TmdbNoKeyException();
      }
      try {
        final MediaTitle remote = key.type == MediaType.movie
            ? await tmdb.movieDetails(key.tmdbId)
            : await tmdb.tvDetails(key.tmdbId);
        if (cached != null) {
          return await db.upsertTitle(remote.copyWith(dbId: cached.dbId));
        }
        return remote;
      } catch (_) {
        if (cached != null) return cached;
        rethrow;
      }
    });

final tvSeasonsProvider = FutureProvider.family<List<TmdbSeason>, int>((
  Ref ref,
  int tmdbId,
) async {
  final LibraryDatabase db = ref.watch(libraryDatabaseProvider);
  final TmdbRemoteDataSource tmdb = ref.watch(tmdbDataSourceProvider);
  final MediaTitle? localShow = await db.titleByTmdb(tmdbId, 'tv');
  if (tmdb.hasKey) {
    try {
      final List<TmdbSeason> seasons = await tmdb.tvSeasons(tmdbId);
      if (localShow?.dbId != null && seasons.isNotEmpty) {
        await db.cacheSeasons(localShow!.dbId!, seasons);
      }
      return seasons;
    } catch (_) {
      if (localShow?.dbId != null) {
        final List<TmdbSeason> cached = await db.cachedSeasons(
          localShow!.dbId!,
        );
        if (cached.isNotEmpty) return cached;
      }
      rethrow;
    }
  }
  if (localShow?.dbId != null) {
    return db.cachedSeasons(localShow!.dbId!);
  }
  return <TmdbSeason>[];
});

final seasonEpisodesProvider =
    FutureProvider.family<List<TmdbEpisode>, ({int tmdbId, int season})>((
      Ref ref,
      ({int tmdbId, int season}) key,
    ) async {
      final LibraryDatabase db = ref.watch(libraryDatabaseProvider);
      final TmdbRemoteDataSource tmdb = ref.watch(tmdbDataSourceProvider);
      final MediaTitle? localShow = await db.titleByTmdb(key.tmdbId, 'tv');
      if (tmdb.hasKey) {
        try {
          final List<TmdbEpisode> episodes = await tmdb.seasonEpisodes(
            key.tmdbId,
            key.season,
          );
          if (localShow?.dbId != null && episodes.isNotEmpty) {
            await db.cacheSeasonEpisodes(
              localShow!.dbId!,
              key.season,
              episodes,
            );
          }
          return episodes;
        } catch (_) {
          if (localShow?.dbId != null) {
            final List<TmdbEpisode> cached = await db.cachedSeasonEpisodes(
              localShow!.dbId!,
              key.season,
            );
            if (cached.isNotEmpty) return cached;
          }
          rethrow;
        }
      }
      if (localShow?.dbId != null) {
        return db.cachedSeasonEpisodes(localShow!.dbId!, key.season);
      }
      return <TmdbEpisode>[];
    });

final FutureProvider<List<UpcomingItem>>
upcomingMediaProvider = FutureProvider<List<UpcomingItem>>((Ref ref) async {
  final TmdbRemoteDataSource tmdb = ref.watch(tmdbDataSourceProvider);
  final LibraryDatabase db = ref.watch(libraryDatabaseProvider);
  final List<MediaTitle> library = await ref.watch(
    libraryTitlesProvider.future,
  );
  final List<UpcomingItem> items = <UpcomingItem>[];
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);

  // 1. Prioritize upcoming episodes for TV shows already in the local library.
  final Iterable<MediaTitle> localShows = library.where(
    (MediaTitle t) => t.mediaType == MediaType.tv && t.tmdbId != null,
  );
  for (final MediaTitle show in localShows.take(15)) {
    bool addedFromRemote = false;
    if (tmdb.hasKey) {
      try {
        final UpcomingItem? nextEp = await tmdb.tvNextEpisodeToAir(
          show.tmdbId!,
          inLocalLibrary: true,
        );
        if (nextEp != null) {
          items.add(nextEp);
          addedFromRemote = true;
        }
      } catch (_) {}
    }
    if (!addedFromRemote && show.dbId != null) {
      final List<DbTvEpisode> cached = await db.allCachedEpisodesForTitle(
        show.dbId!,
      );
      for (final DbTvEpisode ep in cached) {
        final DateTime? air = ep.airDate == null
            ? null
            : DateTime.tryParse(ep.airDate!);
        if (air != null && !air.isBefore(today)) {
          items.add(
            UpcomingItem(
              kind: UpcomingKind.tvEpisode,
              title: show.title,
              tmdbId: show.tmdbId!,
              mediaType: MediaType.tv,
              posterUrl: show.posterUrl,
              backdropUrl: ep.stillUrl ?? show.backdropUrl,
              airDate: ep.airDate,
              seasonNumber: ep.seasonNumber,
              episodeNumber: ep.episodeNumber,
              episodeName: ep.name,
              overview: ep.overview,
              inLocalLibrary: true,
            ),
          );
          break;
        }
      }
    }
  }

  // 2. Upcoming theatrical movie releases from TMDB when online.
  if (tmdb.hasKey) {
    try {
      final List<UpcomingItem> movies = await tmdb.upcomingMovies();
      items.addAll(movies.take(12));
    } catch (_) {}
  }

  return items;
});

/// Season summaries for a TV show, merging local on-device files and optional
/// TMDB season metadata sorted numerically (`S1`, `S2`, ..., `S32`).
final showSeasonsProvider =
    FutureProvider.family<List<ShowSeasonSummary>, ({int? dbId, int? tmdbId})>((
      Ref ref,
      ({int? dbId, int? tmdbId}) key,
    ) async {
      final Map<int, int> localCounts = <int, int>{};
      if (key.dbId != null) {
        final List<MediaFile> files = await ref.watch(
          filesForTitleProvider(key.dbId!).future,
        );
        for (final MediaFile file in files) {
          final int season = file.season ?? 1;
          localCounts[season] = (localCounts[season] ?? 0) + 1;
        }
      }

      final Map<int, int?> tmdbCounts = <int, int?>{};
      if (key.tmdbId != null) {
        try {
          final List<TmdbSeason> remote = await ref.watch(
            tvSeasonsProvider(key.tmdbId!).future,
          );
          for (final TmdbSeason season in remote) {
            tmdbCounts[season.seasonNumber] = season.episodeCount;
          }
        } catch (_) {
          // Local-first: stay functional offline or without a TMDB API key.
        }
      }

      final List<int> sorted = <int>{
        ...localCounts.keys,
        ...tmdbCounts.keys,
      }.toList()..sort();
      return sorted
          .map(
            (int season) => ShowSeasonSummary(
              seasonNumber: season,
              localCount: localCounts[season] ?? 0,
              tmdbEpisodeCount: tmdbCounts[season] ?? 0,
            ),
          )
          .toList(growable: false);
    });

/// Episodes for a specific season of a TV show, merging local files organized
/// by episode number (`S1E1`, `S1E2`, ...) with optional TMDB metadata.
final showSeasonEpisodesProvider =
    FutureProvider.family<
      List<ShowEpisodeItem>,
      ({int? dbId, int? tmdbId, int season})
    >((Ref ref, ({int? dbId, int? tmdbId, int season}) key) async {
      final List<MediaFile> localFiles = key.dbId != null
          ? await ref.watch(filesForTitleProvider(key.dbId!).future)
          : <MediaFile>[];
      final List<MediaFile> seasonFiles =
          localFiles
              .where((MediaFile file) => (file.season ?? 1) == key.season)
              .toList()
            ..sort((MediaFile a, MediaFile b) {
              final int epCompare = (a.episode ?? 9999).compareTo(
                b.episode ?? 9999,
              );
              if (epCompare != 0) return epCompare;
              return a.displayName.toLowerCase().compareTo(
                b.displayName.toLowerCase(),
              );
            });

      List<TmdbEpisode> tmdbEpisodes = const <TmdbEpisode>[];
      if (key.tmdbId != null) {
        try {
          tmdbEpisodes = await ref.watch(
            seasonEpisodesProvider((tmdbId: key.tmdbId!, season: key.season))
                .future,
          );
        } catch (_) {
          // Local-first: offline or missing TMDB key falls back to local files.
        }
      }

      final Map<int, MediaFile> byEpisode = <int, MediaFile>{};
      final List<MediaFile> unnumbered = <MediaFile>[];
      for (final MediaFile file in seasonFiles) {
        final int? ep = file.episode;
        if (ep != null && !byEpisode.containsKey(ep)) {
          byEpisode[ep] = file;
        } else {
          unnumbered.add(file);
        }
      }

      final List<ShowEpisodeItem> items = <ShowEpisodeItem>[];
      final Set<int> emitted = <int>{};

      for (final TmdbEpisode ep in tmdbEpisodes) {
        emitted.add(ep.episodeNumber);
        items.add(
          ShowEpisodeItem(
            seasonNumber: key.season,
            episodeNumber: ep.episodeNumber,
            title: ep.name,
            overview: ep.overview,
            runtimeMinutes: ep.runtimeMinutes,
            stillUrl: ep.stillUrl,
            airDate: ep.airDate,
            localFile: byEpisode[ep.episodeNumber],
          ),
        );
      }

      for (final MapEntry<int, MediaFile> entry in byEpisode.entries) {
        if (emitted.contains(entry.key)) continue;
        emitted.add(entry.key);
        items.add(
          ShowEpisodeItem(
            seasonNumber: key.season,
            episodeNumber: entry.key,
            title: _localEpisodeTitle(entry.value, entry.key),
            localFile: entry.value,
          ),
        );
      }

      int nextSequential = emitted.isEmpty
          ? 1
          : (emitted.reduce((int a, int b) => a > b ? a : b) + 1);
      for (final MediaFile file in unnumbered) {
        final int epNumber = file.episode ?? nextSequential++;
        items.add(
          ShowEpisodeItem(
            seasonNumber: key.season,
            episodeNumber: epNumber,
            title: _localEpisodeTitle(file, epNumber),
            localFile: file,
          ),
        );
      }

      items.sort(
        (ShowEpisodeItem a, ShowEpisodeItem b) =>
            a.episodeNumber.compareTo(b.episodeNumber),
      );
      return items;
    });

String _localEpisodeTitle(MediaFile file, int episodeNumber) {
  final String stem = p.basenameWithoutExtension(file.fileName);
  // Extract optional episode subtitle appearing right after SxEx / s1ep1 / ep1.
  final RegExp marker = RegExp(
    r'(?:[Ss]\d{1,3}[\s._-]*(?:[Ee][Pp]?|[Ee]pisode)[\s._-]*\d{1,3}|\b(?:[Ee][Pp]|[Ee]pisode)[\s._-]*\d{1,3}\b|\b\d{1,2}x\d{1,3}\b)',
  );
  final RegExpMatch? match = marker.firstMatch(stem);
  if (match != null) {
    String tail = stem.substring(match.end);
    tail = tail
        .replaceAll(
          RegExp(
            r'[\s._-]+(?:2160p|1080p|720p|480p|x264|x265|hevc|web-?dl|webrip|bluray|aac|hdr).*$',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'[\s._-]+'), ' ')
        .trim();
    if (tail.isNotEmpty) {
      return tail;
    }
  }
  return 'Episode $episodeNumber';
}
