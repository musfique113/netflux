import 'dart:async';
import 'dart:io';

import 'package:floating/floating.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../sync/presentation/providers/sync_providers.dart';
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

  @override
  PlayerUiState build() {
    ref.onDispose(() {
      _saveTimer?.cancel();
      _hideTimer?.cancel();
      _resumeChipTimer?.cancel();
      unawaited(_stateSubscription?.cancel());
    });
    return const PlayerUiState();
  }

  PlayerService get _service => ref.read(playerServiceProvider);

  Future<void> open(MediaFile file, MediaTitle? title) async {
    state = state.copyWith(
      file: file,
      title: title,
      status: PlayerStatus.loading,
      controlsVisible: true,
    );
    final PlaybackProgress? saved = await ref.read(getPlaybackProgressProvider)(
      file.id ?? -1,
    );
    final Duration startAt = saved != null && saved.resumable && file.id != null
        ? Duration(milliseconds: saved.positionMs)
        : Duration.zero;
    _stateSubscription = _service.stateStream.listen((PlaybackState next) {
      state = state.copyWith(playback: next);
    });
    try {
      await _service.open(file, startAt: startAt);
    } catch (_) {
      state = state.copyWith(status: PlayerStatus.error);
      return;
    }
    state = state.copyWith(
      status: PlayerStatus.ready,
      resumedFrom: startAt > Duration.zero ? startAt : null,
    );
    if (Platform.isAndroid) {
      try {
        final bool available = await Floating().isPipAvailable;
        state = state.copyWith(pipAvailable: available);
      } catch (_) {
        state = state.copyWith(pipAvailable: false);
      }
    }
    if (startAt > Duration.zero) {
      _resumeChipTimer?.cancel();
      _resumeChipTimer = Timer(const Duration(seconds: 4), () {
        state = state.copyWith(clearResumed: true);
      });
    }
    _saveTimer?.cancel();
    _saveTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      unawaited(_saveCurrentProgress());
    });
    _scheduleHide();
  }

  Future<void> _saveCurrentProgress() async {
    final MediaFile? file = state.file;
    final PlaybackState playback = state.playback;
    if (file?.id == null) {
      return;
    }
    if (playback.duration <= Duration.zero) {
      return;
    }
    final int positionMs = playback.position.inMilliseconds;
    final int durationMs = playback.duration.inMilliseconds;
    final PlaybackProgress progress = PlaybackProgress(
      mediaFileId: file!.id!,
      positionMs: positionMs,
      durationMs: durationMs,
      completed: PlaybackMath.isCompleted(positionMs, durationMs),
      updatedAt: DateTime.now(),
    );
    await ref.read(savePlaybackProgressProvider)(progress);
    unawaited(ref.read(syncEngineProvider).enqueueProgress(progress));
    ref.invalidate(continueWatchingProvider);
  }

  Future<void> _enqueuePreferences() async {
    final PlaybackPreferences prefs = await ref
        .read(playbackPreferencesStoreProvider)
        .load();
    unawaited(ref.read(syncEngineProvider).enqueuePreferences(prefs));
  }

  Future<void> close() async {
    _saveTimer?.cancel();
    _hideTimer?.cancel();
    _resumeChipTimer?.cancel();
    await _saveCurrentProgress();
    await _stateSubscription?.cancel();
    _stateSubscription = null;
    await _service.stop();
    state = const PlayerUiState();
  }

  void showControls() {
    state = state.copyWith(controlsVisible: true);
    _scheduleHide();
  }

  void toggleControls() {
    if (state.controlsVisible) {
      _hideTimer?.cancel();
      state = state.copyWith(controlsVisible: false);
    } else {
      showControls();
    }
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      state = state.copyWith(controlsVisible: false);
    });
  }

  Future<void> togglePlay() async {
    await _service.togglePlay();
    showControls();
  }

  Future<void> seekTo(Duration position) async {
    await _service.seek(position);
    showControls();
  }

  Future<void> seekBy(Duration offset) async {
    await _service.seekBy(offset);
    showControls();
  }

  Future<void> setRate(double rate) async {
    await _service.setRate(rate);
    unawaited(_enqueuePreferences());
  }

  Future<void> cycleRate({required bool faster}) async {
    final double next = nextPlaybackRate(state.playback.rate, faster: faster);
    await setRate(next);
  }

  Future<void> setVolume(double volume) async {
    await _service.setVolume(volume);
    unawaited(_enqueuePreferences());
  }

  Future<void> adjustVolumeBy(double delta) async {
    await _service.adjustVolumeBy(delta);
    showControls();
    unawaited(_enqueuePreferences());
  }

  Future<void> toggleMute() async {
    await _service.toggleMute();
    showControls();
    unawaited(_enqueuePreferences());
  }

  Future<bool> toggleFullscreen() async {
    final bool nowFullscreen = await DesktopWindow.toggleFullscreen();
    showControls();
    return nowFullscreen;
  }

  Future<void> setAudioTrack(String trackId) async {
    await _service.setAudioTrack(trackId);
    unawaited(_enqueuePreferences());
  }

  Future<void> setSubtitleTrack(String trackId) async {
    await _service.setSubtitleTrack(trackId);
    unawaited(_enqueuePreferences());
  }

  Future<void> setSubtitleStyle(SubtitleStyle style) async {
    await _service.setSubtitleStyle(style);
    unawaited(_enqueuePreferences());
  }

  Future<void> setFit(VideoFit fit) async {
    await _service.setFit(fit);
    unawaited(_enqueuePreferences());
  }

  Future<void> enterPip() async {
    if (!state.pipAvailable) {
      return;
    }
    try {
      await Floating().enable(const ImmediatePiP());
    } catch (_) {
      return;
    }
  }
}

final NotifierProvider<PlayerNotifier, PlayerUiState> playerControllerProvider =
    NotifierProvider<PlayerNotifier, PlayerUiState>(PlayerNotifier.new);
