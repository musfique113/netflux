import '../../domain/entities/remote_snapshot.dart';
import '../../domain/repositories/sync_remote_repository.dart';

class DisabledSyncRemote implements SyncRemoteRepository {
  @override
  Future<List<RemoteProgress>> fetchProgress(String uid) async =>
      <RemoteProgress>[];

  @override
  Future<void> putProgress(String uid, RemoteProgress progress) async {}

  @override
  Future<void> deleteProgress(String uid, int mediaFileId) async {}

  @override
  Future<List<RemoteWatchlistEntry>> fetchWatchlist(String uid) async =>
      <RemoteWatchlistEntry>[];

  @override
  Future<void> putWatchlistEntry(
    String uid,
    RemoteWatchlistEntry entry,
  ) async {}

  @override
  Future<void> deleteWatchlistEntry(
    String uid,
    int tmdbId,
    String mediaType,
  ) async {}

  @override
  Future<RemotePreferences?> fetchPreferences(String uid) async => null;

  @override
  Future<void> putPreferences(
    String uid,
    RemotePreferences prefs,
  ) async {}
}
