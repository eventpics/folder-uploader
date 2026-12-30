import 'dart:io';

import 'package:eventpics_folder_uploader/app/app_controller.dart';
import 'package:eventpics_folder_uploader/core/platform/system_integration.dart';
import 'package:eventpics_folder_uploader/core/settings/app_settings.dart';
import 'package:eventpics_folder_uploader/features/settings/autostart_tile.dart';
import 'package:eventpics_folder_uploader/features/settings/language_settings_page.dart';
import 'package:eventpics_folder_uploader/features/settings/settings_page.dart';
import 'package:eventpics_folder_uploader/features/setup/setup_screen.dart';
import 'package:eventpics_folder_uploader/features/status/status_screen.dart';
import 'package:eventpics_folder_uploader/l10n/app_localizations.dart';
import 'package:eventpics_folder_uploader/l10n/language_names.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class ReadyController extends AppController {
  @override
  AppSettings get settings => AppSettings(
    watchFolder: '/Users/somebody/Pictures/A rather long folder name for the photo booth of the wedding',
    linkId: 'A',
    eventTitle: 'A wedding with a rather long title that does not fit into one line of a small window',
    albumId: 'B',
    albumTitle: 'Photo booth',
  );
  @override
  bool get isSetupComplete => true;
  @override
  bool get isWaitingForStorage => true;
  @override
  bool get hasFailedUploads => true;
  @override
  String? get lastError => errEventMissing;
  @override
  int? get freeBytes => 123 * 1024 * 1024;
}

class WithAutostart extends SystemIntegration {
  const WithAutostart();
  @override
  Future<bool?> isAutostartEnabled() async => true;
}

void main() {
  // SHOTS=<folder> flutter test test/languages_test.dart writes pictures of all pages.
  final shots = Platform.environment['SHOTS'];

  Widget app(Widget page, {Locale? locale}) => MaterialApp(
    locale: locale,
    debugShowCheckedModeBanner: false,
    theme: ThemeData(fontFamily: shots == null ? null : 'Roboto'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: page,
  );

  testWidgets('every language fits into the window', (tester) async {
    if (shots != null) {
      final fonts = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
      for (final (family, file) in [
        ('Roboto', 'Roboto-Regular.ttf'),
        ('MaterialIcons', 'MaterialIcons-Regular.otf'),
      ]) {
        final bytes = File('$fonts/$file').readAsBytesSync();
        await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
      }
    }
    expect(
      languageNames.keys.toSet(),
      AppLocalizations.supportedLocales.map((locale) => locale.languageCode).toSet(),
    );
    final controller = ReadyController();
    void ignore(Locale? _) {}
    final pages = {
      'status': Scaffold(
        body: SingleChildScrollView(
          child: StatusScreen(controller: controller, onLocaleChanged: ignore),
        ),
      ),
      'setup': Scaffold(body: SetupScreen(controller: controller, onLocaleChanged: ignore)),
      'settings': SettingsPage(controller: controller, onLocaleChanged: ignore),
      'language': LanguageSettingsPage(controller: controller, onLocaleChanged: ignore),
      'autostart': const Scaffold(body: AutostartTile(system: WithAutostart())),
    };
    for (final code in languageNames.keys) {
      for (final MapEntry(key: name, value: page) in pages.entries) {
        await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app(page, locale: Locale(code))));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull, reason: '$code $name');
        if (shots != null) {
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('$shots/${name}_$code.png'));
        }
      }
    }
  });

  testWidgets('an unsupported system language falls back to English', (tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale('nl')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      app(LanguageSettingsPage(controller: ReadyController(), onLocaleChanged: (_) {})),
    );
    expect(find.text('Language'), findsOneWidget);
    final english = tester.widget<RadioListTile<String>>(find.byType(RadioListTile<String>).first);
    expect(english.groupValue, 'en');
  });
}
