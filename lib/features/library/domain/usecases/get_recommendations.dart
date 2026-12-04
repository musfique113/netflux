import '../../data/datasources/tmdb_remote_datasource.dart';
import '../entities/media_title.dart';
import '../utils/recommendation_logic.dart';

class GetRecommendations {
  const GetRecommendations(this._tmdb);

  final TmdbRemoteDataSource _tmdb;

  Future<List<MediaTitle>> call({
    required List<MediaTitle> watchedTitles,
    required List<MediaTitle> fallback,
  }) async {
    if (watchedTitles.isEmpty || !_tmdb.hasKey) {
      return fallback;
    }
    final List<String> genres = topGenres(watchedTitles);
    if (genres.isEmpty) {
      return fallback;
    }
    final Set<int> watchedIds = <int>{
      for (final MediaTitle title in watchedTitles)
        if (title.tmdbId != null) title.tmdbId!,
    };
    try {
      final Map<String, int> movieGenreIds = await _tmdb.genreIdsByName(
        MediaType.movie,
      );
      final Map<String, int> tvGenreIds = await _tmdb.genreIdsByName(
        MediaType.tv,
      );
      final List<List<MediaTitle>> lists = <List<MediaTitle>>[];
      for (final String genre in genres) {
        final int? movieId = movieGenreIds[genre.toLowerCase()];
        if (movieId != null) {
          lists.add(await _tmdb.discoverByGenre(movieId, MediaType.movie));
        }
        final int? tvId = tvGenreIds[genre.toLowerCase()];
        if (tvId != null) {
          lists.add(await _tmdb.discoverByGenre(tvId, MediaType.tv));
        }
      }
      final List<MediaTitle> merged = mergeDeduped(lists);
      final List<MediaTitle> fresh = excludeWatched(merged, watchedIds);
      return fresh.isEmpty ? fallback : fresh;
    } catch (_) {
      return fallback;
    }
  }
}
