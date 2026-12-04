import '../../../library/domain/entities/media_title.dart';
import '../entities/watchlist_entry.dart';
import '../repositories/watchlist_repository.dart';

class ToggleWatchlist {
  const ToggleWatchlist(this._repository);

  final WatchlistRepository _repository;

  Future<bool> call(WatchlistEntry entry) async {
    final bool saved = await _repository.isWatchlisted(
      entry.tmdbId,
      entry.mediaType,
    );
    if (saved) {
      await _repository.removeFromWatchlist(entry.tmdbId, entry.mediaType);
      return false;
    }
    await _repository.addToWatchlist(entry);
    return true;
  }
}

class GetWatchlist {
  const GetWatchlist(this._repository);

  final WatchlistRepository _repository;

  Future<List<WatchlistEntry>> call() => _repository.getWatchlist();
}

class IsWatchlisted {
  const IsWatchlisted(this._repository);

  final WatchlistRepository _repository;

  Future<bool> call(int tmdbId, MediaType mediaType) =>
      _repository.isWatchlisted(tmdbId, mediaType);
}
