import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/core/utils/duration_format.dart';
import 'package:netflux/features/playback/domain/entities/playback_progress.dart';
import 'package:netflux/features/playback/domain/entities/track_info.dart';

void main() {
  group('PlaybackMath.isCompleted', () {
    test('marks 90 percent as completed', () {
      expect(PlaybackMath.isCompleted(90000, 100000), isTrue);
      expect(PlaybackMath.isCompleted(100000, 100000), isTrue);
    });

    test('does not mark below 90 percent as completed', () {
      expect(PlaybackMath.isCompleted(89999, 100000), isFalse);
      expect(PlaybackMath.isCompleted(0, 100000), isFalse);
    });

    test('never completes with zero duration', () {
      expect(PlaybackMath.isCompleted(5000, 0), isFalse);
    });

    test('rejects negative positions', () {
      expect(PlaybackMath.isCompleted(-100, 100000), isFalse);
    });
  });

  group('PlaybackMath.fraction', () {
    test('computes a plain fraction', () {
      expect(PlaybackMath.fraction(50000, 100000), 0.5);
    });

    test('returns zero for zero duration', () {
      expect(PlaybackMath.fraction(5000, 0), 0);
    });

    test('clamps above one', () {
      expect(PlaybackMath.fraction(150000, 100000), 1);
    });

    test('clamps below zero', () {
      expect(PlaybackMath.fraction(-100, 100000), 0);
    });
  });

  group('PlaybackProgress', () {
    test('is resumable after five seconds when not completed', () {
      final PlaybackProgress progress = PlaybackProgress(
        mediaFileId: 1,
        positionMs: 6000,
        durationMs: 600000,
        completed: false,
        updatedAt: _fixedTime,
      );
      expect(progress.resumable, isTrue);
      expect(progress.fraction, closeTo(0.01, 0.0001));
    });

    test('is not resumable at the very start', () {
      final PlaybackProgress progress = PlaybackProgress(
        mediaFileId: 1,
        positionMs: 4000,
        durationMs: 600000,
        completed: false,
        updatedAt: _fixedTime,
      );
      expect(progress.resumable, isFalse);
    });

    test('is not resumable once completed', () {
      final PlaybackProgress progress = PlaybackProgress(
        mediaFileId: 1,
        positionMs: 590000,
        durationMs: 600000,
        completed: true,
        updatedAt: _fixedTime,
      );
      expect(progress.resumable, isFalse);
    });
  });

  group('formatDuration', () {
    test('formats seconds and minutes', () {
      expect(formatDuration(Duration.zero), '0:00');
      expect(formatDuration(const Duration(seconds: 65)), '1:05');
      expect(formatDuration(const Duration(seconds: 600)), '10:00');
    });

    test('formats hours', () {
      expect(formatDuration(const Duration(seconds: 3661)), '1:01:01');
    });
  });

  group('SubtitleStyle', () {
    test('round-trips through json', () {
      const SubtitleStyle style = SubtitleStyle(
        fontSize: 24,
        color: 0xFFFFFF00,
        backgroundColor: 0x88000000,
        bottomPadding: 48,
      );
      final SubtitleStyle restored =
          SubtitleStyle.fromJson(style.toJson());
      expect(restored.fontSize, 24);
      expect(restored.color, 0xFFFFFF00);
      expect(restored.backgroundColor, 0x88000000);
      expect(restored.bottomPadding, 48);
    });
  });

  group('PlaybackPreferences', () {
    test('round-trips through json', () {
      const PlaybackPreferences prefs = PlaybackPreferences(
        rate: 1.5,
        audioLanguage: 'eng',
        subtitleLanguage: 'spa',
        subtitleStyle: SubtitleStyle(fontSize: 28),
        fit: VideoFit.cover,
      );
      final PlaybackPreferences restored =
          PlaybackPreferences.fromJson(prefs.toJson());
      expect(restored.rate, 1.5);
      expect(restored.audioLanguage, 'eng');
      expect(restored.subtitleLanguage, 'spa');
      expect(restored.subtitleStyle.fontSize, 28);
      expect(restored.fit, VideoFit.cover);
    });
  });
}

final DateTime _fixedTime = DateTime(2026, 12, 4, 12, 0);
