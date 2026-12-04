import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/features/library/data/datasources/tmdb_remote_datasource.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/library/domain/usecases/get_recommendations.dart';
import 'package:netflux/features/library/domain/utils/recommendation_logic.dart';

Dio _mockDio(Map<String, Map<String, dynamic>> canned) {
  final Dio dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest:
          (RequestOptions options, RequestInterceptorHandler handler) {
        final Map<String, dynamic>? body = canned[options.path];
        if (body != null) {
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              data: body,
              statusCode: 200,
            ),
          );
        } else {
          handler.reject(
            DioException(
              requestOptions: options,
              error: 'no canned response for ${options.path}',
            ),
          );
        }
      },
    ),
  );
  return dio;
}

MediaTitle _title(
  int tmdbId,
  MediaType type,
  List<String> genres,
) {
  return MediaTitle(
    id: 'tmdb:$tmdbId',
    tmdbId: tmdbId,
    mediaType: type,
    title: 'Title $tmdbId',
    genres: genres,
    genre: genres.isEmpty ? '' : genres.first,
  );
}

const Map<String, dynamic> _genreBody = <String, dynamic>{
  'genres': <Map<String, dynamic>>[
    <String, dynamic>{'id': 28, 'name': 'Action'},
    <String, dynamic>{'id': 18, 'name': 'Drama'},
    <String, dynamic>{'id': 35, 'name': 'Comedy'},
  ],
};

Map<String, dynamic> _discoverBody(List<int> ids) {
  return <String, dynamic>{
    'results': ids
        .map(
          (int id) => <String, dynamic>{
            'id': id,
            'title': 'Discovered $id',
            'release_date': '2024-01-01',
            'genre_ids': <int>[28],
            'vote_average': 7.5,
            'overview': '',
            'poster_path': null,
            'backdrop_path': null,
          },
        )
        .toList(),
  };
}

void main() {
  group('topGenres', () {
    test('counts genres across watched titles, most frequent first', () {
      final List<String> top = topGenres(<MediaTitle>[
        _title(1, MediaType.movie, <String>['Action', 'Drama']),
        _title(2, MediaType.movie, <String>['Action']),
        _title(3, MediaType.tv, <String>['Drama', 'Comedy']),
      ]);
      expect(top, <String>['Action', 'Drama', 'Comedy']);
    });

    test('breaks ties alphabetically and limits the count', () {
      final List<String> top = topGenres(
        <MediaTitle>[
          _title(1, MediaType.movie, <String>['Drama']),
          _title(2, MediaType.movie, <String>['Comedy']),
        ],
        count: 1,
      );
      expect(top, <String>['Comedy']);
    });

    test('returns an empty list when nothing was watched', () {
      expect(topGenres(<MediaTitle>[]), isEmpty);
    });

    test('ignores blank genre names', () {
      final List<String> top = topGenres(<MediaTitle>[
        _title(1, MediaType.movie, <String>['', 'Action']),
      ]);
      expect(top, <String>['Action']);
    });
  });

  group('excludeWatched', () {
    test('removes titles already watched by tmdb id', () {
      final List<MediaTitle> fresh = excludeWatched(
        <MediaTitle>[
          _title(1, MediaType.movie, <String>['Action']),
          _title(2, MediaType.movie, <String>['Action']),
          _title(3, MediaType.movie, <String>['Action']),
        ],
        <int>{2},
      );
      expect(
        fresh.map((MediaTitle t) => t.tmdbId),
        <int?>[1, 3],
      );
    });
  });

  group('mergeDeduped', () {
    test('interleaves lists and drops duplicates', () {
      final List<MediaTitle> merged = mergeDeduped(
        <List<MediaTitle>>[
          <MediaTitle>[
            _title(1, MediaType.movie, <String>[]),
            _title(2, MediaType.movie, <String>[]),
          ],
          <MediaTitle>[
            _title(2, MediaType.movie, <String>[]),
            _title(3, MediaType.movie, <String>[]),
          ],
        ],
      );
      expect(
        merged.map((MediaTitle t) => t.tmdbId),
        <int?>[1, 2, 3],
      );
    });

    test('respects the limit', () {
      final List<MediaTitle> merged = mergeDeduped(
        <List<MediaTitle>>[
          List<MediaTitle>.generate(
            20,
            (int i) => _title(i, MediaType.movie, <String>[]),
          ),
        ],
        limit: 5,
      );
      expect(merged.length, 5);
    });
  });

  group('GetRecommendations', () {
    test('discovers by the most-watched genre and excludes watched', () async {
      final TmdbRemoteDataSource source = TmdbRemoteDataSource(
        dio: _mockDio(<String, Map<String, dynamic>>{
          '/genre/movie/list': _genreBody,
          '/genre/tv/list': _genreBody,
          '/discover/movie': _discoverBody(<int>[900, 901, 550]),
          '/discover/tv': _discoverBody(<int>[902, 903]),
        }),
        apiKey: 'test-key',
      );
      final List<MediaTitle> recommendations =
          await GetRecommendations(source)(
        watchedTitles: <MediaTitle>[
          _title(550, MediaType.movie, <String>['Action']),
          _title(551, MediaType.movie, <String>['Action', 'Drama']),
        ],
        fallback: <MediaTitle>[_title(1, MediaType.movie, <String>[])],
      );
      final List<int?> ids =
          recommendations.map((MediaTitle t) => t.tmdbId).toList();
      expect(ids, isNot(contains(550)));
      expect(ids, contains(900));
      expect(ids.length, lessThanOrEqualTo(12));
    });

    test('falls back to trending when there is no watch history', () async {
      final TmdbRemoteDataSource source = TmdbRemoteDataSource(
        dio: _mockDio(<String, Map<String, dynamic>>{}),
        apiKey: 'test-key',
      );
      final List<MediaTitle> fallback =
          <MediaTitle>[_title(1, MediaType.movie, <String>[])];
      final List<MediaTitle> recommendations =
          await GetRecommendations(source)(
        watchedTitles: <MediaTitle>[],
        fallback: fallback,
      );
      expect(recommendations, fallback);
    });

    test('falls back when no key is configured', () async {
      final TmdbRemoteDataSource source = TmdbRemoteDataSource(
        dio: _mockDio(<String, Map<String, dynamic>>{}),
        apiKey: '',
      );
      final List<MediaTitle> fallback =
          <MediaTitle>[_title(1, MediaType.movie, <String>[])];
      final List<MediaTitle> recommendations =
          await GetRecommendations(source)(
        watchedTitles: <MediaTitle>[
          _title(550, MediaType.movie, <String>['Action']),
        ],
        fallback: fallback,
      );
      expect(recommendations, fallback);
    });
  });
}
