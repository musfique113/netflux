import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/sync/data/datasources/sync_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final FirebaseOptions? options = SyncConfig.options;
  if (options != null) {
    await Firebase.initializeApp(options: options);
  }
  runApp(const ProviderScope(child: NetfluxApp()));
}
