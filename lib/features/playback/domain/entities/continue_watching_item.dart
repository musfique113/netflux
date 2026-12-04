import '../../../library/domain/entities/media_file.dart';
import '../../../library/domain/entities/media_title.dart';
import 'playback_progress.dart';

class ContinueWatchingItem {
  const ContinueWatchingItem({
    required this.file,
    required this.progress,
    this.title,
  });

  final MediaFile file;
  final PlaybackProgress progress;
  final MediaTitle? title;

  String get displayTitle => title?.title ?? file.fileName;
}
