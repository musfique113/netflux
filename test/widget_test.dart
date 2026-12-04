import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netflux/app.dart';
import 'package:netflux/features/library/data/datasources/library_local_datasource.dart';
import 'package:netflux/features/library/presentation/providers/library_providers.dart';

void main() {
  const MethodChannel tvChannel = MethodChannel('netflux/tv');
  late LibraryDatabase testDb;

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      tvChannel,
      (MethodCall call) async => false,
    );
    testDb = LibraryDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(tvChannel, null);
    await testDb.close();
  });

  ProviderScope pumpApp() {
    return ProviderScope(
      overrides: [
        libraryDatabaseProvider.overrideWith((Ref ref) => testDb),
      ],
      child: const NetfluxApp(),
    );
  }

  testWidgets('Netflux app shows the Home screen', (WidgetTester tester) async {
    await tester.pumpWidget(pumpApp());
    await tester.pumpAndSettle();

    expect(find.text('NETFLUX'), findsOneWidget);
    expect(find.text('Trending Now'), findsOneWidget);
    expect(
      find.text('Continue Watching'),
      findsNothing,
    );
    expect(find.text('My List'), findsWidgets);
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.byIcon(Icons.download), findsOneWidget);
    expect(find.byIcon(Icons.bookmark), findsOneWidget);
  });

  testWidgets('My List tab shows the empty state', (WidgetTester tester) async {
    await tester.pumpWidget(pumpApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('My List').last);
    await tester.pumpAndSettle();

    expect(find.text('Your list is empty'), findsOneWidget);
  });

  testWidgets('Downloads tab shows the empty state', (WidgetTester tester) async {
    await tester.pumpWidget(pumpApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Downloads'));
    await tester.pumpAndSettle();

    expect(find.text('No downloads yet'), findsOneWidget);
  });
}
