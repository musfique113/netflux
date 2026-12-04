import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_format.dart';
import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/domain/entities/show_episode_item.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../playback/domain/entities/playback_progress.dart';
import '../../../playback/presentation/pages/player_page.dart';
import '../../../playback/presentation/providers/player_providers.dart';
import '../../../profiles/presentation/widgets/personal_rating_section.dart';
import '../../../watchlist/domain/entities/watchlist_entry.dart';
import '../../../watchlist/presentation/providers/watchlist_providers.dart';
import '../widgets/tv_focusable.dart';

class TvDetailsPage extends ConsumerWidget {
  const TvDetailsPage({required this.title, super.key});

  final MediaTitle title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MediaTitle display = title.tmdbId == null
        ? title
        : ref
                  .watch(
                    titleDetailsProvider((
                      tmdbId: title.tmdbId!,
                      type: title.mediaType,
                    )),
                  )
                  .value ??
              title;
    final List<WatchlistEntry> entries =
        ref.watch(watchlistProvider).value ?? <WatchlistEntry>[];
    final bool saved =
        title.tmdbId != null &&
        entries.any(
          (WatchlistEntry entry) =>
              entry.tmdbId == title.tmdbId &&
              entry.mediaType == title.mediaType,
        );
    final String meta = <String>[
      if (display.year != null) display.year.toString(),
      if (display.genre.isNotEmpty) display.genre,
      if (display.durationLabel.isNotEmpty) display.durationLabel,
    ].join(' · ');
    final bool isDemo = title.id.startsWith('demo:');
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (display.backdropUrl != null)
            CachedNetworkImage(
              imageUrl: display.backdropUrl!,
              fit: BoxFit.cover,
              placeholder: (_, _) => Container(color: AppColors.background),
              errorWidget: (_, _, _) => Container(color: AppColors.background),
            ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[
                  Color(0xF2141414),
                  Color(0xCC141414),
                  Color(0x66141414),
                ],
                stops: <double>[0.0, 0.55, 1.0],
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxl,
              vertical: AppSpacing.xxl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                        child: SizedBox(
                          width: 180,
                          height: 270,
                          child: display.posterUrl == null
                              ? Container(
                                  color: Color(
                                    display.posterColor ?? 0xFF2A2A2A,
                                  ),
                                  child: Center(
                                    child: Text(
                                      display.title.isEmpty
                                          ? '?'
                                          : display.title[0],
                                      style: AppTextStyles.posterInitial,
                                    ),
                                  ),
                                )
                              : CachedNetworkImage(
                                  imageUrl: display.posterUrl!,
                                  fit: BoxFit.cover,
                                  placeholder: (_, _) => Container(
                                    color: Color(
                                      display.posterColor ?? 0xFF2A2A2A,
                                    ),
                                  ),
                                  errorWidget: (_, _, _) => Container(
                                    color: Color(
                                      display.posterColor ?? 0xFF2A2A2A,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(display.title, style: AppTextStyles.tvDisplay),
                            const SizedBox(height: AppSpacing.sm),
                            if (meta.isNotEmpty)
                              Text(meta, style: AppTextStyles.bodySecondary),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              display.rating > 0
                                  ? '★ ${display.rating.toStringAsFixed(1)}/10 TMDB'
                                        '${display.voteCount > 0 ? ' (${display.voteCount} votes)' : ''}'
                                        ' · ${display.typeLabel}'
                                  : display.typeLabel,
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (display.overview.isNotEmpty)
                    Text(display.overview, style: AppTextStyles.body),
                  if (display.cast.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.lg),
                    const Text('Cast', style: AppTextStyles.tvHeadline),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      display.cast.join(', '),
                      style: AppTextStyles.bodySecondary,
                    ),
                  ],
                  if (!isDemo) ...<Widget>[
                    const SizedBox(height: AppSpacing.lg),
                    PersonalRatingSection(title: display),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: <Widget>[
                      if (title.dbId != null)
                        _TvDetailsPlayButton(dbId: title.dbId!, title: display),
                      if (title.dbId != null)
                        const SizedBox(width: AppSpacing.lg),
                      if (title.tmdbId != null)
                        _TvDetailsButton(
                          label: saved ? 'In My List' : 'Add to My List',
                          icon: saved ? Icons.check : Icons.add,
                          filled: !saved,
                          onSelect: () => ref
                              .read(watchlistProvider.notifier)
                              .toggle(title),
                        ),
                    ],
                  ),
                  if (display.mediaType == MediaType.tv &&
                      (display.tmdbId != null ||
                          title.dbId != null)) ...<Widget>[
                    const SizedBox(height: AppSpacing.xxl),
                    _TvSeasonsSection(
                      tmdbId: display.tmdbId,
                      dbId: title.dbId,
                      title: display,
                    ),
                  ],
                  if (title.dbId != null &&
                      display.mediaType != MediaType.tv) ...<Widget>[
                    const SizedBox(height: AppSpacing.xxl),
                    _TvFileList(dbId: title.dbId!, title: display),
                  ],
                  if (isDemo) ...<Widget>[
                    const SizedBox(height: AppSpacing.xl),
                    const Text(
                      'Demo title — import your own files to see real titles here.',
                      style: AppTextStyles.caption,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TvDetailsButton extends StatelessWidget {
  const _TvDetailsButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onSelect,
    this.autofocus = false,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onSelect;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      autofocus: autofocus,
      borderRadius: AppSpacing.radiusMd,
      onSelect: onSelect,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: filled ? AppColors.accent : AppColors.card,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 22, color: AppColors.primaryText),
            const SizedBox(width: AppSpacing.sm),
            Text(label, style: AppTextStyles.tvButton),
          ],
        ),
      ),
    );
  }
}

