import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../features/library/data/models/tmdb_models.dart';
import '../../../features/library/domain/entities/media_file.dart';
import '../../../features/library/domain/entities/media_title.dart';
import '../../../features/library/presentation/providers/library_providers.dart';
import '../../../features/playback/domain/entities/playback_progress.dart';
import '../../../features/playback/presentation/pages/player_page.dart';
import '../../../features/playback/presentation/providers/player_providers.dart';
import '../../../features/tv/presentation/pages/tv_details_page.dart';
import '../../../features/watchlist/domain/entities/watchlist_entry.dart';
import '../../../features/watchlist/presentation/providers/watchlist_providers.dart';
import '../device/tv_detection.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

Future<void> showTitleDetails(BuildContext context, MediaTitle title) {
  final bool isTv = ProviderScope.containerOf(context)
          .read(tvModeProvider)
          .value ??
      false;
  if (isTv) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => TvDetailsPage(title: title),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusXl),
      ),
    ),
    builder: (BuildContext context) {
      return TitleDetailsSheet(title: title);
    },
  );
}

class TitleDetailsSheet extends ConsumerWidget {
  const TitleDetailsSheet({required this.title, super.key});

  final MediaTitle title;

  bool get _isDemo => title.id.startsWith('demo:');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MediaTitle display = title.tmdbId == null
        ? title
        : ref
              .watch(
                titleDetailsProvider(
                  (tmdbId: title.tmdbId!, type: title.mediaType),
                ),
              )
              .value ??
          title;
    final List<WatchlistEntry> entries =
        ref.watch(watchlistProvider).value ?? <WatchlistEntry>[];
    final bool saved = title.tmdbId != null &&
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
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        top: AppSpacing.xl,
        bottom:
            AppSpacing.xl + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: SizedBox(
                    width: 72,
                    height: 108,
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
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(display.title, style: AppTextStyles.headline),
                      const SizedBox(height: AppSpacing.xs),
                      if (meta.isNotEmpty)
                        Text(meta, style: AppTextStyles.bodySecondary),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        display.rating > 0
                            ? '★ ${display.rating.toStringAsFixed(1)} · ${display.typeLabel}'
                            : display.typeLabel,
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (display.overview.isNotEmpty)
              Text(display.overview, style: AppTextStyles.body),
            if (display.cast.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              const Text('Cast', style: AppTextStyles.headline),
              const SizedBox(height: AppSpacing.sm),
              Text(
                display.cast.join(', '),
                style: AppTextStyles.bodySecondary,
              ),
            ],
            if (display.mediaType == MediaType.tv &&
                display.tmdbId != null) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              _TvSeasonsSection(
                tmdbId: display.tmdbId!,
                dbId: title.dbId,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            if (title.dbId != null)
              _PlaySection(dbId: title.dbId!, title: display),
            if (title.dbId != null) const SizedBox(height: AppSpacing.md),
            if (title.tmdbId != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => ref
                      .read(watchlistProvider.notifier)
                      .toggle(title),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: saved ? AppColors.card : AppColors.accent,
                    foregroundColor: AppColors.primaryText,
                    padding:
                        const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  icon: Icon(saved ? Icons.check : Icons.add, size: 18),
                  label: Text(
                    saved ? 'In My List' : 'Add to My List',
                    style: AppTextStyles.button,
                  ),
                ),
              ),
            if (_isDemo) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Demo title — import your own files to see real titles here.',
                style: AppTextStyles.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TvSeasonsSection extends ConsumerStatefulWidget {
  const _TvSeasonsSection({required this.tmdbId, required this.dbId});

  final int tmdbId;
  final int? dbId;

  @override
  ConsumerState<_TvSeasonsSection> createState() => _TvSeasonsSectionState();
}

class _TvSeasonsSectionState extends ConsumerState<_TvSeasonsSection> {
  int? _selectedSeason;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<TmdbSeason>> seasonsAsync =
        ref.watch(tvSeasonsProvider(widget.tmdbId));
    return seasonsAsync.when(
      data: (List<TmdbSeason> seasons) {
        if (seasons.isEmpty) {
          return const SizedBox.shrink();
        }
        final int selected =
            _selectedSeason ?? seasons.first.seasonNumber;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Seasons', style: AppTextStyles.headline),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: seasons.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (BuildContext context, int index) {
                  final TmdbSeason season = seasons[index];
                  final bool active = season.seasonNumber == selected;
                  return ChoiceChip(
                    label: Text('S${season.seasonNumber}'),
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
            const SizedBox(height: AppSpacing.sm),
            _EpisodeList(
              tmdbId: widget.tmdbId,
              season: selected,
              dbId: widget.dbId,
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

class _EpisodeList extends ConsumerWidget {
  const _EpisodeList({
    required this.tmdbId,
    required this.season,
    required this.dbId,
  });

  final int tmdbId;
  final int season;
  final int? dbId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<TmdbEpisode>> episodesAsync = ref.watch(
      seasonEpisodesProvider((tmdbId: tmdbId, season: season)),
    );
    final Map<int, PlaybackProgress> progressByFile =
        ref.watch(allProgressProvider).value ?? <int, PlaybackProgress>{};
    final List<MediaFile> files = dbId == null
        ? <MediaFile>[]
        : ref.watch(filesForTitleProvider(dbId!)).value ?? <MediaFile>[];
    return episodesAsync.when(
      data: (List<TmdbEpisode> episodes) {
        if (episodes.isEmpty) {
          return const Text(
            'No episode details for this season.',
            style: AppTextStyles.bodySecondary,
          );
        }
        return Column(
          children: episodes
              .map(
                (TmdbEpisode episode) {
                  final MediaFile? file = files.where(
                    (MediaFile f) =>
                        f.season == season &&
                        f.episode == episode.episodeNumber,
                  ).firstOrNull;
                  final PlaybackProgress? progress = file?.id == null
                      ? null
                      : progressByFile[file!.id!];
                  return _EpisodeTile(
                    episode: episode,
                    hasFile: file != null,
                    progress: progress,
                  );
                },
              )
              .toList(),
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

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({
    required this.episode,
    required this.hasFile,
    required this.progress,
  });

  final TmdbEpisode episode;
  final bool hasFile;
  final PlaybackProgress? progress;

  @override
  Widget build(BuildContext context) {
    final bool done = progress?.completed ?? false;
    final String stateLabel = !hasFile
        ? ''
        : progress == null
            ? 'Not watched'
            : done
                ? 'Watched'
                : 'In progress';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: CircleAvatar(
        backgroundColor: done ? AppColors.accent : AppColors.card,
        child: done
            ? const Icon(Icons.check, size: 16, color: Colors.white)
            : Text(
                '${episode.episodeNumber}',
                style: AppTextStyles.body,
              ),
      ),
      title: Text(
        episode.name.isEmpty
            ? 'Episode ${episode.episodeNumber}'
            : episode.name,
        style: AppTextStyles.body,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (episode.runtimeMinutes != null || stateLabel.isNotEmpty)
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
              value: progress!.fraction,
              minHeight: 3,
              backgroundColor: AppColors.progressTrack,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.progressValue,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlaySection extends ConsumerWidget {
  const _PlaySection({required this.dbId, required this.title});

  final int dbId;
  final MediaTitle title;

  void _openPlayer(BuildContext context, MediaFile file) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            PlayerPage(file: file, title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<MediaFile>> filesAsync =
        ref.watch(filesForTitleProvider(dbId));
    return filesAsync.when(
      data: (List<MediaFile> files) {
        if (files.isEmpty) {
          return const SizedBox.shrink();
        }
        final MediaFile first = files.first;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openPlayer(context, first),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.primaryText,
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.md,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusMd,
                    ),
                  ),
                ),
                icon: const Icon(Icons.play_arrow, size: 18),
                label: const Text('Play', style: AppTextStyles.button),
              ),
            ),
            if (files.length > 1) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              ...files.map(
                (MediaFile file) {
                  final String label = <String>[
                    if (file.season != null && file.episode != null)
                      'S${file.season} E${file.episode}',
                    if (file.quality != null) file.quality!,
                    file.sizeLabel,
                  ].join(' · ');
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(
                      Icons.movie,
                      color: AppColors.secondaryText,
                    ),
                    title: Text(
                      file.fileName,
                      style: AppTextStyles.body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: label.isEmpty
                        ? null
                        : Text(label, style: AppTextStyles.caption),
                    onTap: () => _openPlayer(context, file),
                  );
                },
              ),
            ],
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
