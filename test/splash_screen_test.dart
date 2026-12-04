import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netflux/core/theme/app_theme.dart';
import 'package:netflux/features/splash/presentation/pages/netflux_splash_screen.dart';

void main() {
  late int completions;
  late List<MethodCall> haptics;

  setUp(() {
    completions = 0;
    haptics = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (
          MethodCall call,
        ) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Widget splash({bool reducedMotion = false, bool enableHaptics = true}) {
    return MaterialApp(
      theme: AppTheme.dark,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reducedMotion),
        child: NetfluxSplashScreen(
          haptics: enableHaptics,
          onFinished: () => completions++,
        ),
      ),
    );
  }

  testWidgets('Completes once after the full animation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(splash());
    await tester.pump(const Duration(milliseconds: 3399));
    expect(completions, 0);

    await tester.pump(const Duration(milliseconds: 17));
    expect(completions, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(completions, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Disposing during the animation never calls onFinished', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(splash());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 4));

    expect(completions, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reduced motion skips the animation and haptics', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(splash(reducedMotion: true));
    expect(completions, 1);
    await tester.pump(const Duration(seconds: 4));

    expect(completions, 1);
    expect(haptics, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Enabling reduced motion during playback completes once', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(splash());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(splash(reducedMotion: true));
    expect(completions, 1);
    await tester.pump(const Duration(seconds: 4));
    expect(completions, 1);
    expect(haptics, isEmpty);
  });

  testWidgets('Mobile haptic fires once when the play triangle appears', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(splash());
    await tester.pump(const Duration(milliseconds: 2100));
    expect(haptics, isEmpty);
    await tester.pump(const Duration(milliseconds: 100));

    expect(haptics, hasLength(1));
    expect(haptics.single.arguments, 'HapticFeedbackType.mediumImpact');
    await tester.pumpAndSettle();
    expect(haptics, hasLength(1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Haptics can be disabled', (WidgetTester tester) async {
    await tester.pumpWidget(splash(enableHaptics: false));
    await tester.pumpAndSettle();

    expect(haptics, isEmpty);
    expect(completions, 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Desktop does not request mobile haptics', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(splash());
    await tester.pumpAndSettle();

    expect(haptics, isEmpty);
    expect(completions, 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  for (final Size size in <Size>[
    const Size(390, 844),
    const Size(1280, 800),
    const Size(1920, 1080),
  ]) {
    testWidgets('Paints all animation phases at $size', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(splash(enableHaptics: false));
      for (int frame = 0; frame < 35; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      }
      expect(completions, 1);
    });
  }
}
