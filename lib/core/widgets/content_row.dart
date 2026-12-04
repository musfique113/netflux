import 'package:material_ui/material_ui.dart';

import '../../../features/library/domain/entities/media_title.dart';
import '../theme/app_spacing.dart';
import 'poster_card.dart';
import 'section_header.dart';

class ContentRow extends StatelessWidget {
  const ContentRow({
    required this.title,
    required this.titles,
    this.onSeeAll,
    this.posterWidth = AppSpacing.posterWidth,
    super.key,
  });

  final String title;
  final List<MediaTitle> titles;
  final VoidCallback? onSeeAll;
  final double posterWidth;

  @override
  Widget build(BuildContext context) {
    final double rowHeight = posterWidth / AppSpacing.posterAspectRatio + 52;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SectionHeader(title: title, onSeeAll: onSeeAll),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: rowHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemCount: titles.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (BuildContext context, int index) {
              return PosterCard(title: titles[index], width: posterWidth);
            },
          ),
        ),
      ],
    );
  }
}
