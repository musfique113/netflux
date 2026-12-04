import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../library/domain/entities/media_title.dart';
import '../../../watchlist/domain/entities/watchlist_entry.dart';
import '../../../watchlist/presentation/providers/watchlist_providers.dart';
import '../../../../core/layout/app_breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/poster_card.dart';
import '../../../../core/widgets/shimmer_loading.dart';

class MyListPage extends ConsumerWidget {
  const MyListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<WatchlistEntry>> watchlistAsync = ref.watch(
      watchlistProvider,
    );
    final List<MediaTitle> saved = (watchlistAsync.value ?? <WatchlistEntry>[])
        .map((WatchlistEntry entry) => entry.toMediaTitle())
        .toList();
    final AppBreakpoint breakpoint = breakpointForWidth(
      MediaQuery.sizeOf(context).width,
    );
    final double maxWidth = maxContentWidthFor(breakpoint);
    return Scaffold(
      appBar: AppBar(title: const Text('My List')),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth.isFinite ? maxWidth : double.infinity,
          ),
          child: watchlistAsync.when(
            data: (_) => saved.isEmpty
                ? const EmptyState(
                    icon: Icons.bookmark_border,
                    title: 'Your list is empty',
                    message: 'Save titles from Home or Search to keep them here. Your list is stored on this device.',
                  )
                : LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          final int columns = posterColumnsFor(breakpoint);
                          final double cellWidth =
                              (constraints.maxWidth -
                                  AppSpacing.lg * 2 -
                                  (columns - 1) * AppSpacing.md) /
                              columns;
                          return GridView.builder(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  mainAxisSpacing: AppSpacing.md,
                                  crossAxisSpacing: AppSpacing.md,
                                  mainAxisExtent:
                                      cellWidth / AppSpacing.posterAspectRatio +
                                      52,
                                ),
                            itemCount: saved.length,
                            itemBuilder: (BuildContext context, int index) {
                              return PosterCard(title: saved[index]);
                            },
                          );
                        },
                  ),
            loading: () =>
                ShimmerPosterGrid(columns: posterColumnsFor(breakpoint)),
            error: (_, _) => const EmptyState(
              icon: Icons.bookmark_border,
              title: 'Your list could not be loaded',
              message: 'Try again later.',
            ),
          ),
        ),
      ),
    );
  }
}
