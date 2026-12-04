import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../library/domain/entities/media_title.dart';
import 'tv_poster_card.dart';

class TvContentRow extends StatelessWidget {
  const TvContentRow({
    required this.title,
    required this.titles,
    this.cardWidth = 200,
    this.autofocusFirst = false,
    super.key,
  });

  final String title;
  final List<MediaTitle> titles;
  final double cardWidth;
  final bool autofocusFirst;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Text(title, style: AppTextStyles.tvHeadline),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: cardWidth / AppSpacing.posterAspectRatio + 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            itemCount: titles.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.lg),
            itemBuilder: (BuildContext context, int index) {
              return TvPosterCard(
                key: ValueKey<String>('tv-card-${titles[index].id}'),
                title: titles[index],
                width: cardWidth,
                autofocus: autofocusFirst && index == 0,
              );
            },
          ),
        ),
      ],
    );
  }
}
