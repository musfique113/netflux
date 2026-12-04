import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../domain/entities/user_profile.dart';
import '../providers/profile_providers.dart';

class PersonalRatingSection extends ConsumerWidget {
  const PersonalRatingSection({required this.title, super.key});

  final MediaTitle title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int profileId = ref.watch(activeProfileIdProvider);
    final ({int? titleId, int? tmdbId, MediaType mediaType}) key = (
      titleId: title.dbId,
      tmdbId: title.tmdbId,
      mediaType: title.mediaType,
    );
    final AsyncValue<PersonalRating?> ratingAsync = ref.watch(
      titlePersonalRatingProvider(key),
    );
    final PersonalRating? current = ratingAsync.value;
    final int currentStars = current == null ? 0 : current.rating.round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Text('Your Rating', style: AppTextStyles.headline),
            const SizedBox(width: AppSpacing.sm),
            const Text('(Saved locally)', style: AppTextStyles.caption),
            const Spacer(),
            if (current != null)
              TextButton(
                onPressed: () async {
                  await ref
                      .read(profileRepositoryProvider)
                      .clearRating(
                        profileId: profileId,
                        titleId: title.dbId,
                        tmdbId: title.tmdbId,
                        mediaType: title.mediaType,
                      );
                  ref.invalidate(titlePersonalRatingProvider(key));
                  ref.invalidate(activeProfileRatingsProvider);
                },
                child: const Text('Clear'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children:
              List<Widget>.generate(5, (int index) {
                final int star = index + 1;
                final bool filled = star <= currentStars;
                return IconButton(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  tooltip: 'Rate $star of 5 stars',
                  icon: Icon(
                    filled ? Icons.star : Icons.star_border,
                    color: filled ? AppColors.accent : AppColors.secondaryText,
                    size: 26,
                  ),
                  onPressed: () async {
                    if (currentStars == star) {
                      await ref
                          .read(profileRepositoryProvider)
                          .clearRating(
                            profileId: profileId,
                            titleId: title.dbId,
                            tmdbId: title.tmdbId,
                            mediaType: title.mediaType,
                          );
                    } else {
                      await ref
                          .read(profileRepositoryProvider)
                          .setRating(
                            profileId: profileId,
                            titleId: title.dbId,
                            tmdbId: title.tmdbId,
                            mediaType: title.mediaType,
                            rating: star.toDouble(),
                          );
                    }
                    ref.invalidate(titlePersonalRatingProvider(key));
                    ref.invalidate(activeProfileRatingsProvider);
                  },
                );
              })..add(
                Expanded(
                  child: Text(
                    currentStars > 0
                        ? '$currentStars / 5'
                        : 'Tap a star to rate',
                    style: AppTextStyles.caption,
                  ),
                ),
              ),
        ),
      ],
    );
  }
}
