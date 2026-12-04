import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../../domain/entities/media_source.dart';
import '../../domain/services/media_source_gateway.dart';
import '../../domain/utils/filename_parser.dart';

class PlatformMediaSourceGateway implements MediaSourceGateway {
  static const MethodChannel _channel = MethodChannel('netflux/media_source');

  @override
  Future<MediaSource?> pickFolder() async {
    final Uri? uri = await FilePicker.pickDirectory();
    if (uri == null) {
      return null;
    }
    return _persistUri(uri);
  }

  Future<MediaSource?> _persistUri(Uri uri) async {
    if (Platform.isAndroid) {
      final String uriString = uri.toString();
      try {
        await _channel.invokeMethod<bool>(
          'takePersistablePermission',
          <String, dynamic>{'uri': uriString},
        );
      } catch (_) {}
      final String displayName = _folderNameFromUri(uri);
      return MediaSource(
        name: displayName,
        rootUri: uriString,
        platformKind: MediaSourcePlatformKind.androidSaf,
        status: MediaSourceStatus.accessible,
        createdAt: DateTime.now(),
      );
    }

    final String path = uri.scheme == 'file'
        ? uri.toFilePath()
        : uri.toString();
    String? bookmark;
    MediaSourcePlatformKind kind = MediaSourcePlatformKind.filesystem;
    if (Platform.isMacOS || Platform.isIOS) {
      kind = Platform.isMacOS
          ? MediaSourcePlatformKind.macosBookmark
          : MediaSourcePlatformKind.iosBookmark;
      try {
        bookmark = await _channel.invokeMethod<String>(
          'createBookmark',
          <String, dynamic>{'path': path},
        );
      } catch (_) {
        bookmark = null;
      }
    }
    final String displayName = p.basename(path).isEmpty
        ? path
        : p.basename(path);
    return MediaSource(
      name: displayName,
      rootUri: path,
      platformKind: kind,
      bookmarkData: bookmark,
      status: MediaSourceStatus.accessible,
      createdAt: DateTime.now(),
    );
  }

  String _folderNameFromUri(Uri uri) {
    final List<String> segments = uri.pathSegments;
    if (segments.isEmpty) return 'Selected Folder';
    final String last = Uri.decodeComponent(segments.last);
    final int colon = last.lastIndexOf(':');
    final String clean = colon >= 0 ? last.substring(colon + 1) : last;
    final String base = p.basename(clean);
    return base.isEmpty ? 'Selected Folder' : base;
  }

  @override
  Future<SourceAccessResult> ensureAccess(MediaSource source) async {
    if (source.platformKind == MediaSourcePlatformKind.androidSaf) {
      try {
        final bool granted =
            await _channel.invokeMethod<bool>(
              'hasPersistedPermission',
              <String, dynamic>{'uri': source.rootUri},
            ) ??
            false;
        if (!granted) {
          return const SourceAccessResult(
            status: MediaSourceStatus.permissionDenied,
            error: 'Folder permission was revoked. Re-select folder to restore access.',
          );
        }
        return SourceAccessResult(
          status: MediaSourceStatus.accessible,
          resolvedPath: source.rootUri,
        );
      } on MissingPluginException {
        return const SourceAccessResult(
          status: MediaSourceStatus.permissionDenied,
          error: 'Android folder access channel is unavailable.',
        );
      } catch (e) {
        return SourceAccessResult(
          status: MediaSourceStatus.permissionDenied,
          error: 'Could not verify folder access: $e',
        );
      }
    }

    if ((Platform.isMacOS || Platform.isIOS) && source.bookmarkData != null) {
      try {
        final Map<Object?, Object?>? resolved = await _channel
            .invokeMapMethod<Object?, Object?>(
              'resolveBookmark',
              <String, dynamic>{'bookmark': source.bookmarkData},
            );
        if (resolved != null) {
          final bool granted = (resolved['granted'] as bool?) ?? false;
          final String? resolvedPath = resolved['path'] as String?;
          final String? refreshed = resolved['bookmark'] as String?;
          if (!granted || resolvedPath == null) {
            return const SourceAccessResult(
              status: MediaSourceStatus.permissionDenied,
              error: 'Security-scoped folder access expired. Please re-select the folder.',
            );
          }
          if (!await Directory(resolvedPath).exists()) {
            return SourceAccessResult(
              status: MediaSourceStatus.missing,
              resolvedPath: resolvedPath,
              error: 'Folder no longer exists at this location.',
            );
          }
          return SourceAccessResult(
            status: MediaSourceStatus.accessible,
            resolvedPath: resolvedPath,
            refreshedBookmark: refreshed,
          );
        }
      } on MissingPluginException {
        // Fall through to filesystem check when running in test environment.
      } catch (e) {
        return SourceAccessResult(
          status: MediaSourceStatus.permissionDenied,
          error: 'Could not access folder: $e',
        );
      }
    }

    try {
      final Directory dir = Directory(source.rootUri);
      if (!await dir.exists()) {
        return const SourceAccessResult(
          status: MediaSourceStatus.missing,
          error: 'Folder was moved or deleted.',
        );
      }
      await dir.list(followLinks: false).take(1).toList();
      return SourceAccessResult(
        status: MediaSourceStatus.accessible,
        resolvedPath: source.rootUri,
      );
    } on FileSystemException {
      return const SourceAccessResult(
        status: MediaSourceStatus.permissionDenied,
        error: 'Permission denied while reading folder.',
      );
    }
  }

