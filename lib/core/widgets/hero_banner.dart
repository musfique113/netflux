import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/demo_titles.dart';
import '../providers/shell_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'title_details_sheet.dart';

class HeroBanner extends ConsumerWidget {
  const HeroBanner({required this.title, super.key});

  final DemoTitle title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool saved = ref.watch(myListProvider).contains(title.id);
    return GestureDetector(
      onTap: () => showTitleDetails(context, title),
      child: Container(
        height: AppSpacing.heroHeight,
        width: double.infinity,
        color: title.posterColor,
        child: Stack(
          children: <Widget>[
            Center(
              child: Text(
                title.title[0],
                style: const TextStyle(
                  fontSize: 180,
                  fontWeight: FontWeight.w900,
                  color: Color(0x22FFFFFF),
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
                  Text(
                    '${title.year} · ${title.genre} · ${title.durationLabel} · ★ ${title.rating}',
                    style: AppTextStyles.bodySecondary,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    title.overview,
                    style: AppTextStyles.bodySecondary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: <Widget>[
                      ElevatedButton.icon(
                        onPressed: () =>
                            ref.read(myListProvider.notifier).toggle(title.id),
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
                        icon: Icon(
                          saved ? Icons.check : Icons.add,
                          size: 18,
                        ),
                        label: Text(
                          saved ? 'In My List' : 'My List',
                          style: AppTextStyles.button,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      OutlinedButton(
                        onPressed: () => showTitleDetails(context, title),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryText,
                          side: const BorderSide(color: AppColors.secondaryText),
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
                        child: const Text('More Info', style: AppTextStyles.button),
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
