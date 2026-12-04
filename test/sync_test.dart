import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/features/library/data/datasources/library_local_datasource.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/playback/data/repositories/playback_repository_impl.dart';
import 'package:netflux/features/playback/data/services/playback_preferences_store.dart';
import 'package:netflux/features/playback/domain/entities/playback_progress.dart';
import 'package:netflux/features/playback/domain/entities/track_info.dart';
import 'package:netflux/features/sync/data/services/sync_engine.dart';
import 'package:netflux/features/sync/data/services/sync_metadata_store.dart';
import 'package:netflux/features/sync/domain/entities/remote_snapshot.dart';
import 'package:netflux/features/sync/domain/entities/sync_op.dart';
import 'package:netflux/features/sync/domain/entities/sync_user.dart';
import 'package:netflux/features/sync/domain/repositories/auth_repository.dart';
import 'package:netflux/features/sync/domain/repositories/sync_remote_repository.dart';
import 'package:netflux/features/sync/domain/utils/sync_merge.dart';
import 'package:netflux/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:netflux/features/watchlist/domain/entities/watchlist_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepository implements AuthRepository {
  SyncUser? user =
      const SyncUser(uid: 'uid-1', email: 'test@example.com');

  @override
  Stream<SyncUser?> get authStateChanges => Stream<SyncUser?>.value(user);

  @override
  Future<SyncUser?> currentUser() async => user;

  @override
  Future<SyncUser> signInWithGoogle() async => user!;

  @override
  Future<void> signOut() async {
    user = null;
  }
}

class _FakeSyncRemote implements SyncRemoteRepository {
  final Map<int, RemoteProgress> progress = <int, RemoteProgress>{};
  final Map<String, RemoteWatchlistEntry> watchlist =
      <String, RemoteWatchlistEntry>{};
  RemotePreferences? preferences;

  @override
  Future<List<RemoteProgress>> fetchProgress(String uid) async =>
      progress.values.toList();

  @override
  Future<void> putProgress(String uid, RemoteProgress value) async {
    progress[value.mediaFileId] = value;
  }

  @override
  Future<void> deleteProgress(String uid, int mediaFileId) async {
    progress.remove(mediaFileId);
  }

  @override
  Future<List<RemoteWatchlistEntry>> fetchWatchlist(String uid) async =>
      watchlist.values.toList();

  @override
  Future<void> putWatchlistEntry(
    String uid,
    RemoteWatchlistEntry entry,
  ) async {
    watchlist['${entry.tmdbId}:${entry.mediaType}'] = entry;
  }

  @override
  Future<void> deleteWatchlistEntry(
    String uid,
    int tmdbId,
    String mediaType,
  ) async {
    watchlist.remove('$tmdbId:$mediaType');
  }

  @override
  Future<RemotePreferences?> fetchPreferences(String uid) async =>
      preferences;

  @override
  Future<void> putPreferences(
    String uid,
    RemotePreferences value,
  ) async {
    preferences = value;
  }
}

class _TestEngine extends SyncEngine {
  _TestEngine({
    required super.authRepository,
    required super.remoteRepository,
    required super.database,
    required super.playbackRepository,
    required super.watchlistRepository,
    required super.preferencesStore,
    required super.metadataStore,
  });

  @override
  bool get isEnabled => true;

  @override
  bool get isConfigured => true;
}

PlaybackProgress _progress(
  int mediaFileId,
  int positionMs,
  DateTime updatedAt,
) {
  return PlaybackProgress(
    mediaFileId: mediaFileId,
    positionMs: positionMs,
    durationMs: 120000,
    completed: false,
    updatedAt: updatedAt,
  );
}

WatchlistEntry _entry(int tmdbId, DateTime addedAt) {
  return WatchlistEntry(
    tmdbId: tmdbId,
    mediaType: MediaType.movie,
    title: 'Title $tmdbId',
    addedAt: addedAt,
  );
}

