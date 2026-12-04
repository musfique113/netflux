import '../../domain/entities/playback_progress.dart';
import '../../domain/repositories/playback_repository.dart';
import '../../../library/data/datasources/library_local_datasource.dart';

class PlaybackRepositoryImpl implements PlaybackRepository {
  const PlaybackRepositoryImpl(this._database);

  final LibraryDatabase _database;

  @override
  Future<void> saveProgress(PlaybackProgress progress) =>
      _database.upsertProgress(progress);

  @override
  Future<PlaybackProgress?> progressFor(int mediaFileId) =>
      _database.progressForFile(mediaFileId);

  @override
  Future<List<PlaybackProgress>> inProgress() =>
      _database.inProgressRows();

  @override
  Future<List<PlaybackProgress>> allProgress() =>
      _database.allProgressRows();

  @override
  Future<void> clearProgress(int mediaFileId) =>
      _database.deleteProgress(mediaFileId);
}
