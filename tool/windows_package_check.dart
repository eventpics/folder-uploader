import 'dart:convert';
import 'dart:io';

import 'package:eventpics_folder_uploader/core/platform/system_integration.dart';
import 'package:eventpics_folder_uploader/core/settings/app_settings.dart';
import 'package:eventpics_folder_uploader/core/settings/settings_repository.dart';
import 'package:flutter/widgets.dart';

/// Started by check_windows_package.ps1 in place of the app, because the autostart of a package only
/// works in an installed package. Writes what it finds to a file and closes.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const system = SystemIntegration();
  final settings = SettingsRepository();
  final found = <String, Object?>{};
  try {
    found['before'] = await system.isAutostartEnabled();
    found['on'] = await system.setAutostart(true);
    found['stillOn'] = await system.isAutostartEnabled();
    found['off'] = await system.setAutostart(false);
    await settings.save(const AppSettings(watchFolder: r'C:\Photos', apiKey: 'test-key'));
    final loaded = await settings.load();
    found['folder'] = loaded.watchFolder;
    found['key'] = loaded.apiKey;
  } catch (error) {
    found['error'] = '$error';
  }
  File(const String.fromEnvironment('RESULT')).writeAsStringSync(jsonEncode(found), flush: true);
  exit(0);
}
