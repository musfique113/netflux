import 'dart:async';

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
import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../domain/entities/playback_state.dart';
import '../../domain/entities/track_info.dart';
import '../../domain/utils/playback_rates.dart';
import '../providers/player_providers.dart';
import '../widgets/keyboard_shortcuts.dart';
import '../widgets/tv_player_keys.dart';

BoxFit _boxFitFor(VideoFit fit) {
  switch (fit) {
    case VideoFit.contain:
      return BoxFit.contain;
    case VideoFit.cover:
      return BoxFit.cover;
    case VideoFit.fill:
      return BoxFit.fill;
  }
}

VideoFit _nextFit(VideoFit fit) {
  switch (fit) {
    case VideoFit.contain:
      return VideoFit.cover;
    case VideoFit.cover:
      return VideoFit.fill;
    case VideoFit.fill:
      return VideoFit.contain;
  }
}

class PlayerPage extends ConsumerStatefulWidget {
  const PlayerPage({required this.file, this.title, super.key});

  final MediaFile file;
  final MediaTitle? title;

  @override
  ConsumerState<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends ConsumerState<PlayerPage> {
  final FocusNode _rootFocusNode = FocusNode();
  final FocusNode _desktopFocusNode = FocusNode();
  final FocusNode _playFocusNode = FocusNode();
  final FocusNode _speedFocusNode = FocusNode();
  final FocusNode _audioFocusNode = FocusNode();
  final FocusNode _subtitleFocusNode = FocusNode();
  final FocusNode _fitFocusNode = FocusNode();
  final FocusNode _pipFocusNode = FocusNode();
  bool _playFocusedOnce = false;
  bool _leaving = false;
  late final PlayerNotifier _notifier;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _notifier = ref.read(playerControllerProvider.notifier);
    _lifecycleListener = AppLifecycleListener(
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
    _lifecycleListener.dispose();
    unawaited(_notifier.close());
    _rootFocusNode.dispose();
    _desktopFocusNode.dispose();
    _playFocusNode.dispose();
    _speedFocusNode.dispose();
    _audioFocusNode.dispose();
    _subtitleFocusNode.dispose();
    _fitFocusNode.dispose();
    _pipFocusNode.dispose();
    super.dispose();
  }

  Future<void> _leavePlayer() async {
    if (_leaving) return;
    _leaving = true;
    await _notifier.close();
    if (mounted) Navigator.of(context).pop();
  }

  bool _isFocusInMenu() {
    final FocusNode? primary = FocusManager.instance.primaryFocus;
    if (primary == null) {
      return false;
    }
    return primary == _speedFocusNode ||
        primary == _audioFocusNode ||
        primary == _subtitleFocusNode ||
        primary == _fitFocusNode ||
        primary == _pipFocusNode;
  }

  void _handleTvAction(TvPlayerKeyAction action, bool isTv) {
    if (!isTv) {
      return;
    }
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
        if (await DesktopWindow.isFullscreen()) {
          await DesktopWindow.exitFullscreen();
        } else if (mounted) {
          await _leavePlayer();
        }
      case PlayerShortcutAction.none:
        break;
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
    ref.listen<bool>(
      playerControllerProvider.select((PlayerUiState s) => s.controlsVisible),
      (bool? previous, bool next) {
        if (!mounted || !isTv) {
          return;
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) {
            return;
          }
          if (next) {
            _playFocusNode.requestFocus();
          } else {
            _rootFocusNode.requestFocus();
          }
        });
      },
    );
    if (isTv && uiState.controlsVisible && !_playFocusedOnce) {
      _playFocusedOnce = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _playFocusNode.requestFocus();
        }
      });
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) unawaited(_leavePlayer());
      },
      child: Scaffold(
        backgroundColor: Colors.black,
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
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => notifier.toggleControls(),
                  child: Video(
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
                      padding: EdgeInsets.fromLTRB(
                        16,
                        0,
                        16,
                        style.bottomPadding,
                      ),
                    ),
                  ),
                ),
                if (uiState.status == PlayerStatus.loading)
                  const Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  ),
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
                            uiState.errorMessage ?? 'Could not play this file.',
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
                    playback.buffering &&
                    playback.playing)
                  const Center(
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: CircularProgressIndicator(
                        color: AppColors.primaryText,
                        strokeWidth: 3,
                      ),
                    ),
                  ),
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
                          onBack: () => unawaited(_leavePlayer()),
                          onInteractionStart: notifier.beginControlsInteraction,
                          onInteractionEnd: notifier.endControlsInteraction,
                          onTogglePlay: () => notifier.togglePlay(),
                          onSeekBy: (Duration offset) =>
                              notifier.seekBy(offset),
                          onSeekTo: (Duration position) =>
                              notifier.seekTo(position),
                          onSetRate: (double rate) => notifier.setRate(rate),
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
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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

