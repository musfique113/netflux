import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/features/library/domain/entities/media_file.dart';
import 'package:netflux/features/playback/domain/entities/playback_progress.dart';
import 'package:netflux/features/playback/domain/entities/playback_state.dart';
import 'package:netflux/features/playback/domain/repositories/playback_repository.dart';
import 'package:netflux/features/playback/domain/services/player_service.dart';
import 'package:netflux/features/playback/presentation/providers/player_providers.dart';

class _RecordingPlaybackStore extends Fake implements PlaybackRepository {
  final List<PlaybackProgress> saved = <PlaybackProgress>[];

  @override
  Future<PlaybackProgress?> progressFor(int mediaFileId) async => null;

  @override
  Future<void> saveProgress(PlaybackProgress progress) async {
    saved.add(progress);
  }
}

class _FakeSeekPlayer extends Fake implements PlayerService {
  final StreamController<PlaybackState> events =
      StreamController<PlaybackState>.broadcast(sync: true);
  PlaybackState playback = const PlaybackState(duration: Duration(minutes: 10));
  MediaFile? file;

  @override
  Stream<PlaybackState> get stateStream => events.stream;

  @override
  PlaybackState get currentState => playback;

  @override
  MediaFile? get currentFile => file;

  void emit(PlaybackState next) {
    playback = next;
    events.add(next);
  }

  @override
  Future<void> open(MediaFile file, {Duration startAt = Duration.zero}) async {
    this.file = file;
    emit(
      const PlaybackState(
        duration: Duration(minutes: 10),
        playing: true,
      ).copyWith(position: startAt),
    );
  }

  @override
  Future<void> seek(Duration position) async {
    emit(playback.copyWith(position: position));
  }

  @override
  Future<void> stop() async {
    file = null;
    emit(PlaybackState.initial);
  }
}

void main() {
  group('PlaybackMath.canAutoComplete', () {
    test('rejects instant scrub to 95% with zero watched time', () {
      expect(
        PlaybackMath.canAutoComplete(
          positionMs: 570000,
          durationMs: 600000,
          sessionWatchedMs: 0,
        ),
        isFalse,
      );
      expect(
        PlaybackMath.canAutoComplete(
          positionMs: 570000,
          durationMs: 600000,
          sessionWatchedMs: 3000,
        ),
        isFalse,
      );
    });

    test('accepts natural playback past 90% threshold', () {
      expect(
        PlaybackMath.canAutoComplete(
          positionMs: 550000,
          durationMs: 600000,
          sessionWatchedMs: 70000,
        ),
        isTrue,
      );
    });
  });

  testWidgets(
    'opening a file and seeking immediately near end does not mark watched',
    (WidgetTester tester) async {
      final _FakeSeekPlayer player = _FakeSeekPlayer();
      final _RecordingPlaybackStore store = _RecordingPlaybackStore();
      final ProviderContainer scope = ProviderContainer(
        overrides: [
          playerServiceProvider.overrideWithValue(player),
          playbackRepositoryProvider.overrideWithValue(store),
        ],
      );
      addTearDown(() async {
        await player.events.close();
        scope.dispose();
      });

      final PlayerNotifier notifier = scope.read(
        playerControllerProvider.notifier,
      );
      await notifier.open(
        MediaFile(
          id: 1,
          filePath: '/movie.mp4',
          fileName: 'movie.mp4',
          createdAt: DateTime(2026),
        ),
        null,
      );

      await notifier.seekTo(const Duration(minutes: 9, seconds: 45));
      await notifier.close();

      expect(store.saved, isNotEmpty);
      expect(store.saved.last.positionMs, 585000);
      expect(store.saved.last.completed, isFalse);
    },
  );
}
