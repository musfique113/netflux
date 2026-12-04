import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../library/domain/entities/media_file.dart';

/// Lightweight paused, muted, low-res `media_kit` preview decoder used to
/// display real video frame thumbnails while scrubbing the timeline.
class ScrubThumbnailController {
  final ValueNotifier<VideoController?> controllerNotifier =
      ValueNotifier<VideoController?>(null);

  Player? _player;
  VideoController? _videoController;
  String? _openedPath;
  bool _opening = false;
  bool _disposed = false;
  DateTime? _lastSeekAt;
  Duration? _queuedSeek;
  Timer? _debounce;

  VideoController? get videoController => _videoController;

  bool get isReady => _videoController != null && _openedPath != null;

  /// Requests a thumbnail frame at [position] for [file], throttled so dragging
  /// stays smooth without flooding keyframe seeks.
  Future<void> requestFrame(MediaFile file, Duration position) async {
    if (_disposed) return;
    _queuedSeek = position;
    if (_openedPath != file.filePath && !_opening) {
      await _openFile(file);
    }
    if (_disposed || _player == null || _openedPath != file.filePath) return;

    final DateTime now = DateTime.now();
    if (_lastSeekAt != null &&
        now.difference(_lastSeekAt!) < const Duration(milliseconds: 120)) {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 120), () {
        final Duration? latest = _queuedSeek;
        if (latest != null && !_disposed) {
          unawaited(_seekNow(latest));
        }
      });
      return;
    }
    await _seekNow(position);
  }

  Future<void> _openFile(MediaFile file) async {
    if (_opening || _disposed) return;
    _opening = true;
    try {
      final bool isUri =
          file.filePath.startsWith('content://') ||
          file.filePath.startsWith('file://');
      if (!isUri && !await File(file.filePath).exists()) {
        return;
      }

      if (_player == null) {
        final Player player = Player();
        final VideoController controller = VideoController(
          player,
          configuration: const VideoControllerConfiguration(
            hwdec: 'no',
            width: 240,
            height: 135,
            enableHardwareAcceleration: false,
          ),
        );
        _player = player;
        _videoController = controller;
        await player.setVolume(0);
        await player.setAudioTrack(AudioTrack.no());
        await player.setSubtitleTrack(SubtitleTrack.no());
        final PlatformPlayer? platform = player.platform;
        if (platform is NativePlayer) {
          await platform.setProperty('hr-seek', 'no');
          await platform.setProperty('vd-lavc-fast', 'yes');
        }
      }

      if (_disposed) return;
      final String uri = isUri
          ? file.filePath
          : Uri.file(file.filePath).toString();
      _openedPath = file.filePath;
      controllerNotifier.value = _videoController;
      await _player!.open(Media(uri), play: false);
      await _player!.pause();
      if (_queuedSeek != null && !_disposed) {
        await _seekNow(_queuedSeek!);
      }
    } catch (_) {
      // Graceful fallback to timestamp-only seek card if decoder init fails.
    } finally {
      _opening = false;
    }
  }

  Future<void> _seekNow(Duration target) async {
    if (_disposed || _player == null) return;
    _lastSeekAt = DateTime.now();
    try {
      final Duration clamped = target < Duration.zero ? Duration.zero : target;
      await _player!.seek(clamped);
    } catch (_) {}
  }

  Future<void> reset() async {
    _debounce?.cancel();
    _queuedSeek = null;
    _openedPath = null;
    controllerNotifier.value = null;
    try {
      await _player?.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    _disposed = true;
    _debounce?.cancel();
    _queuedSeek = null;
    final Player? player = _player;
    _player = null;
    _videoController = null;
    _openedPath = null;
    controllerNotifier.dispose();
    if (player != null) {
      try {
        await player.dispose();
      } catch (_) {}
    }
  }
}
