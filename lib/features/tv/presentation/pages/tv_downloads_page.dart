import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../library/domain/entities/media_source.dart';
import '../../../library/presentation/providers/import_providers.dart';
import '../../../library/presentation/widgets/manual_match_dialog.dart';
import '../../../playback/presentation/pages/player_page.dart';
import '../../../sync/presentation/pages/account_page.dart';
import '../widgets/tv_focusable.dart';
import 'tv_history_page.dart';

class TvDownloadsPage extends ConsumerStatefulWidget {
  const TvDownloadsPage({super.key});

  @override
  ConsumerState<TvDownloadsPage> createState() => _TvDownloadsPageState();
}

class _TvDownloadsPageState extends ConsumerState<TvDownloadsPage> {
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
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Downloads', style: AppTextStyles.tvDisplay),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.lg,
            children: <Widget>[
              _TvActionButton(
                label: 'Import files',
                icon: Icons.file_upload,
                filled: true,
                onSelect: importState.running
                    ? null
                    : () =>
                          ref.read(importProvider.notifier).importPickedFiles(),
              ),
              _TvActionButton(
                label: 'Add folder',
                icon: Icons.folder_open,
                filled: false,
                onSelect: importState.running
                    ? null
                    : () =>
                          ref.read(importProvider.notifier).addAndScanFolder(),
              ),
              if (importState.sources.isNotEmpty)
                _TvActionButton(
                  label: 'Rescan all',
                  icon: Icons.refresh,
                  filled: false,
                  onSelect: importState.running
                      ? null
                      : () => ref
                            .read(importProvider.notifier)
                            .rescanAllSources(),
                ),
              _TvActionButton(
                label: 'History',
                icon: Icons.history,
                filled: false,
                onSelect: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) => const TvHistoryPage(),
                    ),
                  );
                },
              ),
              _TvActionButton(
                label: 'Profile & settings',
                icon: Icons.person,
                filled: false,
                onSelect: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => const AccountPage(),
                  ),
                ),
              ),
            ],
          ),
          if (importState.sources.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            const Text('Media Folders', style: AppTextStyles.tvHeadline),
            const SizedBox(height: AppSpacing.md),
            ...importState.sources.map((MediaSource source) {
              final bool ok = source.status == MediaSourceStatus.accessible;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              ok ? Icons.folder : Icons.folder_off,
                              color: ok
                                  ? AppColors.secondaryText
                                  : AppColors.accent,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                '${source.name} · ${ok ? '${source.fileCount} files' : source.status.name}',
                                style: AppTextStyles.body,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _TvActionButton(
                      label: ok ? 'Rescan' : 'Fix access',
                      icon: ok ? Icons.refresh : Icons.lock_open,
                      filled: !ok,
                      onSelect: importState.running
                          ? null
                          : () => ok
                                ? ref
                                      .read(importProvider.notifier)
                                      .rescanSource(source)
                                : ref
                                      .read(importProvider.notifier)
                                      .reauthorizeSource(source),
                    ),
                  ],
                ),
              );
            }),
          ],
          if (importState.running) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Scanning ${importState.scanned} · ${importState.matched} matched',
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
          ],
          const SizedBox(height: AppSpacing.xl),
          if (importState.files.isEmpty && importState.sources.isEmpty)
            const EmptyState(
              icon: Icons.download,
              title: 'No downloads yet',
              message: 'Import videos or add a folder to see them here.',
            )
          else
            ...importState.files.map((ImportedFileEntry entry) {
              final String quality = entry.file.quality == null
                  ? ''
                  : '${entry.file.quality} · ';
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: TvFocusable(
                        borderRadius: AppSpacing.radiusMd,
                        onSelect: entry.file.isAvailable
                            ? () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (BuildContext context) =>
                                        PlayerPage(
                                          file: entry.file,
                                          title: entry.matchedTitle,
                                        ),
                                  ),
                                );
                              }
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                entry.file.isAvailable
                                    ? Icons.movie
                                    : Icons.warning_amber,
                                color: entry.file.isAvailable
                                    ? AppColors.secondaryText
                                    : AppColors.accent,
                                size: 28,
                              ),
                              const SizedBox(width: AppSpacing.lg),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      entry.file.fileName,
                                      style: AppTextStyles.body,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '$quality${entry.file.sizeLabel} · '
                                      '${!entry.file.isAvailable
                                          ? entry.file.fileStatus.name
                                          : entry.matched
                                          ? entry.matchedTitle?.title ?? 'Matched'
                                          : 'Unmatched'}',
                                      style: AppTextStyles.caption,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              if (entry.matched)
                                const Icon(
                                  Icons.check_circle,
                                  color: AppColors.accent,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    TvFocusable(
                      borderRadius: AppSpacing.radiusMd,
                      onSelect: () => showManualMatchDialog(context, entry),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: entry.matched
                              ? AppColors.card
                              : AppColors.accent,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                        child: Text(
                          entry.matched ? 'Edit' : 'Match',
                          style: AppTextStyles.tvButton,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _TvActionButton extends StatelessWidget {
  const _TvActionButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onSelect,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      borderRadius: AppSpacing.radiusMd,
      onSelect: onSelect,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: filled ? AppColors.accent : AppColors.card,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 22, color: AppColors.primaryText),
            const SizedBox(width: AppSpacing.sm),
            Text(label, style: AppTextStyles.tvButton),
          ],
        ),
      ),
    );
  }
}
