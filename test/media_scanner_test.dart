import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/features/library/data/datasources/library_local_datasource.dart';
import 'package:netflux/features/library/data/datasources/tmdb_remote_datasource.dart';
import 'package:netflux/features/library/data/services/media_scanner_service.dart';
import 'package:netflux/features/library/data/services/platform_media_source_gateway.dart';
import 'package:netflux/features/library/domain/entities/media_file.dart';
import 'package:netflux/features/library/domain/entities/media_source.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/library/domain/services/media_source_gateway.dart';
import 'package:netflux/features/playback/domain/entities/playback_progress.dart';
import 'package:netflux/features/profiles/domain/entities/user_profile.dart';
import 'package:path/path.dart' as p;

Dio _cannedTmdbDio() {
  final Dio dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        final String path = options.path;
        Map<String, dynamic> body = <String, dynamic>{};
        if (path == '/genre/movie/list' || path == '/genre/tv/list') {
          body = <String, dynamic>{
            'genres': <Map<String, dynamic>>[
              <String, dynamic>{'id': 18, 'name': 'Drama'},
            ],
          };
        } else if (path == '/search/movie') {
          final String q = (options.queryParameters['query'] ?? '')
              .toString()
              .toLowerCase();
          if (q.contains('inception')) {
            body = <String, dynamic>{
              'results': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 27205,
                  'title': 'Inception',
                  'release_date': '2010-07-15',
                  'genre_ids': <int>[18],
                  'vote_average': 8.4,
                  'vote_count': 35000,
                },
              ],
            };
          } else {
            body = <String, dynamic>{'results': <dynamic>[]};
          }
        } else if (path == '/search/tv') {
          final String q = (options.queryParameters['query'] ?? '')
              .toString()
              .toLowerCase();
          if (q.contains('breaking bad')) {
            body = <String, dynamic>{
              'results': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 1396,
                  'name': 'Breaking Bad',
                  'first_air_date': '2008-01-20',
                  'genre_ids': <int>[18],
                  'vote_average': 9.5,
                  'vote_count': 12000,
                },
              ],
            };
          } else {
            body = <String, dynamic>{'results': <dynamic>[]};
          }
        } else if (path == '/movie/27205') {
          body = <String, dynamic>{
            'id': 27205,
            'title': 'Inception',
            'release_date': '2010-07-15',
            'genres': <Map<String, dynamic>>[
              <String, dynamic>{'id': 18, 'name': 'Drama'},
            ],
            'runtime': 148,
            'vote_average': 8.4,
            'vote_count': 35000,
            'credits': <String, dynamic>{'cast': <dynamic>[]},
          };
        } else if (path == '/tv/1396') {
          body = <String, dynamic>{
            'id': 1396,
            'name': 'Breaking Bad',
            'first_air_date': '2008-01-20',
            'genres': <Map<String, dynamic>>[
              <String, dynamic>{'id': 18, 'name': 'Drama'},
            ],
            'seasons': <Map<String, dynamic>>[
              <String, dynamic>{
                'season_number': 1,
                'name': 'Season 1',
                'episode_count': 7,
              },
            ],
            'vote_average': 9.5,
            'vote_count': 12000,
            'credits': <String, dynamic>{'cast': <dynamic>[]},
          };
        } else if (path == '/tv/1396/season/1') {
          body = <String, dynamic>{
            'episodes': <Map<String, dynamic>>[
              <String, dynamic>{
                'episode_number': 1,
                'name': 'Pilot',
                'runtime': 58,
                'air_date': '2008-01-20',
              },
            ],
          };
        }
        handler.resolve(
          Response<Map<String, dynamic>>(
            requestOptions: options,
            data: body,
            statusCode: 200,
          ),
        );
      },
    ),
  );
  return dio;
}

class _FakeDeniedGateway implements MediaSourceGateway {
  @override
  Future<SourceAccessResult> ensureAccess(MediaSource source) async =>
      const SourceAccessResult(
        status: MediaSourceStatus.permissionDenied,
        error: 'Permission revoked',
      );

