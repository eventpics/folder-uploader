import 'dart:io';

import 'package:eventpics_folder_uploader/core/platform/system_integration.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Runs on GitHub against the real Windows. It needs admin rights for powercfg and changes the
/// autostart of the current user: flutter test integration_test -d windows
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const system = SystemIntegration();

  Future<String> run(String command, List<String> arguments) async =>
      (await Process.run(command, arguments)).stdout.toString();

  testWidgets('autostart is written to the registry and removed again', (_) async {
    Future<String> entry() => run('reg', [
      'query',
      r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run',
    ]);

    expect(await system.isAutostartEnabled(), isFalse);
    expect(await system.setAutostart(true), isTrue);
    expect(await entry(), contains('"${Platform.resolvedExecutable}"'));
    expect(await system.setAutostart(false), isFalse);
    expect(await entry(), isNot(contains('EventPics Folder Uploader')));
  }, skip: !Platform.isWindows);

  testWidgets('Windows is kept awake only while asked to', (_) async {
    Future<String> requests() => run('powercfg', ['/requests']);
    final name = Platform.resolvedExecutable.split(r'\').last;

    await system.setKeepAwake(true);
    expect(await requests(), contains(name));
    await system.setKeepAwake(false);
    expect(await requests(), isNot(contains(name)));
  }, skip: !Platform.isWindows);
}
