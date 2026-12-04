import '../entities/media_file.dart';
import '../repositories/library_repository.dart';

class SaveMediaFile {
  const SaveMediaFile(this._repository);

  final LibraryRepository _repository;

  Future<MediaFile> call(MediaFile file) => _repository.saveMediaFile(file);
}
