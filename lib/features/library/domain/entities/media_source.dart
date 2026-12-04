enum MediaSourceStatus { accessible, permissionDenied, missing }

enum MediaSourcePlatformKind {
  filesystem,
  androidSaf,
  iosBookmark,
  macosBookmark,
}

class MediaSource {
  const MediaSource({
    this.id,
    required this.name,
    required this.rootUri,
    required this.platformKind,
    this.bookmarkData,
    this.status = MediaSourceStatus.accessible,
    this.lastScannedAt,
    this.lastError,
    this.fileCount = 0,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String rootUri;
  final MediaSourcePlatformKind platformKind;
  final String? bookmarkData;
  final MediaSourceStatus status;
  final DateTime? lastScannedAt;
  final String? lastError;
  final int fileCount;
  final DateTime createdAt;

  MediaSource copyWith({
    int? id,
    String? name,
    String? rootUri,
    MediaSourcePlatformKind? platformKind,
    String? bookmarkData,
    MediaSourceStatus? status,
    DateTime? lastScannedAt,
    String? lastError,
    bool clearError = false,
    int? fileCount,
  }) {
    return MediaSource(
      id: id ?? this.id,
      name: name ?? this.name,
      rootUri: rootUri ?? this.rootUri,
      platformKind: platformKind ?? this.platformKind,
      bookmarkData: bookmarkData ?? this.bookmarkData,
      status: status ?? this.status,
      lastScannedAt: lastScannedAt ?? this.lastScannedAt,
      lastError: clearError ? null : (lastError ?? this.lastError),
      fileCount: fileCount ?? this.fileCount,
      createdAt: createdAt,
    );
  }
}
