import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/watchlist/domain/entities/watchlist_entry.dart';
import 'package:netflux/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:netflux/features/watchlist/domain/usecases/watchlist_usecases.dart';

class _FakeWatchlistRepository implements WatchlistRepository {
  final List<WatchlistEntry> entries = <WatchlistEntry>[];

  @override
  Future<void> addToWatchlist(WatchlistEntry entry) async {
    entries.removeWhere(
      (WatchlistEntry e) =>
          e.tmdbId == entry.tmdbId && e.mediaType == entry.mediaType,
    );
    entries.add(entry);
  }

  @override
  Future<List<WatchlistEntry>> getWatchlist() async =>
      List<WatchlistEntry>.of(entries);

  @override
  Future<bool> isWatchlisted(int tmdbId, MediaType mediaType) async =>
      entries.any(
        (WatchlistEntry e) =>
            e.tmdbId == tmdbId && e.mediaType == mediaType,
      );

  @override
  Future<void> removeFromWatchlist(
    int tmdbId,
    MediaType mediaType,
  ) async {
    entries.removeWhere(
      (WatchlistEntry e) =>
          e.tmdbId == tmdbId && e.mediaType == mediaType,
    );
  }
}

WatchlistEntry _entry(int tmdbId, MediaType type) {
  return WatchlistEntry(
    tmdbId: tmdbId,
    mediaType: type,
    title: 'Title $tmdbId',
    posterUrl: 'https://example.com/poster.jpg',
    addedAt: DateTime(2026, 12, 4, 12, 0),
  );
}

void main() {
  group('ToggleWatchlist', () {
    test('adds an entry that is not saved and returns true', () async {
      final _FakeWatchlistRepository repository =
          _FakeWatchlistRepository();
      final ToggleWatchlist toggle = ToggleWatchlist(repository);
      final bool saved = await toggle(_entry(550, MediaType.movie));
      expect(saved, isTrue);
      expect(repository.entries.length, 1);
    });

    test('removes an entry that is already saved and returns false',
        () async {
      final _FakeWatchlistRepository repository =
          _FakeWatchlistRepository();
      final ToggleWatchlist toggle = ToggleWatchlist(repository);
      await toggle(_entry(550, MediaType.movie));
      final bool saved = await toggle(_entry(550, MediaType.movie));
      expect(saved, isFalse);
      expect(repository.entries, isEmpty);
    });

    test('movie and tv with the same tmdb id are separate entries',
        () async {
      final _FakeWatchlistRepository repository =
          _FakeWatchlistRepository();
      final ToggleWatchlist toggle = ToggleWatchlist(repository);
      await toggle(_entry(100, MediaType.movie));
      await toggle(_entry(100, MediaType.tv));
      expect(repository.entries.length, 2);
    });
  });

  group('GetWatchlist', () {
    test('returns entries in insertion order', () async {
      final _FakeWatchlistRepository repository =
          _FakeWatchlistRepository();
      await repository.addToWatchlist(_entry(1, MediaType.movie));
      await repository.addToWatchlist(_entry(2, MediaType.tv));
      final List<WatchlistEntry> entries =
          await GetWatchlist(repository)();
      expect(entries.map((WatchlistEntry e) => e.tmdbId), <int>[1, 2]);
    });
  });

  group('WatchlistEntry.toMediaTitle', () {
    test('maps to a display title with a tmdb id', () {
      final MediaTitle title = _entry(550, MediaType.movie).toMediaTitle();
      expect(title.id, 'tmdb:550');
      expect(title.tmdbId, 550);
      expect(title.mediaType, MediaType.movie);
      expect(title.title, 'Title 550');
      expect(title.posterUrl, 'https://example.com/poster.jpg');
    });
  });
}