  @override
  Future<bool> fileExists(String uriOrPath) async => false;

  @override
  Future<MediaSource?> pickFolder() async => null;

  @override
  Future<MediaSource?> reauthorizeFolder(MediaSource source) async => null;

  @override
  Future<void> releaseAccess(MediaSource source) async {}

  @override
  Stream<DiscoveredVideoFile> scanFiles(
    MediaSource source, {
    String? resolvedPath,
  }) => const Stream<DiscoveredVideoFile>.empty();
}

void main() {
  late LibraryDatabase db;
  late Directory tempDir;

  setUp(() {
    db = LibraryDatabase.forTesting(NativeDatabase.memory());
    tempDir = Directory.systemTemp.createTempSync('netflux_scanner_');
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  MediaScannerService makeScanner({MediaSourceGateway? gateway}) {
    return MediaScannerService(
      database: db,
      gateway: gateway ?? PlatformMediaSourceGateway(),
      tmdb: TmdbRemoteDataSource(dio: _cannedTmdbDio(), apiKey: 'test-key'),
    );
  }

  test('incremental scan discovers, avoids duplicates, detects moves & deletions, and preserves ratings & manual matches', () async {
    final File movie = File(p.join(tempDir.path, 'Inception (2010) 1080p.mkv'))
      ..writeAsBytesSync(List<int>.filled(64, 1));
    final Directory showDir = Directory(
      p.join(tempDir.path, 'Breaking Bad', 'Season 01'),
    )..createSync(recursive: true);
    File(p.join(showDir.path, '01 - Pilot.mkv'))
        .writeAsBytesSync(List<int>.filled(64, 2));
    File(p.join(tempDir.path, 'IMG_0001.MOV'))
        .writeAsBytesSync(List<int>.filled(32, 3));
    File(p.join(tempDir.path, 'readme.txt')).writeAsStringSync('ignore me');

    final MediaSource source = await db.upsertSource(
      MediaSource(
        name: 'Media',
        rootUri: tempDir.path,
        platformKind: MediaSourcePlatformKind.filesystem,
        createdAt: DateTime.now(),
      ),
    );

    final MediaScannerService scanner = makeScanner();
    final ScanSummary first = await scanner.scanSource(source);
    expect(first.added, 3);
    expect(first.autoMatched, 2);
    expect(first.unmatched, 1);

    // Rescan without changes: 0 added, 0 duplicates.
    final ScanSummary second = await scanner.scanSource(source);
    expect(second.added, 0);
    expect(second.updated, 0);
    expect((await db.allMediaFiles()).length, 3);

    // Overlapping source pointing to subfolder does not duplicate records.
    final MediaSource overlap = await db.upsertSource(
      MediaSource(
        name: 'Breaking Bad',
        rootUri: showDir.path,
        platformKind: MediaSourcePlatformKind.filesystem,
        createdAt: DateTime.now(),
      ),
    );
    final ScanSummary overlapSummary = await scanner.scanSource(overlap);
    expect(overlapSummary.added, 0);
    expect((await db.allMediaFiles()).length, 3);

    // Manually match IMG_0001.MOV and save progress + personal rating on Inception.
    final List<MediaFile> allFiles = await db.allMediaFiles();
    final MediaFile imgFile = allFiles.firstWhere(
      (MediaFile f) => f.fileName == 'IMG_0001.MOV',
    );
    final MediaFile inceptionFile = allFiles.firstWhere(
      (MediaFile f) => f.fileName == 'Inception (2010) 1080p.mkv',
    );
    final MediaTitle manualTitle = await db.upsertTitle(
      const MediaTitle(
        id: 'tmdb:999',
        tmdbId: 999,
        mediaType: MediaType.movie,
        title: 'Custom Home Movie',
      ),
    );
    await db.linkFile(
      imgFile.id!,
      manualTitle.dbId!,
      matchStatus: MatchStatus.manualMatched,
      isManualMatch: true,
    );
    await db.upsertProgress(
      PlaybackProgress(
        mediaFileId: inceptionFile.id!,
        positionMs: 12000,
        durationMs: 60000,
        completed: false,
        updatedAt: DateTime.now(),
      ),
    );
    await db.upsertRating(
      profileId: 1,
      titleId: inceptionFile.titleId,
      tmdbId: 27205,
      mediaType: MediaType.movie,
      rating: 5.0,
    );

    // Modify IMG_0001.MOV size -> rescan must preserve manual match!
    File(imgFile.filePath).writeAsBytesSync(List<int>.filled(96, 4));
    await scanner.scanSource(source);
    final MediaFile reloadedImg = (await db.fileByPath(imgFile.filePath))!;
    expect(reloadedImg.isManualMatch, isTrue);
    expect(reloadedImg.titleId, manualTitle.dbId);

    // Move Inception to a subdirectory -> scan detects missing then relocated,
    // OR moves in single pass if old disappears and new appears.
    final Directory archive = Directory(p.join(tempDir.path, 'Archive'))
      ..createSync();
    final String movedPath = p.join(archive.path, 'Inception (2010) 1080p.mkv');
    movie.renameSync(movedPath);
    final ScanSummary movedScan = await scanner.scanSource(source);
    expect(movedScan.relocated, 1);
    final MediaFile relocatedFile = (await db.fileByPath(movedPath))!;
    expect(relocatedFile.id, inceptionFile.id);
    final PlaybackProgress? preservedProgress = await db.progressForFile(
      relocatedFile.id!,
      profileId: 1,
    );
    expect(preservedProgress?.positionMs, 12000);

    // Delete Inception -> marked missing, rating & title metadata remain intact.
    File(movedPath).deleteSync();
    final ScanSummary deletedScan = await scanner.scanSource(source);
    expect(deletedScan.removed, 1);
    final MediaFile missingFile = (await db.fileByPath(movedPath))!;
    expect(missingFile.fileStatus, MediaFileStatus.missing);
    final PersonalRating? rating = await db.ratingForTitle(
      profileId: 1,
      tmdbId: 27205,
      mediaType: MediaType.movie,
    );
    expect(rating?.rating, 5.0);
  });

  test('revoked folder permissions mark source files inaccessible without deleting data', () async {
    final File f = File(p.join(tempDir.path, 'Inception (2010).mkv'))
      ..writeAsBytesSync(<int>[1, 2, 3]);
    final MediaSource source = await db.upsertSource(
      MediaSource(
        name: 'Media',
        rootUri: tempDir.path,
        platformKind: MediaSourcePlatformKind.filesystem,
        createdAt: DateTime.now(),
      ),
    );
    await makeScanner().scanSource(source);

    final ScanSummary denied = await makeScanner(gateway: _FakeDeniedGateway())
        .scanSource(source);
    expect(denied.hasError, isTrue);
    final MediaFile? stored = await db.fileByPath(f.path);
    expect(stored?.fileStatus, MediaFileStatus.inaccessible);
    final List<MediaSource> sources = await db.allSources();
    expect(sources.single.status, MediaSourceStatus.permissionDenied);
  });

  test('handles scanning 1500 files without duplicates', () async {
    for (int i = 0; i < 1500; i++) {
      File(p.join(tempDir.path, 'Unknown_Clip_$i.mp4')).createSync();
    }
    final MediaSource source = await db.upsertSource(
      MediaSource(
        name: 'Bulk',
        rootUri: tempDir.path,
        platformKind: MediaSourcePlatformKind.filesystem,
        createdAt: DateTime.now(),
      ),
    );
    final MediaScannerService offlineScanner = MediaScannerService(
      database: db,
      gateway: PlatformMediaSourceGateway(),
      tmdb: TmdbRemoteDataSource(apiKey: ''),
    );
    final ScanSummary summary = await offlineScanner.scanSource(source);
    expect(summary.totalSeen, 1500);
    expect(summary.added, 1500);
    expect((await db.allMediaFiles()).length, 1500);
  });
}
