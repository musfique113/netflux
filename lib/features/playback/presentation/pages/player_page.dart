import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/device/desktop_window.dart';
import '../../../../core/device/tv_detection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/duration_format.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../data/services/scrub_thumbnail_controller.dart';
import '../../domain/entities/playback_state.dart';
import '../../domain/entities/track_info.dart';
import '../../domain/utils/playback_rates.dart';
import '../providers/player_providers.dart';
import '../widgets/keyboard_shortcuts.dart';
import '../widgets/tv_player_keys.dart';
import '../widgets/vlc_player_sheets.dart';

BoxFit _boxFitFor(VideoFit fit) {
  switch (fit) {
    case VideoFit.contain:
      return BoxFit.contain;
    case VideoFit.cover:
      return BoxFit.cover;
    case VideoFit.fill:
    case VideoFit.ratio16x9:
    case VideoFit.ratio4x3:
    case VideoFit.ratio21x9:
      return BoxFit.fill;
  }
}

VideoFit _nextFit(VideoFit fit) {
  final List<VideoFit> values = VideoFit.values;
  final int nextIndex = (values.indexOf(fit) + 1) % values.length;
  return values[nextIndex];
}

class PlayerPage extends ConsumerStatefulWidget {
  const PlayerPage({required this.file, this.title, super.key});

  final MediaFile file;
  final MediaTitle? title;

  @override
  ConsumerState<PlayerPage> createState() => _PlayerPageState();
}

enum _DragMode { none, brightness, volume, seek }

class _PlayerPageState extends ConsumerState<PlayerPage> {
  final FocusNode _rootFocusNode = FocusNode();
  final FocusNode _desktopFocusNode = FocusNode();
  final FocusNode _playFocusNode = FocusNode();
  final FocusNode _speedFocusNode = FocusNode();
  final FocusNode _audioFocusNode = FocusNode();
  final FocusNode _subtitleFocusNode = FocusNode();
  final FocusNode _fitFocusNode = FocusNode();
  final FocusNode _pipFocusNode = FocusNode();
  final FocusNode _toolsFocusNode = FocusNode();

  bool _playFocusedOnce = false;
  bool _leaving = false;
  bool _tvDrawerOpen = false;
  bool _showUnlockPill = false;
  bool _landscapeLocked = true;

  // VLC gesture HUD state
  _DragMode _dragMode = _DragMode.none;
  double? _longPressSavedRate;
  Duration? _gestureSeekTarget;
  Duration _gestureSeekDelta = Duration.zero;
  IconData? _hudIcon;
  String? _hudLabel;
  double? _hudProgress;
  bool _hudBoost = false;
  Timer? _hudTimer;
  Timer? _unlockTimer;

  late final PlayerNotifier _notifier;
  late final AppLifecycleListener _lifecycleListener;
  final ScrubThumbnailController _scrubThumbs = ScrubThumbnailController();

