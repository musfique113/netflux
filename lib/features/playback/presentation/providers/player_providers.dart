import 'dart:async';
import 'dart:io';

import 'package:floating/floating.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../sync/presentation/providers/sync_providers.dart';
import '../../../sync/data/datasources/sync_config.dart';
import '../../../../core/device/desktop_window.dart';
import '../../domain/entities/continue_watching_item.dart';
import '../../domain/entities/history_item.dart';
import '../../domain/entities/playback_progress.dart';
import '../../domain/entities/playback_state.dart';
import '../../domain/entities/track_info.dart';
import '../../domain/services/player_service.dart';
import '../../domain/usecases/get_continue_watching.dart';
import '../../domain/usecases/get_playback_history.dart';
import '../../domain/usecases/get_playback_progress.dart';
import '../../domain/usecases/save_playback_progress.dart';
import '../../domain/utils/playback_rates.dart';
import '../../data/repositories/playback_repository_impl.dart';
import '../../data/services/media_kit_player_service.dart';
import '../../data/services/playback_preferences_store.dart';
import '../../domain/repositories/playback_repository.dart';

final Provider<PlaybackPreferencesStore> playbackPreferencesStoreProvider =
    Provider<PlaybackPreferencesStore>((Ref ref) => PlaybackPreferencesStore());

final Provider<PlaybackRepository> playbackRepositoryProvider =
    Provider<PlaybackRepository>(
      (Ref ref) => PlaybackRepositoryImpl(ref.watch(libraryDatabaseProvider)),
    );

final Provider<PlayerService> playerServiceProvider = Provider<PlayerService>((
  Ref ref,
) {
  final MediaKitPlayerService service = MediaKitPlayerService(
    ref.watch(playbackPreferencesStoreProvider),
  );
  ref.onDispose(() {
    unawaited(service.dispose());
  });
  return service;
});

final Provider<SavePlaybackProgress> savePlaybackProgressProvider =
    Provider<SavePlaybackProgress>(
      (Ref ref) => SavePlaybackProgress(ref.watch(playbackRepositoryProvider)),
    );

final Provider<GetPlaybackProgress> getPlaybackProgressProvider =
    Provider<GetPlaybackProgress>(
      (Ref ref) => GetPlaybackProgress(ref.watch(playbackRepositoryProvider)),
    );

final Provider<GetContinueWatching> getContinueWatchingProvider =
    Provider<GetContinueWatching>(
      (Ref ref) => GetContinueWatching(
        ref.watch(playbackRepositoryProvider),
        ref.watch(libraryRepositoryProvider),
      ),
    );

final Provider<GetPlaybackHistory> getPlaybackHistoryProvider =
    Provider<GetPlaybackHistory>(
      (Ref ref) => GetPlaybackHistory(
        ref.watch(playbackRepositoryProvider),
        ref.watch(libraryRepositoryProvider),
      ),
    );

final Provider<GetAllProgress> getAllProgressProvider =
    Provider<GetAllProgress>(
      (Ref ref) => GetAllProgress(ref.watch(playbackRepositoryProvider)),
    );

final FutureProvider<List<HistoryItem>> playbackHistoryProvider =
    FutureProvider<List<HistoryItem>>((Ref ref) async {
      ref.watch(syncVersionProvider);
      final GetPlaybackHistory getHistory = ref.watch(
        getPlaybackHistoryProvider,
      );
      return getHistory();
    });

final FutureProvider<Map<int, PlaybackProgress>> allProgressProvider =
    FutureProvider<Map<int, PlaybackProgress>>((Ref ref) async {
      ref.watch(syncVersionProvider);
      final GetAllProgress getAllProgress = ref.watch(getAllProgressProvider);
      return getAllProgress();
    });

final FutureProvider<Map<int, PlaybackProgress>> titleProgressProvider =
    FutureProvider<Map<int, PlaybackProgress>>((Ref ref) async {
      ref.watch(syncVersionProvider);
      final Map<int, PlaybackProgress> byFile = await ref.watch(
        allProgressProvider.future,
      );
      final List<MediaFile> files = await ref
          .watch(libraryRepositoryProvider)
          .getMediaFiles();
      final Map<int, PlaybackProgress> byTitle = <int, PlaybackProgress>{};
      for (final MediaFile file in files) {
        final int? titleId = file.titleId;
        final int? fileId = file.id;
        if (titleId == null || fileId == null) {
          continue;
        }
        final PlaybackProgress? progress = byFile[fileId];
        if (progress == null) {
          continue;
        }
        final PlaybackProgress? existing = byTitle[titleId];
        if (existing == null ||
            progress.updatedAt.isAfter(existing.updatedAt)) {
          byTitle[titleId] = progress;
        }
      }
      return byTitle;
    });

