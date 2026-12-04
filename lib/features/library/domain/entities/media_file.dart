class MediaFile {
  const MediaFile({
    this.id,
    required this.filePath,
    required this.fileName,
    this.titleId,
    this.sizeBytes = 0,
    this.quality,
    this.season,
    this.episode,
    required this.createdAt,
  });

  final int? id;
  final int? titleId;
  final String filePath;
  final String fileName;
  final int sizeBytes;
  final String? quality;
  final int? season;
  final int? episode;
  final DateTime createdAt;

  MediaFile copyWith({int? titleId}) {
    return MediaFile(
      id: id,
      titleId: titleId ?? this.titleId,
      filePath: filePath,
      fileName: fileName,
      sizeBytes: sizeBytes,
      quality: quality,
      season: season,
      episode: episode,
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
