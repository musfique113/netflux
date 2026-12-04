import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netflux/core/widgets/shimmer_loading.dart';
import 'package:netflux/features/library/domain/entities/media_file.dart';
import 'package:netflux/features/playback/domain/entities/playback_state.dart';
import 'package:netflux/features/playback/domain/entities/track_info.dart';
import 'package:netflux/features/playback/presentation/pages/player_page.dart';
import 'package:netflux/features/playback/presentation/providers/player_providers.dart';

PlayerUiState _uiState({bool playing = true, bool pipAvailable = true}) {
  return PlayerUiState(
    file: MediaFile(
      filePath: '/storage/video.mp4',
      fileName: 'video.mp4',
      createdAt: DateTime(2026, 12, 4),
    ),
    playback: PlaybackState(
      position: const Duration(minutes: 2),
      duration: const Duration(minutes: 10),
      buffered: const Duration(minutes: 5),
      playing: playing,
      rate: 1.0,
      audioTracks: const <TrackInfo>[
        TrackInfo(id: '1', kind: TrackKind.audio, language: 'eng'),
        TrackInfo(id: '2', kind: TrackKind.audio, language: 'spa'),
      ],
      subtitleTracks: const <TrackInfo>[
        TrackInfo(id: '3', kind: TrackKind.subtitle, language: 'eng'),
      ],
      selectedAudioId: '1',
      selectedSubtitleId: 'no',
    ),
    status: PlayerStatus.ready,
    pipAvailable: pipAvailable,
  );
}

