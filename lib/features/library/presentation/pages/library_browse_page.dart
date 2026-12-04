import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/layout/app_breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/poster_card.dart';
import '../../../playback/domain/entities/playback_progress.dart';
import '../../../playback/presentation/providers/player_providers.dart';
import '../../domain/entities/media_file.dart';
import '../../domain/entities/media_title.dart';
import '../providers/import_providers.dart';
import '../providers/library_providers.dart';
import '../widgets/manual_match_dialog.dart';

enum LibraryCategory { movies, tvShows, unmatched }

enum LibrarySort { recentlyAdded, titleAsc, yearDesc, ratingDesc }

class LibraryBrowsePage extends ConsumerStatefulWidget {
  const LibraryBrowsePage({
    this.initialCategory = LibraryCategory.movies,
    super.key,
  });

  final LibraryCategory initialCategory;

  @override
  ConsumerState<LibraryBrowsePage> createState() => _LibraryBrowsePageState();
}

class _LibraryBrowsePageState extends ConsumerState<LibraryBrowsePage> {
  late LibraryCategory _category;
  LibrarySort _sort = LibrarySort.recentlyAdded;
  String? _selectedGenre;
  bool _availableOnly = false;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    Future<void>.microtask(
      () => ref.read(importProvider.notifier).loadExisting(),
    );
  }

  List<MediaTitle> _applyFiltersAndSort(
    List<MediaTitle> titles,
    List<MediaFile> files,
    Map<int, PlaybackProgress> progressByTitle,
  ) {
    final Set<int> availableTitleIds = files
        .where((MediaFile f) => f.isAvailable && f.titleId != null)
        .map((MediaFile f) => f.titleId!)
        .toSet();
    final MediaType targetType = _category == LibraryCategory.movies
        ? MediaType.movie
        : MediaType.tv;

    final Iterable<MediaTitle> filtered = titles.where((MediaTitle t) {
      if (t.mediaType != targetType) return false;
      if (_availableOnly &&
          (t.dbId == null || !availableTitleIds.contains(t.dbId!))) {
        return false;
      }
      if (_selectedGenre != null &&
          !t.genres.any(
            (String g) => g.toLowerCase() == _selectedGenre!.toLowerCase(),
          ) &&
          t.genre.toLowerCase() != _selectedGenre!.toLowerCase()) {
        return false;
      }
      return true;
    });

    final List<MediaTitle> sorted = filtered.map((MediaTitle title) {
      final PlaybackProgress? p = title.dbId == null
          ? null
          : progressByTitle[title.dbId!];
      return p == null
          ? title
          : title.copyWith(progress: p.fraction, completed: p.completed);
    }).toList();

    switch (_sort) {
      case LibrarySort.recentlyAdded:
        sorted.sort(
          (MediaTitle a, MediaTitle b) => (b.dbId ?? 0).compareTo(a.dbId ?? 0),
        );
      case LibrarySort.titleAsc:
        sorted.sort(
          (MediaTitle a, MediaTitle b) =>
              a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      case LibrarySort.yearDesc:
        sorted.sort(
          (MediaTitle a, MediaTitle b) => (b.year ?? 0).compareTo(a.year ?? 0),
        );
      case LibrarySort.ratingDesc:
        sorted.sort(
          (MediaTitle a, MediaTitle b) => b.rating.compareTo(a.rating),
        );
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final List<MediaTitle> titles =
        ref.watch(libraryTitlesProvider).value ?? <MediaTitle>[];
    final List<MediaFile> files =
        ref.watch(allMediaFilesProvider).value ?? <MediaFile>[];
    final Map<int, PlaybackProgress> progressByTitle =
        ref.watch(titleProgressProvider).value ?? <int, PlaybackProgress>{};
    final ImportState importState = ref.watch(importProvider);
    final List<ImportedFileEntry> unmatched = importState.files
        .where((ImportedFileEntry e) => !e.matched)
        .toList();

    final Set<String> allGenres = <String>{
      for (final MediaTitle t in titles) ...t.genres,
      for (final MediaTitle t in titles)
        if (t.genre.isNotEmpty) t.genre,
    };
    final List<String> sortedGenres = allGenres.toList()..sort();

    final AppBreakpoint breakpoint = breakpointForWidth(
      MediaQuery.sizeOf(context).width,
    );
    final List<MediaTitle> gridItems = _category == LibraryCategory.unmatched
        ? <MediaTitle>[]
        : _applyFiltersAndSort(titles, files, progressByTitle);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: <Widget>[
          if (_category != LibraryCategory.unmatched)
            PopupMenuButton<LibrarySort>(
              tooltip: 'Sort',
              icon: const Icon(Icons.sort),
              onSelected: (LibrarySort value) => setState(() => _sort = value),
              itemBuilder: (BuildContext context) =>
                  const <PopupMenuEntry<LibrarySort>>[
                    PopupMenuItem<LibrarySort>(
                      value: LibrarySort.recentlyAdded,
                      child: Text('Recently Added'),
                    ),
                    PopupMenuItem<LibrarySort>(
                      value: LibrarySort.titleAsc,
                      child: Text('Title A–Z'),
                    ),
                    PopupMenuItem<LibrarySort>(
                      value: LibrarySort.yearDesc,
                      child: Text('Release Year'),
                    ),
                    PopupMenuItem<LibrarySort>(
                      value: LibrarySort.ratingDesc,
                      child: Text('TMDB Rating'),
                    ),
                  ],
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Wrap(
              spacing: AppSpacing.sm,
              children: <Widget>[
                ChoiceChip(
                  label: const Text('Movies'),
                  selected: _category == LibraryCategory.movies,
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.card,
                  onSelected: (_) =>
                      setState(() => _category = LibraryCategory.movies),
                ),
                ChoiceChip(
                  label: const Text('TV Shows'),
                  selected: _category == LibraryCategory.tvShows,
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.card,
                  onSelected: (_) =>
                      setState(() => _category = LibraryCategory.tvShows),
                ),
                ChoiceChip(
                  label: Text('Unmatched (${unmatched.length})'),
                  selected: _category == LibraryCategory.unmatched,
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.card,
                  onSelected: (_) =>
                      setState(() => _category = LibraryCategory.unmatched),
                ),
              ],
            ),
          ),
          if (_category != LibraryCategory.unmatched &&
              (sortedGenres.isNotEmpty || files.isNotEmpty))
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: <Widget>[
                  FilterChip(
                    label: const Text('On Device Only'),
                    selected: _availableOnly,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.card,
                    onSelected: (bool v) => setState(() => _availableOnly = v),
                  ),
                  if (sortedGenres.isNotEmpty)
                    const SizedBox(width: AppSpacing.sm),
                  ...sortedGenres.map((String genre) {
                    final bool selected = _selectedGenre == genre;
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: FilterChip(
                        label: Text(genre),
                        selected: selected,
                        selectedColor: AppColors.accent,
                        backgroundColor: AppColors.card,
                        onSelected: (bool v) =>
                            setState(() => _selectedGenre = v ? genre : null),
                      ),
                    );
                  }),
                ],
              ),
            ),
          Expanded(
            child: _category == LibraryCategory.unmatched
                ? unmatched.isEmpty
                      ? const EmptyState(
                          icon: Icons.check_circle_outline,
                          title: 'All files matched',
                          message: 'Unmatched or uncertain files from your folders will appear here for manual review.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          itemCount: unmatched.length,
                          separatorBuilder: (_, _) =>
                              const Divider(color: AppColors.card, height: 1),
                          itemBuilder: (BuildContext context, int index) {
                            final ImportedFileEntry entry = unmatched[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.help_outline,
                                color: AppColors.accent,
                              ),
                              title: Text(
                                entry.file.fileName,
                                style: AppTextStyles.body,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                'Parsed: ${entry.parsed.title.isEmpty ? 'Unknown' : entry.parsed.title}'
                                '${entry.parsed.year != null ? ' (${entry.parsed.year})' : ''}'
                                ' · ${entry.file.sizeLabel}',
                                style: AppTextStyles.caption,
                              ),
                              trailing: TextButton(
                                onPressed: () =>
                                    showManualMatchDialog(context, entry),
                                child: const Text('Match'),
                              ),
                            );
                          },
                        )
                : gridItems.isEmpty
                ? EmptyState(
                    icon: _category == LibraryCategory.movies
                        ? Icons.movie_outlined
                        : Icons.tv_outlined,
                    title: _category == LibraryCategory.movies
                        ? 'No movies yet'
                        : 'No TV shows yet',
                    message:
                        'Add a folder or import local videos in Downloads.',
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
                            itemCount: gridItems.length,
                            itemBuilder: (BuildContext context, int index) {
                              return PosterCard(title: gridItems[index]);
                            },
                          );
                        },
                  ),
          ),
        ],
      ),
    );
  }
}
