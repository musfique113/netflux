import 'package:shared_preferences/shared_preferences.dart';

class SyncMetadataStore {
  static const String _lastSyncKey = 'sync_last_sync_at_ms';
  static const String _prefsUpdatedKey = 'sync_prefs_updated_at_ms';

  Future<DateTime?> lastSyncAt() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? millis = prefs.getInt(_lastSyncKey);
    if (millis == null) {
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> setLastSyncAt(DateTime value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastSyncKey, value.millisecondsSinceEpoch);
  }

  Future<DateTime?> preferencesUpdatedAt() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? millis = prefs.getInt(_prefsUpdatedKey);
    if (millis == null) {
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> setPreferencesUpdatedAt(DateTime value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefsUpdatedKey, value.millisecondsSinceEpoch);
  }
}
