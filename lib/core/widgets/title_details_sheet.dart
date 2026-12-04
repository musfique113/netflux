import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../features/library/domain/entities/media_file.dart';
import '../../../features/library/domain/entities/media_title.dart';
import '../../../features/library/domain/entities/show_episode_item.dart';
import '../../../features/library/domain/utils/filename_parser.dart';
import '../../../features/library/presentation/providers/import_providers.dart';
import '../../../features/library/presentation/providers/library_providers.dart';
import '../../../features/library/presentation/widgets/manual_match_dialog.dart';
import '../../../features/playback/domain/entities/playback_progress.dart';
import '../../../features/playback/presentation/pages/player_page.dart';
import '../../../features/playback/presentation/providers/player_providers.dart';
import '../../../features/profiles/presentation/widgets/personal_rating_section.dart';
import '../../../features/tv/presentation/pages/tv_details_page.dart';
import '../../../features/watchlist/domain/entities/watchlist_entry.dart';
import '../../../features/watchlist/presentation/providers/watchlist_providers.dart';
import '../device/tv_detection.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_format.dart';

/// Opens a full-screen Netflix-style title/show page (or [TvDetailsPage] on TV).
Future<void> showTitleDetails(BuildContext context, MediaTitle title) {
  final bool isTv =
      ProviderScope.containerOf(context).read(tvModeProvider).value ?? false;
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) =>
          isTv ? TvDetailsPage(title: title) : TitleDetailsPage(title: title),
    ),
  );
}

/// Full-screen Netflix-style details page for both TV shows and movies,
/// organized locally by `S1, S2, ...` and `S1E1, S1E2, ...` without requiring
/// TMDB connectivity.
class TitleDetailsPage extends StatelessWidget {
  const TitleDetailsPage({required this.title, super.key});

  final MediaTitle title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _TitleDetailsContent(title: title, fullScreen: true),
    );
  }
}

/// Modal-compatible wrapper preserved for direct callers.
class TitleDetailsSheet extends StatelessWidget {
  const TitleDetailsSheet({required this.title, super.key});

  final MediaTitle title;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: _TitleDetailsContent(title: title, fullScreen: false),
      ),
    );
  }
}

class _TitleDetailsContent extends ConsumerWidget {
  const _TitleDetailsContent({required this.title, required this.fullScreen});

  final MediaTitle title;
  final bool fullScreen;

  bool get _isDemo => title.id.startsWith('demo:');

