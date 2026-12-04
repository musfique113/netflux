import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/features/library/domain/entities/media_file.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/playback/domain/entities/playback_progress.dart';
import 'package:netflux/features/playback/domain/entities/playback_state.dart';
import 'package:netflux/features/playback/domain/repositories/playback_repository.dart';
import 'package:netflux/features/playback/domain/services/player_service.dart';
import 'package:netflux/features/playback/presentation/providers/player_providers.dart';

class PlaybackStore extends Fake implements PlaybackRepository {
  Completer<PlaybackProgress?>? lookup;
  bool failSave = false;
  final List<PlaybackProgress> saved = <PlaybackProgress>[];

  @override
  Future<PlaybackProgress?> progressFor(int id) async => lookup?.future;

  @override
  Future<void> saveProgress(PlaybackProgress progress) async {
    if (failSave) throw StateError('storage unavailable');
    saved.add(progress);
  }
}

class ControlledPlayer extends Fake implements PlayerService {
  final StreamController<PlaybackState> events =
      StreamController<PlaybackState>.broadcast(sync: true);
  PlaybackState playback = const PlaybackState(duration: Duration(minutes: 10));
  MediaFile? file;
  Completer<void>? opening;
  Completer<void>? toggling;
  int opened = 0;
  int stopped = 0;
  int toggled = 0;
  int concurrent = 0;
  int maxConcurrent = 0;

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
    opened++;
    this.file = file;
    if (opening != null) await opening!.future;
    emit(
      const PlaybackState(
        duration: Duration(minutes: 10),
        playing: true,
      ).copyWith(position: startAt),
    );
  }

  @override
  Future<void> pause() async => emit(playback.copyWith(playing: false));

  @override
  Future<void> togglePlay() async {
    concurrent++;
    if (concurrent > maxConcurrent) maxConcurrent = concurrent;
    if (toggling != null) await toggling!.future;
    toggled++;
    emit(playback.copyWith(playing: !playback.playing));
    concurrent--;
  }

  @override
  Future<void> seek(Duration position) async =>
      emit(playback.copyWith(position: position));

  @override
  Future<void> stop() async {
    stopped++;
    file = null;
    emit(PlaybackState.initial);
  }
}

