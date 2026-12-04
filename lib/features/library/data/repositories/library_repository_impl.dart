import '../../domain/entities/media_file.dart';
import '../../domain/entities/media_title.dart';
import '../../domain/repositories/library_repository.dart';
import '../datasources/library_local_datasource.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  const LibraryRepositoryImpl(this._database);

  final LibraryDatabase _database;

  @override
  Future<MediaTitle> saveTitle(MediaTitle title) =>
      _database.upsertTitle(title);

  @override
  Future<List<MediaTitle>> getLibraryTitles() => _database.allTitles();

  @override
  Future<MediaTitle?> findTitleByTmdb(int tmdbId, MediaType mediaType) {
    return _database.titleByTmdb(
      tmdbId,
      mediaType == MediaType.tv ? 'tv' : 'movie',
    );
  }

  @override
  Future<MediaFile> saveMediaFile(MediaFile file) =>
      _database.insertMediaFile(file);

  @override
  Future<List<MediaFile>> getMediaFiles() => _database.allMediaFiles();

  @override
  Future<List<MediaFile>> getUnmatchedFiles() =>
      _database.unmatchedMediaFiles();

  @override
  Future<void> linkFileToTitle(int fileId, int titleId) =>
      _database.linkFile(fileId, titleId);
}
