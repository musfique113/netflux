import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/utils/duration_format.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../playback/domain/entities/history_item.dart';
import '../../../playback/presentation/pages/player_page.dart';
import '../../../playback/presentation/providers/player_providers.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<HistoryItem>> historyAsync = ref.watch(
      playbackHistoryProvider,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Playback History')),
      body: historyAsync.when(
        data: (List<HistoryItem> items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.history,
              title: 'No playback history yet',
              message: 'Watch something and it will show up here.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            itemCount: items.length,
            separatorBuilder: (_, _) =>
                const Divider(color: AppColors.card, height: 1),
            itemBuilder: (BuildContext context, int index) {
              final HistoryItem item = items[index];
              final String? posterUrl = item.title?.posterUrl;
              final bool done = item.progress.completed;
              final String status = done
                  ? 'Watched'
                  : '${formatDuration(Duration(milliseconds: item.progress.durationMs - item.progress.positionMs))} left';
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  child: SizedBox(
                    width: 48,
                    height: 72,
                    child: posterUrl == null
                        ? Container(
                            color: AppColors.card,
                            child: Center(
                              child: Text(
                                item.displayTitle.isEmpty
                                    ? '?'
                                    : item.displayTitle[0],
                                style: AppTextStyles.posterInitial,
                              ),
                            ),
                          )
                        : CachedNetworkImage(
                            imageUrl: posterUrl,
                            fit: BoxFit.cover,
                            placeholder: (_, _) =>
                                Container(color: AppColors.card),
                            errorWidget: (_, _, _) =>
                                Container(color: AppColors.card),
                          ),
                  ),
                ),
                title: Text(
                  item.displayTitle,
                  style: AppTextStyles.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (item.episodeLabel.isNotEmpty)
                      Text(item.episodeLabel, style: AppTextStyles.caption),
                    Row(
                      children: <Widget>[
                        if (done)
                          const Padding(
                            padding: EdgeInsets.only(right: 4),
                            child: Icon(
                              Icons.check_circle,
                              size: 14,
                              color: AppColors.accent,
                            ),
                          ),
                        Expanded(
                          child: Text(
                            '$status · ${relativeDate(item.progress.updatedAt)}',
                            style: AppTextStyles.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: item.progress.fraction,
                      minHeight: 3,
                      backgroundColor: AppColors.progressTrack,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.progressValue,
                      ),
                    ),
                  ],
                ),
                onTap: () {
                  if (!item.file.isAvailable) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'This file is missing or inaccessible on device.',
                        ),
                      ),
                    );
                    return;
                  }
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          PlayerPage(file: item.file, title: item.title),
                    ),
                  );
                },
              );
            },
          );
        },
        loading: () => const ShimmerHistoryList(),
        error: (_, _) => const EmptyState(
          icon: Icons.history,
          title: 'History could not be loaded',
          message: 'Try again later.',
        ),
      ),
    );
  }
}
