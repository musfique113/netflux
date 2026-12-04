import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../history/presentation/pages/history_page.dart';
import '../../../library/data/services/media_scanner_service.dart';
import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_source.dart';
import '../../../library/presentation/providers/import_providers.dart';
import '../../../library/presentation/widgets/manual_match_dialog.dart';
import '../../../playback/presentation/pages/player_page.dart';
import '../../../sync/presentation/pages/account_page.dart';

enum _DownloadsFilter { all, unmatched, matched, missing }

class DownloadsPage extends ConsumerStatefulWidget {
  const DownloadsPage({super.key});

  @override
  ConsumerState<DownloadsPage> createState() => _DownloadsPageState();
}

class _DownloadsPageState extends ConsumerState<DownloadsPage> {
  _DownloadsFilter _filter = _DownloadsFilter.all;
  bool _showPlatformInfo = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => ref.read(importProvider.notifier).loadExisting(),
    );
  }

  List<ImportedFileEntry> _filtered(List<ImportedFileEntry> all) {
    switch (_filter) {
      case _DownloadsFilter.all:
        return all;
      case _DownloadsFilter.unmatched:
        return all.where((ImportedFileEntry e) => !e.matched).toList();
      case _DownloadsFilter.matched:
        return all.where((ImportedFileEntry e) => e.matched).toList();
      case _DownloadsFilter.missing:
        return all.where((ImportedFileEntry e) => !e.file.isAvailable).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ImportState importState = ref.watch(importProvider);
    final List<ImportedFileEntry> visibleFiles = _filtered(importState.files);
    final int unmatchedCount = importState.files
        .where((ImportedFileEntry e) => !e.matched)
        .length;
    final int missingCount = importState.files
        .where((ImportedFileEntry e) => !e.file.isAvailable)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Downloads'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Folder access notes',
            onPressed: () =>
                setState(() => _showPlatformInfo = !_showPlatformInfo),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profile & settings',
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
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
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
                        : () => ref
                              .read(importProvider.notifier)
                              .addAndScanFolder(),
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
                    icon: const Icon(
                      Icons.create_new_folder_outlined,
                      size: 18,
                    ),
                    label: const Text(
                      'Add folder',
                      style: AppTextStyles.button,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_showPlatformInfo)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              child: Card(
                color: AppColors.card,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    'Folder access uses Android Storage Access Framework (SAF) and Apple security-scoped bookmarks so Netflux only reads folders you choose. Background automatic scanning is restricted by mobile and sandboxed OS policies; use Rescan to check for new or removed files.',
                    style: AppTextStyles.caption,
                  ),
                ),
              ),
            ),
          if (importState.sources.isNotEmpty)
            _SourcesSection(
              sources: importState.sources,
              running: importState.running,
              onRescanAll: () =>
                  ref.read(importProvider.notifier).rescanAllSources(),
              onRescan: (MediaSource s) =>
                  ref.read(importProvider.notifier).rescanSource(s),
              onReauthorize: (MediaSource s) =>
                  ref.read(importProvider.notifier).reauthorizeSource(s),
              onRemove: (MediaSource s) =>
                  ref.read(importProvider.notifier).removeSource(s),
            ),
          if (importState.running)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    importState.activeSourceName != null
                        ? 'Scanning ${importState.activeSourceName}: ${importState.scanned} files · ${importState.matched} matched'
                        : 'Importing ${importState.scanned} of ${importState.total} · ${importState.matched} matched',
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
              ),
            ),
          if (!importState.running && importState.errorMessage != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              child: Card(
                color: AppColors.accent.withValues(alpha: 0.15),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    importState.errorMessage!,
                    style: AppTextStyles.bodySecondary,
                  ),
                ),
              ),
            ),
          if (!importState.running &&
              importState.lastSummary != null &&
              !importState.lastSummary!.hasError)
            _ScanSummaryBanner(summary: importState.lastSummary!),
          if (importState.files.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: <Widget>[
                  ChoiceChip(
                    label: Text('All (${importState.files.length})'),
                    selected: _filter == _DownloadsFilter.all,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.card,
                    onSelected: (_) =>
                        setState(() => _filter = _DownloadsFilter.all),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: Text('Unmatched ($unmatchedCount)'),
                    selected: _filter == _DownloadsFilter.unmatched,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.card,
                    onSelected: (_) =>
                        setState(() => _filter = _DownloadsFilter.unmatched),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: Text(
                      'Matched (${importState.files.length - unmatchedCount})',
                    ),
                    selected: _filter == _DownloadsFilter.matched,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.card,
                    onSelected: (_) =>
                        setState(() => _filter = _DownloadsFilter.matched),
                  ),
                  if (missingCount > 0) ...<Widget>[
                    const SizedBox(width: AppSpacing.sm),
                    ChoiceChip(
                      label: Text('Missing ($missingCount)'),
                      selected: _filter == _DownloadsFilter.missing,
                      selectedColor: AppColors.accent,
                      backgroundColor: AppColors.card,
                      onSelected: (_) =>
                          setState(() => _filter = _DownloadsFilter.missing),
                    ),
                  ],
                ],
              ),
            ),
          Expanded(
            child: importState.files.isEmpty && importState.sources.isEmpty
                ? const EmptyState(
                    icon: Icons.download,
                    title: 'No downloads yet',
                    message: 'Import videos or add a local folder to scan. Files stay on your device.',
                  )
                : visibleFiles.isEmpty
                ? const EmptyState(
                    icon: Icons.filter_list_off,
                    title: 'No files in this view',
                    message: 'Try another filter or rescan your folders.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    itemCount: visibleFiles.length,
                    separatorBuilder: (_, _) =>
                        const Divider(color: AppColors.card, height: 1),
                    itemBuilder: (BuildContext context, int index) {
                      final ImportedFileEntry entry = visibleFiles[index];
                      return _FileTile(
                        entry: entry,
                        onMatch: () => showManualMatchDialog(context, entry),
                        onRemoveRecord: entry.file.id == null
                            ? null
                            : () => ref
                                  .read(importProvider.notifier)
                                  .removeFileRecord(entry.file.id!),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SourcesSection extends StatelessWidget {
  const _SourcesSection({
    required this.sources,
    required this.running,
    required this.onRescanAll,
    required this.onRescan,
    required this.onReauthorize,
    required this.onRemove,
  });

  final List<MediaSource> sources;
  final bool running;
  final VoidCallback onRescanAll;
  final void Function(MediaSource) onRescan;
  final void Function(MediaSource) onReauthorize;
  final void Function(MediaSource) onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Card(
        color: AppColors.card,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text('Media Folders', style: AppTextStyles.title),
                  ),
                  TextButton.icon(
                    onPressed: running ? null : onRescanAll,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Rescan all'),
                  ),
                ],
              ),
              ...sources.map((MediaSource source) {
                final bool accessible =
                    source.status == MediaSourceStatus.accessible;
                final String statusLabel = accessible
                    ? '${source.fileCount} files'
                    : source.status == MediaSourceStatus.permissionDenied
                    ? 'Permission required'
                    : 'Folder missing';
                final String scanned = source.lastScannedAt == null
                    ? ''
                    : ' · ${relativeDate(source.lastScannedAt!)}';
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    accessible ? Icons.folder : Icons.folder_off,
                    color: accessible
                        ? AppColors.secondaryText
                        : AppColors.accent,
                  ),
                  title: Text(
                    source.name,
                    style: AppTextStyles.body,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '$statusLabel$scanned',
                    style: AppTextStyles.caption,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (!accessible)
                        TextButton(
                          onPressed: running
                              ? null
                              : () => onReauthorize(source),
                          child: const Text('Fix access'),
                        )
                      else
                        IconButton(
                          tooltip: 'Rescan folder',
                          icon: const Icon(Icons.refresh, size: 18),
                          onPressed: running ? null : () => onRescan(source),
                        ),
                      IconButton(
                        tooltip: 'Remove folder',
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: running ? null : () => onRemove(source),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanSummaryBanner extends StatelessWidget {
  const _ScanSummaryBanner({required this.summary});

  final ScanSummary summary;

  @override
  Widget build(BuildContext context) {
    final String text =
        '${summary.sourceName}: ${summary.totalSeen} scanned · '
        '${summary.added} added · ${summary.updated} updated · '
        '${summary.relocated} moved · ${summary.removed} missing · '
        '${summary.needsReview + summary.unmatched} need review';
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Text(text, style: AppTextStyles.caption),
    );
  }
}

class _FileTile extends StatelessWidget {
  const _FileTile({
    required this.entry,
    required this.onMatch,
    this.onRemoveRecord,
  });

  final ImportedFileEntry entry;
  final VoidCallback onMatch;
  final VoidCallback? onRemoveRecord;

  @override
  Widget build(BuildContext context) {
    final MediaFile file = entry.file;
    final String matchLabel;
    if (!file.isAvailable) {
      matchLabel = file.fileStatus == MediaFileStatus.inaccessible
          ? 'Permission denied'
          : 'Missing on disk';
    } else if (entry.matched) {
      matchLabel = entry.matchedTitle?.title ?? 'Matched';
    } else if (file.matchStatus == MatchStatus.needsReview) {
      matchLabel = 'Needs review';
    } else {
      matchLabel = 'Unmatched';
    }

    final String details = <String>[
      if (file.quality != null) file.quality!,
      file.sizeLabel,
      if (file.season != null && file.episode != null)
        'S${file.season}E${file.episode}',
      matchLabel,
    ].join(' · ');

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        file.isAvailable ? Icons.movie : Icons.warning_amber,
        color: file.isAvailable ? AppColors.secondaryText : AppColors.accent,
      ),
      title: Text(
        file.fileName,
        style: file.isAvailable
            ? AppTextStyles.body
            : AppTextStyles.bodySecondary,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        details,
        style: AppTextStyles.caption,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!file.isAvailable && onRemoveRecord != null)
            IconButton(
              tooltip: 'Remove missing entry',
              icon: const Icon(
                Icons.delete_outline,
                size: 18,
                color: AppColors.secondaryText,
              ),
              onPressed: onRemoveRecord,
            ),
          if (entry.matched)
            IconButton(
              tooltip: 'Edit match',
              icon: Icon(
                file.isManualMatch ? Icons.verified : Icons.check_circle,
                color: AppColors.accent,
              ),
              onPressed: onMatch,
            )
          else
            TextButton(
              onPressed: onMatch,
              child: const Text('Match', style: AppTextStyles.button),
            ),
        ],
      ),
      onTap: () {
        if (!file.isAvailable) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'This file is missing or inaccessible. Rescan or re-grant folder access.',
              ),
            ),
          );
          return;
        }
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) =>
                PlayerPage(file: file, title: entry.matchedTitle),
          ),
        );
      },
    );
  }
}
