import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/duration_format.dart';
import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../domain/entities/playback_state.dart';
import '../../domain/entities/track_info.dart';
import '../providers/player_providers.dart';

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
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => ref.read(playerControllerProvider.notifier).open(
            widget.file,
            widget.title,
          ),
    );
  }

  @override
  void dispose() {
    unawaited(ref.read(playerControllerProvider.notifier).close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PlayerUiState uiState = ref.watch(playerControllerProvider);
    final PlayerNotifier notifier =
        ref.read(playerControllerProvider.notifier);
    final PlaybackState playback = uiState.playback;
    final VideoController controller =
        ref.watch(playerServiceProvider).videoController;
    final SubtitleStyle style = playback.subtitleStyle;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        top: false,
        bottom: false,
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
                    const Text(
                      'Could not play this file.',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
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
            AnimatedOpacity(
              opacity: uiState.controlsVisible ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: IgnorePointer(
                ignoring: !uiState.controlsVisible,
                child: PlayerControlsOverlay(
                  uiState: uiState,
                  onBack: () => Navigator.of(context).pop(),
                  onTogglePlay: () => notifier.togglePlay(),
                  onSeekBy: (Duration offset) => notifier.seekBy(offset),
                  onSeekTo: (Duration position) =>
                      notifier.seekTo(position),
                  onSetRate: (double rate) => notifier.setRate(rate),
                  onSetAudioTrack: (String id) =>
                      notifier.setAudioTrack(id),
                  onSetSubtitleTrack: (String id) =>
                      notifier.setSubtitleTrack(id),
                  onSetFit: () => notifier.setFit(_nextFit(playback.fit)),
                  onEnterPip: () => notifier.enterPip(),
                  onOpenSubtitleStyle: () =>
                      _showSubtitleStyleSheet(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSubtitleStyleSheet(BuildContext context) {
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
    );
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

  static const List<double> _rates = <double>[0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  Widget _menuButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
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
    final String title =
        uiState.title?.title ?? uiState.file?.fileName ?? '';
    final bool hasAudio = playback.audioTracks.isNotEmpty;
    final bool hasSubtitles = playback.subtitleTracks.isNotEmpty;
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.md,
              left: AppSpacing.sm,
              right: AppSpacing.sm,
            ),
            child: Row(
              children: <Widget>[
                IconButton(
                  onPressed: onBack,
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
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              IconButton(
                onPressed: () =>
                    onSeekBy(const Duration(seconds: -10)),
                icon: const Icon(
                  Icons.replay_10,
                  color: AppColors.primaryText,
                  size: 40,
                ),
              ),
              const SizedBox(width: AppSpacing.xl),
              Container(
                decoration: const BoxDecoration(
                  color: Color(0x88000000),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: onTogglePlay,
                  icon: Icon(
                    playback.playing ? Icons.pause : Icons.play_arrow,
                    color: AppColors.primaryText,
                    size: 56,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xl),
              IconButton(
                onPressed: () =>
                    onSeekBy(const Duration(seconds: 10)),
                icon: const Icon(
                  Icons.forward_10,
                  color: AppColors.primaryText,
                  size: 40,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.md,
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
                      PopupMenuButton<double>(
                        color: AppColors.surface,
                        tooltip: 'Playback speed',
                        initialValue: playback.rate,
                        onSelected: onSetRate,
                        child: _menuButton(
                          icon: Icons.speed,
                          label: '${playback.rate}x',
                          onPressed: null,
                        ),
                        itemBuilder: (BuildContext context) {
                          return _rates
                              .map(
                                (double rate) => PopupMenuItem<double>(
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
                                      const SizedBox(width: AppSpacing.sm),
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
                      PopupMenuButton<String>(
                        color: AppColors.surface,
                        tooltip: 'Audio track',
                        enabled: hasAudio,
                        onSelected: onSetAudioTrack,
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
                                  if (playback.selectedAudioId == 'auto' ||
                                      playback.selectedAudioId == null)
                                    const Icon(
                                      Icons.check,
                                      size: 16,
                                      color: AppColors.accent,
                                    )
                                  else
                                    const SizedBox(width: 16),
                                  const SizedBox(width: AppSpacing.sm),
                                  const Text(
                                    'Auto',
                                    style: AppTextStyles.body,
                                  ),
                                ],
                              ),
                            ),
                            ...playback.audioTracks.map(
                              (TrackInfo track) => PopupMenuItem<String>(
                                value: track.id,
                                child: Row(
                                  children: <Widget>[
                                    if (playback.selectedAudioId == track.id)
                                      const Icon(
                                        Icons.check,
                                        size: 16,
                                        color: AppColors.accent,
                                      )
                                    else
                                      const SizedBox(width: 16),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Text(
                                        track.label,
                                        style: AppTextStyles.body,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ];
                        },
                      ),
                      PopupMenuButton<String>(
                        color: AppColors.surface,
                        tooltip: 'Subtitles',
                        enabled: hasSubtitles,
                        onSelected: onSetSubtitleTrack,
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
                                  if (playback.selectedSubtitleId == 'no' ||
                                      playback.selectedSubtitleId == null)
                                    const Icon(
                                      Icons.check,
                                      size: 16,
                                      color: AppColors.accent,
                                    )
                                  else
                                    const SizedBox(width: 16),
                                  const SizedBox(width: AppSpacing.sm),
                                  const Text(
                                    'Off',
                                    style: AppTextStyles.body,
                                  ),
                                ],
                              ),
                            ),
                            ...playback.subtitleTracks.map(
                              (TrackInfo track) => PopupMenuItem<String>(
                                value: track.id,
                                child: Row(
                                  children: <Widget>[
                                    if (playback.selectedSubtitleId ==
                                        track.id)
                                      const Icon(
                                        Icons.check,
                                        size: 16,
                                        color: AppColors.accent,
                                      )
                                    else
                                      const SizedBox(width: 16),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Text(
                                        track.label,
                                        style: AppTextStyles.body,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ];
                        },
                      ),
                      _menuButton(
                        icon: Icons.text_fields,
                        label: 'Style',
                        onPressed: onOpenSubtitleStyle,
                      ),
                      _menuButton(
                        icon: Icons.fit_screen,
                        label: playback.fit.label,
                        onPressed: onSetFit,
                      ),
                      if (uiState.pipAvailable)
                        _menuButton(
                          icon: Icons.picture_in_picture_alt,
                          label: 'PiP',
                          onPressed: onEnterPip,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SeekBar extends StatelessWidget {
  const _SeekBar({
    required this.position,
    required this.duration,
    required this.buffered,
    required this.onSeek,
    super.key,
  });

  final Duration position;
  final Duration duration;
  final Duration buffered;
  final void Function(Duration position) onSeek;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final double playedFraction = duration.inMilliseconds == 0
            ? 0
            : (position.inMilliseconds / duration.inMilliseconds)
                .clamp(0, 1)
                .toDouble();
        final double bufferedFraction = duration.inMilliseconds == 0
            ? 0
            : (buffered.inMilliseconds / duration.inMilliseconds)
                .clamp(0, 1)
                .toDouble();
        void seekFrom(double dx) {
          final double fraction = (dx / width).clamp(0, 1).toDouble();
          onSeek(
            Duration(
              milliseconds:
                  (fraction * duration.inMilliseconds).round(),
            ),
          );
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (TapDownDetails details) =>
              seekFrom(details.localPosition.dx),
          onHorizontalDragUpdate: (DragUpdateDetails details) =>
              seekFrom(details.localPosition.dx),
          child: SizedBox(
            height: 28,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: <Widget>[
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.progressTrack,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: bufferedFraction,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF888888),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: playedFraction,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Positioned(
                  left: (playedFraction * width - 7).clamp(0, width - 14),
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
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
    final SubtitleStyle style =
        ref.watch(playerControllerProvider).playback.subtitleStyle;
    final PlayerNotifier notifier =
        ref.read(playerControllerProvider.notifier);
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
              notifier.setSubtitleStyle(
                style.copyWith(bottomPadding: value),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
