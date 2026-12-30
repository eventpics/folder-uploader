import 'dart:convert';

import 'package:eventpics_folder_uploader/core/settings/app_settings.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  SettingsRepository({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const _legacySettingsKey = 'app_settings_v1';
  static const _apiKey = 'eventpics_api_key_v1';
  static const _watchFolderKey = 'watch_folder';
  static const _includeSubfoldersKey = 'include_subfolders';
  static const _includePhotosKey = 'include_photos';
  static const _includeVideosKey = 'include_videos';
  static const _linkIdKey = 'link_id';
  static const _eventTitleKey = 'event_title';
  static const _albumIdKey = 'album_id';
  static const _albumTitleKey = 'album_title';
  static const _languageCodeKey = 'language_code';
  static const _apiKeyBackupKey = 'api_key_backup';

  final FlutterSecureStorage _secureStorage;

  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_watchFolderKey, settings.watchFolder ?? '');
    await prefs.setBool(_includeSubfoldersKey, settings.includeSubfolders);
    await prefs.setBool(_includePhotosKey, settings.includePhotos);
    await prefs.setBool(_includeVideosKey, settings.includeVideos);
    await prefs.setString(_linkIdKey, settings.linkId ?? '');
    await prefs.setString(_eventTitleKey, settings.eventTitle ?? '');
    await prefs.setString(_albumIdKey, settings.albumId ?? '');
    await prefs.setString(_albumTitleKey, settings.albumTitle ?? '');
    await prefs.setString(_languageCodeKey, settings.languageCode ?? '');
    final apiKey = settings.apiKey ?? '';
    var storedSecurely = false;
    try {
      await _secureStorage.write(key: _apiKey, value: apiKey);
      storedSecurely = (await _secureStorage.read(key: _apiKey) ?? '') == apiKey;
    } on PlatformException {
      // An unsigned macOS build may not be allowed to use the keychain.
    }
    // The readable copy only exists where the system refuses secure storage.
    if (storedSecurely) {
      await prefs.remove(_apiKeyBackupKey);
    } else {
      await prefs.setString(_apiKeyBackupKey, apiKey);
    }
  }

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    await _migrateLegacySettingsIfNeeded(prefs);

    String? secureApiKey;
    try {
      secureApiKey = await _secureStorage.read(key: _apiKey);
    } on PlatformException {
      secureApiKey = null;
    }
    // Versions up to 1.0.1 always kept a readable copy next to the secure one.
    if (_stringOrNull(secureApiKey) != null) await prefs.remove(_apiKeyBackupKey);
    final apiKey = _stringOrNull(secureApiKey) ?? _stringOrNull(prefs.getString(_apiKeyBackupKey));

    return AppSettings(
      watchFolder: _stringOrNull(prefs.getString(_watchFolderKey)),
      includeSubfolders: prefs.getBool(_includeSubfoldersKey) ?? true,
      includePhotos: prefs.getBool(_includePhotosKey) ?? true,
      includeVideos: prefs.getBool(_includeVideosKey) ?? true,
      apiKey: apiKey,
      linkId: _stringOrNull(prefs.getString(_linkIdKey)),
      eventTitle: _stringOrNull(prefs.getString(_eventTitleKey)),
      albumId: _stringOrNull(prefs.getString(_albumIdKey)),
      albumTitle: _stringOrNull(prefs.getString(_albumTitleKey)),
      languageCode: _stringOrNull(prefs.getString(_languageCodeKey)),
    );
  }

  Future<void> _migrateLegacySettingsIfNeeded(SharedPreferences prefs) async {
    final alreadyMigrated = prefs.containsKey(_watchFolderKey);
    if (alreadyMigrated) {
      return;
    }

    String? legacyRaw;
    try {
      legacyRaw = await _secureStorage.read(key: _legacySettingsKey);
    } on PlatformException {
      legacyRaw = null;
    }
    if (legacyRaw == null) {
      return;
    }

    final data = jsonDecode(legacyRaw) as Map<String, dynamic>;
    await prefs.setString(_watchFolderKey, (data['watchFolder'] as String?) ?? '');
    await prefs.setBool(
      _includeSubfoldersKey,
      data['includeSubfolders'] as bool? ?? true,
    );
    await prefs.setBool(_includePhotosKey, data['includePhotos'] as bool? ?? true);
    await prefs.setBool(_includeVideosKey, data['includeVideos'] as bool? ?? true);
    await prefs.setString(_linkIdKey, (data['linkId'] as String?) ?? '');
    await prefs.setString(_albumIdKey, (data['albumId'] as String?) ?? '');
    await prefs.setString(
      _languageCodeKey,
      (data['languageCode'] as String?) ?? '',
    );

    try {
      await _secureStorage.delete(key: _legacySettingsKey);
    } on PlatformException {
      // Ignore cleanup failures on environments without keychain entitlement.
    }
  }

  String? _stringOrNull(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }
}
