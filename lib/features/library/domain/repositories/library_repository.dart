import '../entities/media_file.dart';
import '../entities/media_title.dart';

abstract class LibraryRepository {
  Future<MediaTitle> saveTitle(MediaTitle title);

  Future<List<MediaTitle>> getLibraryTitles();

  Future<MediaTitle?> findTitleByTmdb(int tmdbId, MediaType mediaType);

  Future<MediaFile> saveMediaFile(MediaFile file);

  Future<List<MediaFile>> getMediaFiles();

  Future<List<MediaFile>> getUnmatchedFiles();

  Future<void> linkFileToTitle(int fileId, int titleId);
}
