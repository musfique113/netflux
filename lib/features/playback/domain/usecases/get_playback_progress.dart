import '../entities/playback_progress.dart';
import '../repositories/playback_repository.dart';

class GetPlaybackProgress {
  const GetPlaybackProgress(this._repository);

  final PlaybackRepository _repository;

  Future<PlaybackProgress?> call(int mediaFileId) {
    return _repository.progressFor(mediaFileId);
  }
}
