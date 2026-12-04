import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../library/data/models/demo_title_mapper.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../playback/domain/entities/continue_watching_item.dart';
import '../../../playback/presentation/pages/player_page.dart';
import '../../../playback/presentation/providers/player_providers.dart';
import '../../../../core/constants/demo_titles.dart';
import '../../../../core/providers/shell_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/duration_format.dart';
import '../../../../core/widgets/content_row.dart';
import '../../../../core/widgets/hero_banner.dart';
import '../../../../core/widgets/poster_card.dart';
import '../../../../core/widgets/section_header.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<MediaTitle>> trendingAsync =
        ref.watch(trendingProvider);
    final AsyncValue<List<MediaTitle>> libraryAsync =
        ref.watch(libraryTitlesProvider);
    final List<MediaTitle> demoTrending =
        trendingTitles.map((DemoTitle d) => d.toMediaTitle()).toList();
    final List<MediaTitle> trending =
        trendingAsync.value ?? demoTrending;
    final MediaTitle featured =
        trending.isNotEmpty ? trending.first : featuredTitle.toMediaTitle();
    final List<MediaTitle> library = libraryAsync.value ?? <MediaTitle>[];
    final List<ContinueWatchingItem> continueWatching =
        ref.watch(continueWatchingProvider).value ?? <ContinueWatchingItem>[];
    final Set<String> savedIds = ref.watch(myListProvider);
    final Map<String, MediaTitle> lookup = <String, MediaTitle>{
      for (final MediaTitle title in demoTitlesAsMedia()) title.id: title,
      for (final MediaTitle title in trending) title.id: title,
      for (final MediaTitle title in library) title.id: title,
    };
    final List<MediaTitle> myList = savedIds
        .map((String id) => lookup[id])
        .whereType<MediaTitle>()
        .toList();
    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar(
          floating: true,
          backgroundColor: AppColors.background,
          title: const Text('NETFLUX', style: AppTextStyles.wordmark),
          actions: const <Widget>[
            Padding(
              padding: EdgeInsets.only(right: AppSpacing.lg),
              child: Icon(Icons.cast, color: AppColors.secondaryText),
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              HeroBanner(title: featured),
              const SizedBox(height: AppSpacing.xl),
              ContentRow(title: 'Trending Now', titles: trending),
              const SizedBox(height: AppSpacing.xl),
              if (library.isNotEmpty) ...<Widget>[
                ContentRow(title: 'My Library', titles: library),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (continueWatching.isNotEmpty) ...<Widget>[
                _ContinueWatchingRow(items: continueWatching),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (myList.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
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
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: Text('My List', style: AppTextStyles.headline),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      height: 232,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        itemCount: myList.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.md),
                        itemBuilder: (BuildContext context, int index) {
                          return PosterCard(title: myList[index]);
                        },
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContinueWatchingRow extends StatelessWidget {
  const _ContinueWatchingRow({required this.items});

  final List<ContinueWatchingItem> items;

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
          height: 232,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemCount: items.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: AppSpacing.md),
            itemBuilder: (BuildContext context, int index) {
              final ContinueWatchingItem item = items[index];
              final String? posterUrl = item.title?.posterUrl;
              final int remainingMs = item.progress.durationMs -
                  item.progress.positionMs;
              final String remaining = remainingMs > 0
                  ? '${formatDuration(Duration(milliseconds: remainingMs))} left'
                  : 'Almost done';
              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) => PlayerPage(
                        file: item.file,
                        title: item.title,
                      ),
                    ),
                  );
                },
                child: SizedBox(
                  width: AppSpacing.posterWidth,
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
                                  placeholder: (_, _) => Container(
                                    color: AppColors.card,
                                  ),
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
