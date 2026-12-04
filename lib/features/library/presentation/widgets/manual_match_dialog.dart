import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/media_title.dart';
import '../providers/import_providers.dart';
import '../providers/library_providers.dart';

Future<void> showManualMatchDialog(
  BuildContext context,
  ImportedFileEntry entry,
) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return ManualMatchDialog(entry: entry);
    },
  );
}

class ManualMatchDialog extends ConsumerStatefulWidget {
  const ManualMatchDialog({required this.entry, super.key});

  final ImportedFileEntry entry;

  @override
  ConsumerState<ManualMatchDialog> createState() => _ManualMatchDialogState();
}

class _ManualMatchDialogState extends ConsumerState<ManualMatchDialog> {
  late final TextEditingController _queryController;
  late final TextEditingController _seasonController;
  late final TextEditingController _episodeController;

  @override
  void initState() {
    super.initState();
    final String initialTitle = widget.entry.parsed.title.isNotEmpty
        ? widget.entry.parsed.title
        : widget.entry.file.fileName;
    _queryController = TextEditingController(text: initialTitle);
    _seasonController = TextEditingController(
      text: widget.entry.file.season?.toString() ?? '',
    );
    _episodeController = TextEditingController(
      text: widget.entry.file.episode?.toString() ?? '',
    );
    Future<void>.microtask(() {
      if (mounted) {
        ref.read(manualMatchQueryProvider.notifier).set(initialTitle);
      }
    });
  }

  @override
  void dispose() {
    _queryController.dispose();
    _seasonController.dispose();
    _episodeController.dispose();
    super.dispose();
  }

  Future<void> _selectMatch(MediaTitle title) async {
    final int? fileId = widget.entry.file.id;
    if (fileId == null) return;
    final int? season = int.tryParse(_seasonController.text.trim());
    final int? episode = int.tryParse(_episodeController.text.trim());
    final bool updateEpisode =
        title.mediaType == MediaType.tv || season != null || episode != null;
    await ref
        .read(importProvider.notifier)
        .manualMatch(
          fileId,
          title,
          season: title.mediaType == MediaType.tv ? season : null,
          episode: title.mediaType == MediaType.tv ? episode : null,
          updateEpisode: updateEpisode,
        );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<MediaTitle>> tmdbResults = ref.watch(
      manualMatchResultsProvider,
    );
    final List<MediaTitle> localLibrary =
        ref.watch(libraryTitlesProvider).value ?? <MediaTitle>[];
    final String query = _queryController.text.trim().toLowerCase();
    final List<MediaTitle> localMatches = query.isEmpty
        ? localLibrary
        : localLibrary
              .where((MediaTitle t) => t.title.toLowerCase().contains(query))
              .toList();
    final List<MediaTitle> remote = tmdbResults.value ?? <MediaTitle>[];
    final Set<int?> remoteTmdbIds = remote
        .map((MediaTitle t) => t.tmdbId)
        .toSet();
    final List<MediaTitle> combined = <MediaTitle>[
      ...remote,
      ...localMatches.where(
        (MediaTitle t) => t.tmdbId == null || !remoteTmdbIds.contains(t.tmdbId),
      ),
    ];

    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(
        widget.entry.matched
            ? 'Edit Match'
            : 'Match "${widget.entry.parsed.title.isEmpty ? widget.entry.file.fileName : widget.entry.parsed.title}"',
        style: AppTextStyles.headline,
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 440,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              widget.entry.file.fileName,
              style: AppTextStyles.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _queryController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Search TMDB or local library',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (String value) {
                setState(() {});
                ref.read(manualMatchQueryProvider.notifier).set(value);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _seasonController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Season (TV)',
                      hintText: 'e.g. 1',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: TextField(
                    controller: _episodeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Episode (TV)',
                      hintText: 'e.g. 2',
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (tmdbResults.isLoading)
              const LinearProgressIndicator(
                backgroundColor: AppColors.progressTrack,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.progressValue,
                ),
              ),
            Expanded(
              child: combined.isEmpty
                  ? Center(
                      child: Text(
                        tmdbResults.hasError
                            ? 'TMDB unavailable. Type to filter local library or check connection.'
                            : 'Type at least 2 characters to search TMDB.',
                        style: AppTextStyles.bodySecondary,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.separated(
                      itemCount: combined.length,
                      separatorBuilder: (_, _) =>
                          const Divider(color: AppColors.card, height: 1),
                      itemBuilder: (BuildContext context, int index) {
                        final MediaTitle title = combined[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(title.title, style: AppTextStyles.body),
                          subtitle: Text(
                            <String>[
                              if (title.year != null) '${title.year}',
                              title.typeLabel,
                              if (title.genre.isNotEmpty) title.genre,
                              if (title.dbId != null &&
                                  !remoteTmdbIds.contains(title.tmdbId))
                                'In Library',
                            ].join(' · '),
                            style: AppTextStyles.caption,
                          ),
                          trailing: Text(
                            title.rating > 0
                                ? '★ ${title.rating.toStringAsFixed(1)}'
                                : '',
                            style: AppTextStyles.caption,
                          ),
                          onTap: () => _selectMatch(title),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        if (widget.entry.matched && widget.entry.file.id != null)
          TextButton(
            onPressed: () async {
              await ref
                  .read(importProvider.notifier)
                  .unlinkMatch(widget.entry.file.id!);
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text(
              'Mark Unmatched',
              style: TextStyle(color: AppColors.accent),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: AppTextStyles.button),
        ),
      ],
    );
  }
}
