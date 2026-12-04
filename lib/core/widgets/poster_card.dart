import 'package:material_ui/material_ui.dart';

import '../constants/demo_titles.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'title_details_sheet.dart';

class PosterCard extends StatelessWidget {
  const PosterCard({required this.title, super.key});

  final DemoTitle title;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showTitleDetails(context, title),
      child: SizedBox(
        width: AppSpacing.posterWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AspectRatio(
              aspectRatio: AppSpacing.posterAspectRatio,
              child: Container(
                decoration: BoxDecoration(
                  color: title.posterColor,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Stack(
                  children: <Widget>[
                    Center(
                      child: Text(
                        title.title[0],
                        style: AppTextStyles.posterInitial,
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.sm,
                      right: AppSpacing.sm,
                      bottom: AppSpacing.sm,
                      child: Text(
                        title.title,
                        style: AppTextStyles.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (title.progress != null)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(AppSpacing.radiusMd),
                            bottomRight: Radius.circular(AppSpacing.radiusMd),
                          ),
                          child: LinearProgressIndicator(
                            value: title.progress,
                            minHeight: 3,
                            backgroundColor: AppColors.progressTrack,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.progressValue,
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
              title.title,
              style: AppTextStyles.body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${title.year} · ${title.typeLabel}',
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
