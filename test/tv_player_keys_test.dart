import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netflux/features/playback/presentation/pages/player_page.dart';
import 'package:netflux/features/playback/presentation/providers/player_providers.dart';
import 'package:netflux/features/playback/presentation/widgets/tv_player_keys.dart';
import 'package:netflux/features/playback/domain/entities/playback_state.dart';
import 'package:netflux/features/playback/domain/entities/track_info.dart';
import 'package:netflux/features/library/domain/entities/media_file.dart';

void main() {
  group('resolveTvPlayerKey', () {
    KeyDownEvent down(LogicalKeyboardKey key, PhysicalKeyboardKey physical) {
      return KeyDownEvent(
        logicalKey: key,
        physicalKey: physical,
        timeStamp: Duration.zero,
      );
    }

    test('maps arrow keys to seek and show-controls', () {
      expect(
        resolveTvPlayerKey(
          down(LogicalKeyboardKey.arrowLeft, PhysicalKeyboardKey.arrowLeft),
        ),
        TvPlayerKeyAction.seekBack,
      );
      expect(
        resolveTvPlayerKey(
          down(LogicalKeyboardKey.arrowRight, PhysicalKeyboardKey.arrowRight),
        ),
        TvPlayerKeyAction.seekForward,
      );
      expect(
        resolveTvPlayerKey(
          down(LogicalKeyboardKey.arrowUp, PhysicalKeyboardKey.arrowUp),
        ),
        TvPlayerKeyAction.showControls,
      );
      expect(
        resolveTvPlayerKey(
          down(LogicalKeyboardKey.arrowDown, PhysicalKeyboardKey.arrowDown),
        ),
        TvPlayerKeyAction.showControls,
      );
    });

    test('maps select and enter to toggle play', () {
      expect(
        resolveTvPlayerKey(
          down(LogicalKeyboardKey.select, PhysicalKeyboardKey.select),
        ),
        TvPlayerKeyAction.togglePlay,
      );
      expect(
        resolveTvPlayerKey(
          down(LogicalKeyboardKey.enter, PhysicalKeyboardKey.enter),
        ),
        TvPlayerKeyAction.togglePlay,
      );
    });

    test('ignores key-up events and unrelated keys', () {
      expect(
        resolveTvPlayerKey(
          KeyUpEvent(
            logicalKey: LogicalKeyboardKey.arrowLeft,
            physicalKey: PhysicalKeyboardKey.arrowLeft,
            timeStamp: Duration.zero,
          ),
        ),
        TvPlayerKeyAction.none,
      );
      expect(
        resolveTvPlayerKey(
          down(LogicalKeyboardKey.keyA, PhysicalKeyboardKey.keyA),
        ),
        TvPlayerKeyAction.none,
      );
    });
  });

  group('TvPlayerKeyHandler', () {
    Future<void> pumpHandler(
      WidgetTester tester,
      List<TvPlayerKeyAction> seen,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TvPlayerKeyHandler(
              autofocus: true,
              onAction: seen.add,
              child: const SizedBox(width: 100, height: 100),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('dispatches seek and toggle actions for D-pad keys', (
      WidgetTester tester,
    ) async {
      final List<TvPlayerKeyAction> seen = <TvPlayerKeyAction>[];
      await pumpHandler(tester, seen);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump();
      expect(seen, <TvPlayerKeyAction>[
        TvPlayerKeyAction.seekBack,
        TvPlayerKeyAction.seekForward,
        TvPlayerKeyAction.showControls,
        TvPlayerKeyAction.togglePlay,
      ]);
    });

    testWidgets('ignores unrelated keys', (WidgetTester tester) async {
      final List<TvPlayerKeyAction> seen = <TvPlayerKeyAction>[];
      await pumpHandler(tester, seen);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.pump();
      expect(seen, isEmpty);
    });
  });

  group('PlayerControlsOverlay in TV mode', () {
    PlayerUiState uiState({bool playing = true}) {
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
        pipAvailable: false,
      );
    }

    Future<void> pumpOverlay(
      WidgetTester tester, {
      void Function(Duration offset)? onSeekBy,
      void Function(double rate)? onSetRate,
      void Function(String trackId)? onSetAudioTrack,
      void Function(String trackId)? onSetSubtitleTrack,
      FocusNode? playButtonFocusNode,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlayerControlsOverlay(
              uiState: uiState(),
              tvMode: true,
              playButtonFocusNode: playButtonFocusNode,
              onBack: () {},
              onTogglePlay: () {},
              onSeekBy: onSeekBy ?? (_) {},
              onSeekTo: (_) {},
              onSetRate: onSetRate ?? (_) {},
              onSetAudioTrack: onSetAudioTrack ?? (_) {},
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

    testWidgets('speed button cycles to the next rate', (
      WidgetTester tester,
    ) async {
      double? selected;
      await pumpOverlay(tester, onSetRate: (double rate) => selected = rate);
      await tester.tap(find.text('1.0x'));
      expect(selected, 1.25);
    });

    testWidgets('audio button cycles to the next track', (
      WidgetTester tester,
    ) async {
      String? selected;
      await pumpOverlay(tester, onSetAudioTrack: (String id) => selected = id);
      await tester.tap(find.text('eng').first);
      expect(selected, '2');
    });

    testWidgets('subtitle button cycles to the next track', (
      WidgetTester tester,
    ) async {
      String? selected;
      await pumpOverlay(
        tester,
        onSetSubtitleTrack: (String id) => selected = id,
      );
      await tester.tap(find.text('Off'));
      expect(selected, '3');
    });

    testWidgets('subtitle style button is hidden in TV mode', (
      WidgetTester tester,
    ) async {
      await pumpOverlay(tester);
      expect(find.text('Style'), findsNothing);
    });

    testWidgets(
      'left arrow on the focused play button seeks back ten seconds',
      (WidgetTester tester) async {
        Duration? offset;
        final FocusNode playNode = FocusNode();
        addTearDown(playNode.dispose);
        await pumpOverlay(
          tester,
          onSeekBy: (Duration value) => offset = value,
          playButtonFocusNode: playNode,
        );
        playNode.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump();
        expect(offset, const Duration(seconds: -10));
      },
    );

    testWidgets('right arrow on the focused play button seeks forward', (
      WidgetTester tester,
    ) async {
      Duration? offset;
      final FocusNode playNode = FocusNode();
      addTearDown(playNode.dispose);
      await pumpOverlay(
        tester,
        onSeekBy: (Duration value) => offset = value,
        playButtonFocusNode: playNode,
      );
      playNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(offset, const Duration(seconds: 10));
    });
  });
}
