import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netflux/app.dart';
import 'package:netflux/core/device/tv_detection.dart';
import 'package:netflux/core/theme/app_text_styles.dart';
import 'package:netflux/core/theme/app_theme.dart';
import 'package:netflux/features/library/data/datasources/library_local_datasource.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/library/presentation/providers/library_providers.dart';
import 'package:netflux/features/search/presentation/pages/search_page.dart';
import 'package:netflux/features/tv/presentation/pages/tv_details_page.dart';
import 'package:netflux/features/tv/presentation/pages/tv_shell.dart';

import 'testdata/real_titles.dart';

/// Renders the real app screens with real TMDB poster art and captures
/// them as golden PNGs under docs/screenshots/ for the GitHub README.
///
/// Run with: flutter test --update-goldens test/screenshot_test.dart
///
/// How it works: real trending/search data fetched from TMDB is baked into
/// test/testdata/real_titles.dart, the poster bytes live in
/// test/testdata/posters/, and an HttpOverrides serves those bytes for any
/// image.tmdb.org request so CachedNetworkImage renders real artwork.
/// Real Roboto + MaterialIcons are loaded from the Flutter SDK so text
/// renders properly instead of as blocks.
void main() {
  const MethodChannel tvChannel = MethodChannel('netflux/tv');
  const MethodChannel pathProviderChannel = MethodChannel(
    'plugins.flutter.io/path_provider',
  );
  late LibraryDatabase testDb;
  late Directory tempDir;

  setUpAll(() async {
    await _loadTestFonts();
    tempDir = Directory.systemTemp.createTempSync('netflux_shots');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          pathProviderChannel,
          (MethodCall call) async {
            switch (call.method) {
              case 'getTemporaryDirectory':
              case 'getApplicationSupportDirectory':
              case 'getApplicationDocumentsDirectory':
                return tempDir.path;
              default:
                return null;
            }
          },
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          tvChannel,
          (MethodCall call) async => false,
        );
    final Map<String, Uint8List> posterBytes = <String, Uint8List>{};
    final Directory postersDir = Directory('test/testdata/posters');
    await for (final FileSystemEntity entity in postersDir.list()) {
      if (entity is File && entity.path.endsWith('.jpg')) {
        posterBytes[entity.uri.pathSegments.last] =
            await entity.readAsBytes();
      }
    }
    HttpOverrides.global = TestPosterImageOverrides(posterBytes);
    // Seed the cache manager's disk cache and warm the ImageCache in REAL
    // time (setUpAll runs outside the testWidgets fake-async zone, where
    // the cache manager's real file IO stalls forever and poisons the
    // cached image completers). Only artwork with a local fixture file is
    // seeded; anything else would 404 from the overrides.
    final List<String> artworkUrls = <String>{
      for (final MediaTitle title in <MediaTitle>[
        ...realTrendingTitles,
        ...realDuneSearchTitles,
        dunePartTwoDetailed,
      ])
        ...<String?>[title.posterUrl, title.backdropUrl].whereType<String>(),
    }.where((String url) => posterBytes.containsKey(url.split('/').last)).toList();
    for (final String url in artworkUrls) {
      try {
        await DefaultCacheManager()
            .getSingleFile(url)
            .timeout(const Duration(seconds: 20));
      } catch (_) {}
    }
    await Future.wait(
      artworkUrls.map((String url) async {
        final Completer<void> done = Completer<void>();
        final ImageStream stream = CachedNetworkImageProvider(
          url,
        ).resolve(ImageConfiguration.empty);
        stream.addListener(
          ImageStreamListener(
            (ImageInfo info, bool sync) {
              if (!done.isCompleted) {
                done.complete();
              }
            },
            onError: (Object error, StackTrace? stackTrace) {
              if (!done.isCompleted) {
                done.complete();
              }
            },
          ),
        );
        try {
          await done.future.timeout(const Duration(seconds: 10));
        } catch (_) {}
      }),
    );
  });

  tearDownAll(() {
    HttpOverrides.global = null;
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  setUp(() {
    testDb = LibraryDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await testDb.close();
  });

  void setViewport(WidgetTester tester, Size size, double pixelRatio) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = pixelRatio;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  MediaTitle detailsFor(({int tmdbId, MediaType type}) key) {
    final List<MediaTitle> pool = <MediaTitle>[
      dunePartTwoDetailed,
      ...realTrendingTitles,
      ...realDuneSearchTitles,
    ];
    return pool.firstWhere(
      (MediaTitle title) => title.tmdbId == key.tmdbId,
      orElse: () => dunePartTwoDetailed,
    );
  }

  phoneOverrides() => [
    libraryDatabaseProvider.overrideWith((Ref ref) => testDb),
    trendingProvider.overrideWith(
      (Ref ref) async => realTrendingTitles,
    ),
    tmdbSearchProvider.overrideWith(
      (Ref ref) async => realDuneSearchTitles,
    ),
    titleDetailsProvider.overrideWith(
      (Ref ref, ({int tmdbId, MediaType type}) key) async =>
          detailsFor(key),
    ),
  ];

  tvOverrides() => [
    tvModeProvider.overrideWith((Ref ref) async => true),
    ...phoneOverrides(),
  ];

  // Test-only theme fix: AppBar titles resolve their font through the
  // theme's appBarTheme.titleTextStyle, whose TextStyle has no fontFamily.
  // In a golden test that family-less DefaultTextStyle resolves to the
  // test font (solid blocks) instead of Roboto, while body text renders
  // fine. Giving the title style an explicit Roboto family fixes AppBar
  // titles without touching the app's own theme (on a real device the
  // system font is Roboto, so the app renders the same either way).
  final ThemeData screenshotTheme = AppTheme.dark.copyWith(
    appBarTheme: AppTheme.dark.appBarTheme.copyWith(
      titleTextStyle: AppTextStyles.headline.copyWith(
        fontFamily: 'Roboto',
      ),
    ),
  );

  Future<void> pumpPhoneApp(WidgetTester tester) async {
    // physicalSize is in physical pixels: 390x844 logical at 2x DPR.
    setViewport(tester, const Size(780, 1688), 2.0);
    await tester.pumpWidget(
      ProviderScope(
        overrides: phoneOverrides(),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: screenshotTheme,
          home: const AppShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> pumpTvShell(WidgetTester tester) async {
    setViewport(tester, const Size(1920, 1080), 1.0);
    await tester.pumpWidget(
      ProviderScope(
        overrides: tvOverrides(),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: screenshotTheme,
          home: const TvShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('screenshot: home', (WidgetTester tester) async {
    await pumpPhoneApp(tester);
    expect(find.text('Trending Now'), findsOneWidget);
    expect(find.text('Avengers: Doomsday'), findsWidgets);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/home.png'),
    );
  });

  testWidgets('screenshot: search for dune', (WidgetTester tester) async {
    await pumpPhoneApp(tester);
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'dune');
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('6 results'), findsOneWidget);
    expect(find.text('Dune: Part Two'), findsWidgets);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/search.png'),
    );
  });

  testWidgets('screenshot: title details', (WidgetTester tester) async {
    await pumpPhoneApp(tester);
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'dune');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dune: Part Two').first);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Cast'), findsOneWidget);
    expect(find.textContaining('Timothée Chalamet'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/details.png'),
    );
  });

  testWidgets('screenshot: TV home', (WidgetTester tester) async {
    await pumpTvShell(tester);
    expect(find.text('FEATURED'), findsOneWidget);
    expect(find.text('Avengers: Doomsday'), findsWidgets);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/tv_home.png'),
    );
  });

  testWidgets('screenshot: TV details', (WidgetTester tester) async {
    setViewport(tester, const Size(1920, 1080), 1.0);
    await tester.pumpWidget(
      ProviderScope(
        overrides: tvOverrides(),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: screenshotTheme,
          home: const TvDetailsPage(title: dunePartTwoDetailed),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Dune: Part Two'), findsWidgets);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/tv_details.png'),
    );
  });
}

