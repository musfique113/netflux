import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/features/playback/domain/entities/playback_state.dart';
import 'package:netflux/features/playback/domain/entities/track_info.dart';
import 'package:netflux/features/playback/domain/utils/playback_rates.dart';

void main() {
  group('nextPlaybackRate', () {
    test('steps up and down through the rate list', () {
      expect(nextPlaybackRate(1.0, faster: true), 1.25);
      expect(nextPlaybackRate(1.0, faster: false), 0.75);
      expect(nextPlaybackRate(0.5, faster: true), 0.75);
      expect(nextPlaybackRate(2.0, faster: true), 0.5);
      expect(nextPlaybackRate(0.5, faster: false), 2.0);
    });

    test('falls back to 1.0 for an unknown rate', () {
      expect(nextPlaybackRate(1.3, faster: true), 1.25);
      expect(nextPlaybackRate(1.3, faster: false), 0.75);
    });
  });

  group('PlaybackState volume', () {
    test('defaults to full volume and copyWith keeps it', () {
      const PlaybackState state = PlaybackState.initial;
      expect(state.volume, 1.0);
      final PlaybackState quieter = state.copyWith(volume: 0.4);
      expect(quieter.volume, 0.4);
      expect(quieter.playing, state.playing);
    });
  });

  group('PlaybackPreferences volume', () {
    test('round-trips through JSON and defaults to full volume', () {
      const PlaybackPreferences prefs = PlaybackPreferences(volume: 0.6);
      final PlaybackPreferences restored =
          PlaybackPreferences.fromJson(prefs.toJson());
      expect(restored.volume, 0.6);
      expect(restored.rate, prefs.rate);
      expect(
        PlaybackPreferences.fromJson(<String, dynamic>{}).volume,
        1.0,
      );
    });
  });
}
