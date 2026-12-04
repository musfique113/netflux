import 'dart:async';
import 'dart:io';

import 'package:floating/floating.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/device/desktop_window.dart';
import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../profiles/presentation/providers/profile_providers.dart';
import '../../../sync/data/datasources/sync_config.dart';
import '../../../sync/presentation/providers/sync_providers.dart';
import '../../data/repositories/playback_repository_impl.dart';
import '../../data/services/media_kit_player_service.dart';
import '../../data/services/playback_preferences_store.dart';
import '../../domain/entities/continue_watching_item.dart';
import '../../domain/entities/history_item.dart';
import '../../domain/entities/playback_progress.dart';
import '../../domain/entities/playback_state.dart';
import '../../domain/entities/track_info.dart';
import '../../domain/repositories/playback_repository.dart';
import '../../domain/services/player_service.dart';
import '../../domain/usecases/get_continue_watching.dart';
import '../../domain/usecases/get_playback_history.dart';
import '../../domain/usecases/get_playback_progress.dart';
import '../../domain/usecases/save_playback_progress.dart';
import '../../domain/utils/playback_rates.dart';

final Provider<PlaybackPreferencesStore> playbackPreferencesStoreProvider =
    Provider<PlaybackPreferencesStore>((Ref ref) => PlaybackPreferencesStore());

final Provider<PlaybackRepository> playbackRepositoryProvider =
    Provider<PlaybackRepository>(
      (Ref ref) => PlaybackRepositoryImpl(
        ref.watch(libraryDatabaseProvider),
        profileId: ref.watch(activeProfileIdProvider),
      ),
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
      ref.watch(activeProfileIdProvider);
      final GetPlaybackHistory getHistory = ref.watch(
        getPlaybackHistoryProvider,
      );
      return getHistory();
    });

final FutureProvider<Map<int, PlaybackProgress>> allProgressProvider =
    FutureProvider<Map<int, PlaybackProgress>>((Ref ref) async {
      ref.watch(syncVersionProvider);
      ref.watch(activeProfileIdProvider);
      final GetAllProgress getAllProgress = ref.watch(getAllProgressProvider);
      return getAllProgress();
    });

