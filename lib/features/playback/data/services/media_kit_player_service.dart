import 'dart:async';
import 'dart:io';

import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path/path.dart' as p;

import '../../../library/domain/entities/media_file.dart';
import '../../domain/entities/playback_state.dart';
import '../../domain/entities/track_info.dart';
import '../../domain/services/player_service.dart';
import 'playback_preferences_store.dart';

class MediaKitPlayerService implements PlayerService {
  MediaKitPlayerService(this._prefsStore) {
    _player = Player();
    _videoController = VideoController(_player);
    _wireStreams();
  }

  static const List<String> _subtitleExtensions = <String>[
    '.srt',
    '.vtt',
    '.ass',
    '.ssa',
    '.sub',
  ];

  final PlaybackPreferencesStore _prefsStore;
  late final Player _player;
  late final VideoController _videoController;
  final StreamController<PlaybackState> _stateController =
      StreamController<PlaybackState>.broadcast();
  final List<StreamSubscription<dynamic>> _subscriptions =
      <StreamSubscription<dynamic>>[];
  PlaybackState _current = PlaybackState.initial;
  PlaybackPreferences _preferences = const PlaybackPreferences();
  MediaFile? _currentFile;
  Duration? _pendingSeek;
  String? _externalSubtitlePath;
  bool _trackPrefsApplied = false;
  bool _prefsLoaded = false;
  double _preMuteVolume = 1.0;

  @override
  VideoController get videoController => _videoController;

  @override
  Stream<PlaybackState> get stateStream => _stateController.stream;

  @override
  PlaybackState get currentState => _current;

  @override
  MediaFile? get currentFile => _currentFile;

  void _emit() {
    if (!_stateController.isClosed) {
      _stateController.add(_current);
    }
  }

  void _update({
    Duration? position,
    Duration? duration,
    Duration? buffered,
    bool? playing,
    bool? buffering,
    double? rate,
    List<TrackInfo>? audioTracks,
    List<TrackInfo>? subtitleTracks,
    String? selectedAudioId,
    String? selectedSubtitleId,
    SubtitleStyle? subtitleStyle,
    VideoFit? fit,
    bool? completed,
    double? volume,
  }) {
    _current = _current.copyWith(
      position: position,
      duration: duration,
      buffered: buffered,
      playing: playing,
      buffering: buffering,
      rate: rate,
      audioTracks: audioTracks,
      subtitleTracks: subtitleTracks,
      selectedAudioId: selectedAudioId,
      selectedSubtitleId: selectedSubtitleId,
      subtitleStyle: subtitleStyle,
      fit: fit,
      completed: completed,
      volume: volume,
    );
    _emit();
  }

  void _wireStreams() {
    _subscriptions.add(
      _player.stream.position.listen((Duration value) {
        _update(position: value);
      }),
    );
    _subscriptions.add(
      _player.stream.duration.listen((Duration value) {
        _update(duration: value);
        if (_pendingSeek != null && value > Duration.zero) {
          final Duration target = _pendingSeek!;
          _pendingSeek = null;
          unawaited(_player.seek(target));
        }
      }),
    );
    _subscriptions.add(
      _player.stream.buffer.listen((Duration value) {
        _update(buffered: value);
      }),
    );
    _subscriptions.add(
      _player.stream.playing.listen((bool value) {
        _update(playing: value);
      }),
    );
    _subscriptions.add(
      _player.stream.buffering.listen((bool value) {
        _update(buffering: value);
      }),
    );
    _subscriptions.add(
      _player.stream.rate.listen((double value) {
        _update(rate: value);
      }),
    );
    _subscriptions.add(
      _player.stream.volume.listen((double value) {
        _update(volume: (value / 100).clamp(0, 1.5).toDouble());
      }),
    );
    _subscriptions.add(
      _player.stream.completed.listen((bool value) {
        _update(completed: value);
      }),
    );
    _subscriptions.add(
      _player.stream.tracks.listen((Tracks tracks) {
        final List<TrackInfo> audio = tracks.audio
            .where((AudioTrack track) => track.id != 'auto' && track.id != 'no')
            .map(
              (AudioTrack track) => TrackInfo(
                id: track.id,
                kind: TrackKind.audio,
                title: track.title,
                language: track.language,
              ),
            )
            .toList();
        final List<TrackInfo> subtitles = tracks.subtitle
            .where(
              (SubtitleTrack track) => track.id != 'auto' && track.id != 'no',
            )
            .map(
              (SubtitleTrack track) => TrackInfo(
                id: track.id,
                kind: TrackKind.subtitle,
                title: track.title,
                language: track.language,
              ),
            )
            .toList();
        if (_externalSubtitlePath != null) {
          subtitles.add(
            TrackInfo(
              id: 'external:$_externalSubtitlePath',
              kind: TrackKind.subtitle,
              title: p.basename(_externalSubtitlePath!),
              isExternal: true,
            ),
          );
        }
        _update(audioTracks: audio, subtitleTracks: subtitles);
        if (!_trackPrefsApplied) {
          _trackPrefsApplied = true;
          unawaited(_applyTrackPreferences(audio, subtitles));
        }
      }),
    );
    _subscriptions.add(
      _player.stream.track.listen((Track track) {
        _update(
          selectedAudioId: track.audio.id,
          selectedSubtitleId: track.subtitle.id,
        );
      }),
    );
  }

