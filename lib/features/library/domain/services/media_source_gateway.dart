import '../entities/media_source.dart';

class DiscoveredVideoFile {
  const DiscoveredVideoFile({
    required this.uri,
    required this.fileName,
    required this.relativePath,
    required this.sizeBytes,
    this.modifiedAt,
  });

  final String uri;
  final String fileName;
  final String relativePath;
  final int sizeBytes;
  final DateTime? modifiedAt;
}

class SourceAccessResult {
  const SourceAccessResult({
    required this.status,
    this.resolvedPath,
    this.refreshedBookmark,
    this.error,
  });

  final MediaSourceStatus status;
  final String? resolvedPath;
  final String? refreshedBookmark;
  final String? error;
}

abstract class MediaSourceGateway {
  Future<MediaSource?> pickFolder();

  Future<SourceAccessResult> ensureAccess(MediaSource source);

  Future<MediaSource?> reauthorizeFolder(MediaSource source);

  Future<void> releaseAccess(MediaSource source);

  Stream<DiscoveredVideoFile> scanFiles(
    MediaSource source, {
    String? resolvedPath,
  });

  Future<bool> fileExists(String uriOrPath);
}
