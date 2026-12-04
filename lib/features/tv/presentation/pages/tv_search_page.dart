import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../library/data/models/demo_title_mapper.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../search/presentation/pages/search_page.dart';
import '../widgets/tv_focusable.dart';
import '../widgets/tv_poster_card.dart';

const List<String> _tvGenres = <String>[
  'Action',
  'Comedy',
  'Drama',
  'Horror',
  'Sci-Fi',
  'Romance',
  'Thriller',
  'Animation',
];

class TvSearchPage extends ConsumerWidget {
  const TvSearchPage({super.key});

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
    final List<MediaTitle> episodeShowMatches =
        ref.watch(localEpisodeSearchTitlesProvider).value ?? <MediaTitle>[];
    final List<MediaTitle> library = libraryAsync.value ?? <MediaTitle>[];
    final List<MediaTitle> localPool = <MediaTitle>[
      ...library,
      if (library.isEmpty) ...demoTitlesAsMedia(),
    ];
    final List<MediaTitle> tmdbResults = tmdbAsync.value ?? <MediaTitle>[];
    final List<MediaTitle> results;
    if (query.isEmpty) {
      results = localPool;
    } else {
      final List<MediaTitle> localMatches = <MediaTitle>[
        ...localPool.where(
          (MediaTitle title) =>
              title.title.toLowerCase().contains(lowerQuery) ||
              title.genre.toLowerCase().contains(lowerQuery),
        ),
        ...episodeShowMatches,
      ];
      final Set<int?> tmdbIds = tmdbResults
          .map((MediaTitle t) => t.tmdbId)
          .toSet();
      final List<MediaTitle> dedupedLocal = localMatches
          .where(
            (MediaTitle title) =>
                title.tmdbId == null || !tmdbIds.contains(title.tmdbId),
          )
          .toList();
      results = <MediaTitle>[...dedupedLocal, ...tmdbResults];
    }
    final bool searching = query.isNotEmpty && tmdbAsync.isLoading;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Search', style: AppTextStyles.tvDisplay),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: 640,
            child: TextField(
              onChanged: (String value) {
                ref.read(searchQueryProvider.notifier).setQuery(value);
              },
              style: AppTextStyles.body,
              decoration: const InputDecoration(
                hintText: 'Search movies and TV shows',
                prefixIcon: Icon(Icons.search, color: Color(0xFFB3B3B3)),
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppSpacing.radiusMd),
                  ),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppSpacing.radiusMd),
                  ),
                  borderSide: BorderSide(
                    color: AppColors.primaryText,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const Text('Browse by genre', style: AppTextStyles.tvHeadline),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: _tvGenres.map((String genre) {
              final bool active = query.toLowerCase() == genre.toLowerCase();
              return TvFocusable(
                borderRadius: AppSpacing.radiusXl,
                onSelect: () => ref
                    .read(searchQueryProvider.notifier)
                    .setQuery(active ? '' : genre),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: active ? AppColors.accent : AppColors.card,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  ),
                  child: Text(genre, style: AppTextStyles.tvButton),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            query.isEmpty
                ? 'Browse all titles'
                : '${results.length} result${results.length == 1 ? '' : 's'}',
            style: AppTextStyles.tvHeadline,
          ),
          if (searching)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.md),
              child: LinearProgressIndicator(
                backgroundColor: AppColors.progressTrack,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.progressValue,
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(
                query.isEmpty
                    ? 'No titles in your library yet.'
                    : "No results for '$query'. Try another title or genre.",
                style: AppTextStyles.bodySecondary,
              ),
            )
          else
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double cellWidth =
                    (constraints.maxWidth - 4 * AppSpacing.lg) / 5;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: AppSpacing.lg,
                    crossAxisSpacing: AppSpacing.lg,
                    mainAxisExtent:
                        cellWidth / AppSpacing.posterAspectRatio + 52,
                  ),
                  itemCount: results.length,
                  itemBuilder: (BuildContext context, int index) {
                    return TvPosterCard(title: results[index]);
                  },
                );
              },
            ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}
