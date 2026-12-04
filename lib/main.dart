import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import 'app.dart';
import 'features/sync/data/datasources/sync_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
    try {
      await windowManager.ensureInitialized();
    } catch (_) {
      // Desktop window controls are best-effort; the app runs windowed.
    }
  }
  final FirebaseOptions? options = SyncConfig.options;
  if (options != null) {
    await Firebase.initializeApp(options: options);
  }
  runApp(const ProviderScope(child: NetfluxApp()));
}
