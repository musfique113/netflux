import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../features/library/domain/entities/media_title.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'title_details_sheet.dart';

class PosterCard extends StatefulWidget {
  const PosterCard({required this.title, this.width, super.key});

  final MediaTitle title;
  final double? width;

  @override
  State<PosterCard> createState() => _PosterCardState();
}

class _PosterCardState extends State<PosterCard> {
  bool _hovered = false;
  bool _focused = false;

  MediaTitle get title => widget.title;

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

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.select ||
            event.logicalKey == LogicalKeyboardKey.space)) {
      showTitleDetails(context, title);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final double width = widget.width ?? AppSpacing.posterWidth;
    return Focus(
      onFocusChange: (bool value) => setState(() => _focused = value),
      onKeyEvent: _onKey,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: () => showTitleDetails(context, title),
          child: SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AspectRatio(
                  aspectRatio: AppSpacing.posterAspectRatio,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(
                        color: _focused
                            ? AppColors.primaryText
                            : _hovered
                            ? AppColors.accent.withValues(alpha: 0.8)
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      child: Stack(
                        fit: StackFit.expand,
                        children: <Widget>[
                          _artwork(),
                          if (_hovered)
                            Container(color: const Color(0x14FFFFFF)),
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
                          if (title.completed)
                            const Positioned(
                              top: AppSpacing.sm,
                              right: AppSpacing.sm,
                              child: Icon(
                                Icons.check_circle,
                                size: 20,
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
                                minHeight: 3,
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
        ),
      ),
    );
  }
}