class _TvDetailsPlayButton extends ConsumerWidget {
  const _TvDetailsPlayButton({required this.dbId, required this.title});

  final int dbId;
  final MediaTitle title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<MediaFile>> filesAsync = ref.watch(
      filesForTitleProvider(dbId),
    );
    final List<MediaFile> files = filesAsync.value ?? <MediaFile>[];
    if (files.isEmpty) {
      return const SizedBox.shrink();
    }
    return _TvDetailsButton(
      label: 'Play',
      icon: Icons.play_arrow,
      filled: true,
      autofocus: true,
      onSelect: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) =>
                PlayerPage(file: files.first, title: title),
          ),
        );
      },
    );
  }
}

class _TvSeasonsSection extends ConsumerStatefulWidget {
  const _TvSeasonsSection({
    required this.tmdbId,
    required this.dbId,
    required this.title,
  });

  final int? tmdbId;
  final int? dbId;
  final MediaTitle title;

  @override
  ConsumerState<_TvSeasonsSection> createState() => _TvSeasonsSectionState();
}

class _TvSeasonsSectionState extends ConsumerState<_TvSeasonsSection> {
  int? _selectedSeason;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<ShowSeasonSummary>> seasonsAsync = ref.watch(
      showSeasonsProvider((dbId: widget.dbId, tmdbId: widget.tmdbId)),
    );
    return seasonsAsync.when(
      data: (List<ShowSeasonSummary> seasons) {
        if (seasons.isEmpty) {
          return const SizedBox.shrink();
        }
        final int selected =
            (_selectedSeason != null &&
                seasons.any(
                  (ShowSeasonSummary s) => s.seasonNumber == _selectedSeason,
                ))
            ? _selectedSeason!
            : seasons.first.seasonNumber;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Seasons', style: AppTextStyles.tvHeadline),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: seasons.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (BuildContext context, int index) {
                  final ShowSeasonSummary season = seasons[index];
                  final bool active = season.seasonNumber == selected;
                  final String label = season.localCount > 0
                      ? '${season.shortLabel} (${season.localCount})'
                      : season.shortLabel;
                  return ChoiceChip(
                    label: Text(label),
                    selected: active,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.card,
                    labelStyle: AppTextStyles.button,
                    onSelected: (_) {
                      setState(() {
                        _selectedSeason = season.seasonNumber;
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _TvEpisodeList(
              tmdbId: widget.tmdbId,
              season: selected,
              dbId: widget.dbId,
              title: widget.title,
            ),
          ],
        );
      },
      loading: () => const SizedBox(
        height: 24,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.accent,
            ),
          ),
        ),
      ),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _TvEpisodeList extends ConsumerWidget {
  const _TvEpisodeList({
    required this.tmdbId,
    required this.season,
    required this.dbId,
    required this.title,
  });

  final int? tmdbId;
  final int season;
  final int? dbId;
  final MediaTitle title;

  void _openPlayer(BuildContext context, MediaFile file) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => PlayerPage(file: file, title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ShowEpisodeItem>> episodesAsync = ref.watch(
      showSeasonEpisodesProvider((dbId: dbId, tmdbId: tmdbId, season: season)),
    );
    final Map<int, PlaybackProgress> progressByFile =
        ref.watch(allProgressProvider).value ?? <int, PlaybackProgress>{};
    return episodesAsync.when(
      data: (List<ShowEpisodeItem> episodes) {
        if (episodes.isEmpty) {
          return const Text(
            'No episode details for this season.',
            style: AppTextStyles.bodySecondary,
          );
        }
        return Column(
          children: episodes.map((ShowEpisodeItem episode) {
            final MediaFile? file = episode.localFile;
            final PlaybackProgress? progress = file?.id == null
                ? null
                : progressByFile[file!.id!];
            final bool done = progress?.completed ?? false;
            final bool available = file != null && file.isAvailable;
            final String stateLabel = file == null
                ? (episode.airDate != null
                      ? 'Not on device · Airs ${formatUpcomingDate(episode.airDate)}'
                      : 'Metadata only · Not on device')
                : !available
                ? 'File ${file.fileStatus.name}'
                : progress == null
                ? 'On device · Not watched'
                : done
                ? 'On device · Watched'
                : 'On device · In progress';
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: TvFocusable(
                borderRadius: AppSpacing.radiusMd,
                onSelect: !available ? null : () => _openPlayer(context, file),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Row(
                    children: <Widget>[
                      CircleAvatar(
                        backgroundColor: done
                            ? AppColors.accent
                            : AppColors.surface,
                        child: done
                            ? const Icon(
                                Icons.check,
                                size: 18,
                                color: Colors.white,
                              )
                            : Text(
                                episode.code,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.primaryText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              episode.title.isEmpty
                                  ? 'Episode ${episode.episodeNumber}'
                                  : episode.title,
                              style: AppTextStyles.body,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (episode.runtimeMinutes != null ||
                                stateLabel.isNotEmpty)
                              Text(
                                <String>[
                                  if (episode.runtimeMinutes != null)
                                    '${episode.runtimeMinutes}m',
                                  if (stateLabel.isNotEmpty) stateLabel,
                                ].join(' · '),
                                style: AppTextStyles.caption,
                              ),
                            if (progress != null) ...<Widget>[
                              const SizedBox(height: 4),
                              LinearProgressIndicator(
                                value: progress.fraction,
                                minHeight: 3,
                                backgroundColor: AppColors.progressTrack,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.progressValue,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (available)
                        const Icon(
                          Icons.play_circle_outline,
                          color: AppColors.secondaryText,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
      loading: () => const SizedBox(
        height: 24,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.accent,
            ),
          ),
        ),
      ),
      error: (_, _) => const Text(
        'Episodes could not be loaded.',
        style: AppTextStyles.bodySecondary,
      ),
    );
  }
}

class _TvFileList extends ConsumerWidget {
  const _TvFileList({required this.dbId, required this.title});

  final int dbId;
  final MediaTitle title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<MediaFile>> filesAsync = ref.watch(
      filesForTitleProvider(dbId),
    );
    return filesAsync.when(
      data: (List<MediaFile> files) {
        if (files.length <= 1) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Files', style: AppTextStyles.tvHeadline),
            const SizedBox(height: AppSpacing.sm),
            ...files.map((MediaFile file) {
              final String label = <String>[
                if (file.season != null && file.episode != null)
                  'S${file.season} E${file.episode}',
                if (file.quality != null) file.quality!,
                file.sizeLabel,
              ].join(' · ');
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: TvFocusable(
                  borderRadius: AppSpacing.radiusMd,
                  onSelect: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (BuildContext context) =>
                            PlayerPage(file: file, title: title),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.movie, color: AppColors.secondaryText),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                file.fileName,
                                style: AppTextStyles.body,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (label.isNotEmpty)
                                Text(label, style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
