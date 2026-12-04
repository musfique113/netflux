import 'package:dio/dio.dart';

import '../../domain/entities/media_title.dart';
import '../../domain/entities/upcoming_item.dart';
import '../models/tmdb_models.dart';

class TmdbException implements Exception {
  const TmdbException(this.message);

  final String message;

  @override
  String toString() => 'TmdbException: $message';
}

class TmdbNoKeyException extends TmdbException {
  const TmdbNoKeyException() : super('TMDB API key is not configured');
}

class TmdbInvalidKeyException extends TmdbException {
  const TmdbInvalidKeyException() : super('TMDB API key is invalid');
}

class TmdbRateLimitException extends TmdbException {
  const TmdbRateLimitException()
    : super('TMDB rate limit reached. Please try again shortly.');
}

class _CacheEntry {
  const _CacheEntry(this.data, this.fetchedAt);

  final Map<String, dynamic> data;
  final DateTime fetchedAt;
}

class TmdbRemoteDataSource {
  TmdbRemoteDataSource({Dio? dio, String? apiKey})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://api.themoviedb.org/3',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
            ),
          ),
      _apiKey = apiKey ?? const String.fromEnvironment('TMDB_API_KEY');

  final Dio _dio;
  final String _apiKey;
  final Map<String, _CacheEntry> _cache = <String, _CacheEntry>{};

  static const Duration _cacheTtl = Duration(minutes: 10);

  bool get hasKey => _apiKey.isNotEmpty;

  Future<void> validateKey() async {
    final Map<String, dynamic> data = await _get('/authentication');
    if (data['success'] != true) {
      throw const TmdbInvalidKeyException();
    }
  }

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    if (!hasKey) {
      throw const TmdbNoKeyException();
    }
    final Map<String, dynamic> allQuery = <String, dynamic>{
      'api_key': _apiKey,
      ...?query,
    };
    final String cacheKey =
        '$path?${allQuery.entries.map((MapEntry<String, dynamic> e) => '${e.key}=${e.value}').join('&')}';
    final _CacheEntry? cached = _cache[cacheKey];
    if (cached != null &&
        DateTime.now().difference(cached.fetchedAt) < _cacheTtl) {
      return cached.data;
    }
    for (int attempt = 0; attempt < 2; attempt++) {
      try {
        final Response<Map<String, dynamic>> response = await _dio
            .get<Map<String, dynamic>>(path, queryParameters: allQuery);
        final Map<String, dynamic> data = response.data ?? <String, dynamic>{};
        _cache[cacheKey] = _CacheEntry(data, DateTime.now());
        return data;
      } on DioException catch (error) {
        final int? statusCode = error.response?.statusCode;
        if (statusCode == 401 || statusCode == 403) {
          throw const TmdbInvalidKeyException();
        }
        if (statusCode == 429) {
          if (attempt == 0) {
            final String? retryHeader = error.response?.headers.value(
              'retry-after',
            );
            final int seconds = (int.tryParse(retryHeader ?? '') ?? 1).clamp(
              1,
              3,
            );
            await Future<void>.delayed(Duration(seconds: seconds));
            continue;
          }
          throw const TmdbRateLimitException();
        }
        throw TmdbException(
          error.response?.data is Map
              ? (error.response?.data as Map)['status_message']?.toString() ??
                    'TMDB request failed'
              : 'TMDB request failed',
        );
      }
    }
    throw const TmdbException('TMDB request failed');
  }

  Future<List<MediaTitle>> _list(
    String path,
    MediaType type,
    Map<int, String> genreNames,
  ) async {
    final Map<String, dynamic> data = await _get(path);
    final List<dynamic> results =
        data['results'] as List<dynamic>? ?? <dynamic>[];
    return results
        .map(
          (dynamic item) => tmdbSummaryToTitle(
            item as Map<String, dynamic>,
            type,
            genreNames,
          ),
        )
        .toList();
  }

  Future<Map<int, String>> _genreNames(MediaType type) async {
    final String path = type == MediaType.movie
        ? '/genre/movie/list'
        : '/genre/tv/list';
    final Map<String, dynamic> data = await _get(path);
    final List<dynamic> genres = switch (data['genres']) {
      final List<dynamic> list => list,
      _ => <dynamic>[],
    };
    final Map<int, String> names = <int, String>{};
    for (final Map<String, dynamic> genre
        in genres.whereType<Map<String, dynamic>>()) {
      final Object? id = genre['id'];
      final Object? name = genre['name'];
      if (id is int && name is String) {
        names[id] = name;
      }
    }
    return names;
  }

  Future<List<MediaTitle>> trendingMovies() async {
    final Map<int, String> genres = await _genreNames(MediaType.movie);
    return _list('/trending/movie/day', MediaType.movie, genres);
  }

  Future<List<MediaTitle>> trendingTv() async {
    final Map<int, String> genres = await _genreNames(MediaType.tv);
    return _list('/trending/tv/day', MediaType.tv, genres);
  }

  Future<Map<String, int>> genreIdsByName(MediaType type) async {
    final Map<int, String> names = await _genreNames(type);
    final Map<String, int> byName = <String, int>{};
    for (final MapEntry<int, String> entry in names.entries) {
      byName[entry.value.toLowerCase()] = entry.key;
    }
    return byName;
  }

  Future<List<MediaTitle>> discoverByGenre(int genreId, MediaType type) async {
    final Map<int, String> genres = await _genreNames(type);
    final String path = type == MediaType.movie
        ? '/discover/movie'
        : '/discover/tv';
    final Map<String, dynamic> data = await _get(
      path,
      query: <String, dynamic>{
        'with_genres': genreId.toString(),
        'sort_by': 'popularity.desc',
        'page': 1,
      },
    );
    final List<dynamic> results =
        data['results'] as List<dynamic>? ?? <dynamic>[];
    return results
        .map(
          (dynamic item) =>
              tmdbSummaryToTitle(item as Map<String, dynamic>, type, genres),
        )
        .toList();
  }

  Future<List<MediaTitle>> trendingAll() async {
    final List<MediaTitle> movies = await trendingMovies();
    final List<MediaTitle> shows = await trendingTv();
    final List<MediaTitle> combined = <MediaTitle>[];
    final int count = movies.length > shows.length
        ? movies.length
        : shows.length;
    for (int index = 0; index < count; index++) {
      if (index < movies.length) {
        combined.add(movies[index]);
      }
      if (index < shows.length) {
        combined.add(shows[index]);
      }
    }
    return combined;
  }

  Future<List<MediaTitle>> search(
    String query, {
    int? year,
    MediaType? mediaType,
  }) async {
    final List<MediaTitle> results = <MediaTitle>[];
    if (mediaType == null || mediaType == MediaType.movie) {
      final Map<int, String> movieGenres = await _genreNames(MediaType.movie);
      final Map<String, dynamic> movieData = await _get(
        '/search/movie',
        query: <String, dynamic>{'query': query, 'page': 1, 'year': ?year},
      );
      for (final dynamic item
          in movieData['results'] as List<dynamic>? ?? <dynamic>[]) {
        results.add(
          tmdbSummaryToTitle(
            item as Map<String, dynamic>,
            MediaType.movie,
            movieGenres,
          ),
        );
      }
    }
    if (mediaType == null || mediaType == MediaType.tv) {
      final Map<int, String> tvGenres = await _genreNames(MediaType.tv);
      final Map<String, dynamic> tvData = await _get(
        '/search/tv',
        query: <String, dynamic>{
          'query': query,
          'page': 1,
          'first_air_date_year': ?year,
        },
      );
      for (final dynamic item
          in tvData['results'] as List<dynamic>? ?? <dynamic>[]) {
        results.add(
          tmdbSummaryToTitle(
            item as Map<String, dynamic>,
            MediaType.tv,
            tvGenres,
          ),
        );
      }
    }
    return results;
  }

  Future<MediaTitle> movieDetails(int tmdbId) async {
    final Map<String, dynamic> data = await _get(
      '/movie/$tmdbId',
      query: <String, dynamic>{'append_to_response': 'credits'},
    );
    return tmdbDetailsToTitle(data, MediaType.movie, cast: _topCast(data));
  }

  Future<MediaTitle> tvDetails(int tmdbId) async {
    final Map<String, dynamic> data = await _get(
      '/tv/$tmdbId',
      query: <String, dynamic>{'append_to_response': 'credits'},
    );
    return tmdbDetailsToTitle(data, MediaType.tv, cast: _topCast(data));
  }

  List<String> _topCast(Map<String, dynamic> data) {
    final Map<String, dynamic>? credits =
        data['credits'] as Map<String, dynamic>?;
    final List<dynamic> cast =
        credits?['cast'] as List<dynamic>? ?? <dynamic>[];
    return cast
        .take(8)
        .map((dynamic c) => (c as Map<String, dynamic>)['name'] as String?)
        .whereType<String>()
        .toList();
  }

  Future<List<TmdbSeason>> tvSeasons(int tmdbId) async {
    final Map<String, dynamic> data = await _get('/tv/$tmdbId');
    final List<dynamic> seasons =
        data['seasons'] as List<dynamic>? ?? <dynamic>[];
    return seasons
        .map(
          (dynamic season) =>
              TmdbSeason.fromJson(season as Map<String, dynamic>),
        )
        .where((TmdbSeason season) => season.seasonNumber > 0)
        .toList();
  }

  Future<List<TmdbEpisode>> seasonEpisodes(int tmdbId, int seasonNumber) async {
    final Map<String, dynamic> data = await _get(
      '/tv/$tmdbId/season/$seasonNumber',
    );
    final List<dynamic> episodes =
        data['episodes'] as List<dynamic>? ?? <dynamic>[];
    return episodes
        .map(
          (dynamic episode) =>
              TmdbEpisode.fromJson(episode as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<UpcomingItem>> upcomingMovies() async {
    final Map<int, String> genres = await _genreNames(MediaType.movie);
    final Map<String, dynamic> data = await _get(
      '/movie/upcoming',
      query: <String, dynamic>{'page': 1},
    );
    final List<dynamic> results =
        data['results'] as List<dynamic>? ?? <dynamic>[];
    return results.map((dynamic raw) {
      final Map<String, dynamic> item = raw as Map<String, dynamic>;
      final MediaTitle mapped = tmdbSummaryToTitle(
        item,
        MediaType.movie,
        genres,
      );
      return UpcomingItem(
        kind: UpcomingKind.movieRelease,
        title: mapped.title,
        tmdbId: mapped.tmdbId ?? 0,
        mediaType: MediaType.movie,
        posterUrl: mapped.posterUrl,
        backdropUrl: mapped.backdropUrl,
        airDate: mapped.releaseDate,
        overview: mapped.overview,
      );
    }).toList();
  }

  Future<UpcomingItem?> tvNextEpisodeToAir(
    int tmdbId, {
    bool inLocalLibrary = false,
  }) async {
    final Map<String, dynamic> data = await _get('/tv/$tmdbId');
    final Map<String, dynamic>? nextEp =
        data['next_episode_to_air'] as Map<String, dynamic>?;
    if (nextEp == null) return null;
    final String? airDate = nextEp['air_date'] as String?;
    return UpcomingItem(
      kind: UpcomingKind.tvEpisode,
      title: (data['name'] as String?) ?? 'Unknown series',
      tmdbId: tmdbId,
      mediaType: MediaType.tv,
      posterUrl: tmdbPosterUrl(data['poster_path'] as String?),
      backdropUrl:
          tmdbBackdropUrl(nextEp['still_path'] as String?) ??
          tmdbBackdropUrl(data['backdrop_path'] as String?),
      airDate: airDate != null && airDate.isNotEmpty ? airDate : null,
      seasonNumber: nextEp['season_number'] as int?,
      episodeNumber: nextEp['episode_number'] as int?,
      episodeName: nextEp['name'] as String?,
      overview: (nextEp['overview'] as String?) ?? '',
      inLocalLibrary: inLocalLibrary,
    );
  }

  Future<MediaTitle?> bestMatch(
    String title, {
    int? year,
    required bool isTv,
  }) async {
    final List<MediaTitle> results = await search(title);
    final List<MediaTitle> typed = results
        .where(
          (MediaTitle result) =>
              result.mediaType == (isTv ? MediaType.tv : MediaType.movie),
        )
        .toList();
    if (typed.isEmpty) {
      return null;
    }
    final String needle = title.toLowerCase();
    for (final MediaTitle candidate in typed) {
      if (candidate.title.toLowerCase() == needle) {
        if (year == null || candidate.year == null || candidate.year == year) {
          return candidate;
        }
      }
    }
    for (final MediaTitle candidate in typed) {
      if (year != null && candidate.year != null && candidate.year != year) {
        continue;
      }
      if (candidate.title.toLowerCase().contains(needle) ||
          needle.contains(candidate.title.toLowerCase())) {
        return candidate;
      }
    }
    if (year != null) {
      for (final MediaTitle candidate in typed) {
        if (candidate.year == year) {
          return candidate;
        }
      }
    }
    return typed.first;
  }
}