  Future<void> _applyTrackPreferences(
    List<TrackInfo> audio,
    List<TrackInfo> subtitles,
  ) async {
    final PlaybackPreferences prefs = _preferences;
    if (prefs.audioLanguage != null) {
      final String wanted = prefs.audioLanguage!.toLowerCase();
      for (final TrackInfo track in audio) {
        if (track.language?.toLowerCase() == wanted) {
          await setAudioTrack(track.id);
          break;
        }
      }
    }
    final String? subtitlePref = prefs.subtitleLanguage;
    if (subtitlePref == 'off') {
      await setSubtitleTrack('off');
    } else if (subtitlePref == 'external' && _externalSubtitlePath != null) {
      await setSubtitleTrack('external:$_externalSubtitlePath');
    } else if (subtitlePref != null) {
      final String wanted = subtitlePref.toLowerCase();
      for (final TrackInfo track in subtitles) {
        if (track.language?.toLowerCase() == wanted) {
          await setSubtitleTrack(track.id);
          break;
        }
      }
    }
  }

  String? _findSidecar(String filePath) {
    if (filePath.startsWith('content://') || filePath.startsWith('file://')) {
      return null;
    }
    final String dir = p.dirname(filePath);
    final String base = p.basenameWithoutExtension(filePath);
    for (final String extension in _subtitleExtensions) {
      final String candidate = p.join(dir, '$base$extension');
      if (File(candidate).existsSync()) {
        return candidate;
      }
    }
    return null;
  }

  Future<void> _savePreferences() async {
    await _prefsStore.save(_preferences);
  }