final FutureProvider<Map<int, PlaybackProgress>> titleProgressProvider =
    FutureProvider<Map<int, PlaybackProgress>>((Ref ref) async {
      ref.watch(syncVersionProvider);
      ref.watch(activeProfileIdProvider);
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
      ref.watch(activeProfileIdProvider);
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

Future<void> markFileWatchedState(
  WidgetRef ref, {
  required MediaFile file,
  required bool watched,
}) async {
  final int? fileId = file.id;
  if (fileId == null) return;
  final int profileId = ref.read(activeProfileIdProvider);
  final PlaybackRepository repo = ref.read(playbackRepositoryProvider);
  final PlaybackProgress? existing = await repo.progressFor(fileId);
  if (watched) {
    final int durationMs = existing?.durationMs ?? file.durationMs ?? 1000;
    final PlaybackProgress progress = PlaybackProgress(
      profileId: profileId,
      mediaFileId: fileId,
      positionMs: durationMs,
      durationMs: durationMs,
      completed: true,
      updatedAt: DateTime.now(),
    );
    await repo.saveProgress(progress);
    if (SyncConfig.isConfigured) {
      await ref.read(syncEngineProvider).enqueueProgress(progress);
    }
  } else {
    await repo.clearProgress(fileId);
    if (SyncConfig.isConfigured) {
      await ref.read(syncEngineProvider).enqueueProgressDelete(fileId);
    }
  }
  ref.invalidate(allProgressProvider);
  ref.invalidate(titleProgressProvider);
  ref.invalidate(continueWatchingProvider);
  ref.invalidate(playbackHistoryProvider);
}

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
    this.errorMessage,
    this.screenLocked = false,
    this.brightness = 1.0,
    this.abLoopStart,
    this.abLoopEnd,
    this.sleepTimerRemaining,
    this.sleepAtEndOfVideo = false,
    this.showRemainingTime = false,
    this.bookmarks = const <Duration>[],
  });

  final MediaFile? file;
  final MediaTitle? title;
  final PlaybackState playback;
  final bool controlsVisible;
  final Duration? resumedFrom;
  final PlayerStatus status;
  final bool pipAvailable;
  final String? errorMessage;
  final bool screenLocked;
  final double brightness;
  final Duration? abLoopStart;
  final Duration? abLoopEnd;
  final Duration? sleepTimerRemaining;
  final bool sleepAtEndOfVideo;
  final bool showRemainingTime;
  final List<Duration> bookmarks;

  bool get hasAbLoop => abLoopStart != null && abLoopEnd != null;

  bool get hasSleepTimer =>
      sleepAtEndOfVideo ||
      (sleepTimerRemaining ?? Duration.zero) > Duration.zero;

  PlayerUiState copyWith({
    MediaFile? file,
    MediaTitle? title,
    PlaybackState? playback,
    bool? controlsVisible,
    Duration? resumedFrom,
    PlayerStatus? status,
    bool? pipAvailable,
    String? errorMessage,
    bool? screenLocked,
    double? brightness,
    Duration? abLoopStart,
    Duration? abLoopEnd,
    Duration? sleepTimerRemaining,
    bool? sleepAtEndOfVideo,
    bool? showRemainingTime,
    List<Duration>? bookmarks,
    bool clearResumed = false,
    bool clearError = false,
    bool clearAbLoopStart = false,
    bool clearAbLoopEnd = false,
    bool clearSleepTimer = false,
  }) {
    return PlayerUiState(
      file: file ?? this.file,
      title: title ?? this.title,
      playback: playback ?? this.playback,
      controlsVisible: controlsVisible ?? this.controlsVisible,
      resumedFrom: clearResumed ? null : (resumedFrom ?? this.resumedFrom),
      status: status ?? this.status,
      pipAvailable: pipAvailable ?? this.pipAvailable,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      screenLocked: screenLocked ?? this.screenLocked,
      brightness: brightness ?? this.brightness,
      abLoopStart: clearAbLoopStart ? null : (abLoopStart ?? this.abLoopStart),
      abLoopEnd: clearAbLoopEnd ? null : (abLoopEnd ?? this.abLoopEnd),
      sleepTimerRemaining: clearSleepTimer
          ? null
          : (sleepTimerRemaining ?? this.sleepTimerRemaining),
      sleepAtEndOfVideo: clearSleepTimer
          ? false
          : (sleepAtEndOfVideo ?? this.sleepAtEndOfVideo),
      showRemainingTime: showRemainingTime ?? this.showRemainingTime,
      bookmarks: bookmarks ?? this.bookmarks,
    );
  }
}

