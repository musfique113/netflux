import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netflux/core/theme/app_theme.dart';
import 'package:netflux/features/library/data/datasources/tmdb_remote_datasource.dart';
import 'package:netflux/features/library/data/repositories/secure_tmdb_key_repository.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/library/domain/repositories/tmdb_key_repository.dart';
import 'package:netflux/features/library/presentation/providers/library_providers.dart';
import 'package:netflux/features/library/presentation/providers/tmdb_key_providers.dart';
import 'package:netflux/features/sync/presentation/pages/account_page.dart';

class MemoryKeyRepository implements TmdbKeyRepository {
  MemoryKeyRepository([this.key]);
  String? key;
  bool failWrite = false;
  bool failRead = false;
  bool failDelete = false;

  @override
  Future<String?> read() async {
    if (failRead) throw PlatformException(code: 'unavailable');
    return key;
  }

  @override
  Future<void> save(String key) async {
    if (failWrite) throw PlatformException(code: 'unavailable');
    this.key = key;
  }

  @override
  Future<void> remove() async {
    if (failDelete) throw PlatformException(code: 'unavailable');
    key = null;
  }
}

class TestTmdbSource extends TmdbRemoteDataSource {
  TestTmdbSource(this.key) : super(apiKey: key);
  final String key;

  @override
  Future<void> validateKey() async {
    if (key == 'invalid') throw const TmdbInvalidKeyException();
    if (key == 'offline') throw const TmdbException('network failure');
  }

