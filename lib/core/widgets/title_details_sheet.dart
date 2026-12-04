import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/demo_titles.dart';
import '../providers/shell_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

Future<void> showTitleDetails(BuildContext context, DemoTitle title) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusXl),
      ),
    ),
    builder: (BuildContext context) {
      return TitleDetailsSheet(title: title);
    },
  );
}

class TitleDetailsSheet extends ConsumerWidget {
  const TitleDetailsSheet({required this.title, super.key});

  final DemoTitle title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool saved = ref.watch(myListProvider).contains(title.id);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 72,
                height: 108,
                decoration: BoxDecoration(
                  color: title.posterColor,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Center(
                  child: Text(
                    title.title[0],
                    style: AppTextStyles.posterInitial,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title.title, style: AppTextStyles.headline),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${title.year} · ${title.genre} · ${title.durationLabel}',
                      style: AppTextStyles.bodySecondary,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text('★ ${title.rating} · ${title.typeLabel}', style: AppTextStyles.caption),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(title.overview, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () =>
                  ref.read(myListProvider.notifier).toggle(title.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: saved ? AppColors.card : AppColors.accent,
                foregroundColor: AppColors.primaryText,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
              ),
              icon: Icon(saved ? Icons.check : Icons.add, size: 18),
              label: Text(
                saved ? 'In My List' : 'Add to My List',
                style: AppTextStyles.button,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Demo title — playback and TMDB metadata arrive in later milestones.',
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
