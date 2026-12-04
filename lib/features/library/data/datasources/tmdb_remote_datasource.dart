import 'package:dio/dio.dart';

import '../../domain/entities/media_title.dart';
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
    try {
      final Response<Map<String, dynamic>> response = await _dio
          .get<Map<String, dynamic>>(path, queryParameters: allQuery);
      final Map<String, dynamic> data = response.data ?? <String, dynamic>{};
      _cache[cacheKey] = _CacheEntry(data, DateTime.now());
      return data;
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 ||
          error.response?.statusCode == 403) {
        throw const TmdbInvalidKeyException();
      }
      throw TmdbException(
        error.response?.data is Map
            ? (error.response?.data as Map)['status_message']?.toString() ??
                  'TMDB request failed'
            : 'TMDB request failed',
      );
    }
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

  Future<List<MediaTitle>> search(String query) async {
    final Map<int, String> movieGenres = await _genreNames(MediaType.movie);
    final Map<int, String> tvGenres = await _genreNames(MediaType.tv);
    final Map<String, dynamic> movieData = await _get(
      '/search/movie',
      query: <String, dynamic>{'query': query, 'page': 1},
    );
    final Map<String, dynamic> tvData = await _get(
      '/search/tv',
      query: <String, dynamic>{'query': query, 'page': 1},
    );
    final List<MediaTitle> results = <MediaTitle>[];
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
