import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netflux/features/home/presentation/pages/home_page.dart';
import 'package:netflux/features/home/presentation/providers/home_providers.dart';
import 'package:netflux/features/library/data/datasources/library_local_datasource.dart';
import 'package:netflux/features/library/domain/entities/media_file.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/library/domain/repositories/library_repository.dart';
import 'package:netflux/features/library/presentation/providers/library_providers.dart';
import 'package:netflux/features/playback/domain/entities/history_item.dart';
import 'package:netflux/features/playback/domain/entities/playback_progress.dart';
import 'package:netflux/features/playback/presentation/providers/player_providers.dart';
import 'package:netflux/features/tv/presentation/pages/tv_home_page.dart';

class LocalFiles extends Fake implements LibraryRepository {
  List<MediaFile> files = <MediaFile>[];
  @override
  Future<List<MediaFile>> getMediaFiles() async => files;
}

void main() {
  const MediaTitle local = MediaTitle(
    id: 'db:1',
    dbId: 1,
    title: 'My local movie',
    mediaType: MediaType.movie,
  );
  const MediaTitle suggestion = MediaTitle(
    id: 'db:2',
    dbId: 2,
    title: 'Related movie',
    mediaType: MediaType.movie,
  );
  late LocalFiles repository;
  late Directory fixtures;

  setUp(() {
    repository = LocalFiles();
    fixtures = Directory.systemTemp.createTempSync('netflux-local-home-');
  });
  tearDown(() => fixtures.deleteSync(recursive: true));

  MediaFile file(String name, int day, {int? titleId}) => MediaFile(
    filePath: '${fixtures.path}/$name',
    fileName: name,
    titleId: titleId,
    createdAt: DateTime(2026, 12, day),
  );

  ProviderContainer container() {
    final scope = ProviderContainer(
      overrides: [
        libraryRepositoryProvider.overrideWithValue(repository),
        libraryTitlesProvider.overrideWith((ref) async => <MediaTitle>[local]),
      ],
    );
    addTearDown(scope.dispose);
    return scope;
  }

  test('Saved metadata alone cannot become Featured', () async {
    expect(await container().read(localFeaturedFilesProvider.future), isEmpty);
  });

  test(
    'Featured selects the newest existing imported file and its own metadata',
    () async {
      final existing = file('My.Local.Movie.2026.mp4', 1, titleId: 1);
      File(existing.filePath).writeAsBytesSync(<int>[0]);
      repository.files = <MediaFile>[file('missing.mp4', 2), existing];
      final featured = await container().read(
        localFeaturedFilesProvider.future,
      );
      expect(featured, hasLength(1));
      expect(featured.single.file.filePath, existing.filePath);
      expect(featured.single.title, same(local));
    },
  );

  test('An unmatched local file can be Featured without a TMDB key', () async {
    final raw = file('My.Video.2024.1080p.mp4', 3);
    File(raw.filePath).writeAsBytesSync(<int>[0]);
    repository.files = <MediaFile>[raw];
    final featured = await container().read(localFeaturedFilesProvider.future);
    expect(featured, hasLength(1));
    expect(featured.single.file, same(raw));
    expect(featured.single.title.title, 'My Video');
    expect(featured.single.title.year, 2024);
    expect(featured.single.title.tmdbId, isNull);
  });

  for (final bool tv in <bool>[false, true]) {
    testWidgets(
      'Home removes trending, features local storage, and keeps watched recommendations (TV=$tv)',
      (tester) async {
        tester.view.physicalSize = tv
            ? const Size(1920, 1080)
            : const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final db = LibraryDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final mediaFile = file('local.mp4', 1, titleId: 1);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              libraryDatabaseProvider.overrideWithValue(db),
              libraryTitlesProvider.overrideWith(
                (ref) async => <MediaTitle>[local],
              ),
              localFeaturedFilesProvider.overrideWith(
                (ref) async => <FeaturedLocalFile>[
                  (file: mediaFile, title: local),
                ],
              ),
              recommendationsProvider.overrideWith(
                (ref) async => <MediaTitle>[suggestion],
              ),
              playbackHistoryProvider.overrideWith(
                (ref) async => <HistoryItem>[
                  HistoryItem(
                    file: mediaFile,
                    title: local,
                    progress: PlaybackProgress(
                      mediaFileId: 1,
                      positionMs: 1000,
                      durationMs: 10000,
                      completed: false,
                      updatedAt: DateTime(2026),
                    ),
                  ),
                ],
              ),
            ],
            child: MaterialApp(
              home: Scaffold(body: tv ? const TvHomePage() : const HomePage()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Trending Now'), findsNothing);
        expect(find.text('Neon Harbor'), findsNothing);
        expect(find.text('My local movie'), findsWidgets);
        expect(find.text('Play'), findsOneWidget);
        expect(find.text('Because you watched'), findsOneWidget);
        expect(find.text('Related movie'), findsWidgets);
      },
    );
  }
}
