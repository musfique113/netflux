import 'package:media_kit_video/media_kit_video.dart';

import '../../../library/domain/entities/media_file.dart';
import '../entities/playback_state.dart';
import '../entities/track_info.dart';

abstract class PlayerService {
  VideoController get videoController;

  Stream<PlaybackState> get stateStream;

  PlaybackState get currentState;

  MediaFile? get currentFile;

  Future<void> open(MediaFile file, {Duration startAt = Duration.zero});

  Future<void> play();

  Future<void> pause();

  Future<void> togglePlay();

  Future<void> seek(Duration position);

  Future<void> seekBy(Duration offset);

  Future<void> setRate(double rate);

  Future<void> setVolume(double volume);

  Future<void> adjustVolumeBy(double delta);

  Future<void> toggleMute();

  Future<void> setAudioTrack(String trackId);

  Future<void> setSubtitleTrack(String trackId);

  Future<void> setSubtitleStyle(SubtitleStyle style);

  Future<void> setFit(VideoFit fit);

  Future<void> setAudioDelay(int delayMs);

  Future<void> setSubtitleDelay(int delayMs);

  Future<void> setLoopOne(bool loop);

  Future<void> setEqualizerPreset(EqualizerPreset preset);

  Future<void> loadExternalSubtitle(String path);

  Future<void> stop();

  Future<void> dispose();
}