String _findMaterialFontsDir() {
  final List<String> candidates = <String>[
    if (Platform.environment['FLUTTER_ROOT'] != null)
      '${Platform.environment['FLUTTER_ROOT']!}/bin/cache/artifacts/material_fonts',
    '/home/hatch/workspace/flutter/bin/cache/artifacts/material_fonts',
  ];
  for (final String dir in candidates) {
    if (File('$dir/Roboto-Regular.ttf').existsSync()) {
      return dir;
    }
  }
  throw StateError('material_fonts not found; checked $candidates');
}

Future<void> _loadTestFonts() async {
  final String fontsDir = _findMaterialFontsDir();
  Future<void> load(String family, String file) async {
    final Uint8List bytes =
        await File('$fontsDir/$file').readAsBytes();
    final FontLoader loader = FontLoader(family)
      ..addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
    await loader.load();
  }

  // The SDK's Roboto has no U+2605 ★ (used for ratings), so it renders as
  // a tofu box in tests. The merged fonts in test/testdata/fonts/ are the
  // SDK Roboto with the ★ glyph merged in from DejaVu Sans; they are
  // identical to Roboto for every other glyph, so they replace the SDK
  // faces for the weights that render ratings. Falls back to the SDK
  // files if the merged fixtures are absent.
  Future<void> loadRoboto(String weight, String sdkFile) async {
    final File merged = File('test/testdata/fonts/Roboto-$weight-Star.ttf');
    final String path = await merged.exists()
        ? merged.path
        : '$fontsDir/$sdkFile';
    final Uint8List bytes = await File(path).readAsBytes();
    final FontLoader loader = FontLoader('Roboto')
      ..addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
    await loader.load();
  }

  await loadRoboto('Regular', 'Roboto-Regular.ttf');
  await loadRoboto('Medium', 'Roboto-Medium.ttf');
  await loadRoboto('Bold', 'Roboto-Bold.ttf');
  await load('Roboto', 'Roboto-Black.ttf');
  await load('MaterialIcons', 'MaterialIcons-Regular.otf');
}

