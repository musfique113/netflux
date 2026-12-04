import 'dart:convert';

import '../../../library/data/datasources/library_local_datasource.dart';
import '../../../playback/domain/entities/playback_progress.dart';
import '../../../playback/domain/entities/track_info.dart';
import '../../../playback/domain/repositories/playback_repository.dart';
import '../../../playback/data/services/playback_preferences_store.dart';
import '../../../watchlist/domain/entities/watchlist_entry.dart';
import '../../../watchlist/domain/repositories/watchlist_repository.dart';
import '../../domain/entities/remote_snapshot.dart';
import '../../domain/entities/sync_op.dart';
import '../../domain/entities/sync_status.dart';
import '../../domain/entities/sync_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/sync_remote_repository.dart';
import '../../domain/utils/sync_merge.dart';
import '../datasources/sync_config.dart';
import 'sync_metadata_store.dart';

class SyncEngine {
  SyncEngine({
    required AuthRepository authRepository,
    required SyncRemoteRepository remoteRepository,
    required LibraryDatabase database,
    required PlaybackRepository playbackRepository,
    required WatchlistRepository watchlistRepository,
    required PlaybackPreferencesStore preferencesStore,
    required SyncMetadataStore metadataStore,
  })  : _auth = authRepository,
        _remote = remoteRepository,
        _database = database,
        _playbackRepository = playbackRepository,
        _watchlistRepository = watchlistRepository,
        _preferencesStore = preferencesStore,
        _metadata = metadataStore;

  final AuthRepository _auth;
  final SyncRemoteRepository _remote;
  final LibraryDatabase _database;
  final PlaybackRepository _playbackRepository;
  final WatchlistRepository _watchlistRepository;
  final PlaybackPreferencesStore _preferencesStore;
  final SyncMetadataStore _metadata;

  static final DateTime _epoch =
      DateTime.fromMillisecondsSinceEpoch(0);

  bool get isEnabled => SyncConfig.enabled;

  bool get isConfigured => SyncConfig.isConfigured;

  Future<void> enqueueProgress(PlaybackProgress progress) async {
    if (!isEnabled) {
      return;
    }
    final RemoteProgress remote = RemoteProgress.fromProgress(progress);
    await _database.enqueueSyncOp(
      'progress:${progress.mediaFileId}',
      SyncOpKind.progress.name,
      jsonEncode(remote.toJson()),
    );
  }

  Future<void> enqueueProgressDelete(int mediaFileId) async {
    if (!isEnabled) {
      return;
    }
    await _database.enqueueSyncOp(
      'progress:$mediaFileId',
      SyncOpKind.progressDelete.name,
      jsonEncode(<String, dynamic>{'mediaFileId': mediaFileId}),
    );
  }

  Future<void> enqueueWatchlistAdd(WatchlistEntry entry) async {
    if (!isEnabled) {
      return;
    }
    final RemoteWatchlistEntry remote =
        RemoteWatchlistEntry.fromEntry(entry);
    await _database.enqueueSyncOp(
      'watchlist:${entry.tmdbId}:${entry.mediaType.name}',
      SyncOpKind.watchlistAdd.name,
      jsonEncode(remote.toJson()),
    );
  }

  Future<void> enqueueWatchlistRemove(
    int tmdbId,
    String mediaType,
  ) async {
    if (!isEnabled) {
      return;
    }
    await _database.enqueueSyncOp(
      'watchlist:$tmdbId:$mediaType',
      SyncOpKind.watchlistRemove.name,
      jsonEncode(<String, dynamic>{
        'tmdbId': tmdbId,
        'mediaType': mediaType,
      }),
    );
  }

  Future<void> enqueuePreferences(PlaybackPreferences prefs) async {
    if (!isEnabled) {
      return;
    }
    final DateTime now = DateTime.now();
    final RemotePreferences remote = RemotePreferences(
      preferences: prefs,
      updatedAt: now,
    );
    await _database.enqueueSyncOp(
      'preferences:app',
      SyncOpKind.preferences.name,
      jsonEncode(remote.toJson()),
    );
    await _metadata.setPreferencesUpdatedAt(now);
  }

  Future<int> pendingCount() async {
    final List<DbSyncOp> ops = await _database.queuedSyncOps();
    return ops.length;
  }

  Future<SyncStatus> syncNow() async {
    if (!isConfigured) {
      return SyncStatus.disabled();
    }
    final SyncUser? user = await _auth.currentUser();
    if (user == null) {
      final int pending = await pendingCount();
      return SyncStatus.signedOut(pendingCount: pending);
    }
    try {
      await _pushPending(user.uid);
      await _pull(user.uid);
      final DateTime now = DateTime.now();
      await _metadata.setLastSyncAt(now);
      final int pending = await pendingCount();
      return SyncStatus(
        enabled: true,
        signedIn: true,
        lastSyncAt: now,
        pendingCount: pending,
      );
    } catch (e) {
      final int pending = await pendingCount();
      final DateTime? lastSyncAt = await _metadata.lastSyncAt();
      return SyncStatus(
        enabled: true,
        signedIn: true,
        lastSyncAt: lastSyncAt,
        pendingCount: pending,
        lastError: e.toString(),
      );
    }
  }