void main() {
  late ControlledPlayer player;
  late PlaybackStore store;
  late ProviderContainer scope;
  late PlayerNotifier notifier;

  MediaFile file(int id) => MediaFile(
    id: id,
    filePath: '/video$id.mp4',
    fileName: 'video$id.mp4',
    createdAt: DateTime(2026),
  );

  Future<void> drive(WidgetTester tester, Future<void> action) async {
    bool done = false;
    Object? error;
    StackTrace? stack;
    action.then(
      (_) => done = true,
      onError: (Object e, StackTrace s) {
        error = e;
        stack = s;
        done = true;
      },
    );
    for (int frame = 0; frame < 100 && !done; frame++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    if (!done) throw StateError('Playback operation did not finish');
    if (error != null) Error.throwWithStackTrace(error!, stack!);
  }

  void initialize(WidgetTester tester) {
    player = ControlledPlayer();
    store = PlaybackStore();
    scope = ProviderContainer(
      overrides: [
        playerServiceProvider.overrideWithValue(player),
        playbackRepositoryProvider.overrideWithValue(store),
      ],
    );
    notifier = scope.read(playerControllerProvider.notifier);
    addTearDown(() async {
      await drive(tester, notifier.close());
      scope.dispose();
      await player.events.close();
    });
  }

  testWidgets(
    'Pause keeps controls visible and resume starts a new hide timeout',
    (tester) async {
      initialize(tester);

      await drive(tester, notifier.open(file(1), null));
      await tester.pump(const Duration(seconds: 4));
      expect(scope.read(playerControllerProvider).controlsVisible, isFalse);
      await drive(tester, notifier.togglePlay());
      await tester.pump(const Duration(seconds: 4));
      expect(scope.read(playerControllerProvider).playback.playing, isFalse);
      expect(scope.read(playerControllerProvider).controlsVisible, isTrue);
      await drive(tester, notifier.togglePlay());
      await tester.pump(const Duration(seconds: 2));
      expect(scope.read(playerControllerProvider).controlsVisible, isTrue);
      await tester.pump(const Duration(seconds: 2));
      expect(scope.read(playerControllerProvider).controlsVisible, isFalse);
    },
  );

  testWidgets('Menus and scrubbing hold the controls open', (tester) async {
    initialize(tester);

    await drive(tester, notifier.open(file(1), null));
    notifier.beginControlsInteraction();
    await tester.pump(const Duration(seconds: 7));
    expect(scope.read(playerControllerProvider).controlsVisible, isTrue);
    notifier.endControlsInteraction();
    await tester.pump(const Duration(seconds: 4));
    expect(scope.read(playerControllerProvider).controlsVisible, isFalse);
  });

  testWidgets('Playback completion reveals controls', (tester) async {
    initialize(tester);

    await drive(tester, notifier.open(file(1), null));
    await tester.pump(const Duration(seconds: 4));
    player.emit(player.playback.copyWith(completed: true, playing: false));
    expect(scope.read(playerControllerProvider).controlsVisible, isTrue);
    await tester.pump(const Duration(seconds: 4));
    expect(scope.read(playerControllerProvider).controlsVisible, isTrue);
  });

  testWidgets('Close stops even when saving progress fails and is idempotent', (
    tester,
  ) async {
    initialize(tester);
    await drive(tester, notifier.open(file(1), null));
    store.failSave = true;
    await drive(
      tester,
      Future.wait([notifier.close(), notifier.close()]).then((_) {}),
    );
    expect(player.stopped, 1);
    expect(scope.read(playerControllerProvider).status, PlayerStatus.idle);
    await tester.pump(const Duration(seconds: 7));
    expect(scope.read(playerControllerProvider).status, PlayerStatus.idle);
  });

  testWidgets(
    'Leaving during resume lookup prevents playback from starting later',
    (tester) async {
      initialize(tester);

      store.lookup = Completer<PlaybackProgress?>();
      final Future<void> opening = notifier.open(file(1), null);
      await drive(tester, notifier.close());
      store.lookup!.complete(null);
      await drive(tester, opening);
      expect(player.opened, 0);
      expect(scope.read(playerControllerProvider).status, PlayerStatus.idle);
    },
  );

  testWidgets(
    'Closing an unfinished open stops it before the next file opens',
    (tester) async {
      initialize(tester);

      player.opening = Completer<void>();
      final Future<void> first = notifier.open(file(1), null);
      await tester.pump();
      final Future<void> closing = notifier.close();
      final Future<void> second = notifier.open(file(2), null);
      player.opening!.complete();
      await drive(tester, Future.wait([first, closing, second]).then((_) {}));
      expect(player.stopped, 1);
      expect(player.file!.id, 2);
      expect(scope.read(playerControllerProvider).file!.id, 2);
      expect(scope.read(playerControllerProvider).status, PlayerStatus.ready);
    },
  );

  testWidgets('Rapid play/pause taps execute once each without overlapping', (
    tester,
  ) async {
    initialize(tester);
    await drive(tester, notifier.open(file(1), null));
    player.toggling = Completer<void>();
    final Future<void> first = notifier.togglePlay();
    final Future<void> second = notifier.togglePlay();
    await tester.pump();
    expect(player.concurrent, 1);
    player.toggling!.complete();
    await drive(tester, Future.wait([first, second]).then((_) {}));
    expect(player.maxConcurrent, 1);
    expect(player.toggled, 2);
    expect(player.playback.playing, isTrue);
  });

  testWidgets('Seek is clamped and final progress is saved before resetting', (
    tester,
  ) async {
    initialize(tester);
    await drive(tester, notifier.open(file(1), null));
    await drive(tester, notifier.seekTo(const Duration(seconds: -10)));
    expect(player.playback.position, Duration.zero);
    await drive(tester, notifier.seekBy(const Duration(minutes: 20)));
    expect(player.playback.position, const Duration(minutes: 10));
    await drive(tester, notifier.seekTo(const Duration(seconds: 42)));
    await drive(tester, notifier.close());
    expect(store.saved.last.positionMs, 42000);
    expect(player.playback.position, Duration.zero);
  });

  testWidgets(
    'Opening a raw file clears the previous title and stream subscription',
    (tester) async {
      initialize(tester);

      await drive(
        tester,
        notifier.open(
          file(1),
          const MediaTitle(
            id: 'old',
            title: 'Old title',
            mediaType: MediaType.movie,
          ),
        ),
      );
      await drive(tester, notifier.open(file(2), null));
      expect(scope.read(playerControllerProvider).title, isNull);
      player.emit(
        player.playback.copyWith(position: const Duration(seconds: 3)),
      );
      expect(
        scope.read(playerControllerProvider).playback.position,
        const Duration(seconds: 3),
      );
    },
  );

  testWidgets(
    'Screen lock, brightness, A-B loop, and sleep timer update state cleanly',
    (tester) async {
      initialize(tester);
      await drive(tester, notifier.open(file(1), null));

      notifier.toggleScreenLock();
      expect(scope.read(playerControllerProvider).screenLocked, isTrue);
      expect(scope.read(playerControllerProvider).controlsVisible, isFalse);
      notifier.toggleScreenLock();
      expect(scope.read(playerControllerProvider).screenLocked, isFalse);

      notifier.setBrightness(0.5);
      notifier.adjustBrightnessBy(-0.4);
      expect(scope.read(playerControllerProvider).brightness, 0.25);

      player.emit(
        player.playback.copyWith(position: const Duration(seconds: 10)),
      );
      notifier.setAbLoopPoint();
      player.emit(
        player.playback.copyWith(position: const Duration(seconds: 25)),
      );
      notifier.setAbLoopPoint();
      expect(scope.read(playerControllerProvider).hasAbLoop, isTrue);

      // Crossing B wraps back to A.
      player.emit(
        player.playback.copyWith(
          position: const Duration(seconds: 26),
          playing: true,
        ),
      );
      await tester.pump();
      expect(player.playback.position, const Duration(seconds: 10));

      notifier.clearAbLoop();
      expect(scope.read(playerControllerProvider).hasAbLoop, isFalse);

      notifier.setSleepTimer(const Duration(seconds: 2));
      expect(scope.read(playerControllerProvider).hasSleepTimer, isTrue);
      await tester.pump(const Duration(seconds: 3));
      expect(player.playback.playing, isFalse);
      expect(scope.read(playerControllerProvider).hasSleepTimer, isFalse);
    },
  );
}
