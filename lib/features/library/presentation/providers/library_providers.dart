import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/demo_titles.dart';
import '../../domain/entities/media_title.dart';
import '../../domain/repositories/library_repository.dart';
import '../../domain/usecases/get_library_titles.dart';
import '../../domain/usecases/link_file_to_title.dart';
import '../../domain/usecases/save_media_file.dart';
import '../../domain/usecases/save_title.dart';
import '../../data/datasources/library_local_datasource.dart';
import '../../data/datasources/tmdb_remote_datasource.dart';
import '../../data/models/demo_title_mapper.dart';
import '../../data/models/tmdb_models.dart';
import '../../data/repositories/library_repository_impl.dart';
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
      final TmdbRemoteDataSource tmdb = ref.watch(tmdbDataSourceProvider);
      if (key.type == MediaType.movie) {
        return tmdb.movieDetails(key.tmdbId);
      }
      return tmdb.tvDetails(key.tmdbId);
    });

final tvSeasonsProvider = FutureProvider.family<List<TmdbSeason>, int>((
  Ref ref,
  int tmdbId,
) async {
  final TmdbRemoteDataSource tmdb = ref.watch(tmdbDataSourceProvider);
  return tmdb.tvSeasons(tmdbId);
});

final seasonEpisodesProvider =
    FutureProvider.family<List<TmdbEpisode>, ({int tmdbId, int season})>((
      Ref ref,
      ({int tmdbId, int season}) key,
    ) async {
      final TmdbRemoteDataSource tmdb = ref.watch(tmdbDataSourceProvider);
      return tmdb.seasonEpisodes(key.tmdbId, key.season);
    });