final FutureProvider<List<ContinueWatchingItem>> continueWatchingProvider =
    FutureProvider<List<ContinueWatchingItem>>((Ref ref) async {
      ref.watch(syncVersionProvider);
      final GetContinueWatching getContinueWatching = ref.watch(
        getContinueWatchingProvider,
      );
      return getContinueWatching();
    });

final filesForTitleProvider = FutureProvider.family<List<MediaFile>, int>((
  Ref ref,
  int titleId,
) async {
  final List<MediaFile> files = await ref
      .watch(libraryRepositoryProvider)
      .getMediaFiles();
  return files.where((MediaFile file) => file.titleId == titleId).toList();
});

enum PlayerStatus { idle, loading, ready, error }

class PlayerUiState {
  const PlayerUiState({
    this.file,
    this.title,
    this.playback = PlaybackState.initial,
    this.controlsVisible = true,
    this.resumedFrom,
    this.status = PlayerStatus.idle,
    this.pipAvailable = false,
  });

  final MediaFile? file;
  final MediaTitle? title;
  final PlaybackState playback;
  final bool controlsVisible;
  final Duration? resumedFrom;
  final PlayerStatus status;
  final bool pipAvailable;

  PlayerUiState copyWith({
    MediaFile? file,
    MediaTitle? title,
    PlaybackState? playback,
    bool? controlsVisible,
    Duration? resumedFrom,
    PlayerStatus? status,
    bool? pipAvailable,
    bool clearResumed = false,
  }) {
    return PlayerUiState(
      file: file ?? this.file,
      title: title ?? this.title,
      playback: playback ?? this.playback,
      controlsVisible: controlsVisible ?? this.controlsVisible,
      resumedFrom: clearResumed ? null : (resumedFrom ?? this.resumedFrom),
      status: status ?? this.status,
      pipAvailable: pipAvailable ?? this.pipAvailable,
    );
  }
}

class PlayerNotifier extends Notifier<PlayerUiState> {
  Timer? _saveTimer;
  Timer? _hideTimer;
  Timer? _resumeChipTimer;
  StreamSubscription<PlaybackState>? _stateSubscription;
  Future<void> _commands = Future<void>.value();
  Future<void>? _closeFuture;
  int _session = 0;
  int _interactions = 0;
  bool _active = false;

  @override
  PlayerUiState build() {
    ref.onDispose(() {
      _active = false;
      _session++;
      _cancelTimers();
      _cancelSubscription();
    });
    return const PlayerUiState();
  }

  PlayerService get _service => ref.read(playerServiceProvider);

  bool _isCurrent(int session) => ref.mounted && _active && session == _session;

  void _cancelSubscription() {
    final StreamSubscription<PlaybackState>? subscription = _stateSubscription;
    _stateSubscription = null;
    unawaited(subscription?.cancel().catchError((Object _) {}));
  }

  void _cancelTimers() {
    _saveTimer?.cancel();
    _hideTimer?.cancel();
    _resumeChipTimer?.cancel();
  }

  Future<void> _serialize(Future<void> Function() action) {
    final Future<void> next = _commands.then((_) => action());
    _commands = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }

  Future<void> open(MediaFile file, MediaTitle? title) async {
    if (_active) unawaited(_saveCurrentProgress());
    final int session = ++_session;
    _active = true;
    _closeFuture = null;
    _interactions = 0;
    _cancelTimers();
    state = PlayerUiState(
      file: file,
      title: title,
      status: PlayerStatus.loading,
    );
    Duration startAt = Duration.zero;
    if (file.id != null) {
      try {
        final PlaybackProgress? saved = await ref.read(
          getPlaybackProgressProvider,
        )(file.id!);
        if (!_isCurrent(session)) return;
        if (saved != null && saved.resumable) {
          startAt = Duration(milliseconds: saved.positionMs);
        }
      } catch (_) {
        if (!_isCurrent(session)) return;
      }
    }
    if (!_isCurrent(session)) return;
    await _serialize(() async {
      if (!_isCurrent(session)) return;
      try {
        _cancelSubscription();
        if (!_isCurrent(session)) return;
        final PlayerService service = _service;
        _stateSubscription = service.stateStream.listen(
          (PlaybackState next) {
            if (_isCurrent(session)) _acceptPlayback(next);
          },
          onError: (Object _) {
            if (_isCurrent(session)) _showError();
          },
        );
        await service.open(file, startAt: startAt);
        if (!_isCurrent(session)) return;
        state = state.copyWith(
          status: PlayerStatus.ready,
          resumedFrom: startAt > Duration.zero ? startAt : null,
        );
        _acceptPlayback(service.currentState);
        if (startAt > Duration.zero) {
          _resumeChipTimer = Timer(const Duration(seconds: 4), () {
            if (_isCurrent(session)) state = state.copyWith(clearResumed: true);
          });
        }
        _saveTimer = Timer.periodic(const Duration(seconds: 5), (_) {
          if (_isCurrent(session)) unawaited(_saveCurrentProgress());
        });
        _scheduleHide();
      } catch (_) {
        if (_isCurrent(session)) _showError();
      }
    });
    if (!_isCurrent(session) ||
        state.status != PlayerStatus.ready ||
        !Platform.isAndroid) {
      return;
    }
    try {
      final bool available = await Floating().isPipAvailable;
      if (_isCurrent(session)) state = state.copyWith(pipAvailable: available);
    } catch (_) {
      if (_isCurrent(session)) state = state.copyWith(pipAvailable: false);
    }
  }

  void _showError() {
    _hideTimer?.cancel();
    state = state.copyWith(status: PlayerStatus.error, controlsVisible: true);
  }

  void _acceptPlayback(PlaybackState next) {
    final PlaybackState previous = state.playback;
    final bool changed =
        previous.playing != next.playing ||
        previous.buffering != next.buffering ||
        previous.completed != next.completed;
    final bool keepVisible = !next.playing || next.completed;
    state = state.copyWith(
      playback: next,
      controlsVisible: keepVisible ? true : null,
    );
    if (changed) _scheduleHide();
  }

  Future<void> _saveCurrentProgress() => _persistProgress(state);

  Future<void> _persistProgress(PlayerUiState snapshot) async {
    final MediaFile? file = snapshot.file;
    final PlaybackState playback = snapshot.playback;
    if (file?.id == null ||
        playback.duration <= Duration.zero ||
        !ref.mounted) {
      return;
    }
    final int durationMs = playback.duration.inMilliseconds;
    final int positionMs = playback.position.inMilliseconds.clamp(
      0,
      durationMs,
    );
    final PlaybackProgress progress = PlaybackProgress(
      mediaFileId: file!.id!,
      positionMs: positionMs,
      durationMs: durationMs,
      completed: PlaybackMath.isCompleted(positionMs, durationMs),
      updatedAt: DateTime.now(),
    );
    try {
      final SavePlaybackProgress save = ref.read(savePlaybackProgressProvider);
      await save(progress);
      if (!ref.mounted) return;
      ref.invalidate(continueWatchingProvider);
      ref.invalidate(playbackHistoryProvider);
      ref.invalidate(titleProgressProvider);
      if (SyncConfig.isConfigured) {
        await ref.read(syncEngineProvider).enqueueProgress(progress);
      }
    } catch (_) {}
  }

  Future<void> _enqueuePreferences() async {
    if (!ref.mounted || !SyncConfig.isConfigured) return;
    try {
      final PlaybackPreferences prefs = await ref
          .read(playbackPreferencesStoreProvider)
          .load();
      if (ref.mounted) {
        await ref.read(syncEngineProvider).enqueuePreferences(prefs);
      }
    } catch (_) {}
  }

  Future<void> close() {
    if (_closeFuture != null) return _closeFuture!;
    if (!_active || !ref.mounted) return Future<void>.value();
    final int session = ++_session;
    _active = false;
    _interactions = 0;
    _cancelTimers();
    final PlayerService service = _service;
    final PlayerUiState snapshot = state.copyWith(
      playback: service.currentFile?.filePath == state.file?.filePath
          ? service.currentState
          : state.playback,
    );
    final Future<void> saved = _persistProgress(snapshot);
    return _closeFuture = () async {
      await _serialize(() async {
        _cancelSubscription();
        try {
          await service.stop();
        } catch (_) {
          try {
            await service.pause();
          } catch (_) {}
        }
        if (ref.mounted && session == _session) state = const PlayerUiState();
      });
      await saved;
    }();
  }

