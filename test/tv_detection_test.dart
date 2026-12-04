import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/core/device/tv_detection.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('resolveTvMode', () {
    test('force override wins over the platform result', () {
      expect(resolveTvMode(forceTvUi: true, platformIsTv: false), isTrue);
      expect(resolveTvMode(forceTvUi: true, platformIsTv: null), isTrue);
    });

    test('platform result is used without the override', () {
      expect(resolveTvMode(forceTvUi: false, platformIsTv: true), isTrue);
      expect(resolveTvMode(forceTvUi: false, platformIsTv: false), isFalse);
      expect(resolveTvMode(forceTvUi: false, platformIsTv: null), isFalse);
    });
  });

  group('TvDetector', () {
    const MethodChannel channel = MethodChannel('netflux/tv');

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    void mockChannel(Object? result, {bool throws = false}) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            if (call.method != 'isTelevision') {
              throw MissingPluginException();
            }
            if (throws) {
              throw PlatformException(code: 'ERR');
            }
            return result;
          });
    }

    test('returns true when the platform reports television', () async {
      mockChannel(true);
      expect(await TvDetector().isTelevision(), isTrue);
    });

    test('returns false when the platform reports a phone', () async {
      mockChannel(false);
      expect(await TvDetector().isTelevision(), isFalse);
    });

    test('returns false when the platform returns null', () async {
      mockChannel(null);
      expect(await TvDetector().isTelevision(), isFalse);
    });

    test('returns false when the channel never answers', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            channel,
            (MethodCall call) => Completer<void>().future,
          );
      expect(await TvDetector().isTelevision(), isFalse);
    });

    test('returns false when the channel throws', () async {
      mockChannel(null, throws: true);
      expect(await TvDetector().isTelevision(), isFalse);
    });

    test('caches the result and calls the channel once', () async {
      int calls = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            calls++;
            return true;
          });
      final TvDetector detector = TvDetector();
      await detector.isTelevision();
      await detector.isTelevision();
      expect(calls, 1);
    });
  });

  group('tvModeProvider', () {
    const MethodChannel channel = MethodChannel('netflux/tv');

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('resolves true from the platform channel', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async => true);
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      expect(await container.read(tvModeProvider.future), isTrue);
    });

    test('resolves false when the channel throws', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            throw PlatformException(code: 'ERR');
          });
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      expect(await container.read(tvModeProvider.future), isFalse);
    });
  });
}
