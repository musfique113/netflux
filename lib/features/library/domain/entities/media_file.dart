enum MediaFileStatus { available, missing, inaccessible }

enum MatchStatus { autoMatched, manualMatched, needsReview, unmatched }

class MediaFile {
  const MediaFile({
    this.id,
    required this.filePath,
    required this.fileName,
    this.titleId,
    this.sourceId,
    this.relativePath,
    this.extension,
    this.sizeBytes = 0,
    this.modifiedAt,
    this.durationMs,
    this.resolution,
    this.quality,
    this.season,
    this.episode,
    this.fileStatus = MediaFileStatus.available,
    this.matchStatus = MatchStatus.unmatched,
    this.matchConfidence = 0.0,
    this.isManualMatch = false,
    this.normalizedTitle,
    this.parsedYear,
    required this.createdAt,
  });

  final int? id;
  final int? titleId;
  final int? sourceId;
  final String filePath;
  final String fileName;
  final String? relativePath;
  final String? extension;
  final int sizeBytes;
  final DateTime? modifiedAt;
  final int? durationMs;
  final String? resolution;
  final String? quality;
  final int? season;
  final int? episode;
  final MediaFileStatus fileStatus;
  final MatchStatus matchStatus;
  final double matchConfidence;
  final bool isManualMatch;
  final String? normalizedTitle;
  final int? parsedYear;
  final DateTime createdAt;

  bool get isAvailable => fileStatus == MediaFileStatus.available;

  MediaFile copyWith({
    int? id,
    int? titleId,
    bool clearTitleId = false,
    int? sourceId,
    String? filePath,
    String? fileName,
    String? relativePath,
    String? extension,
    int? sizeBytes,
    DateTime? modifiedAt,
    int? durationMs,
    String? resolution,
    String? quality,
    int? season,
    int? episode,
    bool clearEpisode = false,
    MediaFileStatus? fileStatus,
    MatchStatus? matchStatus,
    double? matchConfidence,
    bool? isManualMatch,
    String? normalizedTitle,
    int? parsedYear,
  }) {
    return MediaFile(
      id: id ?? this.id,
      titleId: clearTitleId ? null : (titleId ?? this.titleId),
      sourceId: sourceId ?? this.sourceId,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      relativePath: relativePath ?? this.relativePath,
      extension: extension ?? this.extension,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      durationMs: durationMs ?? this.durationMs,
      resolution: resolution ?? this.resolution,
      quality: quality ?? this.quality,
      season: clearEpisode ? null : (season ?? this.season),
      episode: clearEpisode ? null : (episode ?? this.episode),
      fileStatus: fileStatus ?? this.fileStatus,
      matchStatus: matchStatus ?? this.matchStatus,
      matchConfidence: matchConfidence ?? this.matchConfidence,
      isManualMatch: isManualMatch ?? this.isManualMatch,
      normalizedTitle: normalizedTitle ?? this.normalizedTitle,
      parsedYear: parsedYear ?? this.parsedYear,
      createdAt: createdAt,
    );
  }

  String get displayName => fileName;

  String get sizeLabel {
    if (sizeBytes >= 1073741824) {
      return '${(sizeBytes / 1073741824).toStringAsFixed(1)} GB';
    }
    if (sizeBytes >= 1048576) {
      return '${(sizeBytes / 1048576).toStringAsFixed(0)} MB';
    }
    if (sizeBytes >= 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(0)} KB';
    }
    return '$sizeBytes B';
  }
}
