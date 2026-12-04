import '../../domain/entities/playback_progress.dart';
import '../../domain/repositories/playback_repository.dart';
import '../../../library/data/datasources/library_local_datasource.dart';

class PlaybackRepositoryImpl implements PlaybackRepository {
  const PlaybackRepositoryImpl(this._database, {this.profileId = 1});

  final LibraryDatabase _database;
  final int profileId;

  @override
  Future<void> saveProgress(PlaybackProgress progress) =>
      _database.upsertProgress(progress, profileId: profileId);

  @override
  Future<PlaybackProgress?> progressFor(int mediaFileId) =>
      _database.progressForFile(mediaFileId, profileId: profileId);

  @override
  Future<List<PlaybackProgress>> inProgress() =>
      _database.inProgressRows(profileId: profileId);

  @override
  Future<List<PlaybackProgress>> allProgress() =>
      _database.allProgressRows(profileId: profileId);

  @override
  Future<void> clearProgress(int mediaFileId) =>
      _database.deleteProgress(mediaFileId, profileId: profileId);
}