  void _enterImmersiveFullscreen() {
    unawaited(
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky)
          .catchError((Object _) {}),
    );
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      unawaited(
        SystemChrome.setPreferredOrientations(
          _landscapeLocked
              ? const <DeviceOrientation>[
                  DeviceOrientation.landscapeLeft,
                  DeviceOrientation.landscapeRight,
                ]
              : const <DeviceOrientation>[DeviceOrientation.portraitUp],
        ).catchError((Object _) {}),
      );
    }
  }

  void _exitImmersiveFullscreen() {
    unawaited(
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)
          .catchError((Object _) {}),
    );
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      unawaited(
        SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
          DeviceOrientation.portraitUp,
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]).catchError((Object _) {}),
      );
    }
  }

  void _toggleOrientationOrFullscreen() {
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      setState(() => _landscapeLocked = !_landscapeLocked);
      _enterImmersiveFullscreen();
      _notifier.showControls();
    } else {
      unawaited(_notifier.toggleFullscreen());
    }
  }

  @override
  void initState() {
    super.initState();
    _enterImmersiveFullscreen();
    _notifier = ref.read(playerControllerProvider.notifier);
    _lifecycleListener = AppLifecycleListener(
      onResume: _enterImmersiveFullscreen,
      onPause: () => unawaited(_notifier.flushProgress()),
      onInactive: () => unawaited(_notifier.flushProgress()),
      onHide: () => unawaited(_notifier.flushProgress()),
      onDetach: () => unawaited(_notifier.flushProgress()),
    );
    Future<void>.microtask(() async {
      if (mounted) await _notifier.open(widget.file, widget.title);
    });
  }

  @override
  void dispose() {
    _hudTimer?.cancel();
    _unlockTimer?.cancel();
    _lifecycleListener.dispose();
    _exitImmersiveFullscreen();
    unawaited(_scrubThumbs.dispose());
    unawaited(_notifier.close());
    _rootFocusNode.dispose();
    _desktopFocusNode.dispose();
    _playFocusNode.dispose();
    _speedFocusNode.dispose();
    _audioFocusNode.dispose();
    _subtitleFocusNode.dispose();
    _fitFocusNode.dispose();
    _pipFocusNode.dispose();
    _toolsFocusNode.dispose();
    super.dispose();
  }

  Future<void> _leavePlayer() async {
    if (_leaving) return;
    _leaving = true;
    _exitImmersiveFullscreen();
    await _notifier.close();
    if (mounted) Navigator.of(context).pop();
  }

  bool _isFocusInMenu() {
    if (_tvDrawerOpen) return true;
    final FocusNode? primary = FocusManager.instance.primaryFocus;
    if (primary == null) {
      return false;
    }
    return primary == _speedFocusNode ||
        primary == _audioFocusNode ||
        primary == _subtitleFocusNode ||
        primary == _fitFocusNode ||
        primary == _pipFocusNode ||
        primary == _toolsFocusNode;
  }

  void _handleTvAction(TvPlayerKeyAction action, bool isTv) {
    if (!isTv) return;
    if (_tvDrawerOpen) return;
    final PlayerNotifier notifier = ref.read(playerControllerProvider.notifier);
    final bool inMenu = _isFocusInMenu();
    switch (action) {
      case TvPlayerKeyAction.seekBack:
        if (!inMenu) {
          unawaited(notifier.seekBy(const Duration(seconds: -10)));
        }
      case TvPlayerKeyAction.seekForward:
        if (!inMenu) {
          unawaited(notifier.seekBy(const Duration(seconds: 10)));
        }
      case TvPlayerKeyAction.togglePlay:
        if (!inMenu) {
          unawaited(notifier.togglePlay());
        }
      case TvPlayerKeyAction.showControls:
        if (inMenu) {
          _rootFocusNode.requestFocus();
        } else {
          notifier.showControls();
        }
      case TvPlayerKeyAction.none:
        break;
    }
  }

  Future<void> _handlePlayerShortcut(PlayerShortcutAction action) async {
    final PlayerNotifier notifier = ref.read(playerControllerProvider.notifier);
    switch (action) {
      case PlayerShortcutAction.togglePlay:
        unawaited(notifier.togglePlay());
      case PlayerShortcutAction.seekBack10:
        unawaited(notifier.seekBy(const Duration(seconds: -10)));
      case PlayerShortcutAction.seekForward10:
        unawaited(notifier.seekBy(const Duration(seconds: 10)));
      case PlayerShortcutAction.seekBack5:
        unawaited(notifier.seekBy(const Duration(seconds: -5)));
      case PlayerShortcutAction.seekForward5:
        unawaited(notifier.seekBy(const Duration(seconds: 5)));
      case PlayerShortcutAction.volumeUp:
        unawaited(notifier.adjustVolumeBy(0.1));
      case PlayerShortcutAction.volumeDown:
        unawaited(notifier.adjustVolumeBy(-0.1));
      case PlayerShortcutAction.toggleMute:
        unawaited(notifier.toggleMute());
      case PlayerShortcutAction.toggleFullscreen:
        unawaited(notifier.toggleFullscreen());
      case PlayerShortcutAction.speedUp:
        unawaited(notifier.cycleRate(faster: true));
      case PlayerShortcutAction.speedDown:
        unawaited(notifier.cycleRate(faster: false));
      case PlayerShortcutAction.closeOrExitFullscreen:
        if (_tvDrawerOpen) {
          setState(() => _tvDrawerOpen = false);
          return;
        }
        if (await DesktopWindow.isFullscreen()) {
          await DesktopWindow.exitFullscreen();
        } else if (mounted) {
          await _leavePlayer();
        }
      case PlayerShortcutAction.none:
        break;
    }
  }

  void _showHud({
    required IconData icon,
    required String label,
    double? progress,
    bool boost = false,
    Duration autoHide = const Duration(milliseconds: 900),
  }) {
    _hudTimer?.cancel();
    setState(() {
      _hudIcon = icon;
      _hudLabel = label;
      _hudProgress = progress;
      _hudBoost = boost;
    });
    _hudTimer = Timer(autoHide, () {
      if (!mounted) return;
      setState(() {
        _hudIcon = null;
        _hudLabel = null;
        _hudProgress = null;
        _hudBoost = false;
      });
    });
  }

  void _revealUnlockPill() {
    _unlockTimer?.cancel();
    setState(() => _showUnlockPill = true);
    _unlockTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showUnlockPill = false);
    });
  }

  Future<void> _switchEpisode(MediaFile episodeFile) async {
    unawaited(_scrubThumbs.reset());
    await _notifier.open(episodeFile, widget.title);
  }

  List<MediaFile> _sortedEpisodes(PlayerUiState uiState) {
    final int? dbId = uiState.title?.dbId;
    if (dbId == null) return const <MediaFile>[];
    final List<MediaFile> raw =
        ref.watch(filesForTitleProvider(dbId)).value ?? const <MediaFile>[];
    final List<MediaFile> available = raw
        .where((MediaFile f) => f.isAvailable)
        .toList();
    available.sort((MediaFile a, MediaFile b) {
      final int s = (a.season ?? 1).compareTo(b.season ?? 1);
      if (s != 0) return s;
      final int e = (a.episode ?? 9999).compareTo(b.episode ?? 9999);
      if (e != 0) return e;
      return a.displayName.compareTo(b.displayName);
    });
    return available;
  }

  PlayerUiState get _currentUi => ref.read(playerControllerProvider);

  void _onDoubleTapZone(TapDownDetails details, double width, PlaybackState p) {
    if (_currentUi.screenLocked || _currentUi.status != PlayerStatus.ready) {
      return;
    }
    final bool isLeft = details.localPosition.dx < width * 0.45;
    final Duration offset = Duration(seconds: isLeft ? -10 : 10);
    unawaited(_notifier.seekBy(offset));
    _showHud(
      icon: isLeft ? Icons.replay_10 : Icons.forward_10,
      label: isLeft ? '-10s' : '+10s',
    );
  }

  void _onVerticalDragStart(DragStartDetails details, double width) {
    if (_currentUi.screenLocked || _currentUi.status != PlayerStatus.ready) {
      _dragMode = _DragMode.none;
      return;
    }
    _dragMode = details.localPosition.dx < width * 0.5
        ? _DragMode.brightness
        : _DragMode.volume;
  }

  void _onVerticalDragUpdate(DragUpdateDetails details, double height) {
    if (_dragMode == _DragMode.none || height <= 0) return;
    final double delta = -(details.primaryDelta ?? 0) / (height * 0.55);
    if (_dragMode == _DragMode.brightness) {
      _notifier.adjustBrightnessBy(delta);
      final double b = _currentUi.brightness;
      _showHud(
        icon: b > 0.6 ? Icons.brightness_high : Icons.brightness_medium,
        label: 'Brightness ${(b * 100).round()}%',
        progress: b,
      );
    } else if (_dragMode == _DragMode.volume) {
      final double nextVol = (_currentUi.playback.volume + delta * 1.3)
          .clamp(0.0, 1.5)
          .toDouble();
      unawaited(_notifier.setVolume(nextVol));
      _showHud(
        icon: nextVol <= 0.01 ? Icons.volume_off : Icons.volume_up,
        label: 'Volume ${(nextVol * 100).round()}%',
        progress: (nextVol / 1.5).clamp(0.0, 1.0),
        boost: nextVol > 1.0,
      );
    }
  }

  void _onHorizontalDragStart(
    DragStartDetails details,
    PlaybackState playback,
  ) {
    if (_currentUi.screenLocked ||
        _currentUi.status != PlayerStatus.ready ||
        playback.duration <= Duration.zero) {
      _dragMode = _DragMode.none;
      return;
    }
    _dragMode = _DragMode.seek;
    _gestureSeekDelta = Duration.zero;
    _gestureSeekTarget = playback.position;
  }

  void _onHorizontalDragUpdate(
    DragUpdateDetails details,
    double width,
    PlaybackState playback,
  ) {
    if (_dragMode != _DragMode.seek || width <= 0) return;
    final double deltaSec =
        ((details.primaryDelta ?? 0) / width) * 120.0; // full swipe = +/-120s
    _gestureSeekDelta += Duration(milliseconds: (deltaSec * 1000).round());
    final Duration raw = playback.position + _gestureSeekDelta;
    final Duration clamped = raw < Duration.zero
        ? Duration.zero
        : (raw > playback.duration ? playback.duration : raw);
    _gestureSeekTarget = clamped;
    final int secs = _gestureSeekDelta.inSeconds;
    final String sign = secs >= 0 ? '+' : '';
    _showHud(
      icon: secs >= 0 ? Icons.fast_forward : Icons.fast_rewind,
      label: '$sign${secs}s · ${formatDuration(clamped)}',
      progress: playback.duration.inMilliseconds > 0
          ? clamped.inMilliseconds / playback.duration.inMilliseconds
          : 0,
      autoHide: const Duration(seconds: 2),
    );
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (_dragMode == _DragMode.seek && _gestureSeekTarget != null) {
      unawaited(_notifier.seekTo(_gestureSeekTarget!));
    }
    _dragMode = _DragMode.none;
    _gestureSeekTarget = null;
    _gestureSeekDelta = Duration.zero;
  }

  void _onLongPressStart(PlaybackState playback) {
    if (_currentUi.screenLocked || _currentUi.status != PlayerStatus.ready) {
      return;
    }
    _longPressSavedRate = playback.rate;
    unawaited(_notifier.setRate(2.0));
    _showHud(
      icon: Icons.fast_forward,
      label: '2.0x Speed',
      autoHide: const Duration(seconds: 10),
    );
  }

  void _onLongPressEnd() {
    if (_longPressSavedRate != null) {
      unawaited(_notifier.setRate(_longPressSavedRate!));
      _longPressSavedRate = null;
      _hudTimer?.cancel();
      if (mounted) {
        setState(() {
          _hudIcon = null;
          _hudLabel = null;
          _hudProgress = null;
          _hudBoost = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final PlayerUiState uiState = ref.watch(playerControllerProvider);
    final PlayerNotifier notifier = ref.read(playerControllerProvider.notifier);
    final PlaybackState playback = uiState.playback;
    final VideoController controller = ref
        .watch(playerServiceProvider)
        .videoController;
    final SubtitleStyle style = playback.subtitleStyle;
    final bool isTv = ref.watch(tvModeProvider).value ?? false;

    final List<MediaFile> episodes = _sortedEpisodes(uiState);
    final int currentEpIdx = episodes.indexWhere(
      (MediaFile f) => f.filePath == uiState.file?.filePath,
    );
    final MediaFile? prevEpisode = currentEpIdx > 0
        ? episodes[currentEpIdx - 1]
        : null;
    final MediaFile? nextEpisode =
        (currentEpIdx >= 0 && currentEpIdx + 1 < episodes.length)
        ? episodes[currentEpIdx + 1]
        : null;
    final bool showUpNext =
        nextEpisode != null &&
        !playback.loopOne &&
        uiState.status == PlayerStatus.ready &&
        playback.duration > const Duration(seconds: 30) &&
        (playback.completed ||
            (playback.duration - playback.position) <=
                const Duration(seconds: 15));

    ref.listen<bool>(
      playerControllerProvider.select((PlayerUiState s) => s.controlsVisible),
      (bool? previous, bool next) {
        if (!mounted || !isTv) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (next) {
            _playFocusNode.requestFocus();
          } else if (!_tvDrawerOpen) {
            _rootFocusNode.requestFocus();
          }
        });
      },
    );
    if (isTv && uiState.controlsVisible && !_playFocusedOnce) {
      _playFocusedOnce = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _playFocusNode.requestFocus();
      });
    }

    final Widget videoWidget = Video(
      controller: controller,
      fit: _boxFitFor(playback.fit),
      fill: Colors.black,
      controls: null,
      pauseUponEnteringBackgroundMode: false,
      subtitleViewConfiguration: SubtitleViewConfiguration(
        style: TextStyle(
          height: 1.4,
          fontSize: style.fontSize,
          color: Color(style.color),
          backgroundColor: Color(style.backgroundColor),
        ),
        padding: EdgeInsets.fromLTRB(16, 0, 16, style.bottomPadding),
      ),
    );
    final double? forcedRatio = playback.fit.forcedAspectRatio;
    final Widget fittedVideo = forcedRatio == null
        ? videoWidget
        : Center(
            child: AspectRatio(aspectRatio: forcedRatio, child: videoWidget),
          );

    TapDownDetails? lastDoubleTapDown;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          if (_tvDrawerOpen) {
            setState(() => _tvDrawerOpen = false);
          } else {
            unawaited(_leavePlayer());
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBody: true,
        extendBodyBehindAppBar: true,
        resizeToAvoidBottomInset: false,
        body: PlayerShortcuts(
          focusNode: _desktopFocusNode,
          autofocus: !isTv,
          enabled: !isTv,
          onAction: _handlePlayerShortcut,
          child: TvPlayerKeyHandler(
            focusNode: _rootFocusNode,
            autofocus: isTv,
            enabled: isTv,
            shouldHandle: (_) => !_isFocusInMenu(),
            onAction: (TvPlayerKeyAction action) =>
                _handleTvAction(action, isTv),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints box) {
                return Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    // Video + VLC gesture layer
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (uiState.screenLocked) {
                          _revealUnlockPill();
                        } else {
                          notifier.toggleControls();
                        }
                      },
                      onDoubleTapDown: (TapDownDetails d) =>
                          lastDoubleTapDown = d,
                      onDoubleTap: isTv || lastDoubleTapDown == null
                          ? null
                          : () => _onDoubleTapZone(
                              lastDoubleTapDown!,
                              box.maxWidth,
                              playback,
                            ),
                      onVerticalDragStart: isTv
                          ? null
                          : (DragStartDetails d) =>
                                _onVerticalDragStart(d, box.maxWidth),
                      onVerticalDragUpdate: isTv
                          ? null
                          : (DragUpdateDetails d) =>
                                _onVerticalDragUpdate(d, box.maxHeight),
                      onVerticalDragEnd: isTv
                          ? null
                          : (_) => _dragMode = _DragMode.none,
                      onHorizontalDragStart: isTv
                          ? null
                          : (DragStartDetails d) =>
                                _onHorizontalDragStart(d, playback),
                      onHorizontalDragUpdate: isTv
                          ? null
                          : (DragUpdateDetails d) => _onHorizontalDragUpdate(
                              d,
                              box.maxWidth,
                              playback,
                            ),
                      onHorizontalDragEnd: isTv ? null : _onHorizontalDragEnd,
                      onLongPressStart: isTv
                          ? null
                          : (_) => _onLongPressStart(playback),
                      onLongPressEnd: isTv ? null : (_) => _onLongPressEnd(),
                      child: fittedVideo,
                    ),

                    // Software brightness filter overlay
                    if (uiState.brightness < 0.99)
                      IgnorePointer(
                        child: ColoredBox(
                          color: Colors.black.withValues(
                            alpha: ((1.0 - uiState.brightness) * 0.75).clamp(
                              0.0,
                              0.65,
                            ),
                          ),
                        ),
                      ),

                    if (uiState.status == PlayerStatus.loading)
                      const ShimmerPlayerLoading(),
                    if (uiState.status == PlayerStatus.error)
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.error_outline,
                              color: AppColors.accent,
                              size: 48,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xl,
                              ),
                              child: Text(
                                uiState.errorMessage ??
                                    'Could not play this file.',
                                style: AppTextStyles.body,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ElevatedButton(
                              onPressed: _leavePlayer,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                foregroundColor: AppColors.primaryText,
                              ),
                              child: const Text('Go back'),
                            ),
                          ],
                        ),
                      ),
                    if (uiState.status == PlayerStatus.ready &&
                        playback.buffering)
                      const Center(
                        child: IgnorePointer(
                          child: VlcHudPill(
                            icon: Icons.slow_motion_video,
                            label: 'Buffering…',
                          ),
                        ),
                      ),

                    // Resume banner
                    if (uiState.resumedFrom != null)
                      Positioned(
                        top: AppSpacing.xl,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xCC000000),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                            ),
                            child: Text(
                              'Resumed from ${formatDuration(uiState.resumedFrom!)}',
                              style: AppTextStyles.body,
                            ),
                          ),
                        ),
                      ),

                    // VLC Gesture HUD Pill
                    if (_hudIcon != null && _hudLabel != null)
                      Center(
                        child: IgnorePointer(
                          child: VlcHudPill(
                            icon: _hudIcon!,
                            label: _hudLabel!,
                            progress: _hudProgress,
                            boost: _hudBoost,
                          ),
                        ),
                      ),

                    // Screen lock unlock pill
                    if (uiState.screenLocked && _showUnlockPill)
                      Positioned(
                        bottom: AppSpacing.xxl,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              setState(() => _showUnlockPill = false);
                              notifier.toggleScreenLock();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xCC161616),
                              foregroundColor: Colors.white,
                              shape: const StadiumBorder(),
                              side: const BorderSide(color: Colors.white24),
                            ),
                            icon: const Icon(Icons.lock_open, size: 18),
                            label: const Text('Tap to unlock'),
                          ),
                        ),
                      ),

                    // Next Episode Netflix overlay card near end of TV episode
                    if (showUpNext && !uiState.screenLocked && !_tvDrawerOpen)
                      Positioned(
                        right: AppSpacing.lg,
                        bottom: uiState.controlsVisible ? 118 : AppSpacing.xl,
                        child: Material(
                          color: const Color(0xE6141414),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                            onTap: () => unawaited(_switchEpisode(nextEpisode)),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusMd,
                                ),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.skip_next,
                                    color: AppColors.accent,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    'Next: ${nextEpisode.season != null && nextEpisode.episode != null ? 'S${nextEpisode.season}E${nextEpisode.episode}' : nextEpisode.displayName}',
                                    style: AppTextStyles.button,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Standard Controls Overlay
                    if (!uiState.screenLocked && !_tvDrawerOpen)
                      ExcludeFocus(
                        excluding: !uiState.controlsVisible,
                        child: AnimatedOpacity(
                          opacity: uiState.controlsVisible ? 1 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: IgnorePointer(
                            ignoring: !uiState.controlsVisible,
                            child: GestureDetector(
                              behavior: HitTestBehavior.translucent,
                              onTap: notifier.toggleControls,
                              child: PlayerControlsOverlay(
                                uiState: uiState,
                                tvMode: isTv,
                                playButtonFocusNode: _playFocusNode,
                                speedButtonFocusNode: _speedFocusNode,
                                audioButtonFocusNode: _audioFocusNode,
                                subtitleButtonFocusNode: _subtitleFocusNode,
                                fitButtonFocusNode: _fitFocusNode,
                                pipButtonFocusNode: _pipFocusNode,
                                toolsButtonFocusNode: _toolsFocusNode,
                                onBack: () => unawaited(_leavePlayer()),
                                onKeepAlive: notifier.showControls,
                                previewControllerListenable:
                                    _scrubThumbs.controllerNotifier,
                                onScrubPreview: (Duration target) {
                                  final MediaFile? currentFile = uiState.file;
                                  if (currentFile != null) {
                                    unawaited(
                                      _scrubThumbs.requestFrame(
                                        currentFile,
                                        target,
                                      ),
                                    );
                                  }
                                },
                                onInteractionStart:
                                    notifier.beginControlsInteraction,
                                onInteractionEnd:
                                    notifier.endControlsInteraction,
                                onTogglePlay: () => notifier.togglePlay(),
                                onSeekBy: (Duration offset) =>
                                    notifier.seekBy(offset),
                                onSeekTo: (Duration position) =>
                                    notifier.seekTo(position),
                                onSetRate: (double rate) =>
                                    notifier.setRate(rate),
                                onSetAudioTrack: (String id) =>
                                    notifier.setAudioTrack(id),
                                onSetSubtitleTrack: (String id) =>
                                    notifier.setSubtitleTrack(id),
                                onSetFit: () =>
                                    notifier.setFit(_nextFit(playback.fit)),
                                onEnterPip: () => notifier.enterPip(),
                                onToggleMute: () => notifier.toggleMute(),
                                onOpenSubtitleStyle: () =>
                                    _showSubtitleStyleSheet(context),
                                onOpenTools: () => isTv
                                    ? setState(() => _tvDrawerOpen = true)
                                    : _showVlcToolsSheet(context, episodes),
                                onToggleLock: () => notifier.toggleScreenLock(),
                                onToggleFullscreen:
                                    _toggleOrientationOrFullscreen,
                                onToggleLoop: () => notifier.toggleLoopOne(),
                                onToggleRemainingTime: () =>
                                    notifier.toggleRemainingTime(),
                                onPrevEpisode: prevEpisode == null
                                    ? null
                                    : () => unawaited(
                                        _switchEpisode(prevEpisode),
                                      ),
                                onNextEpisode: nextEpisode == null
                                    ? null
                                    : () => unawaited(
                                        _switchEpisode(nextEpisode),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Android TV D-Pad Tools Side Drawer
                    if (isTv && _tvDrawerOpen)
                      Align(
                        alignment: Alignment.centerRight,
                        child: VlcTvToolsDrawer(
                          episodes: episodes,
                          onSelectEpisode: (MediaFile ep) =>
                              unawaited(_switchEpisode(ep)),
                          onClose: () {
                            setState(() => _tvDrawerOpen = false);
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) _playFocusNode.requestFocus();
                            });
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _showVlcToolsSheet(BuildContext context, List<MediaFile> episodes) {
    _notifier.beginControlsInteraction();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return VlcControlCenterSheet(
          episodes: episodes,
          onSelectEpisode: (MediaFile ep) => unawaited(_switchEpisode(ep)),
        );
      },
    ).whenComplete(_notifier.endControlsInteraction);
  }

  void _showSubtitleStyleSheet(BuildContext context) {
    _notifier.beginControlsInteraction();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (BuildContext context) {
        return const _SubtitleStyleSheet();
      },
    ).whenComplete(_notifier.endControlsInteraction);
  }
}

class PlayerControlsOverlay extends StatefulWidget {
  const PlayerControlsOverlay({
    required this.uiState,
    required this.onBack,
    required this.onTogglePlay,
    required this.onSeekBy,
    required this.onSeekTo,
    required this.onSetRate,
    required this.onSetAudioTrack,
    required this.onSetSubtitleTrack,
    required this.onSetFit,
    required this.onEnterPip,
    required this.onOpenSubtitleStyle,
    required this.onToggleMute,
    this.onOpenTools,
    this.onToggleLock,
    this.onToggleFullscreen,
    this.onToggleLoop,
    this.onToggleRemainingTime,
    this.onPrevEpisode,
    this.onNextEpisode,
    this.onKeepAlive,
    this.previewControllerListenable,
    this.onScrubPreview,
    this.onInteractionStart,
    this.onInteractionEnd,
    this.tvMode = false,
    this.playButtonFocusNode,
    this.speedButtonFocusNode,
    this.audioButtonFocusNode,
    this.subtitleButtonFocusNode,
    this.fitButtonFocusNode,
    this.pipButtonFocusNode,
    this.toolsButtonFocusNode,
    super.key,
  });

  final PlayerUiState uiState;
  final VoidCallback onBack;
  final VoidCallback onTogglePlay;
  final void Function(Duration offset) onSeekBy;
  final void Function(Duration position) onSeekTo;
  final void Function(double rate) onSetRate;
  final void Function(String trackId) onSetAudioTrack;
  final void Function(String trackId) onSetSubtitleTrack;
  final VoidCallback onSetFit;
  final VoidCallback onEnterPip;
  final VoidCallback onOpenSubtitleStyle;
  final VoidCallback onToggleMute;
  final VoidCallback? onOpenTools;
  final VoidCallback? onToggleLock;
  final VoidCallback? onToggleFullscreen;
  final VoidCallback? onToggleLoop;
  final VoidCallback? onToggleRemainingTime;
  final VoidCallback? onPrevEpisode;
  final VoidCallback? onNextEpisode;
  final VoidCallback? onKeepAlive;
  final ValueListenable<VideoController?>? previewControllerListenable;
  final void Function(Duration target)? onScrubPreview;
  final VoidCallback? onInteractionStart;
  final VoidCallback? onInteractionEnd;
  final bool tvMode;
  final FocusNode? playButtonFocusNode;
  final FocusNode? speedButtonFocusNode;
  final FocusNode? audioButtonFocusNode;
  final FocusNode? subtitleButtonFocusNode;
  final FocusNode? fitButtonFocusNode;
  final FocusNode? pipButtonFocusNode;
  final FocusNode? toolsButtonFocusNode;

  @override
  State<PlayerControlsOverlay> createState() => _PlayerControlsOverlayState();
}

class _PlayerControlsOverlayState extends State<PlayerControlsOverlay> {
  double? _scrubFraction;

  PlayerUiState get uiState => widget.uiState;
  VoidCallback get onBack => widget.onBack;
  VoidCallback get onTogglePlay => widget.onTogglePlay;
  void Function(Duration offset) get onSeekBy => widget.onSeekBy;
  void Function(Duration position) get onSeekTo => widget.onSeekTo;
  void Function(double rate) get onSetRate => widget.onSetRate;
  void Function(String trackId) get onSetAudioTrack => widget.onSetAudioTrack;
  void Function(String trackId) get onSetSubtitleTrack =>
      widget.onSetSubtitleTrack;
  VoidCallback get onSetFit => widget.onSetFit;
  VoidCallback get onEnterPip => widget.onEnterPip;
  VoidCallback get onOpenSubtitleStyle => widget.onOpenSubtitleStyle;
  VoidCallback get onToggleMute => widget.onToggleMute;
  VoidCallback? get onOpenTools => widget.onOpenTools;
  VoidCallback? get onToggleLock => widget.onToggleLock;
  VoidCallback? get onToggleFullscreen => widget.onToggleFullscreen;
  VoidCallback? get onToggleLoop => widget.onToggleLoop;
  VoidCallback? get onToggleRemainingTime => widget.onToggleRemainingTime;
  VoidCallback? get onPrevEpisode => widget.onPrevEpisode;
  VoidCallback? get onNextEpisode => widget.onNextEpisode;
  VoidCallback? get onKeepAlive => widget.onKeepAlive;
  VoidCallback? get onInteractionStart => widget.onInteractionStart;
  VoidCallback? get onInteractionEnd => widget.onInteractionEnd;
  bool get tvMode => widget.tvMode;
  FocusNode? get playButtonFocusNode => widget.playButtonFocusNode;
  FocusNode? get speedButtonFocusNode => widget.speedButtonFocusNode;
  FocusNode? get audioButtonFocusNode => widget.audioButtonFocusNode;
  FocusNode? get subtitleButtonFocusNode => widget.subtitleButtonFocusNode;
  FocusNode? get fitButtonFocusNode => widget.fitButtonFocusNode;
  FocusNode? get pipButtonFocusNode => widget.pipButtonFocusNode;
  FocusNode? get toolsButtonFocusNode => widget.toolsButtonFocusNode;

  double _nextRate(double current) => nextPlaybackRate(current, faster: true);

  String _nextAudioId(PlaybackState playback) {
    final List<String> ids = <String>[
      'auto',
      ...playback.audioTracks.map((TrackInfo track) => track.id),
    ];
    final String current = playback.selectedAudioId ?? 'auto';
    final int index = ids.indexOf(current);
    return ids[(index + 1) % ids.length];
  }

  String _audioLabel(PlaybackState playback) {
    final String? selected = playback.selectedAudioId;
    if (selected == null || selected == 'auto') return 'Auto';
    for (final TrackInfo track in playback.audioTracks) {
      if (track.id == selected) return track.label;
    }
    return 'Auto';
  }

  String _nextSubtitleId(PlaybackState playback) {
    final List<String> ids = <String>[
      'off',
      ...playback.subtitleTracks.map((TrackInfo track) => track.id),
    ];
    final String selected = playback.selectedSubtitleId ?? 'off';
    final String current = selected == 'no' ? 'off' : selected;
    final int index = ids.indexOf(current);
    return ids[(index + 1) % ids.length];
  }

  String _subtitleLabel(PlaybackState playback) {
    final String? selected = playback.selectedSubtitleId;
    if (selected == null || selected == 'no' || selected == 'off') {
      return 'Off';
    }
    for (final TrackInfo track in playback.subtitleTracks) {
      if (track.id == selected) return track.label;
    }
    return 'Off';
  }

  Widget _glassIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    FocusNode? focusNode,
  }) {
    return Container(
      width: 40,
      height: 40,
      margin: const EdgeInsets.only(left: 6),
      decoration: BoxDecoration(
        color: const Color(0x88141418),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 1,
        ),
      ),
      child: IconButton(
        focusNode: focusNode,
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 20, color: AppColors.primaryText),
      ),
    );
  }

  Widget _menuButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    FocusNode? focusNode,
    bool active = false,
  }) {
    final Color fg = active ? Colors.white : AppColors.primaryText;
    final BoxDecoration pill = BoxDecoration(
      color: active
          ? AppColors.accent.withValues(alpha: 0.85)
          : Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: active ? AppColors.accent : Colors.white.withValues(alpha: 0.14),
        width: 1,
      ),
    );
    final Widget content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: pill,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
    if (onPressed == null) {
      return content;
    }
    return Focus(
      focusNode: focusNode,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onPressed,
        child: content,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final PlaybackState playback = uiState.playback;
    final String baseTitle =
        uiState.title?.title ?? uiState.file?.fileName ?? '';
    final String? epCode =
        uiState.file?.season != null && uiState.file?.episode != null
        ? 'S${uiState.file!.season} E${uiState.file!.episode}'
        : null;
    final String? qualityBadge = uiState.file?.quality;
    final bool hasAudio = playback.audioTracks.isNotEmpty;
    final bool hasSubtitles = playback.subtitleTracks.isNotEmpty;
    final bool ready = uiState.status == PlayerStatus.ready;
    final Duration remaining = playback.duration - playback.position;
    final String rightTimeLabel =
        uiState.showRemainingTime && remaining >= Duration.zero
        ? '-${formatDuration(remaining)}'
        : formatDuration(playback.duration);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool compact =
            constraints.maxHeight - MediaQuery.paddingOf(context).vertical <
            320;
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Color(0xC8000000),
                Color(0x14000000),
                Color(0x14000000),
                Color(0xD8000000),
              ],
              stops: <double>[0.0, 0.26, 0.62, 1.0],
            ),
          ),
          child: SafeArea(
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                // Premium Top Bar
                Align(
                  alignment: Alignment.topCenter,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onKeepAlive ?? () {},
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.sm,
                        left: AppSpacing.md,
                        right: AppSpacing.md,
                      ),
                      child: Row(
                        children: <Widget>[
                          _glassIconButton(
                            icon: Icons.arrow_back,
                            tooltip: 'Back',
                            onPressed: onBack,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Flexible(
                                      child: Text(
                                        baseTitle,
                                        style: AppTextStyles.title.copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.2,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (epCode != null) ...<Widget>[
                                      const SizedBox(width: AppSpacing.sm),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.accent,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          epCode,
                                          style: AppTextStyles.meta.copyWith(
                                            color: Colors.white,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                    if (qualityBadge != null &&
                                        qualityBadge.isNotEmpty) ...<Widget>[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white12,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          border: Border.all(
                                            color: Colors.white24,
                                            width: 0.8,
                                          ),
                                        ),
                                        child: Text(
                                          qualityBadge,
                                          style: AppTextStyles.meta.copyWith(
                                            color: AppColors.primaryText,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                if (uiState.hasSleepTimer ||
                                    uiState.hasAbLoop ||
                                    playback.equalizerPreset !=
                                        EqualizerPreset.flat)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Wrap(
                                      spacing: AppSpacing.sm,
                                      children: <Widget>[
                                        if (uiState.hasSleepTimer)
                                          Text(
                                            uiState.sleepAtEndOfVideo
                                                ? 'Sleep: End'
                                                : 'Sleep: ${formatDuration(uiState.sleepTimerRemaining!)}',
                                            style: AppTextStyles.caption
                                                .copyWith(
                                                  color: AppColors.accent,
                                                ),
                                          ),
                                        if (uiState.hasAbLoop)
                                          Text(
                                            'A–B ${formatDuration(uiState.abLoopStart!)}–${formatDuration(uiState.abLoopEnd!)}',
                                            style: AppTextStyles.caption
                                                .copyWith(
                                                  color: AppColors.accent,
                                                ),
                                          ),
                                        if (playback.equalizerPreset !=
                                            EqualizerPreset.flat)
                                          Text(
                                            'EQ · ${playback.equalizerPreset.label}',
                                            style: AppTextStyles.caption,
                                          ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (!tvMode && onToggleLock != null)
                            _glassIconButton(
                              tooltip: 'Lock screen',
                              onPressed: onToggleLock,
                              icon: Icons.lock_outline,
                            ),
                          if (!tvMode && onToggleFullscreen != null)
                            _glassIconButton(
                              tooltip: 'Fullscreen',
                              onPressed: onToggleFullscreen,
                              icon: Icons.fullscreen,
                            ),
                          if (onOpenTools != null)
                            _glassIconButton(
                              focusNode: tvMode ? toolsButtonFocusNode : null,
                              tooltip: 'Player tools',
                              onPressed: onOpenTools,
                              icon: Icons.tune,
                            ),
                          _glassIconButton(
                            tooltip: 'Stop playback',
                            onPressed: onBack,
                            icon: Icons.stop,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Cinema Center Transport Controls (hidden during buffering/loading)
                if (ready && !playback.buffering)
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        if (onPrevEpisode != null) ...<Widget>[
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0x70141418),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white12),
                            ),
                            child: IconButton(
                              tooltip: 'Previous episode',
                              iconSize: compact ? 22 : 28,
                              onPressed: onPrevEpisode,
                              icon: const Icon(
                                Icons.skip_previous,
                                color: AppColors.primaryText,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                        ],
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0x70141418),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white12),
                          ),
                          child: IconButton(
                            tooltip: 'Back 10 seconds',
                            iconSize: compact ? 26 : 36,
                            onPressed: () =>
                                onSeekBy(const Duration(seconds: -10)),
                            icon: const Icon(
                              Icons.replay_10,
                              color: AppColors.primaryText,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xl),
                        Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: <Color>[
                                Color(0xCC222228),
                                Color(0xCC0D0D10),
                              ],
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.28),
                              width: 1.5,
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: AppColors.accent.withValues(alpha: 0.22),
                                blurRadius: 24,
                                spreadRadius: 2,
                              ),
                              const BoxShadow(
                                color: Color(0x88000000),
                                blurRadius: 14,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: CallbackShortcuts(
                            bindings: tvMode
                                ? <ShortcutActivator, VoidCallback>{
                                    const SingleActivator(
                                      LogicalKeyboardKey.arrowLeft,
                                    ): () =>
                                        onSeekBy(const Duration(seconds: -10)),
                                    const SingleActivator(
                                      LogicalKeyboardKey.arrowRight,
                                    ): () =>
                                        onSeekBy(const Duration(seconds: 10)),
                                  }
                                : const <ShortcutActivator, VoidCallback>{},
                            child: IconButton(
                              tooltip: playback.completed
                                  ? 'Replay'
                                  : playback.playing
                                  ? 'Pause'
                                  : 'Play',
                              iconSize: compact ? 34 : 54,
                              constraints: BoxConstraints.tightFor(
                                width: compact ? 56 : 80,
                                height: compact ? 56 : 80,
                              ),
                              focusNode: playButtonFocusNode,
                              onPressed: onTogglePlay,
                              icon: Icon(
                                playback.completed
                                    ? Icons.replay
                                    : playback.playing
                                    ? Icons.pause
                                    : Icons.play_arrow,
                                color: AppColors.primaryText,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xl),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0x70141418),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white12),
                          ),
                          child: IconButton(
                            tooltip: 'Forward 10 seconds',
                            iconSize: compact ? 26 : 36,
                            onPressed: () =>
                                onSeekBy(const Duration(seconds: 10)),
                            icon: const Icon(
                              Icons.forward_10,
                              color: AppColors.primaryText,
                            ),
                          ),
                        ),
                        if (onNextEpisode != null) ...<Widget>[
                          const SizedBox(width: AppSpacing.md),
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0x70141418),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white12),
                            ),
                            child: IconButton(
                              tooltip: 'Next episode',
                              iconSize: compact ? 22 : 28,
                              onPressed: onNextEpisode,
                              icon: const Icon(
                                Icons.skip_next,
                                color: AppColors.primaryText,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                // Frosted Glass Bottom Dock + Unclipped Seek Preview Card
                if (ready)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: compact ? AppSpacing.md : AppSpacing.lg,
                        right: compact ? AppSpacing.md : AppSpacing.lg,
                        bottom: compact ? 2 : AppSpacing.md,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (_scrubFraction != null &&
                              playback.duration > Duration.zero)
                            _SeekPreviewCard(
                              fraction: _scrubFraction!,
                              position: playback.position,
                              duration: playback.duration,
                              previewControllerListenable:
                                  widget.previewControllerListenable,
                            ),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: onKeepAlive ?? () {},
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                compact
                                    ? AppSpacing.radiusMd
                                    : AppSpacing.radiusXl,
                              ),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 12,
                                  sigmaY: 12,
                                ),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: compact ? 4 : AppSpacing.sm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0x9E101014),
                                    borderRadius: BorderRadius.circular(
                                      compact
                                          ? AppSpacing.radiusMd
                                          : AppSpacing.radiusXl,
                                    ),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.12,
                                      ),
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      _SeekBar(
                                        key: const ValueKey<String>('seek-bar'),
                                        position: playback.position,
                                        duration: playback.duration,
                                        buffered: playback.buffered,
                                        abStart: uiState.abLoopStart,
                                        abEnd: uiState.abLoopEnd,
                                        bookmarks: uiState.bookmarks,
                                        onSeek: onSeekTo,
                                        enabled: ready,
                                        onScrubFraction: (double? v) {
                                          setState(() => _scrubFraction = v);
                                          if (v != null &&
                                              playback.duration >
                                                  Duration.zero) {
                                            widget.onScrubPreview?.call(
                                              Duration(
                                                milliseconds:
                                                    (v *
                                                            playback
                                                                .duration
                                                                .inMilliseconds)
                                                        .round(),
                                              ),
                                            );
                                          }
                                        },
                                        onInteractionStart: onInteractionStart,
                                        onInteractionEnd: onInteractionEnd,
                                      ),
                                      Row(
                                        children: <Widget>[
                                          Text(
                                            formatDuration(playback.position),
                                            style: AppTextStyles.caption.copyWith(
                                              color: AppColors.primaryText,
                                              fontFeatures: const <FontFeature>[
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                          const Text(
                                            ' / ',
                                            style: AppTextStyles.caption,
                                          ),
                                          GestureDetector(
                                            onTap: onToggleRemainingTime,
                                            child: Text(
                                              rightTimeLabel,
                                              style: AppTextStyles.caption.copyWith(
                                                fontFeatures: const <FontFeature>[
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const Spacer(),
                                          if (playback.buffering)
                                            const ShimmerBufferingStrip(
                                              width: 84,
                                            ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: compact ? 4 : AppSpacing.sm,
                                      ),
                                      SizedBox(
                                        width: double.infinity,
                                        child: Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          alignment: WrapAlignment.start,
                                          children: <Widget>[
                                            if (tvMode)
                                              _menuButton(
                                                icon: Icons.speed,
                                                label: '${playback.rate}x',
                                                onPressed: () => onSetRate(
                                                  _nextRate(playback.rate),
                                                ),
                                                focusNode: speedButtonFocusNode,
                                              ),
                                            if (!tvMode)
                                              PopupMenuButton<double>(
                                                color: AppColors.surface,
                                                tooltip: 'Playback speed',
                                                enabled: ready,
                                                initialValue: playback.rate,
                                                onOpened: onInteractionStart,
                                                onCanceled: onInteractionEnd,
                                                onSelected: (double value) {
                                                  onSetRate(value);
                                                  onInteractionEnd?.call();
                                                },
                                                child: _menuButton(
                                                  icon: Icons.speed,
                                                  label: '${playback.rate}x',
                                                  onPressed: null,
                                                ),
                                                itemBuilder: (BuildContext context) {
                                                  return kPlaybackRates
                                                      .map(
                                                        (
                                                          double rate,
                                                        ) => PopupMenuItem<double>(
                                                          value: rate,
                                                          child: Row(
                                                            children: <Widget>[
                                                              if (rate ==
                                                                  playback.rate)
                                                                const Icon(
                                                                  Icons.check,
                                                                  size: 16,
                                                                  color: AppColors
                                                                      .accent,
                                                                )
                                                              else
                                                                const SizedBox(
                                                                  width: 16,
                                                                ),
                                                              const SizedBox(
                                                                width:
                                                                    AppSpacing
                                                                        .sm,
                                                              ),
                                                              Text(
                                                                '${rate}x',
                                                                style:
                                                                    AppTextStyles
                                                                        .body,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      )
                                                      .toList();
                                                },
                                              ),
                                            if (tvMode)
                                              _menuButton(
                                                icon: Icons.audiotrack,
                                                label: _audioLabel(playback),
                                                onPressed:
                                                    playback.audioTracks.isEmpty
                                                    ? null
                                                    : () => onSetAudioTrack(
                                                        _nextAudioId(playback),
                                                      ),
                                                focusNode: audioButtonFocusNode,
                                              ),
                                            if (!tvMode)
                                              PopupMenuButton<String>(
                                                color: AppColors.surface,
                                                tooltip: 'Audio track',
                                                enabled: ready && hasAudio,
                                                onOpened: onInteractionStart,
                                                onCanceled: onInteractionEnd,
                                                onSelected: (String value) {
                                                  onSetAudioTrack(value);
                                                  onInteractionEnd?.call();
                                                },
                                                child: _menuButton(
                                                  icon: Icons.audiotrack,
                                                  label: 'Audio',
                                                  onPressed: null,
                                                ),
                                                itemBuilder: (BuildContext context) {
                                                  return <
                                                    PopupMenuEntry<String>
                                                  >[
                                                    PopupMenuItem<String>(
                                                      value: 'auto',
                                                      child: Row(
                                                        children: <Widget>[
                                                          if (playback.selectedAudioId ==
                                                                  'auto' ||
                                                              playback.selectedAudioId ==
                                                                  null)
                                                            const Icon(
                                                              Icons.check,
                                                              size: 16,
                                                              color: AppColors
                                                                  .accent,
                                                            )
                                                          else
                                                            const SizedBox(
                                                              width: 16,
                                                            ),
                                                          const SizedBox(
                                                            width:
                                                                AppSpacing.sm,
                                                          ),
                                                          const Text(
                                                            'Auto',
                                                            style: AppTextStyles
                                                                .body,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    ...playback.audioTracks.map(
                                                      (
                                                        TrackInfo track,
                                                      ) => PopupMenuItem<String>(
                                                        value: track.id,
                                                        child: Row(
                                                          children: <Widget>[
                                                            if (playback
                                                                    .selectedAudioId ==
                                                                track.id)
                                                              const Icon(
                                                                Icons.check,
                                                                size: 16,
                                                                color: AppColors
                                                                    .accent,
                                                              )
                                                            else
                                                              const SizedBox(
                                                                width: 16,
                                                              ),
                                                            const SizedBox(
                                                              width:
                                                                  AppSpacing.sm,
                                                            ),
                                                            Expanded(
                                                              child: Text(
                                                                track.label,
                                                                style:
                                                                    AppTextStyles
                                                                        .body,
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ];
                                                },
                                              ),
                                            if (tvMode)
                                              _menuButton(
                                                icon: Icons.subtitles,
                                                label: _subtitleLabel(playback),
                                                onPressed:
                                                    playback
                                                        .subtitleTracks
                                                        .isEmpty
                                                    ? null
                                                    : () => onSetSubtitleTrack(
                                                        _nextSubtitleId(
                                                          playback,
                                                        ),
                                                      ),
                                                focusNode:
                                                    subtitleButtonFocusNode,
                                              ),
                                            if (!tvMode)
                                              PopupMenuButton<String>(
                                                color: AppColors.surface,
                                                tooltip: 'Subtitles',
                                                enabled: ready && hasSubtitles,
                                                onOpened: onInteractionStart,
                                                onCanceled: onInteractionEnd,
                                                onSelected: (String value) {
                                                  onSetSubtitleTrack(value);
                                                  onInteractionEnd?.call();
                                                },
                                                child: _menuButton(
                                                  icon: Icons.subtitles,
                                                  label: 'Subtitles',
                                                  onPressed: null,
                                                ),
                                                itemBuilder: (BuildContext context) {
                                                  return <
                                                    PopupMenuEntry<String>
                                                  >[
                                                    PopupMenuItem<String>(
                                                      value: 'off',
                                                      child: Row(
                                                        children: <Widget>[
                                                          if (playback.selectedSubtitleId ==
                                                                  'no' ||
                                                              playback.selectedSubtitleId ==
                                                                  null)
                                                            const Icon(
                                                              Icons.check,
                                                              size: 16,
                                                              color: AppColors
                                                                  .accent,
                                                            )
                                                          else
                                                            const SizedBox(
                                                              width: 16,
                                                            ),
                                                          const SizedBox(
                                                            width:
                                                                AppSpacing.sm,
                                                          ),
                                                          const Text(
                                                            'Off',
                                                            style: AppTextStyles
                                                                .body,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    ...playback.subtitleTracks.map(
                                                      (
                                                        TrackInfo track,
                                                      ) => PopupMenuItem<String>(
                                                        value: track.id,
                                                        child: Row(
                                                          children: <Widget>[
                                                            if (playback
                                                                    .selectedSubtitleId ==
                                                                track.id)
                                                              const Icon(
                                                                Icons.check,
                                                                size: 16,
                                                                color: AppColors
                                                                    .accent,
                                                              )
                                                            else
                                                              const SizedBox(
                                                                width: 16,
                                                              ),
                                                            const SizedBox(
                                                              width:
                                                                  AppSpacing.sm,
                                                            ),
                                                            Expanded(
                                                              child: Text(
                                                                track.label,
                                                                style:
                                                                    AppTextStyles
                                                                        .body,
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ];
                                                },
                                              ),
                                            if (!tvMode)
                                              _menuButton(
                                                icon: Icons.text_fields,
                                                label: 'Style',
                                                onPressed: onOpenSubtitleStyle,
                                              ),
                                            _menuButton(
                                              icon: Icons.aspect_ratio,
                                              label: playback.fit.label,
                                              onPressed: onSetFit,
                                              focusNode: fitButtonFocusNode,
                                            ),
                                            if (onToggleLoop != null)
                                              _menuButton(
                                                icon: playback.loopOne
                                                    ? Icons.repeat_one
                                                    : Icons.repeat,
                                                label: 'Loop',
                                                active: playback.loopOne,
                                                onPressed: onToggleLoop,
                                              ),
                                            if (!tvMode)
                                              _menuButton(
                                                icon: playback.volume <= 0
                                                    ? Icons.volume_off
                                                    : Icons.volume_up,
                                                label:
                                                    '${(playback.volume * 100).round()}%',
                                                active: playback.volume > 1.02,
                                                onPressed: onToggleMute,
                                              ),
                                            if (uiState.pipAvailable)
                                              _menuButton(
                                                icon: Icons
                                                    .picture_in_picture_alt,
                                                label: 'PiP',
                                                onPressed: onEnterPip,
                                                focusNode: pipButtonFocusNode,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SeekPreviewCard extends StatelessWidget {
  const _SeekPreviewCard({
    required this.fraction,
    required this.position,
    required this.duration,
    this.previewControllerListenable,
  });

  final double fraction;
  final Duration position;
  final Duration duration;
  final ValueListenable<VideoController?>? previewControllerListenable;

  @override
  Widget build(BuildContext context) {
    final Duration target = Duration(
      milliseconds: (fraction * duration.inMilliseconds).round(),
    );
    final Duration delta = target - position;
    final int deltaSecs = delta.inSeconds;
    final String sign = deltaSecs >= 0 ? '+' : '-';
    final String deltaLabel =
        '$sign${formatDuration(Duration(seconds: deltaSecs.abs()))}';
    const double cardWidth = 176;
    const double cardHeight = 132;

    Widget frameBox() {
      if (previewControllerListenable == null) {
        return const _PreviewPlaceholderFrame();
      }
      return ValueListenableBuilder<VideoController?>(
        valueListenable: previewControllerListenable!,
        builder: (BuildContext context, VideoController? ctrl, _) {
          if (ctrl == null) {
            return const _PreviewPlaceholderFrame();
          }
          return Video(
            controller: ctrl,
            fit: BoxFit.cover,
            fill: const Color(0xFF141418),
            controls: null,
            pauseUponEnteringBackgroundMode: false,
          );
        },
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double maxLeft = (box.maxWidth - cardWidth).clamp(
            0.0,
            double.infinity,
          );
          final double thumbX = fraction * box.maxWidth;
          final double left = (thumbX - cardWidth / 2).clamp(0.0, maxLeft);
          return SizedBox(
            width: box.maxWidth,
            height: cardHeight + 2,
            child: Stack(
              children: <Widget>[
                Positioned(
                  left: left,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    child: Container(
                      width: cardWidth,
                      height: cardHeight,
                      decoration: BoxDecoration(
                        color: const Color(0xFF121216),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                          width: 1.2,
                        ),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0xAA000000),
                            blurRadius: 18,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: <Widget>[
                          SizedBox(
                            width: cardWidth,
                            height: 96,
                            child: frameBox(),
                          ),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                              ),
                              color: const Color(0xEE101014),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    formatDuration(target),
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.primaryText,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: const <FontFeature>[
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    deltaLabel,
                                    style: AppTextStyles.caption.copyWith(
                                      color: deltaSecs >= 0
                                          ? const Color(0xFF90EE90)
                                          : const Color(0xFFFFB74D),
                                      fontWeight: FontWeight.w600,
                                      fontFeatures: const <FontFeature>[
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          LinearProgressIndicator(
                            value: fraction.clamp(0.0, 1.0),
                            minHeight: 3,
                            backgroundColor: Colors.white12,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PreviewPlaceholderFrame extends StatelessWidget {
  const _PreviewPlaceholderFrame();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF23232A), Color(0xFF141418)],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.movie_filter_outlined,
          size: 28,
          color: Colors.white.withValues(alpha: 0.25),
        ),
      ),
    );
  }
}

class _SeekBar extends StatefulWidget {
  const _SeekBar({
    required this.position,
    required this.duration,
    required this.buffered,
    required this.onSeek,
    this.abStart,
    this.abEnd,
    this.bookmarks = const <Duration>[],
    this.enabled = true,
    this.onScrubFraction,
    this.onInteractionStart,
    this.onInteractionEnd,
    super.key,
  });

  final Duration position;
  final Duration duration;
  final Duration buffered;
  final Duration? abStart;
  final Duration? abEnd;
  final List<Duration> bookmarks;
  final void Function(Duration position) onSeek;
  final bool enabled;
  final void Function(double? fraction)? onScrubFraction;
  final VoidCallback? onInteractionStart;
  final VoidCallback? onInteractionEnd;

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  double? _preview;

  @override
  Widget build(BuildContext context) {
    final int duration = widget.duration.inMilliseconds;
    final double played = duration <= 0
        ? 0
        : (widget.position.inMilliseconds / duration).clamp(0.0, 1.0);
    final double buffered = duration <= 0
        ? 0
        : (widget.buffered.inMilliseconds / duration).clamp(0.0, 1.0);
    final double? previewVal = _preview;

    return SizedBox(
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          if (duration > 0 &&
              (widget.bookmarks.isNotEmpty || widget.abStart != null))
            IgnorePointer(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints box) {
                  final double trackWidth = box.maxWidth;
                  return Stack(
                    children: <Widget>[
                      if (widget.abStart != null && widget.abEnd != null)
                        Positioned(
                          left:
                              ((widget.abStart!.inMilliseconds / duration)
                                  .clamp(0.0, 1.0)) *
                              trackWidth,
                          width:
                              (((widget.abEnd!.inMilliseconds -
                                          widget.abStart!.inMilliseconds) /
                                      duration)
                                  .clamp(0.0, 1.0)) *
                              trackWidth,
                          top: 17,
                          height: 6,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      for (final Duration mark in widget.bookmarks)
                        Positioned(
                          left:
                              ((mark.inMilliseconds / duration).clamp(
                                0.0,
                                1.0,
                              )) *
                              (trackWidth - 4),
                          top: 15,
                          width: 4,
                          height: 10,
                          child: const ColoredBox(color: Colors.white),
                        ),
                    ],
                  );
                },
              ),
            ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              value: previewVal ?? played,
              secondaryTrackValue: buffered,
              activeColor: AppColors.accent,
              inactiveColor: AppColors.progressTrack,
              secondaryActiveColor: const Color(0xFF888888),
              semanticFormatterCallback: (double value) => formatDuration(
                Duration(milliseconds: (value * duration).round()),
              ),
              onChangeStart: (double value) {
                widget.onInteractionStart?.call();
                if (widget.enabled && duration > 0) {
                  setState(() => _preview = value);
                  widget.onScrubFraction?.call(value);
                }
              },
              onChanged: widget.enabled && duration > 0
                  ? (double value) {
                      setState(() => _preview = value);
                      widget.onScrubFraction?.call(value);
                    }
                  : null,
              onChangeEnd: (double value) {
                widget.onSeek(
                  Duration(milliseconds: (value * duration).round()),
                );
                setState(() => _preview = null);
                widget.onScrubFraction?.call(null);
                widget.onInteractionEnd?.call();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SubtitleStyleSheet extends ConsumerWidget {
  const _SubtitleStyleSheet();

  static const List<int> _textColors = <int>[
    0xFFFFFFFF,
    0xFFFFFF00,
    0xFF00FFFF,
    0xFFFF8080,
  ];

  static const List<int> _backgrounds = <int>[
    0xAA000000,
    0x88000000,
    0x00000000,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SubtitleStyle style = ref
        .watch(playerControllerProvider)
        .playback
        .subtitleStyle;
    final PlayerNotifier notifier = ref.read(playerControllerProvider.notifier);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Subtitle style', style: AppTextStyles.headline),
          const SizedBox(height: AppSpacing.lg),
          const Text('Size', style: AppTextStyles.bodySecondary),
          Slider(
            value: style.fontSize,
            min: 14,
            max: 36,
            divisions: 11,
            label: style.fontSize.round().toString(),
            activeColor: AppColors.accent,
            onChanged: (double value) {
              notifier.setSubtitleStyle(style.copyWith(fontSize: value));
            },
          ),
          const Text('Text color', style: AppTextStyles.bodySecondary),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: _textColors.map((int colorValue) {
              final bool selected = style.color == colorValue;
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: GestureDetector(
                  onTap: () {
                    notifier.setSubtitleStyle(
                      style.copyWith(color: colorValue),
                    );
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(colorValue),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? AppColors.accent
                            : AppColors.secondaryText,
                        width: selected ? 3 : 1,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Background', style: AppTextStyles.bodySecondary),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: _backgrounds.map((int colorValue) {
              final bool selected = style.backgroundColor == colorValue;
              final String label = colorValue == 0x00000000
                  ? 'None'
                  : colorValue == 0x88000000
                  ? 'Light'
                  : 'Dark';
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: ChoiceChip(
                  label: Text(label, style: AppTextStyles.button),
                  selected: selected,
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.card,
                  onSelected: (_) {
                    notifier.setSubtitleStyle(
                      style.copyWith(backgroundColor: colorValue),
                    );
                  },
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Position', style: AppTextStyles.bodySecondary),
          Slider(
            value: style.bottomPadding,
            min: 8,
            max: 160,
            divisions: 19,
            label: style.bottomPadding.round().toString(),
            activeColor: AppColors.accent,
            onChanged: (double value) {
              notifier.setSubtitleStyle(style.copyWith(bottomPadding: value));
            },
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
