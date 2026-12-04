import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netflux/core/constants/demo_titles.dart';
import 'package:netflux/core/device/tv_detection.dart';
import 'package:netflux/features/library/data/datasources/library_local_datasource.dart';
import 'package:netflux/features/library/data/models/demo_title_mapper.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/library/presentation/providers/library_providers.dart';
import 'package:netflux/features/tv/presentation/pages/tv_shell.dart';
import 'package:netflux/features/tv/presentation/widgets/tv_row.dart';

void main() {
  late LibraryDatabase testDb;

  setUp(() {
    testDb = LibraryDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await testDb.close();
  });

  void setTvViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  final tvOverrides = [
    tvModeProvider.overrideWith((Ref ref) async => true),
    libraryDatabaseProvider.overrideWith((Ref ref) => testDb),
  ];

  String? focusedKey(WidgetTester tester) {
    final Finder focused = find.byWidgetPredicate(
      (Widget widget) => widget is AnimatedScale && widget.scale == 1.06,
    );
    if (focused.evaluate().isEmpty) {
      return null;
    }
    final Element element = tester.element(focused.first);
    String? found;
    element.visitAncestorElements((Element ancestor) {
      final Key? key = ancestor.widget.key;
      if (key is ValueKey<String>) {
        found = key.value;
        return false;
      }
      return true;
    });
    return found;
  }

  Future<void> pumpTvShell(WidgetTester tester) async {
    setTvViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: tvOverrides,
        child: const MaterialApp(home: TvShell()),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('TvShell focus', () {
    testWidgets('focus starts on the Home rail item', (
      WidgetTester tester,
    ) async {
      await pumpTvShell(tester);
      expect(focusedKey(tester), 'tv-nav-0');
      expect(FocusManager.instance.primaryFocus, isNotNull);
    });

    testWidgets('arrow down and up move focus between rail items', (
      WidgetTester tester,
    ) async {
      await pumpTvShell(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(focusedKey(tester), 'tv-nav-1');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(focusedKey(tester), 'tv-nav-0');
    });

    testWidgets('arrow right leaves the rail and arrow left returns', (
      WidgetTester tester,
    ) async {
      await pumpTvShell(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      final String? inContent = focusedKey(tester);
      expect(inContent, isNotNull);
      expect(inContent, isNot('tv-nav-0'));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(focusedKey(tester)?.startsWith('tv-nav-'), isTrue);
    });

    testWidgets('focus is never lost while moving around the home screen', (
      WidgetTester tester,
    ) async {
      await pumpTvShell(tester);
      final List<LogicalKeyboardKey> keys = <LogicalKeyboardKey>[
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.arrowRight,
      ];
      for (final LogicalKeyboardKey key in keys) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(
          FocusManager.instance.primaryFocus,
          isNotNull,
          reason: 'focus lost after $key',
        );
        expect(focusedKey(tester), isNotNull);
      }
    });

    testWidgets('selecting Search in the rail switches the page', (
      WidgetTester tester,
    ) async {
      await pumpTvShell(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(focusedKey(tester), 'tv-nav-1');
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(find.text('Browse by genre'), findsOneWidget);
    });
  });

  group('TvContentRow focus', () {
    final List<MediaTitle> titles = trendingTitles
        .map((DemoTitle d) => d.toMediaTitle())
        .toList();

    Future<void> pumpRow(WidgetTester tester) async {
      setTvViewport(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: tvOverrides,
          child: MaterialApp(
            home: Scaffold(
              body: TvContentRow(
                title: 'Row',
                titles: titles,
                autofocusFirst: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('arrow keys move focus across the row', (
      WidgetTester tester,
    ) async {
      await pumpRow(tester);
      expect(focusedKey(tester), 'tv-card-${titles[0].id}');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(focusedKey(tester), 'tv-card-${titles[1].id}');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(focusedKey(tester), 'tv-card-${titles[2].id}');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(focusedKey(tester), 'tv-card-${titles[1].id}');
    });

    testWidgets('select on a focused card opens the TV details page', (
      WidgetTester tester,
    ) async {
      await pumpRow(tester);
      expect(focusedKey(tester), 'tv-card-${titles[0].id}');
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Demo title — import your own files to see real titles here.',
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(focusedKey(tester), isNotNull);
    });
  });
}
