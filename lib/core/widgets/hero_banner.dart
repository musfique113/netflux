import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../features/library/domain/entities/media_title.dart';
import '../../../features/watchlist/domain/entities/watchlist_entry.dart';
import '../../../features/watchlist/presentation/providers/watchlist_providers.dart';
import '../layout/app_breakpoints.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'title_details_sheet.dart';

class HeroBanner extends ConsumerWidget {
  const HeroBanner({required this.title, this.onPlay, super.key});

  final MediaTitle title;
  final VoidCallback? onPlay;

  Color get _fallbackColor => Color(title.posterColor ?? 0xFF2A2A2A);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<WatchlistEntry> entries =
        ref.watch(watchlistProvider).value ?? <WatchlistEntry>[];
    final bool saved =
        title.tmdbId != null &&
        entries.any(
          (WatchlistEntry entry) =>
              entry.tmdbId == title.tmdbId &&
              entry.mediaType == title.mediaType,
        );
    final String meta = <String>[
      if (title.year != null) title.year.toString(),
      if (title.genre.isNotEmpty) title.genre,
      if (title.durationLabel.isNotEmpty) title.durationLabel,
      if (title.rating > 0) '★ ${title.rating.toStringAsFixed(1)}',
    ].join(' · ');
    return GestureDetector(
      onTap: () => showTitleDetails(context, title),
      child: Container(
        height: heroHeightFor(
          breakpointForWidth(MediaQuery.sizeOf(context).width),
        ),
        width: double.infinity,
        color: _fallbackColor,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (title.backdropUrl != null)
              CachedNetworkImage(
                imageUrl: title.backdropUrl!,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: _fallbackColor),
                errorWidget: (_, _, _) => Container(color: _fallbackColor),
              )
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.25, -0.3),
                    radius: 1.15,
                    colors: <Color>[
                      _fallbackColor.withValues(alpha: 0.55),
                      AppColors.surface,
                      AppColors.background,
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(
                    title.mediaType == MediaType.tv
                        ? Icons.live_tv_outlined
                        : Icons.movie_creation_outlined,
                    size: 96,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0x00000000),
                    Color(0x66000000),
                    AppColors.background,
                  ],
                  stops: <double>[0.35, 0.7, 1.0],
                ),
              ),
            ),
            Positioned(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.lg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('FEATURED', style: AppTextStyles.meta),
                  const SizedBox(height: AppSpacing.xs),
                  Text(title.title, style: AppTextStyles.display),
                  const SizedBox(height: AppSpacing.xs),
                  if (meta.isNotEmpty)
                    Text(meta, style: AppTextStyles.bodySecondary),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    title.overview,
                    style: AppTextStyles.bodySecondary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      if (onPlay != null) ...<Widget>[
                        ElevatedButton.icon(
                          onPressed: onPlay,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Play'),
                        ),
                      ],
                      if (title.tmdbId != null)
                        ElevatedButton.icon(
                          onPressed: () => ref
                              .read(watchlistProvider.notifier)
                              .toggle(title),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: saved
                                ? AppColors.card
                                : AppColors.accent,
                            foregroundColor: AppColors.primaryText,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.md,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                            ),
                          ),
                          icon: Icon(saved ? Icons.check : Icons.add, size: 18),
                          label: Text(
                            saved ? 'In My List' : 'My List',
                            style: AppTextStyles.button,
                          ),
                        ),
                      OutlinedButton(
                        onPressed: () => showTitleDetails(context, title),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryText,
                          side: const BorderSide(
                            color: AppColors.secondaryText,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                          ),
                        ),
                        child: const Text(
                          'More Info',
                          style: AppTextStyles.button,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
