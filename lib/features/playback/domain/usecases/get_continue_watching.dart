import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/domain/repositories/library_repository.dart';
import '../entities/continue_watching_item.dart';
import '../entities/playback_progress.dart';
import '../repositories/playback_repository.dart';

class GetContinueWatching {
  const GetContinueWatching(this._playback, this._library);

  final PlaybackRepository _playback;
  final LibraryRepository _library;

  Future<List<ContinueWatchingItem>> call() async {
    final List<PlaybackProgress> rows = await _playback.inProgress();
    if (rows.isEmpty) {
      return <ContinueWatchingItem>[];
    }
    final List<MediaFile> files = await _library.getMediaFiles();
    final List<MediaTitle> titles = await _library.getLibraryTitles();
    final Map<int?, MediaFile> filesById = <int?, MediaFile>{
      for (final MediaFile file in files) file.id: file,
    };
    final Map<int?, MediaTitle> titlesByDbId = <int?, MediaTitle>{
      for (final MediaTitle title in titles) title.dbId: title,
    };
    final List<ContinueWatchingItem> items = <ContinueWatchingItem>[];
    for (final PlaybackProgress progress in rows) {
      final MediaFile? file = filesById[progress.mediaFileId];
      if (file == null || !file.isAvailable) {
        continue;
      }
      items.add(
        ContinueWatchingItem(
          file: file,
          progress: progress,
          title: file.titleId == null ? null : titlesByDbId[file.titleId],
        ),
      );
    }
    return items;
  }
}
