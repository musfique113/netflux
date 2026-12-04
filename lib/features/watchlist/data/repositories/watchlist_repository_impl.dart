import 'package:drift/drift.dart';

import '../../../library/data/datasources/library_local_datasource.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../domain/entities/watchlist_entry.dart';
import '../../domain/repositories/watchlist_repository.dart';

WatchlistEntry _rowToEntry(DbWatchlistEntry row) {
  return WatchlistEntry(
    profileId: row.profileId,
    tmdbId: row.tmdbId,
    mediaType: row.mediaType == 'tv' ? MediaType.tv : MediaType.movie,
    title: row.title,
    posterUrl: row.posterUrl,
    addedAt: row.addedAt,
  );
}

class WatchlistRepositoryImpl implements WatchlistRepository {
  const WatchlistRepositoryImpl(this._database, {this.profileId = 1});

  final LibraryDatabase _database;
  final int profileId;

  @override
  Future<List<WatchlistEntry>> getWatchlist() async {
    final List<DbWatchlistEntry> rows = await _database.allWatchlistEntries(
      profileId: profileId,
    );
    return rows.map(_rowToEntry).toList();
  }

  @override
  Future<bool> isWatchlisted(int tmdbId, MediaType mediaType) =>
      _database.isWatchlisted(
        tmdbId,
        mediaType == MediaType.tv ? 'tv' : 'movie',
        profileId: profileId,
      );

  @override
  Future<void> addToWatchlist(WatchlistEntry entry) =>
      _database.upsertWatchlistEntry(
        WatchlistRowsCompanion(
          profileId: Value<int>(profileId),
          tmdbId: Value<int>(entry.tmdbId),
          mediaType: Value<String>(
            entry.mediaType == MediaType.tv ? 'tv' : 'movie',
          ),
          title: Value<String>(entry.title),
          posterUrl: Value<String?>(entry.posterUrl),
          addedAt: Value<DateTime>(entry.addedAt),
        ),
      );

  @override
  Future<void> removeFromWatchlist(int tmdbId, MediaType mediaType) =>
      _database.removeWatchlistEntry(
        tmdbId,
        mediaType == MediaType.tv ? 'tv' : 'movie',
        profileId: profileId,
      );
}