void main() {
  final DateTime t0 = DateTime(2026, 12, 1, 10, 0);
  final DateTime t1 = DateTime(2026, 12, 2, 10, 0);
  final DateTime t2 = DateTime(2026, 12, 3, 10, 0);

  group('SyncOp mapping', () {
    test('round-trips through json', () {
      final SyncOp op = SyncOp(
        key: 'progress:7',
        kind: SyncOpKind.progress,
        payload: '{}',
        createdAt: DateTime(2026, 12, 4, 12, 0),
      );
      final SyncOp decoded =
          SyncOp.fromJson(jsonDecode(jsonEncode(op.toJson())));
      expect(decoded.key, 'progress:7');
      expect(decoded.kind, SyncOpKind.progress);
      expect(decoded.createdAt, op.createdAt);
    });
  });

  group('Remote snapshot mapping', () {
    test('RemoteProgress round-trips', () {
      final RemoteProgress value = RemoteProgress.fromProgress(
        _progress(7, 60000, t1),
      );
      final RemoteProgress decoded =
          RemoteProgress.fromJson(jsonDecode(jsonEncode(value.toJson())));
      expect(decoded.mediaFileId, 7);
      expect(decoded.positionMs, 60000);
      expect(decoded.updatedAt, t1);
    });

    test('RemoteWatchlistEntry round-trips', () {
      final RemoteWatchlistEntry value =
          RemoteWatchlistEntry.fromEntry(_entry(550, t1));
      final RemoteWatchlistEntry decoded = RemoteWatchlistEntry.fromJson(
        jsonDecode(jsonEncode(value.toJson())),
      );
      expect(decoded.tmdbId, 550);
      expect(decoded.mediaType, 'movie');
      expect(decoded.addedAt, t1);
    });

    test('RemotePreferences round-trips', () {
      const PlaybackPreferences prefs = PlaybackPreferences(
        rate: 1.5,
        subtitleLanguage: 'es',
      );
      final RemotePreferences value =
          RemotePreferences(preferences: prefs, updatedAt: t1);
      final RemotePreferences decoded = RemotePreferences.fromJson(
        jsonDecode(jsonEncode(value.toJson())),
      );
      expect(decoded.preferences.rate, 1.5);
      expect(decoded.preferences.subtitleLanguage, 'es');
      expect(decoded.updatedAt, t1);
    });
  });

  group('SyncMerge.mergeProgress', () {
    test('remote newer wins', () {
      final ProgressMergeResult result = SyncMerge.mergeProgress(
        local: <PlaybackProgress>[_progress(7, 1000, t1)],
        remote: <RemoteProgress>[
          RemoteProgress.fromProgress(_progress(7, 5000, t2)),
        ],
        lastSyncAt: t0,
      );
      expect(result.upsert.length, 1);
      expect(result.upsert.first.positionMs, 5000);
      expect(result.deleteLocalIds, isEmpty);
    });

    test('local newer wins', () {
      final ProgressMergeResult result = SyncMerge.mergeProgress(
        local: <PlaybackProgress>[_progress(7, 5000, t2)],
        remote: <RemoteProgress>[
          RemoteProgress.fromProgress(_progress(7, 1000, t1)),
        ],
        lastSyncAt: t0,
      );
      expect(result.upsert, isEmpty);
      expect(result.deleteLocalIds, isEmpty);
    });

    test('stale local row missing remotely is deleted', () {
      final ProgressMergeResult result = SyncMerge.mergeProgress(
        local: <PlaybackProgress>[_progress(7, 1000, t0)],
        remote: <RemoteProgress>[],
        lastSyncAt: t1,
      );
      expect(result.deleteLocalIds, <int>[7]);
    });

    test('fresh local row missing remotely is kept', () {
      final ProgressMergeResult result = SyncMerge.mergeProgress(
        local: <PlaybackProgress>[_progress(7, 1000, t2)],
        remote: <RemoteProgress>[],
        lastSyncAt: t1,
      );
      expect(result.deleteLocalIds, isEmpty);
    });
  });

  group('SyncMerge.mergeWatchlist', () {
    test('remote-only entries are upserted', () {
      final WatchlistMergeResult result = SyncMerge.mergeWatchlist(
        local: <WatchlistEntry>[],
        remote: <RemoteWatchlistEntry>[
          RemoteWatchlistEntry.fromEntry(_entry(550, t1)),
        ],
        lastSyncAt: t0,
      );
      expect(result.upsert.length, 1);
      expect(result.deleteLocal, isEmpty);
    });

    test('stale local entries missing remotely are deleted', () {
      final WatchlistMergeResult result = SyncMerge.mergeWatchlist(
        local: <WatchlistEntry>[_entry(550, t0)],
        remote: <RemoteWatchlistEntry>[],
        lastSyncAt: t1,
      );
      expect(result.deleteLocal.length, 1);
      expect(result.deleteLocal.first.tmdbId, 550);
    });

    test('fresh local entries missing remotely are kept', () {
      final WatchlistMergeResult result = SyncMerge.mergeWatchlist(
        local: <WatchlistEntry>[_entry(550, t2)],
        remote: <RemoteWatchlistEntry>[],
        lastSyncAt: t1,
      );
      expect(result.deleteLocal, isEmpty);
    });
  });

  group('Pending sync queue', () {
    late LibraryDatabase db;

    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      db = LibraryDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('same key replaces the payload', () async {
      await db.enqueueSyncOp('progress:7', 'progress', '{"positionMs":1}');
      await db.enqueueSyncOp('progress:7', 'progress', '{"positionMs":2}');
      final List<DbSyncOp> ops = await db.queuedSyncOps();
      expect(ops.length, 1);
      expect(ops.first.payload, '{"positionMs":2}');
    });

    test('ops come back oldest first', () async {
      await db.enqueueSyncOp('k1', 'progress', '{}');
      await db.enqueueSyncOp('k2', 'progress', '{}');
      final List<DbSyncOp> ops = await db.queuedSyncOps();
      expect(ops.map((DbSyncOp o) => o.key), <String>['k1', 'k2']);
    });

    test('deleteSyncOp removes one op', () async {
      await db.enqueueSyncOp('k1', 'progress', '{}');
      await db.enqueueSyncOp('k2', 'progress', '{}');
      await db.deleteSyncOp('k1');
      final List<DbSyncOp> ops = await db.queuedSyncOps();
      expect(ops.map((DbSyncOp o) => o.key), <String>['k2']);
    });
  });

  group('SyncEngine with fakes', () {
    late LibraryDatabase db;
    late _FakeAuthRepository auth;
    late _FakeSyncRemote remote;
    late _TestEngine engine;
    late SyncMetadataStore metadata;

    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      db = LibraryDatabase.forTesting(NativeDatabase.memory());
      auth = _FakeAuthRepository();
      remote = _FakeSyncRemote();
      metadata = SyncMetadataStore();
      engine = _TestEngine(
        authRepository: auth,
        remoteRepository: remote,
        database: db,
        playbackRepository: PlaybackRepositoryImpl(db),
        watchlistRepository: WatchlistRepositoryImpl(db),
        preferencesStore: PlaybackPreferencesStore(),
        metadataStore: metadata,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('syncNow pushes queued ops and empties the queue', () async {
      await engine.enqueueProgress(_progress(7, 60000, t1));
      await engine.enqueueWatchlistAdd(_entry(550, t1));
      await engine.enqueuePreferences(
        const PlaybackPreferences(rate: 1.5),
      );
      final dynamic status = await engine.syncNow();
      expect(status.signedIn, isTrue);
      expect(remote.progress[7]?.positionMs, 60000);
      expect(remote.watchlist.containsKey('550:movie'), isTrue);
      expect(remote.preferences?.preferences.rate, 1.5);
      expect(await db.queuedSyncOps(), isEmpty);
      expect(await metadata.lastSyncAt(), isNotNull);
    });

    test('pull applies newer remote progress over local', () async {
      await engine.enqueueProgress(_progress(7, 1000, t1));
      await engine.syncNow();
      remote.progress[7] =
          RemoteProgress.fromProgress(_progress(7, 5000, t2));
      await engine.syncNow();
      final PlaybackProgress? local =
          await db.progressForFile(7);
      expect(local?.positionMs, 5000);
    });

    test('pull keeps newer local progress', () async {
      await engine.enqueueProgress(_progress(7, 5000, t2));
      await engine.syncNow();
      remote.progress[7] =
          RemoteProgress.fromProgress(_progress(7, 1000, t1));
      await engine.syncNow();
      final PlaybackProgress? local =
          await db.progressForFile(7);
      expect(local?.positionMs, 5000);
      expect(remote.progress[7]?.positionMs, 5000);
    });

    test('pull deletes a locally removed watchlist entry', () async {
      await engine.enqueueWatchlistAdd(_entry(550, t0));
      await engine.syncNow();
      remote.watchlist.remove('550:movie');
      await engine.syncNow();
      final List<WatchlistEntry> local =
          await WatchlistRepositoryImpl(db).getWatchlist();
      expect(local, isEmpty);
    });

    test('pull applies newer remote preferences', () async {
      await metadata.setPreferencesUpdatedAt(t1);
      remote.preferences = RemotePreferences(
        preferences: const PlaybackPreferences(rate: 2.0),
        updatedAt: DateTime(2026, 12, 3, 10, 0),
      );
      await engine.syncNow();
      final PlaybackPreferences prefs =
          await PlaybackPreferencesStore().load();
      expect(prefs.rate, 2.0);
    });

    test('syncNow reports signed out with no user', () async {
      auth.user = null;
      final dynamic status = await engine.syncNow();
      expect(status.signedIn, isFalse);
    });

    test('enqueue is a no-op when the engine is disabled', () async {
      final SyncEngine disabledEngine = SyncEngine(
        authRepository: auth,
        remoteRepository: remote,
        database: db,
        playbackRepository: PlaybackRepositoryImpl(db),
        watchlistRepository: WatchlistRepositoryImpl(db),
        preferencesStore: PlaybackPreferencesStore(),
        metadataStore: metadata,
      );
      await disabledEngine.enqueueProgress(_progress(7, 1000, t1));
      expect(await db.queuedSyncOps(), isEmpty);
    });
  });
}