class PlayerNotifier extends Notifier<PlayerUiState> {
  Timer? _saveTimer;
  Timer? _hideTimer;
  Timer? _resumeChipTimer;
  Timer? _sleepTimer;
  DateTime? _lastAbSeekAt;
  StreamSubscription<PlaybackState>? _stateSubscription;
  Future<void> _commands = Future<void>.value();
  Future<void>? _closeFuture;
  int _session = 0;
  int _interactions = 0;
  bool _active = false;
  int _sessionWatchedMs = 0;
  Duration? _lastObservedPosition;
  bool _resumedSession = false;
  bool _wasCompleted = false;
  int? _lastSavedPositionMs;
  bool? _lastSavedCompleted;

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
    _sleepTimer?.cancel();
  }

  Future<void> _serialize(Future<void> Function() action) {
    final Future<void> next = _commands.then((_) => action());
    _commands = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }

  Future<void> open(MediaFile file, MediaTitle? title) async {
    if (_active) unawaited(_saveCurrentProgress(force: true));
    final int session = ++_session;
    _active = true;
    _closeFuture = null;
    _interactions = 0;
    _sessionWatchedMs = 0;
    _lastObservedPosition = null;
    _resumedSession = false;
    _wasCompleted = false;
    _lastSavedPositionMs = null;
    _lastSavedCompleted = null;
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
        if (saved != null) {
          _wasCompleted = saved.completed;
          if (saved.resumable) {
            startAt = Duration(milliseconds: saved.positionMs);
            _resumedSession = true;
          }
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
          onError: (Object error) {
            if (_isCurrent(session)) _showError(_errorMessageFor(error));
          },
        );
        await service.open(file, startAt: startAt);
        if (!_isCurrent(session)) return;
        state = state.copyWith(
          status: PlayerStatus.ready,
          resumedFrom: startAt > Duration.zero ? startAt : null,
          clearError: true,
        );
        _acceptPlayback(service.currentState);
        if (startAt > Duration.zero) {
          _resumeChipTimer = Timer(const Duration(seconds: 4), () {
            if (_isCurrent(session)) state = state.copyWith(clearResumed: true);
          });
        }
        _saveTimer = Timer.periodic(const Duration(seconds: 5), (_) {
          if (_isCurrent(session)) {
            unawaited(_saveCurrentProgress(force: false));
          }
        });
        _scheduleHide();
      } catch (error) {
        if (_isCurrent(session)) _showError(_errorMessageFor(error));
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

  String _errorMessageFor(Object error) {
    if (error is FileSystemException) {
      return 'File is missing or inaccessible. Check folder permissions or rescan.';
    }
    return 'Could not play this file. Format may be unsupported or the file is unavailable.';
  }

  void _showError([String? message]) {
    _hideTimer?.cancel();
    state = state.copyWith(
      status: PlayerStatus.error,
      controlsVisible: true,
      errorMessage: message ?? 'Could not play this file.',
    );
  }

  void _acceptPlayback(PlaybackState next) {
    final PlaybackState previous = state.playback;
    if (next.playing && !next.buffering) {
      if (_lastObservedPosition != null) {
        final int delta =
            next.position.inMilliseconds -
            _lastObservedPosition!.inMilliseconds;
        if (delta > 0 && delta <= 4000) {
          _sessionWatchedMs += delta;
        }
      }
      _lastObservedPosition = next.position;
    } else {
      _lastObservedPosition = next.position;
    }
    final bool changed =
        previous.playing != next.playing ||
        previous.buffering != next.buffering ||
        previous.completed != next.completed;
    final bool keepVisible = !next.playing || next.completed;
    state = state.copyWith(
      playback: next,
      controlsVisible: keepVisible ? true : null,
    );
    if (previous.playing && !next.playing) {
      unawaited(_saveCurrentProgress(force: true));
    }
    if (!previous.completed && next.completed) {
      unawaited(_saveCurrentProgress(force: true));
      if (state.sleepAtEndOfVideo) {
        state = state.copyWith(clearSleepTimer: true, controlsVisible: true);
        unawaited(_service.pause());
      }
    }
    final Duration? a = state.abLoopStart;
    final Duration? b = state.abLoopEnd;
    if (a != null && b != null && next.playing && next.position >= b) {
      final DateTime now = DateTime.now();
      if (_lastAbSeekAt == null ||
          now.difference(_lastAbSeekAt!) > const Duration(milliseconds: 500)) {
        _lastAbSeekAt = now;
        unawaited(seekTo(a));
      }
    }
    if (changed) _scheduleHide();
  }

  Future<void> flushProgress() => _saveCurrentProgress(force: true);

  Future<void> _saveCurrentProgress({required bool force}) =>
      _persistProgress(state, force: force);

  Future<void> _persistProgress(
    PlayerUiState snapshot, {
    bool force = false,
  }) async {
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
    final bool completed =
        _wasCompleted ||
        PlaybackMath.canAutoComplete(
          positionMs: positionMs,
          durationMs: durationMs,
          sessionWatchedMs: _sessionWatchedMs,
          resumed: _resumedSession,
        );
    if (!force &&
        _lastSavedPositionMs == positionMs &&
        _lastSavedCompleted == completed) {
      return;
    }
    final int profileId = ref.read(activeProfileIdProvider);
    final PlaybackProgress progress = PlaybackProgress(
      profileId: profileId,
      mediaFileId: file!.id!,
      positionMs: positionMs,
      durationMs: durationMs,
      completed: completed,
      updatedAt: DateTime.now(),
    );
    try {
      final SavePlaybackProgress save = ref.read(savePlaybackProgressProvider);
      await save(progress);
      _lastSavedPositionMs = positionMs;
      _lastSavedCompleted = completed;
      if (completed) {
        _wasCompleted = true;
      }
      if (!ref.mounted) return;
      ref.invalidate(continueWatchingProvider);
      ref.invalidate(playbackHistoryProvider);
      ref.invalidate(titleProgressProvider);
      ref.invalidate(allProgressProvider);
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
    final Future<void> saved = _persistProgress(snapshot, force: true);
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
      } catch (error) {
        if (_isCurrent(session)) _showError(_errorMessageFor(error));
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
    _lastObservedPosition = target;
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
    _lastObservedPosition = target;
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

  Future<void> setAudioDelay(int delayMs) =>
      _command((PlayerService service) => service.setAudioDelay(delayMs));

  Future<void> setSubtitleDelay(int delayMs) =>
      _command((PlayerService service) => service.setSubtitleDelay(delayMs));

  Future<void> toggleLoopOne() => _command(
    (PlayerService service) => service.setLoopOne(!state.playback.loopOne),
  );

  Future<void> setEqualizerPreset(EqualizerPreset preset) =>
      _command((PlayerService service) => service.setEqualizerPreset(preset));

  Future<void> loadExternalSubtitle(String path) =>
      _command((PlayerService service) => service.loadExternalSubtitle(path));

  void toggleScreenLock() {
    if (!_active || !ref.mounted) return;
    final bool next = !state.screenLocked;
    if (next) {
      _hideTimer?.cancel();
      state = state.copyWith(screenLocked: true, controlsVisible: false);
    } else {
      state = state.copyWith(screenLocked: false, controlsVisible: true);
      _scheduleHide();
    }
  }

  void setBrightness(double brightness) {
    if (!_active || !ref.mounted) return;
    state = state.copyWith(brightness: brightness.clamp(0.25, 1.0).toDouble());
  }

  void adjustBrightnessBy(double delta) =>
      setBrightness(state.brightness + delta);

  void toggleRemainingTime() {
    if (!_active || !ref.mounted) return;
    state = state.copyWith(showRemainingTime: !state.showRemainingTime);
  }

  void setAbLoopPoint() {
    if (!_active || !ref.mounted) return;
    final Duration now = state.playback.position;
    if (state.abLoopStart == null) {
      state = state.copyWith(abLoopStart: now, clearAbLoopEnd: true);
    } else if (state.abLoopEnd == null) {
      final Duration start = state.abLoopStart!;
      if (now <= start + const Duration(seconds: 1)) {
        state = state.copyWith(
          abLoopStart: now,
          abLoopEnd: start + const Duration(seconds: 2),
        );
      } else {
        state = state.copyWith(abLoopEnd: now);
      }
    } else {
      clearAbLoop();
    }
  }

  void clearAbLoop() {
    if (!ref.mounted) return;
    state = state.copyWith(clearAbLoopStart: true, clearAbLoopEnd: true);
  }

  void setSleepTimer(Duration? duration, {bool atEnd = false}) {
    _sleepTimer?.cancel();
    if (!ref.mounted) return;
    if (!atEnd && (duration == null || duration <= Duration.zero)) {
      state = state.copyWith(clearSleepTimer: true);
      return;
    }
    if (atEnd) {
      state = state.copyWith(clearSleepTimer: true, sleepAtEndOfVideo: true);
      return;
    }
    state = state.copyWith(
      sleepTimerRemaining: duration,
      sleepAtEndOfVideo: false,
    );
    final int session = _session;
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!_isCurrent(session)) {
        timer.cancel();
        return;
      }
      final Duration remaining = state.sleepTimerRemaining ?? Duration.zero;
      if (remaining <= const Duration(seconds: 1)) {
        timer.cancel();
        state = state.copyWith(clearSleepTimer: true, controlsVisible: true);
        unawaited(_service.pause());
      } else {
        state = state.copyWith(
          sleepTimerRemaining: remaining - const Duration(seconds: 1),
        );
      }
    });
  }

  void addBookmark() {
    if (!_active || !ref.mounted) return;
    final Duration current = state.playback.position;
    final bool exists = state.bookmarks.any(
      (Duration b) => (b - current).abs() < const Duration(seconds: 2),
    );
    if (exists) return;
    final List<Duration> updated = List<Duration>.from(state.bookmarks)
      ..add(current)
      ..sort();
    state = state.copyWith(bookmarks: updated);
  }

  void removeBookmark(Duration bookmark) {
    if (!ref.mounted) return;
    state = state.copyWith(
      bookmarks: state.bookmarks
          .where((Duration b) => b != bookmark)
          .toList(growable: false),
    );
  }

  Future<void> enterPip() async {
    if (!_active || !state.pipAvailable) return;
    try {
      await Floating().enable(const ImmediatePiP());
    } catch (_) {}
  }
}

final NotifierProvider<PlayerNotifier, PlayerUiState> playerControllerProvider =
    NotifierProvider<PlayerNotifier, PlayerUiState>(PlayerNotifier.new);
