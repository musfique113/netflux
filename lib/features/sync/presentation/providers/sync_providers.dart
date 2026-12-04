import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../library/presentation/providers/library_providers.dart';
import '../../domain/entities/sync_status.dart';
import '../../domain/entities/sync_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/sync_remote_repository.dart';
import '../../data/datasources/firestore_sync_remote.dart';
import '../../data/datasources/sync_config.dart';
import '../../data/repositories/disabled_auth_repository.dart';
import '../../data/repositories/disabled_sync_remote.dart';
import '../../data/repositories/firebase_auth_repository.dart';
import '../../data/services/sync_engine.dart';
import '../../data/services/sync_metadata_store.dart';
import '../../../playback/data/repositories/playback_repository_impl.dart';
import '../../../playback/data/services/playback_preferences_store.dart';
import '../../../watchlist/data/repositories/watchlist_repository_impl.dart';

final Provider<SyncMetadataStore> syncMetadataStoreProvider =
    Provider<SyncMetadataStore>((Ref ref) => SyncMetadataStore());

final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>(
      (Ref ref) => SyncConfig.isConfigured
          ? FirebaseAuthRepository(GoogleSignIn.instance)
          : DisabledAuthRepository(),
    );

final Provider<SyncRemoteRepository> syncRemoteRepositoryProvider =
    Provider<SyncRemoteRepository>(
      (Ref ref) => SyncConfig.isConfigured
          ? FirestoreSyncRemote()
          : DisabledSyncRemote(),
    );

final Provider<SyncEngine> syncEngineProvider = Provider<SyncEngine>(
  (Ref ref) => SyncEngine(
    authRepository: ref.watch(authRepositoryProvider),
    remoteRepository: ref.watch(syncRemoteRepositoryProvider),
    database: ref.watch(libraryDatabaseProvider),
    playbackRepository: PlaybackRepositoryImpl(
      ref.watch(libraryDatabaseProvider),
    ),
    watchlistRepository: WatchlistRepositoryImpl(
      ref.watch(libraryDatabaseProvider),
    ),
    preferencesStore: PlaybackPreferencesStore(),
    metadataStore: ref.watch(syncMetadataStoreProvider),
  ),
);

final StreamProvider<SyncUser?> authUserProvider = StreamProvider<SyncUser?>(
  (Ref ref) => ref.watch(authRepositoryProvider).authStateChanges,
);

class SyncVersionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() {
    state++;
  }
}

final NotifierProvider<SyncVersionNotifier, int> syncVersionProvider =
    NotifierProvider<SyncVersionNotifier, int>(SyncVersionNotifier.new);

class SyncController extends AsyncNotifier<SyncStatus> {
  bool _bootstrapped = false;

  @override
  Future<SyncStatus> build() async {
    if (!SyncConfig.isConfigured) {
      return SyncStatus.disabled();
    }
    final SyncUser? user = await ref.read(authRepositoryProvider).currentUser();
    final SyncEngine engine = ref.read(syncEngineProvider);
    final int pending = await engine.pendingCount();
    final DateTime? lastSyncAt = await ref
        .read(syncMetadataStoreProvider)
        .lastSyncAt();
    final SyncStatus status = SyncStatus(
      enabled: true,
      signedIn: user != null,
      lastSyncAt: lastSyncAt,
      pendingCount: pending,
    );
    if (user != null && !_bootstrapped) {
      _bootstrapped = true;
      Future<void>.microtask(() async {
        await syncNow();
      });
    }
    return status;
  }

  Future<void> signIn() async {
    state = const AsyncLoading<SyncStatus>();
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
      final SyncStatus status = await ref.read(syncEngineProvider).syncNow();
      _bumpVersion();
      state = AsyncData<SyncStatus>(status);
    } catch (e, stackTrace) {
      state = AsyncError<SyncStatus>(e, stackTrace);
    }
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = AsyncData<SyncStatus>(SyncStatus.signedOut());
  }

  Future<void> syncNow() async {
    final SyncStatus status = await ref.read(syncEngineProvider).syncNow();
    _bumpVersion();
    state = AsyncData<SyncStatus>(status);
  }

  void _bumpVersion() {
    ref.read(syncVersionProvider.notifier).bump();
  }
}

final AsyncNotifierProvider<SyncController, SyncStatus> syncControllerProvider =
    AsyncNotifierProvider<SyncController, SyncStatus>(SyncController.new);
