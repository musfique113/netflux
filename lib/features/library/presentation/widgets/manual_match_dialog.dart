import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/media_title.dart';
import '../providers/import_providers.dart';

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

class ManualMatchDialog extends ConsumerWidget {
  const ManualMatchDialog({required this.entry, super.key});

  final ImportedFileEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<MediaTitle>> results =
        ref.watch(manualMatchResultsProvider);
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(
        'Match "${entry.parsed.title}"',
        style: AppTextStyles.headline,
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 360,
        child: Column(
          children: <Widget>[
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Search TMDB for the correct title',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (String value) => ref
                  .read(manualMatchQueryProvider.notifier)
                  .set(value),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: results.when(
                data: (List<MediaTitle> titles) {
                  if (titles.isEmpty) {
                    return const Center(
                      child: Text(
                        'Type at least 2 characters to search TMDB.',
                        style: AppTextStyles.bodySecondary,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: titles.length,
                    separatorBuilder: (_, _) =>
                        const Divider(color: AppColors.card, height: 1),
                    itemBuilder: (BuildContext context, int index) {
                      final MediaTitle title = titles[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(title.title, style: AppTextStyles.body),
                        subtitle: Text(
                          '${title.year ?? ''} · ${title.typeLabel}'
                          '${title.genre.isEmpty ? '' : ' · ${title.genre}'}',
                          style: AppTextStyles.caption,
                        ),
                        trailing: Text(
                          title.rating > 0
                              ? '★ ${title.rating.toStringAsFixed(1)}'
                              : '',
                          style: AppTextStyles.caption,
                        ),
                        onTap: () {
                          final int? fileId = entry.file.id;
                          if (fileId != null) {
                            ref
                                .read(importProvider.notifier)
                                .manualMatch(fileId, title);
                          }
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.accent,
                  ),
                ),
                error: (_, _) => const Center(
                  child: Text(
                    'Search failed. Check the connection and try again.',
                    style: AppTextStyles.bodySecondary,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: AppTextStyles.button),
        ),
      ],
    );
  }
}
