import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netflux/app.dart';
import 'package:netflux/features/library/data/datasources/library_local_datasource.dart';
import 'package:netflux/features/library/presentation/providers/library_providers.dart';
import 'package:netflux/features/splash/presentation/pages/netflux_splash_screen.dart';
import 'package:netflux/features/tv/presentation/pages/tv_shell.dart';

void main() {
  const MethodChannel tvChannel = MethodChannel('netflux/tv');
  late LibraryDatabase testDb;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(tvChannel, (MethodCall call) async => false);
    testDb = LibraryDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(tvChannel, null);
    await testDb.close();
  });

  ProviderScope pumpApp() {
    return ProviderScope(
      overrides: [libraryDatabaseProvider.overrideWith((Ref ref) => testDb)],
      child: const NetfluxApp(),
    );
  }

  testWidgets('Netflux app shows the Home screen', (WidgetTester tester) async {
    await tester.pumpWidget(pumpApp());
    expect(find.byType(NetfluxSplashScreen), findsOneWidget);
    expect(find.text('Trending Now'), findsNothing);
    await tester.pumpAndSettle();

    expect(find.byType(NetfluxSplashScreen), findsNothing);
    expect(find.text('NETFLUX'), findsOneWidget);
    expect(find.text('Trending Now'), findsNothing);
    expect(find.text('Your library is empty'), findsOneWidget);
    expect(find.text('Continue Watching'), findsNothing);
    expect(find.text('My List'), findsWidgets);
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.byIcon(Icons.download), findsOneWidget);
    expect(find.byIcon(Icons.bookmark), findsOneWidget);
  });

  testWidgets('Splash opens the TV shell on a television', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(tvChannel, (MethodCall call) async => true);

    await tester.pumpWidget(pumpApp());
    expect(find.byType(NetfluxSplashScreen), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.byType(NetfluxSplashScreen), findsNothing);
    expect(find.byType(TvShell), findsOneWidget);
    expect(find.byType(PhoneShell), findsNothing);
  });

  testWidgets('My List tab shows the empty state', (WidgetTester tester) async {
    await tester.pumpWidget(pumpApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('My List').last);
    await tester.pumpAndSettle();

    expect(find.text('Your list is empty'), findsOneWidget);
  });

  testWidgets('Downloads tab shows the empty state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(pumpApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Downloads'));
    await tester.pumpAndSettle();

    expect(find.text('No downloads yet'), findsOneWidget);
    expect(find.byType(NetfluxSplashScreen), findsNothing);
  });

  testWidgets(
    'Minimal left side rail renders cleanly in compact landscape without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(pumpApp());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);
    },
  );

  testWidgets(
    'Minimal left side rail renders cleanly in compact landscape without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(pumpApp());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);
    },
  );
}
