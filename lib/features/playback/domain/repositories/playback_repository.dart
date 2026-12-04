import '../entities/playback_progress.dart';

abstract class PlaybackRepository {
  Future<void> saveProgress(PlaybackProgress progress);

  Future<PlaybackProgress?> progressFor(int mediaFileId);

  Future<List<PlaybackProgress>> inProgress();

  Future<List<PlaybackProgress>> allProgress();

  Future<void> clearProgress(int mediaFileId);
}
