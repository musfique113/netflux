import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/library/domain/entities/media_title.dart';
import '../../features/library/domain/entities/upcoming_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_format.dart';
import 'section_header.dart';
import 'title_details_sheet.dart';

class UpcomingRow extends StatelessWidget {
  const UpcomingRow({
    required this.items,
    this.posterWidth = AppSpacing.posterWidth,
    super.key,
  });

  final List<UpcomingItem> items;
  final double posterWidth;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SectionHeader(title: 'Upcoming Releases & Episodes'),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            'Release schedule from TMDB · Not on device',
            style: AppTextStyles.caption,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: posterWidth / AppSpacing.posterAspectRatio + 68,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (BuildContext context, int index) {
              final UpcomingItem item = items[index];
              final String dateLabel = formatUpcomingDate(item.airDate);
              final String sub = item.kind == UpcomingKind.tvEpisode
                  ? '${item.episodeCode.isEmpty ? 'Next ep' : item.episodeCode} · $dateLabel'
                  : dateLabel;
              return GestureDetector(
                onTap: () => showTitleDetails(
                  context,
                  MediaTitle(
                    id: 'tmdb:${item.tmdbId}',
                    tmdbId: item.tmdbId,
                    mediaType: item.mediaType,
                    title: item.title,
                    posterUrl: item.posterUrl,
                    backdropUrl: item.backdropUrl,
                    overview: item.overview,
                    releaseDate: item.airDate,
                  ),
                ),
                child: SizedBox(
                  width: posterWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AspectRatio(
                        aspectRatio: AppSpacing.posterAspectRatio,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: <Widget>[
                              if (item.posterUrl != null)
                                CachedNetworkImage(
                                  imageUrl: item.posterUrl!,
                                  fit: BoxFit.cover,
                                  placeholder: (_, _) =>
                                      Container(color: AppColors.card),
                                  errorWidget: (_, _, _) =>
                                      Container(color: AppColors.card),
                                )
                              else
                                Container(
                                  color: AppColors.card,
                                  child: Center(
                                    child: Text(
                                      item.title.isEmpty ? '?' : item.title[0],
                                      style: AppTextStyles.posterInitial,
                                    ),
                                  ),
                                ),
                              Positioned(
                                top: AppSpacing.xs,
                                left: AppSpacing.xs,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: item.inLocalLibrary
                                        ? AppColors.accent
                                        : const Color(0xCC141414),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    item.inLocalLibrary
                                        ? 'IN LIBRARY'
                                        : 'UPCOMING',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        item.title,
                        style: AppTextStyles.body,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        sub,
                        style: AppTextStyles.caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
