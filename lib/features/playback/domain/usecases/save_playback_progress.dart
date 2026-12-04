import '../entities/playback_progress.dart';
import '../repositories/playback_repository.dart';

class SavePlaybackProgress {
  const SavePlaybackProgress(this._repository);

  final PlaybackRepository _repository;

  Future<void> call(PlaybackProgress progress) {
    return _repository.saveProgress(progress);
  }
}
