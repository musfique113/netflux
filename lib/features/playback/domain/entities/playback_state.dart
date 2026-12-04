import 'playback_progress.dart';
import 'track_info.dart';

class PlaybackState {
  const PlaybackState({
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.buffered = Duration.zero,
    this.playing = false,
    this.buffering = false,
    this.rate = 1.0,
    this.audioTracks = const <TrackInfo>[],
    this.subtitleTracks = const <TrackInfo>[],
    this.selectedAudioId,
    this.selectedSubtitleId,
    this.subtitleStyle = SubtitleStyle.defaults,
    this.fit = VideoFit.contain,
    this.completed = false,
    this.volume = 1.0,
    this.audioDelayMs = 0,
    this.subtitleDelayMs = 0,
    this.loopOne = false,
    this.equalizerPreset = EqualizerPreset.flat,
  });

  static const PlaybackState initial = PlaybackState();

  final Duration position;
  final Duration duration;
  final Duration buffered;
  final bool playing;
  final bool buffering;
  final double rate;
  final List<TrackInfo> audioTracks;
  final List<TrackInfo> subtitleTracks;
  final String? selectedAudioId;
  final String? selectedSubtitleId;
  final SubtitleStyle subtitleStyle;
  final VideoFit fit;
  final bool completed;
  final double volume;
  final int audioDelayMs;
  final int subtitleDelayMs;
  final bool loopOne;
  final EqualizerPreset equalizerPreset;

  double get progress =>
      PlaybackMath.fraction(position.inMilliseconds, duration.inMilliseconds);

  PlaybackState copyWith({
    Duration? position,
    Duration? duration,
    Duration? buffered,
    bool? playing,
    bool? buffering,
    double? rate,
    List<TrackInfo>? audioTracks,
    List<TrackInfo>? subtitleTracks,
    String? selectedAudioId,
    String? selectedSubtitleId,
    SubtitleStyle? subtitleStyle,
    VideoFit? fit,
    bool? completed,
    double? volume,
    int? audioDelayMs,
    int? subtitleDelayMs,
    bool? loopOne,
    EqualizerPreset? equalizerPreset,
  }) {
    return PlaybackState(
      position: position ?? this.position,
      duration: duration ?? this.duration,
      buffered: buffered ?? this.buffered,
      playing: playing ?? this.playing,
      buffering: buffering ?? this.buffering,
      rate: rate ?? this.rate,
      audioTracks: audioTracks ?? this.audioTracks,
      subtitleTracks: subtitleTracks ?? this.subtitleTracks,
      selectedAudioId: selectedAudioId ?? this.selectedAudioId,
      selectedSubtitleId: selectedSubtitleId ?? this.selectedSubtitleId,
      subtitleStyle: subtitleStyle ?? this.subtitleStyle,
      fit: fit ?? this.fit,
      completed: completed ?? this.completed,
      volume: volume ?? this.volume,
      audioDelayMs: audioDelayMs ?? this.audioDelayMs,
      subtitleDelayMs: subtitleDelayMs ?? this.subtitleDelayMs,
      loopOne: loopOne ?? this.loopOne,
      equalizerPreset: equalizerPreset ?? this.equalizerPreset,
    );
  }
}
