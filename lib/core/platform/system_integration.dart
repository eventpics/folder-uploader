import 'package:flutter/services.dart';

/// Autostart and keeping the computer awake. The native side is in macos/Runner/MainFlutterWindow.swift
/// and windows/runner/system_integration.cpp.
class SystemIntegration {
  const SystemIntegration();

  static const _channel = MethodChannel('eventpics/system');

  /// Prevents the computer from falling asleep on its own. The screen may still turn off.
  Future<void> setKeepAwake(bool value) => _call('setKeepAwake', value);

  /// Whether the app starts with the computer. Null means the system does not support it.
  Future<bool?> isAutostartEnabled() => _call('isAutostartEnabled');

  /// Returns the state afterwards, which can differ when the system refuses.
  Future<bool?> setAutostart(bool value) => _call('setAutostart', value);

  Future<bool?> _call(String method, [bool? value]) async {
    try {
      return await _channel.invokeMethod<bool>(method, value);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      // Tests run without the native side.
      return null;
    }
  }
}
