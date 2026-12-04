import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../library/data/models/demo_title_mapper.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../../core/constants/demo_titles.dart';
import '../../../../core/providers/shell_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/content_row.dart';
import '../../../../core/widgets/hero_banner.dart';
import '../../../../core/widgets/poster_card.dart';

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
    final List<MediaTitle> continueWatching = demoTitlesAsMedia()
        .where((MediaTitle title) => title.progress != null)
        .toList();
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
              ContentRow(
                title: 'Continue Watching',
                titles: continueWatching,
              ),
              const SizedBox(height: AppSpacing.xl),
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
