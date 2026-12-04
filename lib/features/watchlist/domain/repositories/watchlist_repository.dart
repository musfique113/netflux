import '../../../library/domain/entities/media_title.dart';
import '../entities/watchlist_entry.dart';

abstract class WatchlistRepository {
  Future<List<WatchlistEntry>> getWatchlist();

  Future<bool> isWatchlisted(int tmdbId, MediaType mediaType);

  Future<void> addToWatchlist(WatchlistEntry entry);

  Future<void> removeFromWatchlist(int tmdbId, MediaType mediaType);
}
