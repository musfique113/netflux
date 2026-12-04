import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

enum TvPlayerKeyAction { seekBack, seekForward, togglePlay, showControls, none }

TvPlayerKeyAction resolveTvPlayerKey(KeyEvent event) {
  if (event is! KeyDownEvent) {
    return TvPlayerKeyAction.none;
  }
  final LogicalKeyboardKey key = event.logicalKey;
  if (key == LogicalKeyboardKey.arrowLeft) {
    return TvPlayerKeyAction.seekBack;
  }
  if (key == LogicalKeyboardKey.arrowRight) {
    return TvPlayerKeyAction.seekForward;
  }
  if (key == LogicalKeyboardKey.arrowUp ||
      key == LogicalKeyboardKey.arrowDown) {
    return TvPlayerKeyAction.showControls;
  }
  if (key == LogicalKeyboardKey.select || key == LogicalKeyboardKey.enter) {
    return TvPlayerKeyAction.togglePlay;
  }
  return TvPlayerKeyAction.none;
}

class TvPlayerKeyHandler extends StatelessWidget {
  const TvPlayerKeyHandler({
    required this.child,
    required this.onAction,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    this.shouldHandle,
    super.key,
  });

  final Widget child;
  final void Function(TvPlayerKeyAction action) onAction;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool enabled;
  final bool Function(TvPlayerKeyAction action)? shouldHandle;

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: autofocus,
      focusNode: focusNode,
      onKeyEvent: (FocusNode node, KeyEvent event) {
        if (!enabled) return KeyEventResult.ignored;
        final TvPlayerKeyAction action = resolveTvPlayerKey(event);
        if (action == TvPlayerKeyAction.none ||
            shouldHandle?.call(action) == false) {
          return KeyEventResult.ignored;
        }
        onAction(action);
        return KeyEventResult.handled;
      },
      child: child,
    );
  }
}
