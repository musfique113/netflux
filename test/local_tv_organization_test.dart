import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netflux/core/widgets/title_details_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:netflux/features/library/data/datasources/library_local_datasource.dart';
import 'package:netflux/features/library/data/services/local_library_organizer.dart';
import 'package:netflux/features/library/domain/entities/media_file.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/library/domain/entities/show_episode_item.dart';
import 'package:netflux/features/library/domain/utils/filename_parser.dart';
import 'package:netflux/features/library/presentation/providers/library_providers.dart';
import 'package:netflux/features/profiles/presentation/widgets/profile_switcher_card.dart';

void main() {
  late LibraryDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    db = LibraryDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<MediaFile> seedFile(String relativePath, {required String fileName}) {
    final ParsedFilename parsed = parseMediaPath(relativePath);
    return db.insertMediaFile(
      MediaFile(
        filePath: '/storage/Movies/$relativePath',
        fileName: fileName,
        relativePath: relativePath,
        normalizedTitle: parsed.normalizedTitle,
        season: parsed.season,
        episode: parsed.episode,
        quality: parsed.quality,
        createdAt: DateTime(2026, 12, 4),
      ),
    );
  }

  test('LocalLibraryOrganizer groups multi-season local episodes by S1, S2, S32 without TMDB', () async {
    await seedFile('Dark/s1ep1.mkv', fileName: 's1ep1.mkv');
    await seedFile('Dark/s1ep2.mkv', fileName: 's1ep2.mkv');
    await seedFile('Dark/s2/ep1.mkv', fileName: 'ep1.mkv');
    await seedFile('Dark/S32/ep5.mkv', fileName: 'ep5.mkv');
    await seedFile(
      'Arrival.2016.1080p.mp4',
      fileName: 'Arrival.2016.1080p.mp4',
    );

    final int organized = await LocalLibraryOrganizer.organizeUnlinkedFiles(db);
    expect(organized, 5);

    final List<MediaTitle> titles = await db.allTitles();
    expect(titles, hasLength(2));

    final MediaTitle show = titles.singleWhere(
      (MediaTitle t) => t.mediaType == MediaType.tv,
    );
    expect(show.title, 'Dark');
    expect(show.tmdbId, isNull);
    expect(show.seasonCount, 3);

    final MediaTitle movie = titles.singleWhere(
      (MediaTitle t) => t.mediaType == MediaType.movie,
    );
    expect(movie.title, 'Arrival');
    expect(movie.tmdbId, isNull);

    final ProviderContainer scope = ProviderContainer(
      overrides: [libraryDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(scope.dispose);

    final List<ShowSeasonSummary> seasons = await scope.read(
      showSeasonsProvider((dbId: show.dbId, tmdbId: null)).future,
    );
    expect(
      seasons.map((ShowSeasonSummary s) => s.shortLabel).toList(),
      <String>['S1', 'S2', 'S32'],
    );
    expect(seasons.map((ShowSeasonSummary s) => s.localCount).toList(), <int>[
      2,
      1,
      1,
    ]);

    final List<ShowEpisodeItem> s1Episodes = await scope.read(
      showSeasonEpisodesProvider((dbId: show.dbId, tmdbId: null, season: 1))
          .future,
    );
    expect(s1Episodes.map((ShowEpisodeItem e) => e.code).toList(), <String>[
      'S1E1',
      'S1E2',
    ]);
  });

  testWidgets(
    'TitleDetailsPage displays S1, S2, S32 tabs and switches to S32E5 locally',
    (WidgetTester tester) async {
      await seedFile('Dark/s1ep1.mkv', fileName: 's1ep1.mkv');
      await seedFile('Dark/s1ep2.mkv', fileName: 's1ep2.mkv');
      await seedFile('Dark/s2/ep1.mkv', fileName: 'ep1.mkv');
      await seedFile('Dark/S32/ep5.mkv', fileName: 'ep5.mkv');
      await LocalLibraryOrganizer.organizeUnlinkedFiles(db);
      final MediaTitle show = (await db.allTitles()).single;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [libraryDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(home: TitleDetailsPage(title: show)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('Play S1E1'), findsOneWidget);
      expect(find.text('S1 (2)'), findsOneWidget);
      expect(find.text('S2 (1)'), findsOneWidget);
      expect(find.text('S32 (1)'), findsOneWidget);
      expect(find.text('1. Episode 1'), findsOneWidget);
      expect(find.text('2. Episode 2'), findsOneWidget);

      await tester.ensureVisible(find.text('S32 (1)'));
      await tester.tap(find.text('S32 (1)'));
      await tester.pumpAndSettle();

      expect(find.text('S32E5'), findsWidgets);
    },
  );

  testWidgets(
    'ProfileSwitcherCard create profile dialog submits and closes without controller dispose error',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [libraryDatabaseProvider.overrideWithValue(db)],
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: ProfileSwitcherCard()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('New Profile'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Kid');
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Kid'), findsOneWidget);
    },
  );
}