class PlayerControlsOverlay extends StatelessWidget {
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
    this.onInteractionStart,
    this.onInteractionEnd,
    this.tvMode = false,
    this.playButtonFocusNode,
    this.speedButtonFocusNode,
    this.audioButtonFocusNode,
    this.subtitleButtonFocusNode,
    this.fitButtonFocusNode,
    this.pipButtonFocusNode,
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
  final VoidCallback? onInteractionStart;
  final VoidCallback? onInteractionEnd;
  final bool tvMode;
  final FocusNode? playButtonFocusNode;
  final FocusNode? speedButtonFocusNode;
  final FocusNode? audioButtonFocusNode;
  final FocusNode? subtitleButtonFocusNode;
  final FocusNode? fitButtonFocusNode;
  final FocusNode? pipButtonFocusNode;

  double _nextRate(double current) {
    return nextPlaybackRate(current, faster: true);
  }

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
    if (selected == null || selected == 'auto') {
      return 'Auto';
    }
    for (final TrackInfo track in playback.audioTracks) {
      if (track.id == selected) {
        return track.label;
      }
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
      if (track.id == selected) {
        return track.label;
      }
    }
    return 'Off';
  }

  Widget _menuButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    FocusNode? focusNode,
  }) {
    if (onPressed == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 18, color: AppColors.primaryText),
            const SizedBox(width: AppSpacing.xs),
            Text(label, style: AppTextStyles.button),
          ],
        ),
      );
    }
    return TextButton.icon(
      focusNode: focusNode,
      onPressed: onPressed,
      icon: Icon(icon, size: 18, color: AppColors.primaryText),
      label: Text(label, style: AppTextStyles.button),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryText,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final PlaybackState playback = uiState.playback;
    final String title = uiState.title?.title ?? uiState.file?.fileName ?? '';
    final bool hasAudio = playback.audioTracks.isNotEmpty;
    final bool hasSubtitles = playback.subtitleTracks.isNotEmpty;
    final bool ready = uiState.status == PlayerStatus.ready;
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
                Color(0xAA000000),
                Color(0x00000000),
                Color(0x00000000),
                Color(0xAA000000),
              ],
              stops: <double>[0.0, 0.25, 0.65, 1.0],
            ),
          ),
          child: SafeArea(
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.md,
                      left: AppSpacing.sm,
                      right: AppSpacing.sm,
                    ),
                    child: Row(
                      children: <Widget>[
                        IconButton(
                          onPressed: onBack,
                          tooltip: 'Back',
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.primaryText,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            title,
                            style: AppTextStyles.body,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Stop playback',
                          onPressed: onBack,
                          icon: const Icon(
                            Icons.stop,
                            color: AppColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (ready)
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        IconButton(
                          tooltip: 'Back 10 seconds',
                          iconSize: compact ? 28 : 40,
                          onPressed: ready
                              ? () => onSeekBy(const Duration(seconds: -10))
                              : null,
                          icon: const Icon(
                            Icons.replay_10,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xl),
                        Container(
                          decoration: const BoxDecoration(
                            color: Color(0x88000000),
                            shape: BoxShape.circle,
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
                              iconSize: compact ? 40 : 56,
                              constraints: BoxConstraints.tightFor(
                                width: compact ? 64 : 80,
                                height: compact ? 64 : 80,
                              ),
                              focusNode: playButtonFocusNode,
                              onPressed: ready ? onTogglePlay : null,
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
                        IconButton(
                          tooltip: 'Forward 10 seconds',
                          iconSize: compact ? 28 : 40,
                          onPressed: ready
                              ? () => onSeekBy(const Duration(seconds: 10))
                              : null,
                          icon: const Icon(
                            Icons.forward_10,
                            color: AppColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (ready)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: AppSpacing.lg,
                        right: AppSpacing.lg,
                        bottom: compact ? 0 : AppSpacing.md,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _SeekBar(
                            key: const ValueKey<String>('seek-bar'),
                            position: playback.position,
                            duration: playback.duration,
                            buffered: playback.buffered,
                            onSeek: onSeekTo,
                            enabled: ready,
                            onInteractionStart: onInteractionStart,
                            onInteractionEnd: onInteractionEnd,
                          ),
                          Row(
                            children: <Widget>[
                              Text(
                                formatDuration(playback.position),
                                style: AppTextStyles.caption,
                              ),
                              const Text(' / ', style: AppTextStyles.caption),
                              Text(
                                formatDuration(playback.duration),
                                style: AppTextStyles.caption,
                              ),
                              const Spacer(),
                              if (playback.buffering)
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    color: AppColors.primaryText,
                                    strokeWidth: 2,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: <Widget>[
                                if (tvMode)
                                  _menuButton(
                                    icon: Icons.speed,
                                    label: '${playback.rate}x',
                                    onPressed: () =>
                                        onSetRate(_nextRate(playback.rate)),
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
                                                  if (rate == playback.rate)
                                                    const Icon(
                                                      Icons.check,
                                                      size: 16,
                                                      color: AppColors.accent,
                                                    )
                                                  else
                                                    const SizedBox(width: 16),
                                                  const SizedBox(
                                                    width: AppSpacing.sm,
                                                  ),
                                                  Text(
                                                    '${rate}x',
                                                    style: AppTextStyles.body,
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
                                    onPressed: playback.audioTracks.isEmpty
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
                                      return <PopupMenuEntry<String>>[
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
                                                  color: AppColors.accent,
                                                )
                                              else
                                                const SizedBox(width: 16),
                                              const SizedBox(
                                                width: AppSpacing.sm,
                                              ),
                                              const Text(
                                                'Auto',
                                                style: AppTextStyles.body,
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
                                                if (playback.selectedAudioId ==
                                                    track.id)
                                                  const Icon(
                                                    Icons.check,
                                                    size: 16,
                                                    color: AppColors.accent,
                                                  )
                                                else
                                                  const SizedBox(width: 16),
                                                const SizedBox(
                                                  width: AppSpacing.sm,
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    track.label,
                                                    style: AppTextStyles.body,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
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
                                    onPressed: playback.subtitleTracks.isEmpty
                                        ? null
                                        : () => onSetSubtitleTrack(
                                            _nextSubtitleId(playback),
                                          ),
                                    focusNode: subtitleButtonFocusNode,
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
                                      return <PopupMenuEntry<String>>[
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
                                                  color: AppColors.accent,
                                                )
                                              else
                                                const SizedBox(width: 16),
                                              const SizedBox(
                                                width: AppSpacing.sm,
                                              ),
                                              const Text(
                                                'Off',
                                                style: AppTextStyles.body,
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
                                                    color: AppColors.accent,
                                                  )
                                                else
                                                  const SizedBox(width: 16),
                                                const SizedBox(
                                                  width: AppSpacing.sm,
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    track.label,
                                                    style: AppTextStyles.body,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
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
                                  icon: Icons.fit_screen,
                                  label: playback.fit.label,
                                  onPressed: onSetFit,
                                  focusNode: fitButtonFocusNode,
                                ),
                                if (!tvMode)
                                  _menuButton(
                                    icon: playback.volume <= 0
                                        ? Icons.volume_off
                                        : Icons.volume_up,
                                    label:
                                        '${(playback.volume * 100).round()}%',
                                    onPressed: onToggleMute,
                                  ),
                                if (uiState.pipAvailable)
                                  _menuButton(
                                    icon: Icons.picture_in_picture_alt,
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
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SeekBar extends StatefulWidget {
  const _SeekBar({
    required this.position,
    required this.duration,
    required this.buffered,
    required this.onSeek,
    this.enabled = true,
    this.onInteractionStart,
    this.onInteractionEnd,
    super.key,
  });

  final Duration position;
  final Duration duration;
  final Duration buffered;
  final void Function(Duration position) onSeek;
  final bool enabled;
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
    return SizedBox(
      height: 40,
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 4,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
        ),
        child: Slider(
          value: _preview ?? played,
          secondaryTrackValue: buffered,
          activeColor: AppColors.accent,
          inactiveColor: AppColors.progressTrack,
          secondaryActiveColor: const Color(0xFF888888),
          semanticFormatterCallback: (double value) => formatDuration(
            Duration(milliseconds: (value * duration).round()),
          ),
          onChangeStart: (_) => widget.onInteractionStart?.call(),
          onChanged: widget.enabled && duration > 0
              ? (double value) => setState(() => _preview = value)
              : null,
          onChangeEnd: (double value) {
            widget.onSeek(Duration(milliseconds: (value * duration).round()));
            setState(() => _preview = null);
            widget.onInteractionEnd?.call();
          },
        ),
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