  void _openPlayer(BuildContext context, MediaFile file, MediaTitle display) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            PlayerPage(file: file, title: display),
      ),
    );
  }

  MediaFile? _pickSmartFile(
    List<MediaFile> files,
    Map<int, PlaybackProgress> allProgress,
  ) {
    if (files.isEmpty) return null;
    final List<MediaFile> sorted = List<MediaFile>.from(files)
      ..sort((MediaFile a, MediaFile b) {
        final int seasonCmp = (a.season ?? 1).compareTo(b.season ?? 1);
        if (seasonCmp != 0) return seasonCmp;
        final int epCmp = (a.episode ?? 9999).compareTo(b.episode ?? 9999);
        if (epCmp != 0) return epCmp;
        return a.displayName.compareTo(b.displayName);
      });
    final List<MediaFile> available = sorted
        .where((MediaFile f) => f.isAvailable)
        .toList();
    final List<MediaFile> pool = available.isNotEmpty ? available : sorted;

    for (final MediaFile f in pool) {
      final PlaybackProgress? p = f.id == null ? null : allProgress[f.id!];
      if (p != null && p.resumable) {
        return f;
      }
    }
    for (final MediaFile f in pool) {
      final PlaybackProgress? p = f.id == null ? null : allProgress[f.id!];
      if (p == null || !p.completed) {
        return f;
      }
    }
    return pool.first;
  }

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

    final List<WatchlistEntry> watchlist =
        ref.watch(watchlistProvider).value ?? <WatchlistEntry>[];
    final bool saved =
        title.tmdbId != null &&
        watchlist.any(
          (WatchlistEntry entry) =>
              entry.tmdbId == title.tmdbId &&
              entry.mediaType == title.mediaType,
        );

    final List<MediaFile> localFiles = title.dbId == null
        ? const <MediaFile>[]
        : (ref.watch(filesForTitleProvider(title.dbId!)).value ??
              const <MediaFile>[]);
    final Map<int, PlaybackProgress> allProgress =
        ref.watch(allProgressProvider).value ?? <int, PlaybackProgress>{};
    final MediaFile? smartFile = _pickSmartFile(localFiles, allProgress);
    final PlaybackProgress? smartProgress = smartFile?.id == null
        ? null
        : allProgress[smartFile!.id!];
    final bool smartDone = smartProgress?.completed ?? false;

    final int? smartSeason = smartFile?.season;

    final Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _HeroHeader(
          display: display,
          fullScreen: fullScreen,
          localFileCount: localFiles.length,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (smartFile != null) ...<Widget>[
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: smartFile.isAvailable
                        ? () => _openPlayer(context, smartFile, display)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      disabledBackgroundColor: AppColors.card,
                      disabledForegroundColor: AppColors.secondaryText,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusSm,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow, size: 24),
                    label: Text(
                      _primaryPlayLabel(
                        display: display,
                        file: smartFile,
                        progress: smartProgress,
                      ),
                      style: AppTextStyles.button.copyWith(
                        color: smartFile.isAvailable
                            ? Colors.black
                            : AppColors.secondaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (title.tmdbId != null)
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        ref.read(watchlistProvider.notifier).toggle(title),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.card,
                      foregroundColor: AppColors.primaryText,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusSm,
                        ),
                      ),
                    ),
                    icon: Icon(saved ? Icons.check : Icons.add, size: 20),
                    label: Text(
                      saved ? 'In My List' : 'My List',
                      style: AppTextStyles.button,
                    ),
                  ),
                ),
              if (smartFile != null && smartFile.id != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                _ActionStrip(
                  file: smartFile,
                  title: display,
                  isWatched: smartDone,
                  onToggleWatched: () => markFileWatchedState(
                    ref,
                    file: smartFile,
                    watched: !smartDone,
                  ),
                ),
              ],
              if (display.overview.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Text(display.overview, style: AppTextStyles.body),
              ],
              if (display.cast.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Cast: ${display.cast.take(6).join(', ')}',
                  style: AppTextStyles.caption,
                ),
              ],
              if (display.releaseDate != null &&
                  display.releaseDate!.length > 4) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Release: ${formatUpcomingDate(display.releaseDate)}',
                  style: AppTextStyles.caption,
                ),
              ],
              if (!_isDemo) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                PersonalRatingSection(title: display),
              ],
              if (display.mediaType == MediaType.tv &&
                  (title.dbId != null || display.tmdbId != null)) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                _LocalFirstSeasonsSection(
                  dbId: title.dbId,
                  tmdbId: display.tmdbId,
                  title: display,
                  initialSeason: smartSeason,
                ),
              ],
              if (display.mediaType != MediaType.tv &&
                  localFiles.length > 1) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                const Text('Local Versions', style: AppTextStyles.headline),
                const SizedBox(height: AppSpacing.xs),
                ...localFiles.map(
                  (MediaFile f) => _VersionTile(
                    file: f,
                    title: display,
                    progress: f.id == null ? null : allProgress[f.id!],
                    onTap: () => _openPlayer(context, f, display),
                  ),
                ),
              ],
              if (_isDemo) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Demo title — import your own files to see real titles here.',
                  style: AppTextStyles.caption,
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ],
    );

    if (!fullScreen) return body;
    return CustomScrollView(slivers: <Widget>[SliverToBoxAdapter(child: body)]);
  }

  String _primaryPlayLabel({
    required MediaTitle display,
    required MediaFile file,
    required PlaybackProgress? progress,
  }) {
    if (!file.isAvailable) {
      return 'File ${file.fileStatus.name}';
    }
    final bool resumable = progress != null && progress.resumable;
    if (display.mediaType == MediaType.tv) {
      final int s = file.season ?? 1;
      final String epPart = file.episode != null ? 'E${file.episode}' : '';
      return resumable ? 'Resume S$s$epPart' : 'Play S$s$epPart';
    }
    return resumable ? 'Resume' : 'Play';
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.display,
    required this.fullScreen,
    required this.localFileCount,
  });

  final MediaTitle display;
  final bool fullScreen;
  final int localFileCount;

  @override
  Widget build(BuildContext context) {
    final String? artUrl = display.backdropUrl ?? display.posterUrl;
    final Color tint = Color(display.posterColor ?? 0xFFE50914);
    final List<String> pills = <String>[
      display.typeLabel,
      if (display.year != null) display.year.toString(),
      if (display.mediaType == MediaType.tv && (display.seasonCount ?? 0) > 0)
        '${display.seasonCount} ${display.seasonCount == 1 ? 'Season' : 'Seasons'}'
      else if (display.durationLabel.isNotEmpty)
        display.durationLabel,
      if (localFileCount > 0)
        '$localFileCount ${localFileCount == 1 ? 'file' : 'files'}',
      if (display.rating > 0) '★ ${display.rating.toStringAsFixed(1)}',
    ];

    return Stack(
      children: <Widget>[
        Container(
          height: fullScreen ? 280 : 180,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                tint.withValues(alpha: 0.45),
                AppColors.surface,
                AppColors.background,
              ],
            ),
          ),
          child: artUrl != null
              ? CachedNetworkImage(
                  imageUrl: artUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => const SizedBox.shrink(),
                  errorWidget: (_, _, _) => const SizedBox.shrink(),
                )
              : Center(
                  child: Icon(
                    display.mediaType == MediaType.tv
                        ? Icons.tv
                        : Icons.movie_creation_outlined,
                    size: 72,
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Colors.black.withValues(alpha: 0.55),
                  Colors.transparent,
                  AppColors.background.withValues(alpha: 0.92),
                  AppColors.background,
                ],
                stops: const <double>[0.0, 0.35, 0.78, 1.0],
              ),
            ),
          ),
        ),
        if (fullScreen)
          Positioned(
            top: MediaQuery.of(context).padding.top + AppSpacing.xs,
            left: AppSpacing.xs,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withValues(alpha: 0.55),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        Positioned(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          bottom: AppSpacing.md,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (display.tmdbId == null && !display.id.startsWith('demo:'))
                Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    'LOCAL LIBRARY',
                    style: AppTextStyles.meta.copyWith(
                      color: AppColors.primaryText,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
              Text(
                display.title,
                style: AppTextStyles.display.copyWith(fontSize: 26),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: pills
                    .map(
                      (String label) => Text(
                        label,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primaryText.withValues(alpha: 0.8),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionStrip extends StatelessWidget {
  const _ActionStrip({
    required this.file,
    required this.title,
    required this.isWatched,
    required this.onToggleWatched,
  });

  final MediaFile file;
  final MediaTitle title;
  final bool isWatched;
  final VoidCallback onToggleWatched;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        _StripButton(
          icon: isWatched ? Icons.check_circle : Icons.check_circle_outline,
          label: isWatched ? 'Watched' : 'Mark watched',
          highlighted: isWatched,
          onTap: onToggleWatched,
        ),
        const SizedBox(width: AppSpacing.xl),
        _StripButton(
          icon: Icons.tune,
          label: 'Fix match',
          onTap: () => showManualMatchDialog(
            context,
            ImportedFileEntry(
              file: file,
              parsed: parseMediaPath(file.relativePath ?? file.fileName),
              matched: title.tmdbId != null,
              matchedTitle: title,
            ),
          ),
        ),
      ],
    );
  }
}

class _StripButton extends StatelessWidget {
  const _StripButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final Color color = highlighted
        ? AppColors.accent
        : AppColors.secondaryText;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.caption.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

class _LocalFirstSeasonsSection extends ConsumerStatefulWidget {
  const _LocalFirstSeasonsSection({
    required this.dbId,
    required this.tmdbId,
    required this.title,
    this.initialSeason,
  });

  final int? dbId;
  final int? tmdbId;
  final MediaTitle title;
  final int? initialSeason;

  @override
  ConsumerState<_LocalFirstSeasonsSection> createState() =>
      _LocalFirstSeasonsSectionState();
}

class _LocalFirstSeasonsSectionState
    extends ConsumerState<_LocalFirstSeasonsSection> {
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
        final List<int> availableNums = seasons
            .map((ShowSeasonSummary s) => s.seasonNumber)
            .toList();
        final int selected =
            (_selectedSeason != null &&
                availableNums.contains(_selectedSeason!))
            ? _selectedSeason!
            : (widget.initialSeason != null &&
                  availableNums.contains(widget.initialSeason!))
            ? widget.initialSeason!
            : seasons.first.seasonNumber;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Text('Episodes', style: AppTextStyles.headline),
                const Spacer(),
                Text(
                  '${seasons.length} ${seasons.length == 1 ? 'Season' : 'Seasons'}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: seasons.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (BuildContext context, int index) {
                  final ShowSeasonSummary season = seasons[index];
                  final bool isSelected = season.seasonNumber == selected;
                  final String label = season.localCount > 0
                      ? '${season.shortLabel} (${season.localCount})'
                      : season.shortLabel;
                  return ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.card,
                    labelStyle: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryText,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                    onSelected: (_) {
                      setState(() => _selectedSeason = season.seasonNumber);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _EpisodeList(
              dbId: widget.dbId,
              tmdbId: widget.tmdbId,
              seasonNumber: selected,
              title: widget.title,
            ),
          ],
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _EpisodeList extends ConsumerWidget {
  const _EpisodeList({
    required this.dbId,
    required this.tmdbId,
    required this.seasonNumber,
    required this.title,
  });

  final int? dbId;
  final int? tmdbId;
  final int seasonNumber;
  final MediaTitle title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ShowEpisodeItem>> episodesAsync = ref.watch(
      showSeasonEpisodesProvider((
        dbId: dbId,
        tmdbId: tmdbId,
        season: seasonNumber,
      )),
    );
    final Map<int, PlaybackProgress> allProgress =
        ref.watch(allProgressProvider).value ?? <int, PlaybackProgress>{};

    return episodesAsync.when(
      data: (List<ShowEpisodeItem> episodes) {
        if (episodes.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Text(
              'No episodes found in this season.',
              style: AppTextStyles.caption,
            ),
          );
        }
        return Column(
          children: episodes.map((ShowEpisodeItem episode) {
            final MediaFile? file = episode.localFile;
            final PlaybackProgress? progress = file?.id == null
                ? null
                : allProgress[file!.id!];
            return _EpisodeCard(
              episode: episode,
              progress: progress,
              onPlay: file != null && file.isAvailable
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) =>
                              PlayerPage(file: file, title: title),
                        ),
                      );
                    }
                  : null,
              onToggleWatched: file?.id != null
                  ? () => markFileWatchedState(
                      ref,
                      file: file!,
                      watched: !(progress?.completed ?? false),
                    )
                  : null,
            );
          }).toList(),
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _EpisodeCard extends StatelessWidget {
  const _EpisodeCard({
    required this.episode,
    required this.progress,
    this.onPlay,
    this.onToggleWatched,
  });

  final ShowEpisodeItem episode;
  final PlaybackProgress? progress;
  final VoidCallback? onPlay;
  final VoidCallback? onToggleWatched;

  @override
  Widget build(BuildContext context) {
    final MediaFile? file = episode.localFile;
    final bool available = file != null && file.isAvailable;
    final bool done = progress?.completed ?? false;
    final double fraction = progress?.fraction ?? 0.0;
    final String meta = <String>[
      if (episode.runtimeMinutes != null) '${episode.runtimeMinutes}m',
      if (file?.quality != null) file!.quality!,
      if (file != null) file.sizeLabel,
      if (file == null)
        episode.airDate != null && episode.airDate!.isNotEmpty
            ? 'Airs ${formatUpcomingDate(episode.airDate)}'
            : 'Not on device',
    ].join(' · ');

    return InkWell(
      onTap: onPlay,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  child: SizedBox(
                    width: 118,
                    height: 68,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        if (episode.stillUrl != null)
                          CachedNetworkImage(
                            imageUrl: episode.stillUrl!,
                            fit: BoxFit.cover,
                            placeholder: (_, _) =>
                                Container(color: AppColors.card),
                            errorWidget: (_, _, _) =>
                                Container(color: AppColors.card),
                          )
                        else
                          Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: <Color>[
                                  Color(0xFF282828),
                                  AppColors.card,
                                ],
                              ),
                            ),
                            child: Center(
                              child: Text(
                                episode.code,
                                style: AppTextStyles.meta.copyWith(
                                  color: AppColors.secondaryText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        if (available)
                          Center(
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  width: 1.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.play_arrow,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        if (fraction > 0 || done)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: LinearProgressIndicator(
                              value: done ? 1.0 : fraction,
                              minHeight: 3,
                              backgroundColor: Colors.black54,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.accent,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${episode.episodeNumber}. ${episode.title}',
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: available
                              ? AppColors.primaryText
                              : AppColors.secondaryText,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${episode.code}${meta.isEmpty ? '' : ' · $meta'}',
                        style: AppTextStyles.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (onToggleWatched != null)
                  IconButton(
                    icon: Icon(
                      done ? Icons.check_circle : Icons.check_circle_outline,
                      size: 20,
                      color: done ? AppColors.accent : AppColors.secondaryText,
                    ),
                    tooltip: done ? 'Mark unwatched' : 'Mark watched',
                    onPressed: onToggleWatched,
                  ),
              ],
            ),
            if (episode.overview.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              Text(
                episode.overview,
                style: AppTextStyles.caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _VersionTile extends StatelessWidget {
  const _VersionTile({
    required this.file,
    required this.title,
    required this.progress,
    required this.onTap,
  });

  final MediaFile file;
  final MediaTitle title;
  final PlaybackProgress? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool done = progress?.completed ?? false;
    final String label = <String>[
      if (file.quality != null) file.quality!,
      file.sizeLabel,
      if (!file.isAvailable) file.fileStatus.name.toUpperCase(),
      if (done) 'Watched',
    ].join(' · ');

    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      enabled: file.isAvailable,
      leading: Icon(
        file.isAvailable ? Icons.movie : Icons.warning_amber,
        color: file.isAvailable ? AppColors.secondaryText : AppColors.accent,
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
      trailing: file.id == null
          ? null
          : IconButton(
              icon: const Icon(
                Icons.tune,
                size: 18,
                color: AppColors.secondaryText,
              ),
              tooltip: 'Fix match',
              onPressed: () => showManualMatchDialog(
                context,
                ImportedFileEntry(
                  file: file,
                  parsed: parseMediaPath(file.relativePath ?? file.fileName),
                  matched: title.tmdbId != null,
                  matchedTitle: title,
                ),
              ),
            ),
      onTap: file.isAvailable ? onTap : null,
    );
  }
}
