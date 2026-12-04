import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../library/data/models/demo_title_mapper.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../../core/providers/shell_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/poster_card.dart';

class MyListPage extends ConsumerWidget {
  const MyListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Set<String> savedIds = ref.watch(myListProvider);
    final List<MediaTitle> trending =
        ref.watch(trendingProvider).value ?? <MediaTitle>[];
    final List<MediaTitle> library =
        ref.watch(libraryTitlesProvider).value ?? <MediaTitle>[];
    final Map<String, MediaTitle> lookup = <String, MediaTitle>{
      for (final MediaTitle title in demoTitlesAsMedia()) title.id: title,
      for (final MediaTitle title in trending) title.id: title,
      for (final MediaTitle title in library) title.id: title,
    };
    final List<MediaTitle> saved = savedIds
        .map((String id) => lookup[id])
        .whereType<MediaTitle>()
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('My List')),
      body: saved.isEmpty
          ? const EmptyState(
              icon: Icons.bookmark_border,
              title: 'Your list is empty',
              message: 'Save titles from Home to keep them here.',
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
    );
  }
}
