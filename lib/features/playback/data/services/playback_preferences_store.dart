import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/track_info.dart';

class PlaybackPreferencesStore {
  static const String _key = 'playback_prefs_v1';

  Future<PlaybackPreferences> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_key);
    if (raw == null) {
      return const PlaybackPreferences();
    }
    try {
      final Map<String, dynamic> json =
          jsonDecode(raw) as Map<String, dynamic>;
      return PlaybackPreferences.fromJson(json);
    } catch (_) {
      return const PlaybackPreferences();
    }
  }

  Future<void> save(PlaybackPreferences preferences) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(preferences.toJson()));
  }
}
