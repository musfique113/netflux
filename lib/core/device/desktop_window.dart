import 'dart:io';

import 'package:window_manager/window_manager.dart';

class DesktopWindow {
  DesktopWindow._();

  static bool get isDesktop =>
      Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  static Future<bool> isFullscreen() async {
    if (!isDesktop) {
      return false;
    }
    try {
      return await windowManager.isFullScreen();
    } catch (_) {
      return false;
    }
  }

  static Future<bool> toggleFullscreen() async {
    if (!isDesktop) {
      return false;
    }
    try {
      final bool current = await windowManager.isFullScreen();
      await windowManager.setFullScreen(!current);
      return !current;
    } catch (_) {
      return false;
    }
  }

  static Future<void> exitFullscreen() async {
    if (!isDesktop) {
      return;
    }
    try {
      await windowManager.setFullScreen(false);
    } catch (_) {
      return;
    }
  }
}
