import '../../../playback/domain/entities/playback_progress.dart';
import '../../../playback/domain/entities/track_info.dart';
import '../../../watchlist/domain/entities/watchlist_entry.dart';
import '../../../library/domain/entities/media_title.dart';

class RemoteProgress {
  const RemoteProgress({
    required this.mediaFileId,
    required this.positionMs,
    required this.durationMs,
    required this.completed,
    required this.updatedAt,
  });

  final int mediaFileId;
  final int positionMs;
  final int durationMs;
  final bool completed;
  final DateTime updatedAt;

  factory RemoteProgress.fromProgress(PlaybackProgress progress) {
    return RemoteProgress(
      mediaFileId: progress.mediaFileId,
      positionMs: progress.positionMs,
      durationMs: progress.durationMs,
      completed: progress.completed,
      updatedAt: progress.updatedAt,
    );
  }

  PlaybackProgress toProgress() {
    return PlaybackProgress(
      mediaFileId: mediaFileId,
      positionMs: positionMs,
      durationMs: durationMs,
      completed: completed,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'mediaFileId': mediaFileId,
      'positionMs': positionMs,
      'durationMs': durationMs,
      'completed': completed,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory RemoteProgress.fromJson(Map<String, dynamic> json) {
    return RemoteProgress(
      mediaFileId: (json['mediaFileId'] as num?)?.toInt() ?? 0,
      positionMs: (json['positionMs'] as num?)?.toInt() ?? 0,
      durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
      completed: json['completed'] as bool? ?? false,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['updatedAt'] as num?)?.toInt() ?? 0,
      ),
    );
  }
}

class RemoteWatchlistEntry {
  const RemoteWatchlistEntry({
    required this.tmdbId,
    required this.mediaType,
    required this.title,
    this.posterUrl,
    required this.addedAt,
  });

  final int tmdbId;
  final String mediaType;
  final String title;
  final String? posterUrl;
  final DateTime addedAt;

  factory RemoteWatchlistEntry.fromEntry(WatchlistEntry entry) {
    return RemoteWatchlistEntry(
      tmdbId: entry.tmdbId,
      mediaType: entry.mediaType == MediaType.tv ? 'tv' : 'movie',
      title: entry.title,
      posterUrl: entry.posterUrl,
      addedAt: entry.addedAt,
    );
  }

  WatchlistEntry toEntry() {
    return WatchlistEntry(
      tmdbId: tmdbId,
      mediaType: mediaType == 'tv' ? MediaType.tv : MediaType.movie,
      title: title,
      posterUrl: posterUrl,
      addedAt: addedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'tmdbId': tmdbId,
      'mediaType': mediaType,
      'title': title,
      'posterUrl': posterUrl,
      'addedAt': addedAt.millisecondsSinceEpoch,
    };
  }

  factory RemoteWatchlistEntry.fromJson(Map<String, dynamic> json) {
    return RemoteWatchlistEntry(
      tmdbId: (json['tmdbId'] as num?)?.toInt() ?? 0,
      mediaType: json['mediaType'] as String? ?? 'movie',
      title: json['title'] as String? ?? '',
      posterUrl: json['posterUrl'] as String?,
      addedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['addedAt'] as num?)?.toInt() ?? 0,
      ),
    );
  }
}

class RemotePreferences {
  const RemotePreferences({
    required this.preferences,
    required this.updatedAt,
  });

  final PlaybackPreferences preferences;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = preferences.toJson();
    json['updatedAt'] = updatedAt.millisecondsSinceEpoch;
    return json;
  }

  factory RemotePreferences.fromJson(Map<String, dynamic> json) {
    return RemotePreferences(
      preferences: PlaybackPreferences.fromJson(json),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['updatedAt'] as num?)?.toInt() ?? 0,
      ),
    );
  }
}
