import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/title_details_sheet.dart';
import '../../../library/domain/entities/media_title.dart';
import 'tv_focusable.dart';

class TvPosterCard extends StatelessWidget {
  const TvPosterCard({
    required this.title,
    this.width = 200,
    this.autofocus = false,
    this.focusNode,
    super.key,
  });

  final MediaTitle title;
  final double width;
  final bool autofocus;
  final FocusNode? focusNode;

  Color get _fallbackColor => Color(title.posterColor ?? 0xFF2A2A2A);

  Widget _artwork() {
    final String? posterUrl = title.posterUrl;
    if (posterUrl == null) {
      return Container(
        color: _fallbackColor,
        child: Center(
          child: Text(
            title.title.isEmpty ? '?' : title.title[0],
            style: AppTextStyles.posterInitial,
          ),
        ),
      );
    }
    return CachedNetworkImage(
      imageUrl: posterUrl,
      fit: BoxFit.cover,
      placeholder: (_, _) => Container(color: _fallbackColor),
      errorWidget: (_, _, _) => Container(
        color: _fallbackColor,
        child: Center(
          child: Text(
            title.title.isEmpty ? '?' : title.title[0],
            style: AppTextStyles.posterInitial,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      autofocus: autofocus,
      focusNode: focusNode,
      onSelect: () => showTitleDetails(context, title),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AspectRatio(
              aspectRatio: AppSpacing.posterAspectRatio,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    _artwork(),
                    if (title.completed)
                      const Positioned(
                        top: AppSpacing.sm,
                        right: AppSpacing.sm,
                        child: Icon(
                          Icons.check_circle,
                          size: 24,
                          color: AppColors.accent,
                        ),
                      ),
                    if (title.progress != null)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: LinearProgressIndicator(
                          value: title.progress,
                          minHeight: 4,
                          backgroundColor: AppColors.progressTrack,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.progressValue,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title.title,
              style: AppTextStyles.body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${title.year ?? ''} · ${title.typeLabel}',
              style: AppTextStyles.caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
