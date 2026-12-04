import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/duration_format.dart';
import '../../../library/domain/entities/media_file.dart';
import '../../domain/entities/track_info.dart';
import '../../domain/utils/playback_rates.dart';
import '../providers/player_providers.dart';

/// Translucent floating HUD pill shown briefly during VLC-style touch gestures.
class VlcHudPill extends StatelessWidget {
  const VlcHudPill({
    required this.icon,
    required this.label,
    this.progress,
    this.boost = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final double? progress;
  final bool boost;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: const Color(0xB8121216),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
              width: 1,
            ),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    icon,
                    color: boost
                        ? const Color(0xFFFF8C00)
                        : AppColors.primaryText,
                    size: 22,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    label,
                    style: AppTextStyles.title.copyWith(
                      color: boost
                          ? const Color(0xFFFF8C00)
                          : AppColors.primaryText,
                    ),
                  ),
                ],
              ),
              if (progress != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: 140,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: progress!.clamp(0.0, 1.0),
                      minHeight: 5,
                      backgroundColor: Colors.white24,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        boost ? const Color(0xFFFF8C00) : AppColors.accent,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Mobile/desktop VLC-inspired control center sheet with speed, EQ, audio/sub
/// sync delays, external subtitle picker, A-B loop, sleep timer & bookmarks.
class VlcControlCenterSheet extends ConsumerWidget {
  const VlcControlCenterSheet({
    required this.episodes,
    required this.onSelectEpisode,
    super.key,
  });

  final List<MediaFile> episodes;
  final void Function(MediaFile file) onSelectEpisode;

  Future<void> _pickSubtitleFile(BuildContext context, WidgetRef ref) async {
    final List<PlatformFile> picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['srt', 'vtt', 'ass', 'ssa', 'sub'],
    );
    final String? path = picked.isEmpty ? null : picked.first.path;
    if (path == null || path.isEmpty) return;
    await ref
        .read(playerControllerProvider.notifier)
        .loadExternalSubtitle(path);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PlayerUiState uiState = ref.watch(playerControllerProvider);
    final PlayerNotifier notifier = ref.read(playerControllerProvider.notifier);
    final playback = uiState.playback;

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (BuildContext context, ScrollController scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppSpacing.radiusXl),
            ),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: <Widget>[
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text('Player Tools', style: AppTextStyles.headline),
              const SizedBox(height: AppSpacing.lg),

              // Speed slider + presets
              _SectionTitle(
                'Playback Speed',
                trailing: '${playback.rate.toStringAsFixed(2)}x',
              ),
              Slider(
                value: playback.rate.clamp(0.25, 3.0),
                min: 0.25,
                max: 3.0,
                divisions: 11,
                activeColor: AppColors.accent,
                onChanged: (double v) =>
                    notifier.setRate(double.parse(v.toStringAsFixed(2))),
              ),
              Wrap(
                spacing: AppSpacing.sm,
                children: kPlaybackRates.map((double r) {
                  final bool active = (playback.rate - r).abs() < 0.01;
                  return ChoiceChip(
                    label: Text('${r}x'),
                    selected: active,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.card,
                    labelStyle: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryText,
                    ),
                    onSelected: (_) => notifier.setRate(r),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Volume boost (up to 150%) & brightness
              _SectionTitle(
                'Volume & Boost',
                trailing: '${(playback.volume * 100).round()}%',
              ),
              Slider(
                value: playback.volume.clamp(0.0, 1.5),
                min: 0.0,
                max: 1.5,
                divisions: 30,
                activeColor: playback.volume > 1.0
                    ? const Color(0xFFFF8C00)
                    : AppColors.accent,
                onChanged: (double v) => notifier.setVolume(v),
              ),
              _SectionTitle(
                'Brightness',
                trailing: '${(uiState.brightness * 100).round()}%',
              ),
              Slider(
                value: uiState.brightness,
                min: 0.25,
                max: 1.0,
                divisions: 15,
                activeColor: AppColors.accent,
                onChanged: notifier.setBrightness,
              ),
              const SizedBox(height: AppSpacing.md),

              // Equalizer Presets
              const _SectionTitle('Audio Equalizer'),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: EqualizerPreset.values.map((EqualizerPreset preset) {
                  final bool selected = playback.equalizerPreset == preset;
                  return ChoiceChip(
                    label: Text(preset.label),
                    selected: selected,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.card,
                    labelStyle: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryText,
                    ),
                    onSelected: (_) => notifier.setEqualizerPreset(preset),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Audio & Subtitle Sync Delay
              _DelayRow(
                title: 'Audio Delay',
                delayMs: playback.audioDelayMs,
                stepMs: 50,
                onChange: notifier.setAudioDelay,
              ),
              const SizedBox(height: AppSpacing.sm),
              _DelayRow(
                title: 'Subtitle Delay',
                delayMs: playback.subtitleDelayMs,
                stepMs: 100,
                onChange: notifier.setSubtitleDelay,
              ),
              const SizedBox(height: AppSpacing.md),

              // External subtitle file picker
              OutlinedButton.icon(
                onPressed: () => _pickSubtitleFile(context, ref),
                icon: const Icon(Icons.subtitles_outlined, size: 18),
                label: const Text(
                  'Load External Subtitle (.srt / .vtt / .ass)',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryText,
                  side: const BorderSide(color: Colors.white24),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Repeat & A-B Loop
              const _SectionTitle('Repeat & A–B Loop'),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  FilterChip(
                    label: const Text('Loop Video'),
                    selected: playback.loopOne,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.card,
                    labelStyle: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryText,
                    ),
                    onSelected: (_) => notifier.toggleLoopOne(),
                  ),
                  ActionChip(
                    label: Text(
                      uiState.abLoopStart == null
                          ? 'Set A'
                          : uiState.abLoopEnd == null
                          ? 'Set B (A=${formatDuration(uiState.abLoopStart!)})'
                          : 'A ${formatDuration(uiState.abLoopStart!)} – B ${formatDuration(uiState.abLoopEnd!)}',
                    ),
                    backgroundColor: uiState.hasAbLoop
                        ? AppColors.accent
                        : AppColors.card,
                    labelStyle: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryText,
                    ),
                    onPressed: notifier.setAbLoopPoint,
                  ),
                  if (uiState.abLoopStart != null)
                    ActionChip(
                      label: const Text('Clear A–B'),
                      backgroundColor: AppColors.card,
                      labelStyle: AppTextStyles.caption.copyWith(
                        color: AppColors.primaryText,
                      ),
                      onPressed: notifier.clearAbLoop,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Sleep Timer
              _SectionTitle(
                'Sleep Timer',
                trailing: uiState.sleepAtEndOfVideo
                    ? 'End of video'
                    : uiState.sleepTimerRemaining != null
                    ? formatDuration(uiState.sleepTimerRemaining!)
                    : 'Off',
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  ChoiceChip(
                    label: const Text('Off'),
                    selected: !uiState.hasSleepTimer,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.card,
                    labelStyle: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryText,
                    ),
                    onSelected: (_) => notifier.setSleepTimer(null),
                  ),
                  for (final int mins in <int>[15, 30, 60])
                    ChoiceChip(
                      label: Text('${mins}m'),
                      selected: false,
                      backgroundColor: AppColors.card,
                      labelStyle: AppTextStyles.caption.copyWith(
                        color: AppColors.primaryText,
                      ),
                      onSelected: (_) =>
                          notifier.setSleepTimer(Duration(minutes: mins)),
                    ),
                  ChoiceChip(
                    label: const Text('End of video'),
                    selected: uiState.sleepAtEndOfVideo,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.card,
                    labelStyle: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryText,
                    ),
                    onSelected: (_) =>
                        notifier.setSleepTimer(null, atEnd: true),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Chapter Bookmarks
              Row(
                children: <Widget>[
                  const Text('Bookmarks', style: AppTextStyles.title),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: notifier.addBookmark,
                    icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                    label: Text(
                      'Pin ${formatDuration(playback.position)}',
                      style: AppTextStyles.caption,
                    ),
                  ),
                ],
              ),
              if (uiState.bookmarks.isNotEmpty)
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: uiState.bookmarks
                      .map(
                        (Duration mark) => InputChip(
                          label: Text(formatDuration(mark)),
                          backgroundColor: AppColors.card,
                          labelStyle: AppTextStyles.caption.copyWith(
                            color: AppColors.primaryText,
                          ),
                          onPressed: () {
                            notifier.seekTo(mark);
                            Navigator.of(context).pop();
                          },
                          onDeleted: () => notifier.removeBookmark(mark),
                        ),
                      )
                      .toList(),
                ),

              // Quick Episode Switcher for TV shows
              if (episodes.length > 1) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                const _SectionTitle('Episodes'),
                const SizedBox(height: AppSpacing.xs),
                ...episodes.map((MediaFile ep) {
                  final bool current = ep.filePath == uiState.file?.filePath;
                  final String tag = ep.season != null && ep.episode != null
                      ? 'S${ep.season}E${ep.episode} · '
                      : '';
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      current ? Icons.equalizer : Icons.play_arrow,
                      color: current
                          ? AppColors.accent
                          : AppColors.secondaryText,
                    ),
                    title: Text(
                      '$tag${ep.displayName}',
                      style: AppTextStyles.body.copyWith(
                        color: current
                            ? AppColors.accent
                            : AppColors.primaryText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: current
                        ? null
                        : () {
                            Navigator.of(context).pop();
                            onSelectEpisode(ep);
                          },
                  );
                }),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// D-pad navigable right-side VLC tools drawer for Android TV.
class VlcTvToolsDrawer extends ConsumerWidget {
  const VlcTvToolsDrawer({
    required this.episodes,
    required this.onSelectEpisode,
    required this.onClose,
    super.key,
  });

  final List<MediaFile> episodes;
  final void Function(MediaFile file) onSelectEpisode;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PlayerUiState uiState = ref.watch(playerControllerProvider);
    final PlayerNotifier notifier = ref.read(playerControllerProvider.notifier);
    final playback = uiState.playback;

    return Container(
      width: 380,
      height: double.infinity,
      color: const Color(0xEB141414),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: FocusTraversalGroup(
        child: ListView(
          children: <Widget>[
            Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    'VLC Player Tools',
                    style: AppTextStyles.headline,
                  ),
                ),
                IconButton(
                  autofocus: true,
                  onPressed: onClose,
                  icon: const Icon(Icons.close, color: AppColors.primaryText),
                  tooltip: 'Close tools',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const _SectionTitle('Speed'),
            Wrap(
              spacing: AppSpacing.sm,
              children: kPlaybackRates.map((double rate) {
                final bool active = (playback.rate - rate).abs() < 0.01;
                return ChoiceChip(
                  label: Text('${rate}x'),
                  selected: active,
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.card,
                  onSelected: (_) => notifier.setRate(rate),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            const _SectionTitle('Equalizer'),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: EqualizerPreset.values.map((EqualizerPreset preset) {
                return ChoiceChip(
                  label: Text(preset.label),
                  selected: playback.equalizerPreset == preset,
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.card,
                  onSelected: (_) => notifier.setEqualizerPreset(preset),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            _DelayRow(
              title: 'Audio Delay',
              delayMs: playback.audioDelayMs,
              stepMs: 50,
              onChange: notifier.setAudioDelay,
            ),
            const SizedBox(height: AppSpacing.sm),
            _DelayRow(
              title: 'Subtitle Delay',
              delayMs: playback.subtitleDelayMs,
              stepMs: 100,
              onChange: notifier.setSubtitleDelay,
            ),
            const SizedBox(height: AppSpacing.md),
            const _SectionTitle('Repeat & Sleep'),
            Wrap(
              spacing: AppSpacing.sm,
              children: <Widget>[
                FilterChip(
                  label: const Text('Loop Video'),
                  selected: playback.loopOne,
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.card,
                  onSelected: (_) => notifier.toggleLoopOne(),
                ),
                ChoiceChip(
                  label: const Text('Sleep Off'),
                  selected: !uiState.hasSleepTimer,
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.card,
                  onSelected: (_) => notifier.setSleepTimer(null),
                ),
                ChoiceChip(
                  label: const Text('30m Sleep'),
                  selected: false,
                  backgroundColor: AppColors.card,
                  onSelected: (_) =>
                      notifier.setSleepTimer(const Duration(minutes: 30)),
                ),
              ],
            ),
            if (episodes.length > 1) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              const _SectionTitle('Episodes'),
              ...episodes.map((MediaFile ep) {
                final bool current = ep.filePath == uiState.file?.filePath;
                final String prefix = ep.season != null && ep.episode != null
                    ? 'S${ep.season}E${ep.episode} · '
                    : '';
                return ListTile(
                  dense: true,
                  selected: current,
                  selectedColor: AppColors.accent,
                  title: Text(
                    '$prefix${ep.displayName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: current
                      ? null
                      : () {
                          onClose();
                          onSelectEpisode(ep);
                        },
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(title, style: AppTextStyles.title),
        if (trailing != null) ...<Widget>[
          const Spacer(),
          Text(
            trailing!,
            style: AppTextStyles.caption.copyWith(color: AppColors.primaryText),
          ),
        ],
      ],
    );
  }
}

class _DelayRow extends StatelessWidget {
  const _DelayRow({
    required this.title,
    required this.delayMs,
    required this.stepMs,
    required this.onChange,
  });

  final String title;
  final int delayMs;
  final int stepMs;
  final Future<void> Function(int ms) onChange;

  @override
  Widget build(BuildContext context) {
    final String sign = delayMs > 0 ? '+' : '';
    return Row(
      children: <Widget>[
        Expanded(child: Text(title, style: AppTextStyles.body)),
        IconButton(
          onPressed: () => onChange(delayMs - stepMs),
          icon: const Icon(Icons.remove, size: 18),
          tooltip: 'Earlier',
        ),
        GestureDetector(
          onTap: () => onChange(0),
          child: SizedBox(
            width: 68,
            child: Text(
              '$sign${delayMs}ms',
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                color: delayMs == 0
                    ? AppColors.secondaryText
                    : AppColors.accent,
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: () => onChange(delayMs + stepMs),
          icon: const Icon(Icons.add, size: 18),
          tooltip: 'Later',
        ),
      ],
    );
  }
}
