import '../entities/media_title.dart';
import '../repositories/library_repository.dart';

class SaveTitle {
  const SaveTitle(this._repository);

  final LibraryRepository _repository;

  Future<MediaTitle> call(MediaTitle title) => _repository.saveTitle(title);
}
