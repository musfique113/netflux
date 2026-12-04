import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../../library/domain/repositories/library_repository.dart';
import '../entities/history_item.dart';
import '../entities/playback_progress.dart';
import '../repositories/playback_repository.dart';

class GetPlaybackHistory {
  const GetPlaybackHistory(this._playback, this._library);

  final PlaybackRepository _playback;
  final LibraryRepository _library;

  Future<List<HistoryItem>> call() async {
    final List<PlaybackProgress> rows = await _playback.allProgress();
    if (rows.isEmpty) {
      return <HistoryItem>[];
    }
    final List<MediaFile> files = await _library.getMediaFiles();
    final List<MediaTitle> titles = await _library.getLibraryTitles();
    final Map<int?, MediaFile> filesById = <int?, MediaFile>{
      for (final MediaFile file in files) file.id: file,
    };
    final Map<int?, MediaTitle> titlesByDbId = <int?, MediaTitle>{
      for (final MediaTitle title in titles) title.dbId: title,
    };
    final List<HistoryItem> items = <HistoryItem>[];
    for (final PlaybackProgress progress in rows) {
      final MediaFile? file = filesById[progress.mediaFileId];
      if (file == null) {
        continue;
      }
      items.add(
        HistoryItem(
          file: file,
          progress: progress,
          title: file.titleId == null ? null : titlesByDbId[file.titleId],
        ),
      );
    }
    return items;
  }
}

class GetAllProgress {
  const GetAllProgress(this._playback);

  final PlaybackRepository _playback;

  Future<Map<int, PlaybackProgress>> call() async {
    final List<PlaybackProgress> rows = await _playback.allProgress();
    return <int, PlaybackProgress>{
      for (final PlaybackProgress row in rows) row.mediaFileId: row,
    };
  }
}
