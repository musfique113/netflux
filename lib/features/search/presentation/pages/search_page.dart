import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/demo_titles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/poster_card.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) {
    state = value;
  }
}

final NotifierProvider<SearchQueryNotifier, String> searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

class SearchPage extends ConsumerWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String query = ref.watch(searchQueryProvider).trim().toLowerCase();
    final List<DemoTitle> results = query.isEmpty
        ? demoTitles
        : demoTitles.where((DemoTitle title) {
            return title.title.toLowerCase().contains(query) ||
                title.genre.toLowerCase().contains(query);
          }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: TextField(
              onChanged: (String value) {
                ref.read(searchQueryProvider.notifier).setQuery(value);
              },
              decoration: const InputDecoration(
                hintText: 'Search movies and TV shows',
                prefixIcon: Icon(Icons.search, color: Color(0xFFB3B3B3)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              query.isEmpty
                  ? 'Browse all titles'
                  : '${results.length} result${results.length == 1 ? '' : 's'}',
              style: AppTextStyles.headline,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Text(
                        "No results for '$query'. Try another title or genre.",
                        style: AppTextStyles.bodySecondary,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: AppSpacing.md,
                      crossAxisSpacing: AppSpacing.md,
                      childAspectRatio: 0.62,
                    ),
                    itemCount: results.length,
                    itemBuilder: (BuildContext context, int index) {
                      return PosterCard(title: results[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