  void showControls() {
    if (!_active || !ref.mounted) return;
    state = state.copyWith(controlsVisible: true);
    _scheduleHide();
  }

  void toggleControls() {
    if (!_active || !ref.mounted) return;
    if (state.controlsVisible &&
        state.status == PlayerStatus.ready &&
        state.playback.playing &&
        !state.playback.completed &&
        _interactions == 0) {
      _hideTimer?.cancel();
      state = state.copyWith(controlsVisible: false);
    } else {
      showControls();
    }
  }

  void beginControlsInteraction() {
    _interactions++;
    showControls();
  }

  void endControlsInteraction() {
    if (_interactions > 0) _interactions--;
    _scheduleHide();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    if (!_active ||
        !ref.mounted ||
        state.status != PlayerStatus.ready ||
        !state.playback.playing ||
        state.playback.buffering ||
        state.playback.completed ||
        _interactions > 0) {
      return;
    }
    final int session = _session;
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (_isCurrent(session)) state = state.copyWith(controlsVisible: false);
    });
  }

  Future<void> _command(
    Future<void> Function(PlayerService service) action, {
    bool preferences = false,
  }) async {
    final int session = _session;
    if (!_isCurrent(session) || state.status != PlayerStatus.ready) return;
    showControls();
    await _serialize(() async {
      if (!_isCurrent(session)) return;
      try {
        final PlayerService service = _service;
        await action(service);
        if (!_isCurrent(session)) return;
        _acceptPlayback(service.currentState);
        _scheduleHide();
        if (preferences) unawaited(_enqueuePreferences());
      } catch (_) {
        if (_isCurrent(session)) _showError();
      }
    });
  }

  Future<void> togglePlay() =>
      _command((PlayerService service) => service.togglePlay());

  Future<void> seekTo(Duration position) => _command((PlayerService service) {
    final Duration duration = service.currentState.duration;
    final Duration target = position < Duration.zero
        ? Duration.zero
        : duration > Duration.zero && position > duration
        ? duration
        : position;
    return service.seek(target);
  });

  Future<void> seekBy(Duration offset) => _command((PlayerService service) {
    final PlaybackState playback = service.currentState;
    final Duration position = playback.position + offset;
    final Duration target = position < Duration.zero
        ? Duration.zero
        : playback.duration > Duration.zero && position > playback.duration
        ? playback.duration
        : position;
    return service.seek(target);
  });

  Future<void> setRate(double rate) => _command(
    (PlayerService service) => service.setRate(rate),
    preferences: true,
  );

  Future<void> cycleRate({required bool faster}) => _command(
    (PlayerService service) => service.setRate(
      nextPlaybackRate(service.currentState.rate, faster: faster),
    ),
    preferences: true,
  );

  Future<void> setVolume(double volume) => _command(
    (PlayerService service) => service.setVolume(volume),
    preferences: true,
  );

  Future<void> adjustVolumeBy(double delta) => _command(
    (PlayerService service) => service.adjustVolumeBy(delta),
    preferences: true,
  );

  Future<void> toggleMute() => _command(
    (PlayerService service) => service.toggleMute(),
    preferences: true,
  );

  Future<bool> toggleFullscreen() async {
    final bool nowFullscreen = await DesktopWindow.toggleFullscreen();
    if (ref.mounted) showControls();
    return nowFullscreen;
  }

  Future<void> setAudioTrack(String trackId) => _command(
    (PlayerService service) => service.setAudioTrack(trackId),
    preferences: true,
  );

  Future<void> setSubtitleTrack(String trackId) => _command(
    (PlayerService service) => service.setSubtitleTrack(trackId),
    preferences: true,
  );

  Future<void> setSubtitleStyle(SubtitleStyle style) => _command(
    (PlayerService service) => service.setSubtitleStyle(style),
    preferences: true,
  );

  Future<void> setFit(VideoFit fit) => _command(
    (PlayerService service) => service.setFit(fit),
    preferences: true,
  );

  Future<void> enterPip() async {
    if (!_active || !state.pipAvailable) return;
    try {
      await Floating().enable(const ImmediatePiP());
    } catch (_) {}
  }
}

final NotifierProvider<PlayerNotifier, PlayerUiState> playerControllerProvider =
    NotifierProvider<PlayerNotifier, PlayerUiState>(PlayerNotifier.new);