  @override
  Future<MediaSource?> reauthorizeFolder(MediaSource source) async {
    final MediaSource? picked = await pickFolder();
    if (picked == null) return null;
    return picked.copyWith(id: source.id);
  }

  @override
  Future<void> releaseAccess(MediaSource source) async {
    if (source.platformKind == MediaSourcePlatformKind.androidSaf) {
      try {
        await _channel.invokeMethod<void>(
          'releasePersistablePermission',
          <String, dynamic>{'uri': source.rootUri},
        );
      } catch (_) {}
      return;
    }
    if (Platform.isMacOS || Platform.isIOS) {
      try {
        await _channel.invokeMethod<void>('stopAccessing', <String, dynamic>{
          'path': source.rootUri,
        });
      } catch (_) {}
    }
  }

  @override
  Stream<DiscoveredVideoFile> scanFiles(
    MediaSource source, {
    String? resolvedPath,
  }) async* {
    if (source.platformKind == MediaSourcePlatformKind.androidSaf) {
      final List<dynamic>? raw = await _channel.invokeListMethod<dynamic>(
        'listTreeFiles',
        <String, dynamic>{'uri': resolvedPath ?? source.rootUri},
      );
      if (raw == null) return;
      for (final dynamic item in raw) {
        final Map<Object?, Object?> map = item as Map<Object?, Object?>;
        final String name = map['name']?.toString() ?? '';
        final String uri = map['uri']?.toString() ?? '';
        if (name.isEmpty || uri.isEmpty || !isVideoFile(name)) continue;
        final int sizeBytes = (map['sizeBytes'] as num?)?.toInt() ?? 0;
        final int? modifiedMs = (map['modifiedMs'] as num?)?.toInt();
        final String relPath = map['relativePath']?.toString() ?? name;
        yield DiscoveredVideoFile(
          uri: uri,
          fileName: name,
          relativePath: relPath,
          sizeBytes: sizeBytes,
          modifiedAt: modifiedMs == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(modifiedMs),
        );
      }
      return;
    }

    final String root = resolvedPath ?? source.rootUri;
    final Directory rootDir = Directory(root);
    if (!await rootDir.exists()) return;
    await for (final FileSystemEntity entity in rootDir.list(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is! File || !isVideoFile(entity.path)) {
        continue;
      }
      int size = 0;
      DateTime? modifiedAt;
      try {
        final FileStat stat = await entity.stat();
        size = stat.size;
        modifiedAt = stat.modified;
      } catch (_) {
        size = 0;
      }
      final String relPath = p.relative(entity.path, from: root);
      yield DiscoveredVideoFile(
        uri: entity.path,
        fileName: p.basename(entity.path),
        relativePath: relPath,
        sizeBytes: size,
        modifiedAt: modifiedAt,
      );
    }
  }

  @override
  Future<bool> fileExists(String uriOrPath) async {
    if (uriOrPath.startsWith('content://')) {
      try {
        return await _channel.invokeMethod<bool>(
              'documentExists',
              <String, dynamic>{'uri': uriOrPath},
            ) ??
            false;
      } catch (_) {
        return false;
      }
    }
    return File(uriOrPath).exists();
  }
}
