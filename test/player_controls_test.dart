import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netflux/features/library/domain/entities/media_file.dart';
import 'package:netflux/features/playback/domain/entities/playback_state.dart';
import 'package:netflux/features/playback/domain/entities/track_info.dart';
import 'package:netflux/features/playback/presentation/pages/player_page.dart';
import 'package:netflux/features/playback/presentation/providers/player_providers.dart';

PlayerUiState _uiState({
  bool playing = true,
  bool pipAvailable = true,
}) {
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
  void Function(double rate)? onSetRate,
  void Function(String trackId)? onSetSubtitleTrack,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: PlayerControlsOverlay(
          uiState: uiState,
          onBack: () {},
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
    testWidgets('shows pause icon while playing and calls toggle on tap',
        (WidgetTester tester) async {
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

    testWidgets('shows position and duration labels',
        (WidgetTester tester) async {
      await _pumpOverlay(tester, _uiState());
      expect(find.text('2:00'), findsOneWidget);
      expect(find.text('10:00'), findsOneWidget);
    });

    testWidgets('seek bar tap seeks to the tapped fraction',
        (WidgetTester tester) async {
      Duration? sought;
      await _pumpOverlay(
        tester,
        _uiState(),
        onSeekTo: (Duration position) => sought = position,
      );
      await tester.tap(find.byKey(const ValueKey<String>('seek-bar')));
      expect(sought, isNotNull);
      expect(
        sought!.inMilliseconds,
        closeTo(300000, 30000),
      );
    });

    testWidgets('skip buttons seek by ten seconds',
        (WidgetTester tester) async {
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

    testWidgets('speed menu lists rates and selects one',
        (WidgetTester tester) async {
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

    testWidgets('subtitle menu lists Off and tracks',
        (WidgetTester tester) async {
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

    testWidgets('PiP button shows only when PiP is available',
        (WidgetTester tester) async {
      await _pumpOverlay(tester, _uiState(pipAvailable: true));
      expect(find.text('PiP'), findsOneWidget);
      await _pumpOverlay(tester, _uiState(pipAvailable: false));
      expect(find.text('PiP'), findsNothing);
    });
  });
}