  Future<void> _pushPending(String uid) async {
    final List<DbSyncOp> ops = await _database.queuedSyncOps();
    for (final DbSyncOp op in ops) {
      await _applyOp(uid, op);
      await _database.deleteSyncOp(op.key);
    }
  }

  Future<void> _applyOp(String uid, DbSyncOp op) async {
    final SyncOpKind? kind = SyncOpKindName.fromName(op.kind);
    if (kind == null) {
      return;
    }
    final Map<String, dynamic> json =
        jsonDecode(op.payload) as Map<String, dynamic>;
    switch (kind) {
      case SyncOpKind.progress:
        await _remote.putProgress(
          uid,
          RemoteProgress.fromJson(json),
        );
      case SyncOpKind.progressDelete:
        await _remote.deleteProgress(
          uid,
          (json['mediaFileId'] as num?)?.toInt() ?? 0,
        );
      case SyncOpKind.watchlistAdd:
        await _remote.putWatchlistEntry(
          uid,
          RemoteWatchlistEntry.fromJson(json),
        );
      case SyncOpKind.watchlistRemove:
        await _remote.deleteWatchlistEntry(
          uid,
          (json['tmdbId'] as num?)?.toInt() ?? 0,
          json['mediaType'] as String? ?? 'movie',
        );
      case SyncOpKind.preferences:
        await _remote.putPreferences(
          uid,
          RemotePreferences.fromJson(json),
        );
    }
  }

  Future<void> _pull(String uid) async {
    final DateTime lastSyncAt =
        await _metadata.lastSyncAt() ?? _epoch;
    final List<RemoteProgress> remoteProgress =
        await _remote.fetchProgress(uid);
    final List<PlaybackProgress> localProgress =
        await _playbackRepository.allProgress();
    final ProgressMergeResult progressResult = SyncMerge.mergeProgress(
      local: localProgress,
      remote: remoteProgress,
      lastSyncAt: lastSyncAt,
    );
    for (final RemoteProgress remote in progressResult.upsert) {
      await _playbackRepository.saveProgress(remote.toProgress());
    }
    for (final int mediaFileId in progressResult.deleteLocalIds) {
      await _playbackRepository.clearProgress(mediaFileId);
    }
    final Map<int, RemoteProgress> remoteByFile = <int, RemoteProgress>{
      for (final RemoteProgress r in remoteProgress) r.mediaFileId: r,
    };
    for (final PlaybackProgress local in localProgress) {
      final RemoteProgress? remote = remoteByFile[local.mediaFileId];
      if (remote != null &&
          local.updatedAt.isAfter(remote.updatedAt)) {
        await _remote.putProgress(
          uid,
          RemoteProgress.fromProgress(local),
        );
      }
    }
    final List<RemoteWatchlistEntry> remoteWatchlist =
        await _remote.fetchWatchlist(uid);
    final List<WatchlistEntry> localWatchlist =
        await _watchlistRepository.getWatchlist();
    final WatchlistMergeResult watchlistResult =
        SyncMerge.mergeWatchlist(
      local: localWatchlist,
      remote: remoteWatchlist,
      lastSyncAt: lastSyncAt,
    );
    for (final RemoteWatchlistEntry remote in watchlistResult.upsert) {
      await _watchlistRepository.addToWatchlist(remote.toEntry());
    }
    for (final WatchlistEntry entry in watchlistResult.deleteLocal) {
      await _watchlistRepository.removeFromWatchlist(
        entry.tmdbId,
        entry.mediaType,
      );
    }
    final RemotePreferences? remotePrefs =
        await _remote.fetchPreferences(uid);
    final DateTime localPrefsAt =
        await _metadata.preferencesUpdatedAt() ?? _epoch;
    if (remotePrefs != null &&
        remotePrefs.updatedAt.isAfter(localPrefsAt)) {
      await _preferencesStore.save(remotePrefs.preferences);
      await _metadata.setPreferencesUpdatedAt(remotePrefs.updatedAt);
    } else if (localPrefsAt.isAfter(_epoch) &&
        (remotePrefs == null ||
            localPrefsAt.isAfter(remotePrefs.updatedAt))) {
      final PlaybackPreferences localPrefs =
          await _preferencesStore.load();
      await _remote.putPreferences(
        uid,
        RemotePreferences(
          preferences: localPrefs,
          updatedAt: localPrefsAt,
        ),
      );
    }
  }
}
