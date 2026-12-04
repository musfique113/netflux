import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/duration_format.dart';
import '../../../../core/widgets/title_details_sheet.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/providers/shell_providers.dart';
import '../../../../core/widgets/upcoming_row.dart';
import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/domain/entities/upcoming_item.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../playback/domain/entities/continue_watching_item.dart';
import '../../../playback/domain/entities/history_item.dart';
import '../../../playback/domain/entities/playback_progress.dart';
import '../../../playback/presentation/pages/player_page.dart';
import '../../../playback/presentation/providers/player_providers.dart';
import '../../../watchlist/domain/entities/watchlist_entry.dart';
import '../../../watchlist/presentation/providers/watchlist_providers.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../home/presentation/widgets/featured_carousel.dart';
import '../widgets/tv_focusable.dart';
import '../widgets/tv_row.dart';

class TvHomePage extends ConsumerWidget {
  const TvHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<FeaturedLocalFile>> featuredAsync = ref.watch(
      localFeaturedFilesProvider,
    );
    final List<FeaturedLocalFile> featured =
        featuredAsync.value ?? <FeaturedLocalFile>[];
    final AsyncValue<List<MediaTitle>> libraryAsync = ref.watch(
      libraryTitlesProvider,
    );
    final List<MediaTitle> library = libraryAsync.value ?? <MediaTitle>[];
    final List<ContinueWatchingItem> continueWatching =
        ref.watch(continueWatchingProvider).value ?? <ContinueWatchingItem>[];
    final List<HistoryItem> history =
        ref.watch(playbackHistoryProvider).value ?? <HistoryItem>[];
    final List<MediaTitle> recentlyWatched = _recentlyWatchedTitles(history);
    final Map<int, PlaybackProgress> titleProgress =
        ref.watch(titleProgressProvider).value ?? <int, PlaybackProgress>{};
    final List<MediaTitle> libraryWithProgress = library.map((
      MediaTitle title,
    ) {
      final PlaybackProgress? progress = title.dbId == null
          ? null
          : titleProgress[title.dbId!];
      if (progress == null) {
        return title;
      }
      return title.copyWith(
        progress: progress.fraction,
        completed: progress.completed,
      );
    }).toList();
    final List<MediaTitle> recommendations =
        ref.watch(recommendationsProvider).value ?? <MediaTitle>[];
    final List<MediaTitle> recentlyAdded =
        ref.watch(recentlyAddedTitlesProvider).value ?? <MediaTitle>[];
    final List<UpcomingItem> upcoming =
        ref.watch(upcomingMediaProvider).value ?? <UpcomingItem>[];
    final List<MediaTitle> movies = libraryWithProgress
        .where((MediaTitle t) => t.mediaType == MediaType.movie)
        .toList();
    final List<MediaTitle> tvShows = libraryWithProgress
        .where((MediaTitle t) => t.mediaType == MediaType.tv)
        .toList();
    final List<MediaTitle> myList =
        (ref.watch(watchlistProvider).value ?? <WatchlistEntry>[])
            .map((WatchlistEntry entry) => entry.toMediaTitle())
            .toList();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (featured.isNotEmpty)
            FeaturedCarousel(
              height: 520,
              itemCount: featured.length,
              itemBuilder: (BuildContext context, int index) => _TvHero(
                title: featured[index].title,
                file: featured[index].file,
              ),
            )
          else if (featuredAsync.isLoading)
            const ShimmerHeroSkeleton(heroHeight: 520)
          else
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                children: <Widget>[
                  EmptyState(
                    icon: Icons.video_library_outlined,
                    title: featuredAsync.hasError
                        ? 'Could not load your library'
                        : 'Your library is empty',
                    message: 'Import videos from your device in Downloads to feature them here.',
                  ),
                  _TvHeroButton(
                    key: const ValueKey<String>('tv-empty-import'),
                    label: 'Open Downloads',
                    icon: Icons.folder_open,
                    filled: true,
                    onSelect: () => ref.read(shellNavProvider.notifier).goTo(2),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.xxl),
          if (continueWatching.isNotEmpty) ...<Widget>[
            _TvContinueWatchingRow(items: continueWatching),
            const SizedBox(height: AppSpacing.xxl),
          ],
          if (recentlyAdded.isNotEmpty) ...<Widget>[
            TvContentRow(title: 'Recently Added', titles: recentlyAdded),
            const SizedBox(height: AppSpacing.xxl),
          ],
          if (movies.isNotEmpty) ...<Widget>[
            TvContentRow(title: 'Movies', titles: movies),
            const SizedBox(height: AppSpacing.xxl),
          ],
          if (tvShows.isNotEmpty) ...<Widget>[
            TvContentRow(title: 'TV Shows', titles: tvShows),
            const SizedBox(height: AppSpacing.xxl),
          ],
          if (recentlyWatched.isNotEmpty) ...<Widget>[
            TvContentRow(title: 'Recently Watched', titles: recentlyWatched),
            const SizedBox(height: AppSpacing.xxl),
          ],
          if (history.isNotEmpty && recommendations.isNotEmpty) ...<Widget>[
            TvContentRow(title: 'Because you watched', titles: recommendations),
            const SizedBox(height: AppSpacing.xxl),
          ],
          if (upcoming.isNotEmpty) ...<Widget>[
            UpcomingRow(items: upcoming, posterWidth: 180),
            const SizedBox(height: AppSpacing.xxl),
          ],
          if (myList.isNotEmpty) ...<Widget>[
            TvContentRow(title: 'My List', titles: myList),
            const SizedBox(height: AppSpacing.xxl),
          ],
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

List<MediaTitle> _recentlyWatchedTitles(List<HistoryItem> history) {
  final List<MediaTitle> titles = <MediaTitle>[];
  final Set<String> seen = <String>{};
  for (final HistoryItem item in history) {
    final MediaTitle? title = item.title;
    if (title == null) {
      continue;
    }
    final String key = 'db:${title.dbId}';
    if (!seen.add(key)) {
      continue;
    }
    titles.add(
      title.copyWith(
        progress: item.progress.fraction,
        completed: item.progress.completed,
      ),
    );
    if (titles.length >= 10) {
      break;
    }
  }
  return titles;
}

class _TvHero extends ConsumerWidget {
  const _TvHero({required this.title, required this.file});

  final MediaTitle title;
  final MediaFile file;

  Color get _fallbackColor => Color(title.posterColor ?? 0xFF2A2A2A);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      if (title.year != null) title.year.toString(),
      if (title.genre.isNotEmpty) title.genre,
      if (title.durationLabel.isNotEmpty) title.durationLabel,
      if (title.rating > 0) '★ ${title.rating.toStringAsFixed(1)}',
    ].join(' · ');
    return Container(
      height: 520,
      width: double.infinity,
      color: _fallbackColor,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (title.backdropUrl != null)
            CachedNetworkImage(
              imageUrl: title.backdropUrl!,
              fit: BoxFit.cover,
              placeholder: (_, _) => Container(color: _fallbackColor),
              errorWidget: (_, _, _) => Container(color: _fallbackColor),
            ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[
                  Color(0xDD141414),
                  Color(0x88141414),
                  Color(0x00141414),
                ],
                stops: <double>[0.0, 0.45, 0.8],
              ),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Color(0x00000000),
                  Color(0x66000000),
                  AppColors.background,
                ],
                stops: <double>[0.5, 0.8, 1.0],
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.xxl,
            top: 120,
            width: (MediaQuery.sizeOf(context).width - 360).clamp(280.0, 720.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('FEATURED', style: AppTextStyles.meta),
                const SizedBox(height: AppSpacing.sm),
                Text(title.title, style: AppTextStyles.tvDisplay),
                const SizedBox(height: AppSpacing.sm),
                if (meta.isNotEmpty)
                  Text(meta, style: AppTextStyles.tvBodySecondary),
                const SizedBox(height: AppSpacing.md),
                Text(
                  title.overview,
                  style: AppTextStyles.tvBodySecondary,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: <Widget>[
                    _TvHeroButton(
                      label: 'Play',
                      icon: Icons.play_arrow,
                      filled: true,
                      onSelect: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) =>
                              PlayerPage(file: file, title: title),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    if (title.tmdbId != null)
                      _TvHeroButton(
                        key: const ValueKey<String>('tv-hero-mylist'),
                        label: saved ? 'In My List' : 'My List',
                        icon: saved ? Icons.check : Icons.add,
                        filled: !saved,
                        onSelect: () =>
                            ref.read(watchlistProvider.notifier).toggle(title),
                      ),
                    const SizedBox(width: AppSpacing.lg),
                    _TvHeroButton(
                      key: const ValueKey<String>('tv-hero-more-info'),
                      label: 'More Info',
                      icon: Icons.info_outline,
                      filled: false,
                      onSelect: () => showTitleDetails(context, title),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TvHeroButton extends StatelessWidget {
  const _TvHeroButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onSelect,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      borderRadius: AppSpacing.radiusMd,
      onSelect: onSelect,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: filled ? AppColors.accent : const Color(0xFF2A2A2A),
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

class _TvContinueWatchingRow extends StatelessWidget {
  const _TvContinueWatchingRow({required this.items});

  final List<ContinueWatchingItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Text('Continue Watching', style: AppTextStyles.tvHeadline),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 200 / AppSpacing.posterAspectRatio + 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.lg),
            itemBuilder: (BuildContext context, int index) {
              final ContinueWatchingItem item = items[index];
              final String? posterUrl = item.title?.posterUrl;
              final int remainingMs =
                  item.progress.durationMs - item.progress.positionMs;
              final String remaining = remainingMs > 0
                  ? '${formatDuration(Duration(milliseconds: remainingMs))} left'
                  : 'Almost done';
              return TvFocusable(
                onSelect: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          PlayerPage(file: item.file, title: item.title),
                    ),
                  );
                },
                child: SizedBox(
                  width: 200,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AspectRatio(
                        aspectRatio: AppSpacing.posterAspectRatio,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: <Widget>[
                              if (posterUrl != null)
                                CachedNetworkImage(
                                  imageUrl: posterUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (_, _) =>
                                      Container(color: AppColors.card),
                                  errorWidget: (_, _, _) => Container(
                                    color: AppColors.card,
                                    child: Center(
                                      child: Text(
                                        item.displayTitle.isEmpty
                                            ? '?'
                                            : item.displayTitle[0],
                                        style: AppTextStyles.posterInitial,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  color: AppColors.card,
                                  child: Center(
                                    child: Text(
                                      item.displayTitle.isEmpty
                                          ? '?'
                                          : item.displayTitle[0],
                                      style: AppTextStyles.posterInitial,
                                    ),
                                  ),
                                ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: LinearProgressIndicator(
                                  value: item.progress.fraction,
                                  minHeight: 4,
                                  backgroundColor: AppColors.progressTrack,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        AppColors.progressValue,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        item.displayTitle,
                        style: AppTextStyles.body,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(remaining, style: AppTextStyles.caption),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
