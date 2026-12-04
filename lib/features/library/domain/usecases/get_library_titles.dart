import '../entities/media_title.dart';
import '../repositories/library_repository.dart';

class GetLibraryTitles {
  const GetLibraryTitles(this._repository);

  final LibraryRepository _repository;

  Future<List<MediaTitle>> call() => _repository.getLibraryTitles();
}
