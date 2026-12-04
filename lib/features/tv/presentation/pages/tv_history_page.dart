import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/utils/duration_format.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../playback/domain/entities/history_item.dart';
import '../../../playback/presentation/pages/player_page.dart';
import '../../../playback/presentation/providers/player_providers.dart';
import '../widgets/tv_focusable.dart';

class TvHistoryPage extends ConsumerWidget {
  const TvHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<HistoryItem>> historyAsync = ref.watch(
      playbackHistoryProvider,
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxl,
          vertical: AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Playback History', style: AppTextStyles.tvDisplay),
            const SizedBox(height: AppSpacing.xl),
            historyAsync.when(
              data: (List<HistoryItem> items) {
                if (items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.history,
                    title: 'No playback history yet',
                    message: 'Watch something and it will show up here.',
                  );
                }
                return Column(
                  children: items.map((HistoryItem item) {
                    final String? posterUrl = item.title?.posterUrl;
                    final bool done = item.progress.completed;
                    final String status = done
                        ? 'Watched'
                        : '${formatDuration(Duration(milliseconds: item.progress.durationMs - item.progress.positionMs))} left';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: TvFocusable(
                        borderRadius: AppSpacing.radiusMd,
                        onSelect: !item.file.isAvailable
                            ? null
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (BuildContext context) =>
                                        PlayerPage(
                                          file: item.file,
                                          title: item.title,
                                        ),
                                  ),
                                );
                              },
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
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusSm,
                                ),
                                child: SizedBox(
                                  width: 72,
                                  height: 108,
                                  child: posterUrl == null
                                      ? Container(
                                          color: AppColors.surface,
                                          child: Center(
                                            child: Text(
                                              item.displayTitle.isEmpty
                                                  ? '?'
                                                  : item.displayTitle[0],
                                              style:
                                                  AppTextStyles.posterInitial,
                                            ),
                                          ),
                                        )
                                      : CachedNetworkImage(
                                          imageUrl: posterUrl,
                                          fit: BoxFit.cover,
                                          placeholder: (_, _) => Container(
                                            color: AppColors.surface,
                                          ),
                                          errorWidget: (_, _, _) => Container(
                                            color: AppColors.surface,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.lg),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      item.displayTitle,
                                      style: AppTextStyles.body,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (item.episodeLabel.isNotEmpty)
                                      Text(
                                        item.episodeLabel,
                                        style: AppTextStyles.caption,
                                      ),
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
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                            AppColors.progressValue,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              error: (_, _) => const EmptyState(
                icon: Icons.history,
                title: 'History could not be loaded',
                message: 'Try again later.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
