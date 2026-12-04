import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter/services.dart';

import '../widgets/featured_carousel.dart';

import '../../../library/domain/entities/media_title.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../playback/domain/entities/continue_watching_item.dart';
import '../../../playback/domain/entities/history_item.dart';
import '../../../playback/domain/entities/playback_progress.dart';
import '../../../playback/presentation/pages/player_page.dart';
import '../../../playback/presentation/providers/player_providers.dart';
import '../providers/home_providers.dart';
import '../../../watchlist/domain/entities/watchlist_entry.dart';
import '../../../watchlist/presentation/providers/watchlist_providers.dart';
import '../../../../core/layout/app_breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/duration_format.dart';
import '../../../../core/widgets/content_row.dart';
import '../../../../core/widgets/hero_banner.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/providers/shell_providers.dart';
import '../../../../core/widgets/poster_card.dart';
import '../../../../core/widgets/section_header.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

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
    final List<MediaTitle> myList =
        (ref.watch(watchlistProvider).value ?? <WatchlistEntry>[])
            .map((WatchlistEntry entry) => entry.toMediaTitle())
            .toList();
    final AppBreakpoint breakpoint = breakpointForWidth(
      MediaQuery.sizeOf(context).width,
    );
    final double posterWidth = posterWidthFor(breakpoint);
    final double maxWidth = maxContentWidthFor(breakpoint);
    final double rowHeight = posterWidth / AppSpacing.posterAspectRatio + 52;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
        title: const Text('NETFLUX', style: AppTextStyles.wordmark),
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xBB000000), Colors.transparent],
            ),
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (featured.isNotEmpty)
                  FeaturedCarousel(
                    height: heroHeightFor(breakpoint),
                    itemCount: featured.length,
                    itemBuilder: (BuildContext context, int index) {
                      final FeaturedLocalFile item = featured[index];
                      return HeroBanner(
                        key: ValueKey<String>(item.file.filePath),
                        title: item.title,
                        onPlay: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext context) =>
                                PlayerPage(file: item.file, title: item.title),
                          ),
                        ),
                      );
                    },
                  )
                else if (featuredAsync.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  Padding(
                    padding: EdgeInsets.only(
                      top: MediaQuery.paddingOf(context).top + kToolbarHeight,
                    ),
                    child: Column(
                      children: <Widget>[
                        EmptyState(
                          icon: Icons.video_library_outlined,
                          title: featuredAsync.hasError
                              ? 'Could not load your library'
                              : 'Your library is empty',
                          message: 'Import videos from your device in Downloads to feature them here.',
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              ref.read(shellNavProvider.notifier).goTo(2),
                          icon: const Icon(Icons.folder_open),
                          label: const Text('Open Downloads'),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: maxWidth.isFinite ? maxWidth : double.infinity,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (library.isNotEmpty) ...<Widget>[
                          ContentRow(
                            title: 'My Library',
                            titles: libraryWithProgress,
                            posterWidth: posterWidth,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                        if (continueWatching.isNotEmpty) ...<Widget>[
                          _ContinueWatchingRow(
                            items: continueWatching,
                            posterWidth: posterWidth,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                        if (recentlyWatched.isNotEmpty) ...<Widget>[
                          ContentRow(
                            title: 'Recently Watched',
                            titles: recentlyWatched,
                            posterWidth: posterWidth,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                        if (history.isNotEmpty &&
                            recommendations.isNotEmpty) ...<Widget>[
                          ContentRow(
                            title: 'Because you watched',
                            titles: recommendations,
                            posterWidth: posterWidth,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                        if (myList.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text('My List', style: AppTextStyles.headline),
                                SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Nothing saved yet — tap My List on any title to keep it here.',
                                  style: AppTextStyles.bodySecondary,
                                ),
                              ],
                            ),
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                ),
                                child: Text(
                                  'My List',
                                  style: AppTextStyles.headline,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              SizedBox(
                                height: rowHeight,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.lg,
                                  ),
                                  itemCount: myList.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: AppSpacing.md),
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                        return PosterCard(
                                          title: myList[index],
                                          width: posterWidth,
                                        );
                                      },
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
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

class _ContinueWatchingRow extends StatelessWidget {
  const _ContinueWatchingRow({
    required this.items,
    this.posterWidth = AppSpacing.posterWidth,
  });

  final List<ContinueWatchingItem> items;
  final double posterWidth;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SectionHeader(title: 'Continue Watching'),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: posterWidth / AppSpacing.posterAspectRatio + 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (BuildContext context, int index) {
              final ContinueWatchingItem item = items[index];
              final String? posterUrl = item.title?.posterUrl;
              final int remainingMs =
                  item.progress.durationMs - item.progress.positionMs;
              final String remaining = remainingMs > 0
                  ? '${formatDuration(Duration(milliseconds: remainingMs))} left'
                  : 'Almost done';
              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          PlayerPage(file: item.file, title: item.title),
                    ),
                  );
                },
                child: SizedBox(
                  width: posterWidth,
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
                                  minHeight: 3,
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