Future<void> _pumpOverlay(
  WidgetTester tester,
  PlayerUiState uiState, {
  void Function(Duration position)? onSeekTo,
  void Function(Duration offset)? onSeekBy,
  VoidCallback? onTogglePlay,
  VoidCallback? onBack,
  void Function(double rate)? onSetRate,
  void Function(String trackId)? onSetSubtitleTrack,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: PlayerControlsOverlay(
          uiState: uiState,
          onBack: onBack ?? () {},
          onTogglePlay: onTogglePlay ?? () {},
          onSeekBy: onSeekBy ?? (_) {},
          onSeekTo: onSeekTo ?? (_) {},
          onSetRate: onSetRate ?? (_) {},
          onSetAudioTrack: (_) {},
          onSetSubtitleTrack: onSetSubtitleTrack ?? (_) {},
          onSetFit: () {},
          onEnterPip: () {},
          onToggleMute: () {},
          onOpenSubtitleStyle: () {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('PlayerControlsOverlay', () {
    testWidgets('shows pause icon while playing and calls toggle on tap', (
      WidgetTester tester,
    ) async {
      bool toggled = false;
      await _pumpOverlay(
        tester,
        _uiState(playing: true),
        onTogglePlay: () => toggled = true,
      );
      expect(find.byIcon(Icons.pause), findsOneWidget);
      await tester.tap(find.byIcon(Icons.pause));
      expect(toggled, isTrue);
    });

    testWidgets('shows play icon while paused', (WidgetTester tester) async {
      await _pumpOverlay(tester, _uiState(playing: false));
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    });

    testWidgets('shows position and duration labels', (
      WidgetTester tester,
    ) async {
      await _pumpOverlay(tester, _uiState());
      expect(find.text('2:00'), findsOneWidget);
      expect(find.text('10:00'), findsOneWidget);
    });

    testWidgets('seek bar tap seeks to the tapped fraction', (
      WidgetTester tester,
    ) async {
      Duration? sought;
      await _pumpOverlay(
        tester,
        _uiState(),
        onSeekTo: (Duration position) => sought = position,
      );
      await tester.tap(find.byKey(const ValueKey<String>('seek-bar')));
      expect(sought, isNotNull);
      expect(sought!.inMilliseconds, closeTo(300000, 30000));
    });

    testWidgets('skip buttons seek by ten seconds', (
      WidgetTester tester,
    ) async {
      Duration? offset;
      await _pumpOverlay(
        tester,
        _uiState(),
        onSeekBy: (Duration value) => offset = value,
      );
      await tester.tap(find.byIcon(Icons.replay_10));
      expect(offset, const Duration(seconds: -10));
      await tester.tap(find.byIcon(Icons.forward_10));
      expect(offset, const Duration(seconds: 10));
    });

    testWidgets('speed menu lists rates and selects one', (
      WidgetTester tester,
    ) async {
      double? selected;
      await _pumpOverlay(
        tester,
        _uiState(),
        onSetRate: (double rate) => selected = rate,
      );
      await tester.tap(find.text('1.0x'));
      await tester.pumpAndSettle();
      expect(find.text('1.5x'), findsOneWidget);
      await tester.tap(find.text('1.5x'));
      await tester.pumpAndSettle();
      expect(selected, 1.5);
    });

    testWidgets('subtitle menu lists Off and tracks', (
      WidgetTester tester,
    ) async {
      String? selected;
      await _pumpOverlay(
        tester,
        _uiState(),
        onSetSubtitleTrack: (String id) => selected = id,
      );
      await tester.tap(find.text('Subtitles'));
      await tester.pumpAndSettle();
      expect(find.text('Off'), findsOneWidget);
      expect(find.text('eng'), findsOneWidget);
      await tester.tap(find.text('eng').last);
      await tester.pumpAndSettle();
      expect(selected, '3');
    });

    testWidgets(
      'transport is centered and controls stay inside system insets',
      (tester) async {
        tester.view.physicalSize = const Size(844, 390);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(
          top: 24,
          bottom: 24,
          left: 32,
        );
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);
        await _pumpOverlay(tester, _uiState());
        final Offset center = tester.getCenter(find.byIcon(Icons.pause));
        expect(center.dy, closeTo(195, 1));
        expect(
          tester.getTopLeft(find.byTooltip('Back')).dx,
          greaterThanOrEqualTo(32),
        );
        expect(
          tester.getTopLeft(find.byTooltip('Back')).dy,
          greaterThanOrEqualTo(24),
        );
        expect(
          tester
              .getBottomRight(find.byKey(const ValueKey<String>('seek-bar')))
              .dy,
          lessThanOrEqualTo(366),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'scrubbing previews movement and commits a single seek on release',
      (tester) async {
        final List<Duration> seeks = <Duration>[];
        await _pumpOverlay(tester, _uiState(), onSeekTo: seeks.add);
        final Rect bar = tester.getRect(
          find.byKey(const ValueKey<String>('seek-bar')),
        );
        final TestGesture drag = await tester.startGesture(
          Offset(bar.left + bar.width * 0.2, bar.center.dy),
        );
        await drag.moveTo(Offset(bar.left + bar.width * 0.4, bar.center.dy));
        await tester.pump();
        await drag.moveTo(Offset(bar.left + bar.width * 0.7, bar.center.dy));
        await tester.pump();
        expect(seeks, isEmpty);
        await drag.up();
        expect(seeks, hasLength(1));
        expect(seeks.single.inSeconds, closeTo(420, 30));
      },
    );

    testWidgets(
      'stop action leaves the player and completed playback offers Replay',
      (tester) async {
        bool stopped = false;
        await _pumpOverlay(tester, _uiState(), onBack: () => stopped = true);
        await tester.tap(find.byTooltip('Stop playback'));
        expect(stopped, isTrue);
        final PlayerUiState ended = _uiState().copyWith(
          playback: _uiState().playback.copyWith(
            completed: true,
            playing: false,
          ),
        );
        await _pumpOverlay(tester, ended);
        expect(find.byTooltip('Replay'), findsOneWidget);
      },
    );

    testWidgets('PiP button shows only when PiP is available', (
      WidgetTester tester,
    ) async {
      await _pumpOverlay(tester, _uiState(pipAvailable: true));
      expect(find.text('PiP'), findsOneWidget);
      await _pumpOverlay(tester, _uiState(pipAvailable: false));
      expect(find.text('PiP'), findsNothing);
    });

    testWidgets(
      'VLC controls support lock, tools, loop, and remaining time toggle',
      (WidgetTester tester) async {
        bool locked = false;
        bool openedTools = false;
        bool looped = false;
        bool toggledRemaining = false;
        final PlayerUiState state = _uiState().copyWith(
          showRemainingTime: true,
          playback: _uiState().playback.copyWith(
            fit: VideoFit.ratio16x9,
            volume: 1.35,
            loopOne: true,
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PlayerControlsOverlay(
                uiState: state,
                onBack: () {},
                onTogglePlay: () {},
                onSeekBy: (_) {},
                onSeekTo: (_) {},
                onSetRate: (_) {},
                onSetAudioTrack: (_) {},
                onSetSubtitleTrack: (_) {},
                onSetFit: () {},
                onEnterPip: () {},
                onToggleMute: () {},
                onOpenSubtitleStyle: () {},
                onToggleLock: () => locked = true,
                onOpenTools: () => openedTools = true,
                onToggleLoop: () => looped = true,
                onToggleRemainingTime: () => toggledRemaining = true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('-8:00'), findsOneWidget);
        expect(find.text('16:9'), findsOneWidget);
        expect(find.text('135%'), findsOneWidget);

        await tester.tap(find.byTooltip('Lock screen'));
        await tester.tap(find.byTooltip('Player tools'));
        await tester.tap(find.text('Loop'));
        await tester.tap(find.text('-8:00'));

        expect(locked, isTrue);
        expect(openedTools, isTrue);
        expect(looped, isTrue);
        expect(toggledRemaining, isTrue);
      },
    );

    testWidgets(
      'displays episode and quality badges and renders shimmer loaders without circular spinners',
      (WidgetTester tester) async {
        final PlayerUiState epState = _uiState().copyWith(
          file: MediaFile(
            filePath: '/storage/Dark/s1ep2.mkv',
            fileName: 's1ep2.mkv',
            season: 1,
            episode: 2,
            quality: '1080p',
            createdAt: DateTime(2026, 12, 4),
          ),
        );
        await _pumpOverlay(tester, epState);
        expect(find.text('S1 E2'), findsOneWidget);
        expect(find.text('1080p'), findsOneWidget);

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Column(
                children: <Widget>[Expanded(child: ShimmerPlayerLoading())],
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byType(ShimmerSweep), findsWidgets);
      },
    );

    testWidgets(
      'bottom dock pills wrap into multiple rows on narrow portrait screens without clipping',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await _pumpOverlay(tester, _uiState(pipAvailable: true));

        final Offset speedTopLeft = tester.getTopLeft(find.text('1.0x'));
        final Offset pipTopLeft = tester.getTopLeft(find.text('PiP'));
        expect(pipTopLeft.dy, greaterThan(speedTopLeft.dy));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'scrubbing shows live seek preview card with thumbnail above dock and tapping dock calls onKeepAlive',
      (WidgetTester tester) async {
        bool keptAlive = false;
        Duration? scrubbedTarget;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PlayerControlsOverlay(
                uiState: _uiState(),
                onBack: () {},
                onTogglePlay: () {},
                onSeekBy: (_) {},
                onSeekTo: (_) {},
                onSetRate: (_) {},
                onSetAudioTrack: (_) {},
                onSetSubtitleTrack: (_) {},
                onSetFit: () {},
                onEnterPip: () {},
                onToggleMute: () {},
                onOpenSubtitleStyle: () {},
                onKeepAlive: () => keptAlive = true,
                onScrubPreview: (Duration target) => scrubbedTarget = target,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Rect bar = tester.getRect(
          find.byKey(const ValueKey<String>('seek-bar')),
        );
        final TestGesture drag = await tester.startGesture(
          Offset(bar.left + bar.width * 0.2, bar.center.dy),
        );
        await drag.moveTo(Offset(bar.left + bar.width * 0.7, bar.center.dy));
        await tester.pump();
        expect(find.byIcon(Icons.movie_filter_outlined), findsOneWidget);
        expect(scrubbedTarget, isNotNull);
        expect(find.textContaining('+'), findsOneWidget);
        expect(
          tester.getBottomLeft(find.textContaining('+')).dy,
          lessThan(bar.top),
        );
        await drag.up();
        await tester.pump();
        expect(find.textContaining('+'), findsNothing);

        await tester.tapAt(Offset(bar.center.dx, bar.bottom + 8));
        expect(keptAlive, isTrue);
      },
    );

    testWidgets('hides center play and 10s seek buttons while buffering', (
      WidgetTester tester,
    ) async {
      final PlayerUiState bufferingState = _uiState().copyWith(
        playback: _uiState().playback.copyWith(buffering: true),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlayerControlsOverlay(
              uiState: bufferingState,
              onBack: () {},
              onTogglePlay: () {},
              onSeekBy: (_) {},
              onSeekTo: (_) {},
              onSetRate: (_) {},
              onSetAudioTrack: (_) {},
              onSetSubtitleTrack: (_) {},
              onSetFit: () {},
              onEnterPip: () {},
              onToggleMute: () {},
              onOpenSubtitleStyle: () {},
              onPrevEpisode: () {},
              onNextEpisode: () {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byIcon(Icons.pause), findsNothing);
      expect(find.byIcon(Icons.play_arrow), findsNothing);
      expect(find.byIcon(Icons.replay_10), findsNothing);
      expect(find.byIcon(Icons.forward_10), findsNothing);
      expect(find.byIcon(Icons.skip_previous), findsNothing);
      expect(find.byIcon(Icons.skip_next), findsNothing);
    });

    testWidgets(
      'hides center play and 10s seek buttons while buffering',
      (WidgetTester tester) async {
        final PlayerUiState bufferingState = _uiState().copyWith(
          playback: _uiState().playback.copyWith(buffering: true),
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PlayerControlsOverlay(
                uiState: bufferingState,
                onBack: () {},
                onTogglePlay: () {},
                onSeekBy: (_) {},
                onSeekTo: (_) {},
                onSetRate: (_) {},
                onSetAudioTrack: (_) {},
                onSetSubtitleTrack: (_) {},
                onSetFit: () {},
                onEnterPip: () {},
                onToggleMute: () {},
                onOpenSubtitleStyle: () {},
                onPrevEpisode: () {},
                onNextEpisode: () {},
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byIcon(Icons.pause), findsNothing);
        expect(find.byIcon(Icons.play_arrow), findsNothing);
        expect(find.byIcon(Icons.replay_10), findsNothing);
        expect(find.byIcon(Icons.forward_10), findsNothing);
        expect(find.byIcon(Icons.skip_previous), findsNothing);
        expect(find.byIcon(Icons.skip_next), findsNothing);
      },
    );
  });
}
