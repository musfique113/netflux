import '../entities/remote_snapshot.dart';

abstract class SyncRemoteRepository {
  Future<List<RemoteProgress>> fetchProgress(String uid);

  Future<void> putProgress(String uid, RemoteProgress progress);

  Future<void> deleteProgress(String uid, int mediaFileId);

  Future<List<RemoteWatchlistEntry>> fetchWatchlist(String uid);

  Future<void> putWatchlistEntry(
    String uid,
    RemoteWatchlistEntry entry,
  );

  Future<void> deleteWatchlistEntry(
    String uid,
    int tmdbId,
    String mediaType,
  );

  Future<RemotePreferences?> fetchPreferences(String uid);

  Future<void> putPreferences(String uid, RemotePreferences prefs);
}