  @override
  Future<void> open(MediaFile file, {Duration startAt = Duration.zero}) async {
    if (!_prefsLoaded) {
      _preferences = await _prefsStore.load();
      _prefsLoaded = true;
    }
    final bool isUri =
        file.filePath.startsWith('content://') ||
        file.filePath.startsWith('file://');
    if (!isUri && !await File(file.filePath).exists()) {
      throw FileSystemException(
        'File not found or permission was revoked',
        file.filePath,
      );
    }
    _currentFile = file;
    _pendingSeek = startAt > Duration.zero ? startAt : null;
    _trackPrefsApplied = false;
    _externalSubtitlePath = _findSidecar(file.filePath);
    _current = PlaybackState.initial.copyWith(
      rate: _preferences.rate,
      subtitleStyle: _preferences.subtitleStyle,
      fit: _preferences.fit,
      volume: _preferences.volume,
    );
    _emit();
    final String mediaUri = isUri
        ? file.filePath
        : Uri.file(file.filePath).toString();
    await _player.open(Media(mediaUri));
    await _player.setRate(_preferences.rate);
    await _player.setVolume(_preferences.volume * 100);
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> togglePlay() => _player.playOrPause();

  @override
  Future<void> seek(Duration position) async {
    final Duration target = position < Duration.zero ? Duration.zero : position;
    await _player.seek(target);
  }

  @override
  Future<void> seekBy(Duration offset) async {
    await seek(_current.position + offset);
  }

  @override
  Future<void> setRate(double rate) async {
    final double clamped = rate.clamp(0.25, 3.0).toDouble();
    _preferences = _preferences.copyWith(rate: clamped);
    await _player.setRate(clamped);
    _update(rate: clamped);
    await _savePreferences();
  }

  @override
  Future<void> setVolume(double volume) async {
    final double clamped = volume.clamp(0, 1.5).toDouble();
    _preferences = _preferences.copyWith(volume: clamped);
    await _player.setVolume(clamped * 100);
    _update(volume: clamped);
    await _savePreferences();
  }

  @override
  Future<void> adjustVolumeBy(double delta) async {
    await setVolume(_current.volume + delta);
  }

  @override
  Future<void> toggleMute() async {
    if (_current.volume > 0) {
      _preMuteVolume = _current.volume;
      await setVolume(0);
    } else {
      await setVolume(_preMuteVolume);
    }
  }

  @override
  Future<void> setAudioTrack(String trackId) async {
    await _player.setAudioTrack(AudioTrack(trackId, null, null));
    final TrackInfo? selected = _current.audioTracks
        .where((TrackInfo track) => track.id == trackId)
        .firstOrNull;
    if (selected?.language != null) {
      _preferences = _preferences.copyWith(audioLanguage: selected!.language);
      await _savePreferences();
    }
    _update(selectedAudioId: trackId);
  }

  @override
  Future<void> setSubtitleTrack(String trackId) async {
    if (trackId == 'off') {
      await _player.setSubtitleTrack(SubtitleTrack.no());
      _preferences = _preferences.copyWith(subtitleLanguage: 'off');
      await _savePreferences();
      _update(selectedSubtitleId: 'no');
      return;
    }
    if (trackId.startsWith('external:')) {
      final String path = trackId.substring('external:'.length);
      await _player.setSubtitleTrack(
        SubtitleTrack.uri(Uri.file(path).toString(), title: p.basename(path)),
      );
      _preferences = _preferences.copyWith(subtitleLanguage: 'external');
      await _savePreferences();
      _update(selectedSubtitleId: trackId);
      return;
    }
    await _player.setSubtitleTrack(SubtitleTrack(trackId, null, null));
    final TrackInfo? selected = _current.subtitleTracks
        .where((TrackInfo track) => track.id == trackId)
        .firstOrNull;
    if (selected?.language != null) {
      _preferences = _preferences.copyWith(
        subtitleLanguage: selected!.language,
      );
      await _savePreferences();
    }
    _update(selectedSubtitleId: trackId);
  }

  @override
  Future<void> setSubtitleStyle(SubtitleStyle style) async {
    _preferences = _preferences.copyWith(subtitleStyle: style);
    _update(subtitleStyle: style);
    await _savePreferences();
  }

  Future<void> _setMpvProperty(String name, String value) async {
    try {
      final PlatformPlayer? platform = _player.platform;
      if (platform is NativePlayer) {
        await platform.setProperty(name, value);
      }
    } catch (_) {}
  }

  @override
  Future<void> setFit(VideoFit fit) async {
    _preferences = _preferences.copyWith(fit: fit);
    _update(fit: fit);
    await _savePreferences();
  }

  @override
  Future<void> setAudioDelay(int delayMs) async {
    final int clamped = delayMs.clamp(-5000, 5000);
    await _setMpvProperty('audio-delay', (clamped / 1000.0).toStringAsFixed(3));
    _current = _current.copyWith(audioDelayMs: clamped);
    _emit();
  }

  @override
  Future<void> setSubtitleDelay(int delayMs) async {
    final int clamped = delayMs.clamp(-10000, 10000);
    await _setMpvProperty('sub-delay', (clamped / 1000.0).toStringAsFixed(3));
    _current = _current.copyWith(subtitleDelayMs: clamped);
    _emit();
  }

  @override
  Future<void> setLoopOne(bool loop) async {
    await _player.setPlaylistMode(
      loop ? PlaylistMode.single : PlaylistMode.none,
    );
    _current = _current.copyWith(loopOne: loop);
    _emit();
  }

  @override
  Future<void> setEqualizerPreset(EqualizerPreset preset) async {
    await _setMpvProperty('af', preset.mpvFilter);
    _current = _current.copyWith(equalizerPreset: preset);
    _emit();
  }

  @override
  Future<void> loadExternalSubtitle(String path) async {
    _externalSubtitlePath = path;
    final String trackId = 'external:$path';
    final List<TrackInfo> updated =
        List<TrackInfo>.from(
          _current.subtitleTracks.where((TrackInfo t) => !t.isExternal),
        )..add(
          TrackInfo(
            id: trackId,
            kind: TrackKind.subtitle,
            title: p.basename(path),
            isExternal: true,
          ),
        );
    _update(subtitleTracks: updated);
    await setSubtitleTrack(trackId);
  }

  @override
  Future<void> stop() async {
    _pendingSeek = null;
    _currentFile = null;
    _externalSubtitlePath = null;
    await _setMpvProperty('audio-delay', '0');
    await _setMpvProperty('sub-delay', '0');
    await _setMpvProperty('af', '');
    await _player.setPlaylistMode(PlaylistMode.none);
    await _player.stop();
    _current = PlaybackState.initial.copyWith(
      rate: _preferences.rate,
      subtitleStyle: _preferences.subtitleStyle,
      fit: _preferences.fit,
      volume: _preferences.volume,
    );
    _emit();
  }

  @override
  Future<void> dispose() async {
    for (final StreamSubscription<dynamic> subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _stateController.close();
    await _player.dispose();
  }
}
