import 'dart:io';

import 'package:flutter/services.dart';

/// Keeps the access to the chosen folder across app starts.
///
/// The macOS sandbox only grants access until the app quits. A security-scoped bookmark, stored on
/// the native side, brings it back. Other platforms need nothing.
class FolderAccess {
  const FolderAccess();

  static const _channel = MethodChannel('eventpics/folder_access');

  Future<void> remember(String path) => _call('remember', path);

  Future<void> restore(String path) => _call('restore', path);

  Future<void> _call(String method, String path) async {
    if (!Platform.isMacOS) {
      return;
    }
    try {
      await _channel.invokeMethod<bool>(method, path);
    } on PlatformException {
      // Without access, starting reports "no access" and offers to choose the folder again.
    } on MissingPluginException {
      // Widget tests run without the native side.
    }
  }
}
