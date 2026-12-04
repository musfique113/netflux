import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netflux/features/playback/presentation/widgets/keyboard_shortcuts.dart';

void main() {
  group('resolvePlayerShortcut', () {
    KeyDownEvent down(LogicalKeyboardKey key, PhysicalKeyboardKey physical) {
      return KeyDownEvent(
        logicalKey: key,
        physicalKey: physical,
        timeStamp: Duration.zero,
      );
    }

    test('maps space and K to toggle play', () {
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.space, PhysicalKeyboardKey.space),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.togglePlay,
      );
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.keyK, PhysicalKeyboardKey.keyK),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.togglePlay,
      );
    });

    test('maps J and L to seek ten seconds', () {
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.keyJ, PhysicalKeyboardKey.keyJ),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.seekBack10,
      );
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.keyL, PhysicalKeyboardKey.keyL),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.seekForward10,
      );
    });

    test('maps arrows to seek five seconds and volume', () {
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.arrowLeft, PhysicalKeyboardKey.arrowLeft),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.seekBack5,
      );
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.arrowRight, PhysicalKeyboardKey.arrowRight),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.seekForward5,
      );
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.arrowUp, PhysicalKeyboardKey.arrowUp),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.volumeUp,
      );
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.arrowDown, PhysicalKeyboardKey.arrowDown),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.volumeDown,
      );
    });

    test('maps F to fullscreen, M to mute, Esc to close', () {
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.keyF, PhysicalKeyboardKey.keyF),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.toggleFullscreen,
      );
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.keyM, PhysicalKeyboardKey.keyM),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.toggleMute,
      );
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.escape, PhysicalKeyboardKey.escape),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.closeOrExitFullscreen,
      );
    });

    test('maps comma/period and brackets to speed steps', () {
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.comma, PhysicalKeyboardKey.comma),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.speedDown,
      );
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.period, PhysicalKeyboardKey.period),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.speedUp,
      );
      expect(
        resolvePlayerShortcut(
          down(
            LogicalKeyboardKey.bracketLeft,
            PhysicalKeyboardKey.bracketLeft,
          ),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.speedDown,
      );
      expect(
        resolvePlayerShortcut(
          down(
            LogicalKeyboardKey.bracketRight,
            PhysicalKeyboardKey.bracketRight,
          ),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.speedUp,
      );
    });

    test('ignores key-up events, unrelated keys, and text-field focus', () {
      expect(
        resolvePlayerShortcut(
          KeyUpEvent(
            logicalKey: LogicalKeyboardKey.space,
            physicalKey: PhysicalKeyboardKey.space,
            timeStamp: Duration.zero,
          ),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.none,
      );
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.keyA, PhysicalKeyboardKey.keyA),
          textFieldFocused: false,
        ),
        PlayerShortcutAction.none,
      );
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.space, PhysicalKeyboardKey.space),
          textFieldFocused: true,
        ),
        PlayerShortcutAction.none,
      );
      expect(
        resolvePlayerShortcut(
          down(LogicalKeyboardKey.keyK, PhysicalKeyboardKey.keyK),
          textFieldFocused: true,
        ),
        PlayerShortcutAction.none,
      );
    });
  });

  group('resolveShellShortcut', () {
    KeyDownEvent down(LogicalKeyboardKey key, PhysicalKeyboardKey physical) {
      return KeyDownEvent(
        logicalKey: key,
        physicalKey: physical,
        timeStamp: Duration.zero,
      );
    }

    test('maps Ctrl+K and slash to focus search', () {
      expect(
        resolveShellShortcut(
          down(LogicalKeyboardKey.keyK, PhysicalKeyboardKey.keyK),
          textFieldFocused: false,
          controlOrMetaPressed: true,
        ),
        ShellShortcutAction.focusSearch,
      );
      expect(
        resolveShellShortcut(
          down(LogicalKeyboardKey.slash, PhysicalKeyboardKey.slash),
          textFieldFocused: false,
          controlOrMetaPressed: false,
        ),
        ShellShortcutAction.focusSearch,
      );
    });

    test('plain K without a modifier does nothing', () {
      expect(
        resolveShellShortcut(
          down(LogicalKeyboardKey.keyK, PhysicalKeyboardKey.keyK),
          textFieldFocused: false,
          controlOrMetaPressed: false,
        ),
        ShellShortcutAction.none,
      );
    });

    test('nothing fires while a text field is focused', () {
      expect(
        resolveShellShortcut(
          down(LogicalKeyboardKey.slash, PhysicalKeyboardKey.slash),
          textFieldFocused: true,
          controlOrMetaPressed: false,
        ),
        ShellShortcutAction.none,
      );
      expect(
        resolveShellShortcut(
          down(LogicalKeyboardKey.keyK, PhysicalKeyboardKey.keyK),
          textFieldFocused: true,
          controlOrMetaPressed: true,
        ),
        ShellShortcutAction.none,
      );
    });
  });

  group('PlayerShortcuts widget', () {
    Future<void> pumpShortcuts(
      WidgetTester tester,
      List<PlayerShortcutAction> seen,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlayerShortcuts(
              autofocus: true,
              onAction: seen.add,
              child: const SizedBox(width: 100, height: 100),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('dispatches player actions for keyboard input',
        (WidgetTester tester) async {
      final List<PlayerShortcutAction> seen = <PlayerShortcutAction>[];
      await pumpShortcuts(tester, seen);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyM);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyEvent(LogicalKeyboardKey.comma);
      await tester.sendKeyEvent(LogicalKeyboardKey.period);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(seen, <PlayerShortcutAction>[
        PlayerShortcutAction.togglePlay,
        PlayerShortcutAction.seekBack10,
        PlayerShortcutAction.seekForward10,
        PlayerShortcutAction.seekBack5,
        PlayerShortcutAction.volumeUp,
        PlayerShortcutAction.toggleMute,
        PlayerShortcutAction.toggleFullscreen,
        PlayerShortcutAction.speedDown,
        PlayerShortcutAction.speedUp,
        PlayerShortcutAction.closeOrExitFullscreen,
      ]);
    });

    testWidgets('does not fire while a text field is focused',
        (WidgetTester tester) async {
      final List<PlayerShortcutAction> seen = <PlayerShortcutAction>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlayerShortcuts(
              autofocus: true,
              onAction: seen.add,
              child: const TextField(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.pump();
      expect(seen, isEmpty);
    });
  });

  group('ShellShortcuts widget', () {
    testWidgets('Ctrl+K and slash focus search',
        (WidgetTester tester) async {
      final List<ShellShortcutAction> seen = <ShellShortcutAction>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ShellShortcuts(
              onAction: seen.add,
              child: const SizedBox(width: 100, height: 100),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.slash);
      await tester.pump();
      expect(seen, <ShellShortcutAction>[
        ShellShortcutAction.focusSearch,
        ShellShortcutAction.focusSearch,
      ]);
    });
  });
}
