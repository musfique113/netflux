import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/features/library/data/datasources/tmdb_remote_datasource.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';

Dio mockDio(Map<String, Map<String, dynamic>> canned) {
  final Dio dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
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

void main() {
  const Map<String, dynamic> genreBody = <String, dynamic>{
    'genres': <Map<String, dynamic>>[
      <String, dynamic>{'id': 28, 'name': 'Action'},
      <String, dynamic>{'id': 18, 'name': 'Drama'},
    ],
  };

  const Map<String, dynamic> trendingBody = <String, dynamic>{
    'results': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 550,
        'title': 'Fight Club',
        'release_date': '1999-10-15',
        'genre_ids': <int>[18],
        'vote_average': 8.8,
        'overview': 'An insomniac office worker...',
        'poster_path': '/poster.jpg',
        'backdrop_path': '/backdrop.jpg',
      },
      <String, dynamic>{
        'id': 27205,
        'title': 'Inception',
        'release_date': '2010-07-15',
        'genre_ids': <int>[28],
        'vote_average': 8.4,
        'overview': 'A thief who steals secrets...',
        'poster_path': '/inception.jpg',
        'backdrop_path': null,
      },
    ],
  };

  const Map<String, dynamic> detailsBody = <String, dynamic>{
    'id': 550,
    'title': 'Fight Club',
    'release_date': '1999-10-15',
    'genres': <Map<String, dynamic>>[
      <String, dynamic>{'id': 18, 'name': 'Drama'},
    ],
    'vote_average': 8.8,
    'overview': 'An insomniac office worker...',
    'poster_path': '/poster.jpg',
    'backdrop_path': '/backdrop.jpg',
    'runtime': 139,
    'credits': <String, dynamic>{
      'cast': <Map<String, dynamic>>[
        <String, dynamic>{'name': 'Brad Pitt'},
        <String, dynamic>{'name': 'Edward Norton'},
      ],
    },
  };

  group('TmdbRemoteDataSource', () {
    test('validates a key with TMDB authentication', () async {
      final TmdbRemoteDataSource source = TmdbRemoteDataSource(
        dio: mockDio(<String, Map<String, dynamic>>{
          '/authentication': <String, dynamic>{'success': true},
        }),
        apiKey: 'test-key',
      );
      await source.validateKey();
    });

    test(
      'rejects invalid authentication without exposing credentials',
      () async {
        final Dio dio = Dio();
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  response: Response(requestOptions: options, statusCode: 401),
                ),
              );
            },
          ),
        );
        final TmdbRemoteDataSource source = TmdbRemoteDataSource(
          dio: dio,
          apiKey: 'private-key',
        );
        await expectLater(
          source.validateKey(),
          throwsA(isA<TmdbInvalidKeyException>()),
        );
        expect(
          const TmdbInvalidKeyException().toString(),
          isNot(contains('private-key')),
        );
      },
    );

    test('trendingMovies maps results with poster urls and genres', () async {
      final TmdbRemoteDataSource source = TmdbRemoteDataSource(
        dio: mockDio(<String, Map<String, dynamic>>{
          '/genre/movie/list': genreBody,
          '/trending/movie/day': trendingBody,
        }),
        apiKey: 'test-key',
      );
      final List<MediaTitle> titles = await source.trendingMovies();
      expect(titles.length, 2);
      expect(titles[0].title, 'Fight Club');
      expect(titles[0].tmdbId, 550);
      expect(titles[0].year, 1999);
      expect(titles[0].genre, 'Drama');
      expect(titles[0].posterUrl, 'https://image.tmdb.org/t/p/w500/poster.jpg');
      expect(
        titles[0].backdropUrl,
        'https://image.tmdb.org/t/p/w780/backdrop.jpg',
      );
      expect(
        titles[1].posterUrl,
        'https://image.tmdb.org/t/p/w500/inception.jpg',
      );
      expect(titles[1].backdropUrl, isNull);
    });

    test('search returns movies and tv together', () async {
      final TmdbRemoteDataSource source = TmdbRemoteDataSource(
        dio: mockDio(<String, Map<String, dynamic>>{
          '/genre/movie/list': genreBody,
          '/genre/tv/list': genreBody,
          '/search/movie': trendingBody,
          '/search/tv': <String, dynamic>{
            'results': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 1396,
                'name': 'Breaking Bad',
                'first_air_date': '2008-01-20',
                'genre_ids': <int>[18],
                'vote_average': 9.5,
                'overview': 'A chemistry teacher...',
                'poster_path': '/bb.jpg',
                'backdrop_path': null,
              },
            ],
          },
        }),
        apiKey: 'test-key',
      );
      final List<MediaTitle> results = await source.search('breaking');
      expect(results.length, 3);
      expect(
        results.where((MediaTitle t) => t.mediaType == MediaType.tv).length,
        1,
      );
      expect(results.last.title, 'Breaking Bad');
      expect(results.last.year, 2008);
    });

    test('movieDetails includes runtime and top cast', () async {
      final TmdbRemoteDataSource source = TmdbRemoteDataSource(
        dio: mockDio(<String, Map<String, dynamic>>{'/movie/550': detailsBody}),
        apiKey: 'test-key',
      );
      final MediaTitle title = await source.movieDetails(550);
      expect(title.title, 'Fight Club');
      expect(title.runtimeMinutes, 139);
      expect(title.durationLabel, '2h 19m');
      expect(title.cast, <String>['Brad Pitt', 'Edward Norton']);
    });

    test('bestMatch prefers exact title and year', () async {
      final TmdbRemoteDataSource source = TmdbRemoteDataSource(
        dio: mockDio(<String, Map<String, dynamic>>{
          '/genre/movie/list': genreBody,
          '/genre/tv/list': genreBody,
          '/search/movie': trendingBody,
          '/search/tv': <String, dynamic>{'results': <dynamic>[]},
        }),
        apiKey: 'test-key',
      );
      final MediaTitle? match = await source.bestMatch(
        'Fight Club',
        year: 1999,
        isTv: false,
      );
      expect(match, isNotNull);
      expect(match!.tmdbId, 550);
      final MediaTitle? miss = await source.bestMatch(
        'Nothing Called This',
        isTv: false,
      );
      expect(miss, isNotNull);
      expect(miss!.title, 'Fight Club');
    });

    test('throws TmdbNoKeyException when no key is configured', () async {
      final TmdbRemoteDataSource source = TmdbRemoteDataSource(
        dio: mockDio(<String, Map<String, dynamic>>{}),
        apiKey: '',
      );
      expect(source.hasKey, isFalse);
      await expectLater(
        source.trendingMovies(),
        throwsA(isA<TmdbNoKeyException>()),
      );
    });
  });
}
