import '../repositories/library_repository.dart';

class LinkFileToTitle {
  const LinkFileToTitle(this._repository);

  final LibraryRepository _repository;

  Future<void> call(int fileId, int titleId) =>
      _repository.linkFileToTitle(fileId, titleId);
}
