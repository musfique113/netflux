import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../library/presentation/providers/import_providers.dart';
import '../../../library/presentation/widgets/manual_match_dialog.dart';
import '../../../history/presentation/pages/history_page.dart';
import '../../../playback/presentation/pages/player_page.dart';
import '../../../sync/presentation/pages/account_page.dart';

class DownloadsPage extends ConsumerStatefulWidget {
  const DownloadsPage({super.key});

  @override
  ConsumerState<DownloadsPage> createState() => _DownloadsPageState();
}

class _DownloadsPageState extends ConsumerState<DownloadsPage> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => ref.read(importProvider.notifier).loadExisting(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ImportState importState = ref.watch(importProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Downloads'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Account & sync',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => const AccountPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Playback history',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => const HistoryPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: importState.running
                        ? null
                        : () => ref
                              .read(importProvider.notifier)
                              .importPickedFiles(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.primaryText,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.file_upload, size: 18),
                    label: const Text(
                      'Import files',
                      style: AppTextStyles.button,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: importState.running
                        ? null
                        : () =>
                              ref.read(importProvider.notifier).scanFolder(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryText,
                      side: const BorderSide(color: AppColors.secondaryText),
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.folder_open, size: 18),
                    label: const Text(
                      'Scan folder',
                      style: AppTextStyles.button,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (importState.running)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Importing ${importState.scanned} of ${importState.total} · ${importState.matched} matched',
                    style: AppTextStyles.bodySecondary,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  LinearProgressIndicator(
                    value: importState.total == 0
                        ? null
                        : importState.scanned / importState.total,
                    backgroundColor: AppColors.progressTrack,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.progressValue,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          Expanded(
            child: importState.files.isEmpty
                ? const EmptyState(
                    icon: Icons.download,
                    title: 'No downloads yet',
                    message:
                        'Import videos to see them here. Downloads will show file size, quality and progress.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    itemCount: importState.files.length,
                    separatorBuilder: (_, _) => const Divider(
                      color: AppColors.card,
                      height: 1,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final ImportedFileEntry entry = importState.files[index];
                      final String quality = entry.file.quality == null
                          ? ''
                          : '${entry.file.quality} · ';
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.movie,
                          color: AppColors.secondaryText,
                        ),
                        title: Text(
                          entry.file.fileName,
                          style: AppTextStyles.body,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '$quality${entry.file.sizeLabel} · '
                          '${entry.matched ? entry.matchedTitle?.title ?? 'Matched' : 'Unmatched'}',
                          style: AppTextStyles.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: entry.matched
                            ? const Icon(
                                Icons.check_circle,
                                color: AppColors.accent,
                              )
                            : TextButton(
                                onPressed: () =>
                                    showManualMatchDialog(context, entry),
                                child: const Text(
                                  'Match',
                                  style: AppTextStyles.button,
                                ),
                              ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (BuildContext context) => PlayerPage(
                                file: entry.file,
                                title: entry.matchedTitle,
                              ),
                            ),
                          );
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
