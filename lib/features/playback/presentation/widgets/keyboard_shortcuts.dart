import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

enum PlayerShortcutAction {
  togglePlay,
  seekBack10,
  seekForward10,
  seekBack5,
  seekForward5,
  volumeUp,
  volumeDown,
  toggleMute,
  toggleFullscreen,
  speedUp,
  speedDown,
  closeOrExitFullscreen,
  none,
}

PlayerShortcutAction resolvePlayerShortcut(
  KeyEvent event, {
  required bool textFieldFocused,
}) {
  if (event is! KeyDownEvent) {
    return PlayerShortcutAction.none;
  }
  if (textFieldFocused) {
    return PlayerShortcutAction.none;
  }
  final LogicalKeyboardKey key = event.logicalKey;
  if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.keyK) {
    return PlayerShortcutAction.togglePlay;
  }
  if (key == LogicalKeyboardKey.keyJ) {
    return PlayerShortcutAction.seekBack10;
  }
  if (key == LogicalKeyboardKey.keyL) {
    return PlayerShortcutAction.seekForward10;
  }
  if (key == LogicalKeyboardKey.arrowLeft) {
    return PlayerShortcutAction.seekBack5;
  }
  if (key == LogicalKeyboardKey.arrowRight) {
    return PlayerShortcutAction.seekForward5;
  }
  if (key == LogicalKeyboardKey.arrowUp) {
    return PlayerShortcutAction.volumeUp;
  }
  if (key == LogicalKeyboardKey.arrowDown) {
    return PlayerShortcutAction.volumeDown;
  }
  if (key == LogicalKeyboardKey.keyF) {
    return PlayerShortcutAction.toggleFullscreen;
  }
  if (key == LogicalKeyboardKey.keyM) {
    return PlayerShortcutAction.toggleMute;
  }
  if (key == LogicalKeyboardKey.comma ||
      key == LogicalKeyboardKey.less ||
      key == LogicalKeyboardKey.bracketLeft ||
      key == LogicalKeyboardKey.braceLeft) {
    return PlayerShortcutAction.speedDown;
  }
  if (key == LogicalKeyboardKey.period ||
      key == LogicalKeyboardKey.greater ||
      key == LogicalKeyboardKey.bracketRight ||
      key == LogicalKeyboardKey.braceRight) {
    return PlayerShortcutAction.speedUp;
  }
  if (key == LogicalKeyboardKey.escape) {
    return PlayerShortcutAction.closeOrExitFullscreen;
  }
  return PlayerShortcutAction.none;
}

enum ShellShortcutAction { focusSearch, none }

ShellShortcutAction resolveShellShortcut(
  KeyEvent event, {
  required bool textFieldFocused,
  required bool controlOrMetaPressed,
}) {
  if (event is! KeyDownEvent) {
    return ShellShortcutAction.none;
  }
  if (textFieldFocused) {
    return ShellShortcutAction.none;
  }
  if (event.logicalKey == LogicalKeyboardKey.keyK && controlOrMetaPressed) {
    return ShellShortcutAction.focusSearch;
  }
  if (event.logicalKey == LogicalKeyboardKey.slash) {
    return ShellShortcutAction.focusSearch;
  }
  return ShellShortcutAction.none;
}

bool isTextFieldFocused() {
  final BuildContext? context = FocusManager.instance.primaryFocus?.context;
  if (context == null) {
    return false;
  }
  return context.widget is EditableText ||
      context.findAncestorWidgetOfExactType<EditableText>() != null;
}

class PlayerShortcuts extends StatelessWidget {
  const PlayerShortcuts({
    required this.child,
    required this.onAction,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    super.key,
  });

  final Widget child;
  final void Function(PlayerShortcutAction action) onAction;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return child;
    }
    return Focus(
      autofocus: autofocus,
      focusNode: focusNode,
      onKeyEvent: (FocusNode node, KeyEvent event) {
        final PlayerShortcutAction action = resolvePlayerShortcut(
          event,
          textFieldFocused: isTextFieldFocused(),
        );
        if (action == PlayerShortcutAction.none) {
          return KeyEventResult.ignored;
        }
        onAction(action);
        return KeyEventResult.handled;
      },
      child: child,
    );
  }
}

class ShellShortcuts extends StatelessWidget {
  const ShellShortcuts({
    required this.child,
    required this.onAction,
    super.key,
  });

  final Widget child;
  final void Function(ShellShortcutAction action) onAction;

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (FocusNode node, KeyEvent event) {
        final ShellShortcutAction action = resolveShellShortcut(
          event,
          textFieldFocused: isTextFieldFocused(),
          controlOrMetaPressed:
              HardwareKeyboard.instance.isControlPressed ||
              HardwareKeyboard.instance.isMetaPressed,
        );
        if (action == ShellShortcutAction.none) {
          return KeyEventResult.ignored;
        }
        onAction(action);
        return KeyEventResult.handled;
      },
      child: child,
    );
  }
}
