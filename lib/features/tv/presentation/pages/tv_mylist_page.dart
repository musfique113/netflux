import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../watchlist/domain/entities/watchlist_entry.dart';
import '../../../watchlist/presentation/providers/watchlist_providers.dart';
import '../widgets/tv_poster_card.dart';

class TvMyListPage extends ConsumerWidget {
  const TvMyListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<WatchlistEntry>> watchlistAsync = ref.watch(
      watchlistProvider,
    );
    final List<MediaTitle> saved = (watchlistAsync.value ?? <WatchlistEntry>[])
        .map((WatchlistEntry entry) => entry.toMediaTitle())
        .toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('My List', style: AppTextStyles.tvDisplay),
          const SizedBox(height: AppSpacing.xl),
          watchlistAsync.when(
            data: (_) => saved.isEmpty
                ? const EmptyState(
                    icon: Icons.bookmark_border,
                    title: 'Your list is empty',
                    message: 'Save titles from Home or Search to keep them here. Your list is stored on this device.',
                  )
                : LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          final double cellWidth =
                              (constraints.maxWidth - 4 * AppSpacing.lg) / 5;
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 5,
                                  mainAxisSpacing: AppSpacing.lg,
                                  crossAxisSpacing: AppSpacing.lg,
                                  mainAxisExtent:
                                      cellWidth / AppSpacing.posterAspectRatio +
                                      52,
                                ),
                            itemCount: saved.length,
                            itemBuilder: (BuildContext context, int index) {
                              return TvPosterCard(title: saved[index]);
                            },
                          );
                        },
                  ),
            loading: () => const ShimmerPosterGrid(
              columns: 5,
              shrinkWrap: true,
              itemCount: 5,
            ),
            error: (_, _) => const EmptyState(
              icon: Icons.bookmark_border,
              title: 'Your list could not be loaded',
              message: 'Try again later.',
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}
