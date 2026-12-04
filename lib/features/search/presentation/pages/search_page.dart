import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../library/data/models/demo_title_mapper.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../../core/layout/app_breakpoints.dart';
import '../../../../core/providers/shell_providers.dart';
import '../../../../core/theme/app_colors.dart';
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

final FutureProvider<List<MediaTitle>> tmdbSearchProvider =
    FutureProvider<List<MediaTitle>>((Ref ref) async {
      final String query = ref.watch(searchQueryProvider).trim();
      if (query.isEmpty) {
        return <MediaTitle>[];
      }
      final tmdb = ref.watch(tmdbDataSourceProvider);
      if (!tmdb.hasKey) {
        return <MediaTitle>[];
      }
      await Future<void>.delayed(const Duration(milliseconds: 400));
      try {
        return await tmdb.search(query);
      } catch (_) {
        return <MediaTitle>[];
      }
    });

class SearchPage extends ConsumerWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String query = ref.watch(searchQueryProvider).trim();
    final String lowerQuery = query.toLowerCase();
    final AsyncValue<List<MediaTitle>> tmdbAsync = ref.watch(
      tmdbSearchProvider,
    );
    final AsyncValue<List<MediaTitle>> libraryAsync = ref.watch(
      libraryTitlesProvider,
    );
    final List<MediaTitle> library = libraryAsync.value ?? <MediaTitle>[];
    final List<MediaTitle> localPool = <MediaTitle>[
      ...demoTitlesAsMedia(),
      ...library,
    ];
    final List<MediaTitle> tmdbResults = tmdbAsync.value ?? <MediaTitle>[];
    final List<MediaTitle> results;
    if (query.isEmpty) {
      results = localPool;
    } else {
      final List<MediaTitle> localMatches = localPool
          .where(
            (MediaTitle title) =>
                title.title.toLowerCase().contains(lowerQuery) ||
                title.genre.toLowerCase().contains(lowerQuery),
          )
          .toList();
      final Set<int?> tmdbIds = tmdbResults
          .map((MediaTitle t) => t.tmdbId)
          .toSet();
      final List<MediaTitle> dedupedLocal = localMatches
          .where(
            (MediaTitle title) =>
                title.tmdbId == null || !tmdbIds.contains(title.tmdbId),
          )
          .toList();
      results = <MediaTitle>[...tmdbResults, ...dedupedLocal];
    }
    final bool searching = query.isNotEmpty && tmdbAsync.isLoading;
    final FocusNode searchFocus = ref.watch(searchFieldFocusProvider);
    final AppBreakpoint breakpoint = breakpointForWidth(
      MediaQuery.sizeOf(context).width,
    );
    final double maxWidth = maxContentWidthFor(breakpoint);
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth.isFinite ? maxWidth : double.infinity,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: TextField(
                  focusNode: searchFocus,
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
              if (searching)
                const Padding(
                  padding: EdgeInsets.only(
                    left: AppSpacing.lg,
                    right: AppSpacing.lg,
                    top: AppSpacing.md,
                  ),
                  child: LinearProgressIndicator(
                    backgroundColor: AppColors.progressTrack,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.progressValue,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: results.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Text(
                            query.isEmpty
                                ? 'No titles in your library yet.'
                                : "No results for '$query'. Try another title or genre.",
                            style: AppTextStyles.bodySecondary,
                            textAlign: TextAlign.center,
                          ),
                        ),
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
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                ),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: columns,
                                      mainAxisSpacing: AppSpacing.md,
                                      crossAxisSpacing: AppSpacing.md,
                                      mainAxisExtent:
                                          cellWidth /
                                              AppSpacing.posterAspectRatio +
                                          52,
                                    ),
                                itemCount: results.length,
                                itemBuilder: (BuildContext context, int index) {
                                  return PosterCard(title: results[index]);
                                },
                              );
                            },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
