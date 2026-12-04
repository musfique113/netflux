import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/core/utils/date_format.dart';
import 'package:netflux/features/library/data/datasources/library_local_datasource.dart';
import 'package:netflux/features/library/data/models/tmdb_models.dart';
import 'package:netflux/features/library/domain/entities/media_file.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/playback/data/repositories/playback_repository_impl.dart';
import 'package:netflux/features/playback/domain/entities/playback_progress.dart';
import 'package:netflux/features/profiles/data/repositories/profile_repository_impl.dart';
import 'package:netflux/features/profiles/domain/entities/user_profile.dart';
import 'package:netflux/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:netflux/features/watchlist/domain/entities/watchlist_entry.dart';

void main() {
  late LibraryDatabase db;

  setUp(() {
    db = LibraryDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'profile switching isolates progress, history, ratings, and watchlist',
    () async {
      final ProfileRepositoryImpl profiles = ProfileRepositoryImpl(db);
      final UserProfile alice = await profiles.createProfile('Alice');
      final UserProfile bob = await profiles.createProfile('Bob');

      final MediaTitle movie = await db.upsertTitle(
        const MediaTitle(
          id: 'tmdb:550',
          tmdbId: 550,
          mediaType: MediaType.movie,
          title: 'Fight Club',
        ),
      );
      final MediaFile file = await db.insertMediaFile(
        MediaFile(
          titleId: movie.dbId,
          filePath: '/movies/fight.club.mkv',
          fileName: 'fight.club.mkv',
          createdAt: DateTime(2026),
        ),
      );

      final PlaybackRepositoryImpl alicePlayback = PlaybackRepositoryImpl(
        db,
        profileId: alice.id,
      );
      final PlaybackRepositoryImpl bobPlayback = PlaybackRepositoryImpl(
        db,
        profileId: bob.id,
      );

      await alicePlayback.saveProgress(
        PlaybackProgress(
          profileId: alice.id,
          mediaFileId: file.id!,
          positionMs: 30000,
          durationMs: 120000,
          completed: false,
          updatedAt: DateTime(2026, 12, 1),
        ),
      );
      expect((await alicePlayback.progressFor(file.id!))?.positionMs, 30000);
      expect(await bobPlayback.progressFor(file.id!), isNull);
      expect(await db.watchHistoryForProfile(alice.id), hasLength(1));
      expect(await db.watchHistoryForProfile(bob.id), isEmpty);

      await profiles.setRating(
        profileId: alice.id,
        titleId: movie.dbId,
        tmdbId: 550,
        mediaType: MediaType.movie,
        rating: 4.0,
      );
      await profiles.setRating(
        profileId: bob.id,
        titleId: movie.dbId,
        tmdbId: 550,
        mediaType: MediaType.movie,
        rating: 2.0,
      );
      expect(
        (await profiles.getRating(
          profileId: alice.id,
          tmdbId: 550,
          mediaType: MediaType.movie,
        ))?.rating,
        4.0,
      );
      expect(
        (await profiles.getRating(
          profileId: bob.id,
          tmdbId: 550,
          mediaType: MediaType.movie,
        ))?.rating,
        2.0,
      );

      final WatchlistRepositoryImpl aliceWatchlist = WatchlistRepositoryImpl(
        db,
        profileId: alice.id,
      );
      final WatchlistRepositoryImpl bobWatchlist = WatchlistRepositoryImpl(
        db,
        profileId: bob.id,
      );

      await aliceWatchlist.addToWatchlist(
        WatchlistEntry(
          profileId: alice.id,
          tmdbId: 550,
          mediaType: MediaType.movie,
          title: 'Fight Club',
          addedAt: DateTime(2026, 12, 1),
        ),
      );
      expect(await aliceWatchlist.isWatchlisted(550, MediaType.movie), isTrue);
      expect(await bobWatchlist.isWatchlisted(550, MediaType.movie), isFalse);

      // Deleting Alice removes only Alice's records; Bob's remain intact.
      await profiles.deleteProfile(alice.id);
      expect(await alicePlayback.progressFor(file.id!), isNull);
      expect(
        (await profiles.getRating(
          profileId: bob.id,
          tmdbId: 550,
          mediaType: MediaType.movie,
        ))?.rating,
        2.0,
      );
    },
  );

  test(
    'offline cached TV seasons and episodes persist and search locally',
    () async {
      final MediaTitle show = await db.upsertTitle(
        const MediaTitle(
          id: 'tmdb:1396',
          tmdbId: 1396,
          mediaType: MediaType.tv,
          title: 'Breaking Bad',
        ),
      );
      await db.cacheSeasons(show.dbId!, const <TmdbSeason>[
        TmdbSeason(
          seasonNumber: 1,
          name: 'Season 1',
          episodeCount: 7,
          airDate: '2008-01-20',
        ),
      ]);
      await db.cacheSeasonEpisodes(show.dbId!, 1, const <TmdbEpisode>[
        TmdbEpisode(
          episodeNumber: 1,
          name: 'Pilot',
          runtimeMinutes: 58,
          airDate: '2008-01-20',
        ),
      ]);

      final List<TmdbSeason> seasons = await db.cachedSeasons(show.dbId!);
      expect(seasons, hasLength(1));
      final List<TmdbEpisode> episodes = await db.cachedSeasonEpisodes(
        show.dbId!,
        1,
      );
      expect(episodes.single.name, 'Pilot');
      final List<DbTvEpisode> found = await db.searchCachedEpisodes('pilot');
      expect(found.single.titleId, show.dbId);
    },
  );

  test('upcoming date formatting handles known and unknown dates safely', () {
    final DateTime ref = DateTime(2026, 12, 4);
    expect(formatUpcomingDate(null, now: ref), 'Date unknown');
    expect(formatUpcomingDate('', now: ref), 'Date unknown');
    expect(formatUpcomingDate('not-a-date', now: ref), 'Date unknown');
    expect(
      formatUpcomingDate('2026-12-05', now: ref),
      'Tomorrow · Dec 5, 2026',
    );
    expect(formatUpcomingDate('2026-12-25', now: ref), 'Dec 25, 2026');
  });
}