class TestPosterImageOverrides extends HttpOverrides {
  TestPosterImageOverrides(this.bytesByName);

  final Map<String, Uint8List> bytesByName;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      _PosterHttpClient(bytesByName);
}

class _PosterHttpClient implements HttpClient {
  _PosterHttpClient(this.bytesByName);

  final Map<String, Uint8List> bytesByName;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    final String name = url.pathSegments.last;
    return _PosterHttpRequest(bytesByName[name]);
  }

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(
    invocation,
  );
}

class _PosterHttpRequest implements HttpClientRequest {
  _PosterHttpRequest(this.bytes);

  final Uint8List? bytes;
  final HttpHeaders _headers = _PosterHttpHeaders();

  @override
  HttpHeaders get headers => _headers;

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;

  @override
  int contentLength = -1;

  @override
  bool persistentConnection = true;

  @override
  void add(List<int> data) {}

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await for (final List<int> _ in stream) {}
  }

  @override
  Future<HttpClientResponse> close() async => _PosterHttpResponse(bytes);

  @override
  Future<HttpClientResponse> get done => close();

  @override
  Future<void> flush() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(
    invocation,
  );
}

class _PosterHttpResponse extends Stream<List<int>>
    implements HttpClientResponse {
  _PosterHttpResponse(this.bytes);

  final Uint8List? bytes;

  @override
  int get statusCode => bytes == null ? 404 : 200;

  @override
  int get contentLength => bytes?.length ?? 0;

  @override
  HttpHeaders get headers =>
      _PosterHttpHeaders()..set('content-type', 'image/jpeg');

  @override
  bool get isRedirect => false;

  @override
  List<RedirectInfo> get redirects => <RedirectInfo>[];

  @override
  bool get persistentConnection => true;

  @override
  String get reasonPhrase => bytes == null ? 'Not Found' : 'OK';

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    final Stream<List<int>> stream = bytes == null
        ? Stream<List<int>>.empty()
        : Stream<List<int>>.value(bytes!);
    return stream.listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(
    invocation,
  );
}

class _PosterHttpHeaders implements HttpHeaders {
  final Map<String, List<String>> _values = <String, List<String>>{};

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    _values[name.toLowerCase()] = <String>[value.toString()];
  }

  @override
  void forEach(void Function(String name, List<String> values) action) {
    _values.forEach(action);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(
    invocation,
  );
}
