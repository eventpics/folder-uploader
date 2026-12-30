import 'package:eventpics_folder_uploader/core/settings/app_settings.dart';
import 'package:eventpics_folder_uploader/core/settings/settings_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<String?> readableCopy() async => (await SharedPreferences.getInstance()).getString('api_key_backup');

  test('the API key is not kept in readable form when secure storage works', () async {
    SharedPreferences.setMockInitialValues({'api_key_backup': 'old'});
    FlutterSecureStorage.setMockInitialValues({'eventpics_api_key_v1': 'old'});
    final repository = SettingsRepository();

    expect((await repository.load()).apiKey, 'old');
    expect(await readableCopy(), isNull);

    await repository.save(const AppSettings(apiKey: 'new'));
    expect(await readableCopy(), isNull);
    expect((await repository.load()).apiKey, 'new');
  });
}
