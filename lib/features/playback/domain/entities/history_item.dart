import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_title.dart';
import 'playback_progress.dart';

class HistoryItem {
  const HistoryItem({
    required this.file,
    required this.progress,
    this.title,
  });

  final MediaFile file;
  final PlaybackProgress progress;
  final MediaTitle? title;

  String get displayTitle => title?.title ?? file.fileName;

  String get episodeLabel {
    if (file.season != null && file.episode != null) {
      return 'S${file.season} E${file.episode}';
    }
    return '';
  }
}
