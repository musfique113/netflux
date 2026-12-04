import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../library/domain/entities/media_title.dart';
import '../../../watchlist/domain/entities/watchlist_entry.dart';
import '../../../watchlist/presentation/providers/watchlist_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/poster_card.dart';

class MyListPage extends ConsumerWidget {
  const MyListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<WatchlistEntry>> watchlistAsync =
        ref.watch(watchlistProvider);
    final List<MediaTitle> saved = (watchlistAsync.value ?? <WatchlistEntry>[])
        .map((WatchlistEntry entry) => entry.toMediaTitle())
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('My List')),
      body: watchlistAsync.when(
        data: (_) => saved.isEmpty
            ? const EmptyState(
                icon: Icons.bookmark_border,
                title: 'Your list is empty',
                message:
                    'Save titles from Home or Search to keep them here. Your list is stored on this device.',
              )
            : GridView.builder(
                padding: const EdgeInsets.all(AppSpacing.lg),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 0.62,
                ),
                itemCount: saved.length,
                itemBuilder: (BuildContext context, int index) {
                  return PosterCard(title: saved[index]);
                },
              ),
        loading: () => const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
        error: (_, _) => const EmptyState(
          icon: Icons.bookmark_border,
          title: 'Your list could not be loaded',
          message: 'Try again later.',
        ),
      ),
    );
  }
}
