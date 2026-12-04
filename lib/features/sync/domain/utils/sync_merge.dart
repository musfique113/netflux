import '../../../playback/domain/entities/playback_progress.dart';
import '../../../watchlist/domain/entities/watchlist_entry.dart';
import '../entities/remote_snapshot.dart';

class ProgressMergeResult {
  const ProgressMergeResult({
    required this.upsert,
    required this.deleteLocalIds,
  });

  final List<RemoteProgress> upsert;
  final List<int> deleteLocalIds;
}

class WatchlistMergeResult {
  const WatchlistMergeResult({
    required this.upsert,
    required this.deleteLocal,
  });

  final List<RemoteWatchlistEntry> upsert;
  final List<WatchlistEntry> deleteLocal;
}

class SyncMerge {
  static ProgressMergeResult mergeProgress({
    required List<PlaybackProgress> local,
    required List<RemoteProgress> remote,
    required DateTime lastSyncAt,
  }) {
    final Map<int, PlaybackProgress> localByFile =
        <int, PlaybackProgress>{
      for (final PlaybackProgress p in local) p.mediaFileId: p,
    };
    final Map<int, RemoteProgress> remoteByFile = <int, RemoteProgress>{
      for (final RemoteProgress r in remote) r.mediaFileId: r,
    };
    final List<RemoteProgress> upsert = <RemoteProgress>[];
    final List<int> deleteLocalIds = <int>[];
    for (final RemoteProgress r in remote) {
      final PlaybackProgress? existing = localByFile[r.mediaFileId];
      if (existing == null ||
          r.updatedAt.isAfter(existing.updatedAt)) {
        upsert.add(r);
      }
    }
    for (final PlaybackProgress p in local) {
      if (!remoteByFile.containsKey(p.mediaFileId) &&
          p.updatedAt.isBefore(lastSyncAt)) {
        deleteLocalIds.add(p.mediaFileId);
      }
    }
    return ProgressMergeResult(
      upsert: upsert,
      deleteLocalIds: deleteLocalIds,
    );
  }

  static WatchlistMergeResult mergeWatchlist({
    required List<WatchlistEntry> local,
    required List<RemoteWatchlistEntry> remote,
    required DateTime lastSyncAt,
  }) {
    final Map<String, WatchlistEntry> localByKey = <String, WatchlistEntry>{
      for (final WatchlistEntry e in local) _watchlistKey(e): e,
    };
    final Map<String, RemoteWatchlistEntry> remoteByKey =
        <String, RemoteWatchlistEntry>{
      for (final RemoteWatchlistEntry e in remote) _remoteKey(e): e,
    };
    final List<RemoteWatchlistEntry> upsert = <RemoteWatchlistEntry>[];
    final List<WatchlistEntry> deleteLocal = <WatchlistEntry>[];
    for (final RemoteWatchlistEntry r in remote) {
      if (!localByKey.containsKey(_remoteKey(r))) {
        upsert.add(r);
      }
    }
    for (final WatchlistEntry e in local) {
      if (!remoteByKey.containsKey(_watchlistKey(e)) &&
          e.addedAt.isBefore(lastSyncAt)) {
        deleteLocal.add(e);
      }
    }
    return WatchlistMergeResult(upsert: upsert, deleteLocal: deleteLocal);
  }

  static String _watchlistKey(WatchlistEntry entry) =>
      '${entry.tmdbId}:${entry.mediaType.name}';

  static String _remoteKey(RemoteWatchlistEntry entry) =>
      '${entry.tmdbId}:${entry.mediaType}';
}
