import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

bool resolveTvMode({
  required bool forceTvUi,
  required bool? platformIsTv,
}) {
  if (forceTvUi) {
    return true;
  }
  return platformIsTv ?? false;
}

class TvDetector {
  TvDetector({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('netflux/tv');

  final MethodChannel _channel;
  bool? _cached;

  Future<bool> isTelevision() async {
    if (_cached != null) {
      return _cached!;
    }
    try {
      final bool? result = await _channel
          .invokeMethod<bool>('isTelevision')
          .timeout(const Duration(seconds: 2));
      _cached = result ?? false;
    } catch (_) {
      _cached = false;
    }
    return _cached!;
  }
}

final Provider<TvDetector> tvDetectorProvider =
    Provider<TvDetector>((Ref ref) => TvDetector());

const bool forceTvUi = bool.fromEnvironment('FORCE_TV_UI');

final FutureProvider<bool> tvModeProvider =
    FutureProvider<bool>((Ref ref) async {
  if (forceTvUi) {
    return true;
  }
  return ref.watch(tvDetectorProvider).isTelevision();
});
