import 'package:firebase_core/firebase_core.dart';

class SyncConfig {
  static const bool enabled =
      bool.fromEnvironment('NETFLUX_SYNC_ENABLED', defaultValue: false);

  static const String apiKey =
      String.fromEnvironment('FIREBASE_API_KEY');

  static const String appId = String.fromEnvironment('FIREBASE_APP_ID');

  static const String messagingSenderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');

  static const String projectId =
      String.fromEnvironment('FIREBASE_PROJECT_ID');

  static bool get isConfigured =>
      enabled &&
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      messagingSenderId.isNotEmpty &&
      projectId.isNotEmpty;

  static FirebaseOptions? get options {
    if (!isConfigured) {
      return null;
    }
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
    );
  }
}
