import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    final List<DemoTitle> myList = demoTitles
        .where((DemoTitle title) => ref.watch(myListProvider).contains(title.id))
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
              HeroBanner(title: featuredTitle),
              const SizedBox(height: AppSpacing.xl),
              ContentRow(title: 'Trending Now', titles: trendingTitles),
              const SizedBox(height: AppSpacing.xl),
              ContentRow(
                title: 'Continue Watching',
                titles: continueWatchingTitles,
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
