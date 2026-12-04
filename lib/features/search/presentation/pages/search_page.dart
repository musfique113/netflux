import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/layout/app_breakpoints.dart';
import '../../../../core/providers/shell_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/poster_card.dart';
import '../../../library/data/datasources/library_local_datasource.dart';
import '../../../library/data/models/demo_title_mapper.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/presentation/providers/library_providers.dart';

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

final FutureProvider<List<MediaTitle>> localEpisodeSearchTitlesProvider =
    FutureProvider<List<MediaTitle>>((Ref ref) async {
      final String query = ref.watch(searchQueryProvider).trim();
      if (query.length < 2) {
        return <MediaTitle>[];
      }
      final LibraryDatabase db = ref.watch(libraryDatabaseProvider);
      final List<DbTvEpisode> episodes = await db.searchCachedEpisodes(query);
      if (episodes.isEmpty) {
        return <MediaTitle>[];
      }
      final List<MediaTitle> library = await ref.watch(
        libraryTitlesProvider.future,
      );
      final Map<int, MediaTitle> byId = <int, MediaTitle>{
        for (final MediaTitle t in library)
          if (t.dbId != null) t.dbId!: t,
      };
      final Set<int> seen = <int>{};
      final List<MediaTitle> matchedShows = <MediaTitle>[];
      for (final DbTvEpisode ep in episodes) {
        if (!seen.add(ep.titleId)) continue;
        final MediaTitle? show = byId[ep.titleId];
        if (show != null) {
          matchedShows.add(show);
        }
      }
      return matchedShows;
    });

enum _SearchFilter { all, movies, tv, localOnly }

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  _SearchFilter _filter = _SearchFilter.all;

  @override
  Widget build(BuildContext context) {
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
    final List<MediaTitle> tmdbResults = _filter == _SearchFilter.localOnly
        ? <MediaTitle>[]
        : (tmdbAsync.value ?? <MediaTitle>[]);

    final List<MediaTitle> rawResults;
    if (query.isEmpty) {
      rawResults = localPool;
    } else {
      final List<MediaTitle> localMatches = <MediaTitle>[
        ...localPool.where(
          (MediaTitle title) =>
              title.title.toLowerCase().contains(lowerQuery) ||
              title.genre.toLowerCase().contains(lowerQuery),
        ),
        ...episodeShowMatches,
      ];
      final Set<String> seenLocal = <String>{};
      final List<MediaTitle> uniqueLocal = localMatches
          .where((MediaTitle t) => seenLocal.add('${t.tmdbId}:${t.id}'))
          .toList();
      final Set<int?> tmdbIds = tmdbResults
          .map((MediaTitle t) => t.tmdbId)
          .toSet();
      final List<MediaTitle> dedupedLocal = uniqueLocal
          .where(
            (MediaTitle title) =>
                title.tmdbId == null || !tmdbIds.contains(title.tmdbId),
          )
          .toList();
      rawResults = <MediaTitle>[...dedupedLocal, ...tmdbResults];
    }

    final List<MediaTitle> results = rawResults.where((MediaTitle t) {
      switch (_filter) {
        case _SearchFilter.all:
        case _SearchFilter.localOnly:
          return true;
        case _SearchFilter.movies:
          return t.mediaType == MediaType.movie;
        case _SearchFilter.tv:
          return t.mediaType == MediaType.tv;
      }
    }).toList();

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
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: TextField(
                  focusNode: searchFocus,
                  onChanged: (String value) {
                    ref.read(searchQueryProvider.notifier).setQuery(value);
                  },
                  decoration: const InputDecoration(
                    hintText: 'Search movies, TV shows, and episode titles',
                    prefixIcon: Icon(Icons.search, color: Color(0xFFB3B3B3)),
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _filter == _SearchFilter.all,
                      selectedColor: AppColors.accent,
                      backgroundColor: AppColors.card,
                      onSelected: (_) =>
                          setState(() => _filter = _SearchFilter.all),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ChoiceChip(
                      label: const Text('Movies'),
                      selected: _filter == _SearchFilter.movies,
                      selectedColor: AppColors.accent,
                      backgroundColor: AppColors.card,
                      onSelected: (_) =>
                          setState(() => _filter = _SearchFilter.movies),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ChoiceChip(
                      label: const Text('TV Shows'),
                      selected: _filter == _SearchFilter.tv,
                      selectedColor: AppColors.accent,
                      backgroundColor: AppColors.card,
                      onSelected: (_) =>
                          setState(() => _filter = _SearchFilter.tv),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ChoiceChip(
                      label: const Text('Local Only'),
                      selected: _filter == _SearchFilter.localOnly,
                      selectedColor: AppColors.accent,
                      backgroundColor: AppColors.card,
                      onSelected: (_) =>
                          setState(() => _filter = _SearchFilter.localOnly),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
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
                                : "No results for '$query'. Try another title, episode, or genre.",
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