  @override
  Future<List<MediaTitle>> trendingAll() async => <MediaTitle>[
    MediaTitle(
      id: key,
      title: 'Live movie',
      mediaType: MediaType.movie,
      posterUrl: 'https://image.tmdb.org/t/p/w500/poster.jpg',
    ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MemoryKeyRepository repository;

  setUp(() => repository = MemoryKeyRepository());

  ProviderContainer container({String buildKey = ''}) {
    final ProviderContainer value = ProviderContainer(
      overrides: [
        tmdbKeyRepositoryProvider.overrideWithValue(repository),
        buildTimeTmdbKeyProvider.overrideWithValue(buildKey),
        tmdbClientFactoryProvider.overrideWithValue(TestTmdbSource.new),
      ],
    );
    addTearDown(value.dispose);
    return value;
  }

  test(
    'Secure repository writes, restores, and deletes through secure storage',
    () async {
      FlutterSecureStorage.setMockInitialValues(<String, String>{});
      final SecureTmdbKeyRepository storage = SecureTmdbKeyRepository();
      expect(await storage.read(), isNull);
      await storage.save('saved-key');
      expect(await SecureTmdbKeyRepository().read(), 'saved-key');
      await storage.remove();
      expect(await storage.read(), isNull);
    },
  );

  test('No key keeps the demo catalog available', () async {
    final ProviderContainer scope = container();
    await scope.read(tmdbKeyProvider.future);
    expect(scope.read(tmdbDataSourceProvider).hasKey, isFalse);
    final List<MediaTitle> titles = await scope.read(trendingProvider.future);
    expect(titles.first.id, startsWith('demo:'));
  });

  test('Build-time key works without a saved key', () async {
    final ProviderContainer scope = container(buildKey: 'build-key');
    await scope.read(tmdbKeyProvider.future);
    expect(
      (scope.read(tmdbDataSourceProvider) as TestTmdbSource).key,
      'build-key',
    );
  });

  test(
    'Saving trims, persists, overrides build key, and refreshes catalog',
    () async {
      final ProviderContainer scope = container(buildKey: 'build-key');
      await scope.read(tmdbKeyProvider.future);
      expect((await scope.read(trendingProvider.future)).first.id, 'build-key');

      await scope.read(tmdbKeyProvider.notifier).save('  personal-key  ');

      expect(repository.key, 'personal-key');
      expect(
        (await scope.read(trendingProvider.future)).first.id,
        'personal-key',
      );
      expect((await container().read(tmdbKeyProvider.future)), 'personal-key');
    },
  );

  test('Removing a saved key restores the build-time key', () async {
    repository.key = 'personal-key';
    final ProviderContainer scope = container(buildKey: 'build-key');
    await scope.read(tmdbKeyProvider.future);
    expect(
      (scope.read(tmdbDataSourceProvider) as TestTmdbSource).key,
      'personal-key',
    );

    await scope.read(tmdbKeyProvider.notifier).remove();
    expect(repository.key, isNull);
    expect(
      (scope.read(tmdbDataSourceProvider) as TestTmdbSource).key,
      'build-key',
    );
  });

  test('Removing the only key returns to demo data', () async {
    repository.key = 'personal-key';
    final ProviderContainer scope = container();
    await scope.read(tmdbKeyProvider.future);
    await scope.read(tmdbKeyProvider.notifier).remove();
    expect(
      (await scope.read(trendingProvider.future)).first.id,
      startsWith('demo:'),
    );
  });

  for (final String badKey in <String>['invalid', 'offline', '']) {
    test(
      'Rejected or unavailable key "$badKey" preserves the previous key',
      () async {
        repository.key = 'previous-key';
        final ProviderContainer scope = container();
        await scope.read(tmdbKeyProvider.future);
        await expectLater(
          scope.read(tmdbKeyProvider.notifier).save(badKey),
          throwsA(isA<TmdbException>()),
        );
        expect(repository.key, 'previous-key');
        expect(scope.read(tmdbKeyProvider).value, 'previous-key');
      },
    );
  }

  test('Storage failures preserve the active key', () async {
    repository.key = 'previous-key';
    final ProviderContainer scope = container();
    await scope.read(tmdbKeyProvider.future);
    repository.failWrite = true;
    await expectLater(
      scope.read(tmdbKeyProvider.notifier).save('replacement'),
      throwsA(isA<PlatformException>()),
    );
    repository.failDelete = true;
    await expectLater(
      scope.read(tmdbKeyProvider.notifier).remove(),
      throwsA(isA<PlatformException>()),
    );
    expect(scope.read(tmdbKeyProvider).value, 'previous-key');
    expect(repository.key, 'previous-key');
  });

  Future<void> pumpProfile(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tmdbKeyRepositoryProvider.overrideWithValue(repository),
          buildTimeTmdbKeyProvider.overrideWithValue(''),
          tmdbClientFactoryProvider.overrideWithValue(TestTmdbSource.new),
        ],
        child: MaterialApp(theme: AppTheme.dark, home: const AccountPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Profile accepts a key without sign-in and hides stored values', (
    WidgetTester tester,
  ) async {
    await pumpProfile(tester);
    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isTrue,
    );
    await tester.enterText(find.byType(TextFormField), 'personal-key');
    await tester.ensureVisible(find.text('Validate & save'));
    await tester.tap(find.text('Validate & save'));
    await tester.pumpAndSettle();

    expect(repository.key, 'personal-key');
    expect(find.text('personal-key'), findsNothing);
    expect(
      find.text('Your TMDB key is saved securely on this device.'),
      findsOneWidget,
    );
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
      isEmpty,
    );

    await tester.ensureVisible(find.text('Remove saved key'));
    await tester.tap(find.text('Remove saved key'));
    await tester.pumpAndSettle();
    expect(repository.key, isNull);
    expect(find.text('Remove saved key'), findsNothing);
  });

  testWidgets('Invalid keys show a useful error and keep the saved key', (
    WidgetTester tester,
  ) async {
    repository.key = 'previous-key';
    await pumpProfile(tester);
    expect(find.text('previous-key'), findsNothing);
    await tester.enterText(find.byType(TextFormField), 'invalid');
    await tester.ensureVisible(find.text('Validate & save'));
    await tester.tap(find.text('Validate & save'));
    await tester.pumpAndSettle();

    expect(repository.key, 'previous-key');
    expect(find.textContaining('TMDB rejected this key.'), findsOneWidget);
  });

  testWidgets('Secure storage read failure has a working retry', (
    WidgetTester tester,
  ) async {
    repository.failRead = true;
    await pumpProfile(tester);
    expect(find.text('Could not open secure storage.'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    repository.failRead = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Could not open secure storage.'), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
  });
}
