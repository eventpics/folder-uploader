import 'dart:io';

import 'package:eventpics_folder_uploader/app/app.dart';
import 'package:eventpics_folder_uploader/app/app_controller.dart';
import 'package:eventpics_folder_uploader/core/queue/upload_queue_repository.dart';
import 'package:eventpics_folder_uploader/core/settings/app_settings.dart';
import 'package:eventpics_folder_uploader/core/uploader/eventpics_api_client.dart';
import 'package:eventpics_folder_uploader/core/uploader/eventpics_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Writes the pictures for the Mac App Store (2560 x 1600) in all languages. It shows the real app
/// with an example event, on a Mac because of the system font:
/// SHOTS=<folder> flutter test --update-goldens tool/store_screenshots_test.dart
const _gb = 1024 * 1024 * 1024;

/// Event, second event, album, folder.
const _texts = {
  'en': ("Emma & Liam's Wedding", 'Summer Party', 'Photo booth', 'Photo Booth'),
  'de': ('Hochzeit Emma & Liam', 'Sommerfest', 'Fotobox', 'Fotobox'),
  'es': ('Boda de Emma y Liam', 'Fiesta de verano', 'Fotomatón', 'Fotomatón'),
  'fr': ('Mariage d’Emma et Liam', 'Fête d’été', 'Photobooth', 'Photobooth'),
  'it': ('Matrimonio di Emma e Liam', 'Festa d’estate', 'Photobooth', 'Photobooth'),
  'pt': ('Casamento da Emma e do Liam', 'Festa de verão', 'Cabine de fotos', 'Cabine de fotos'),
};

class _ExampleApi extends EventpicsApiClient {
  _ExampleApi(this.language);
  final String language;

  @override
  Future<List<EventpicsEvent>> fetchEventsAndAlbums({required String apiKey}) async {
    final (event, second, album, _) = _texts[language]!;
    return [
      EventpicsEvent(
        title: event,
        linkId: 'A',
        albums: [EventpicsAlbum(id: 'box', title: album)],
        freeBytes: 21 * _gb,
      ),
      EventpicsEvent(title: second, linkId: 'B', albums: [], freeBytes: 21 * _gb),
    ];
  }
}

class _ExampleController extends AppController {
  _ExampleController(this.language) : super(apiClient: _ExampleApi(language));
  final String language;

  @override
  Future<void> initialize() async {}
  @override
  Future<void> resumeWatching() async {}
  @override
  bool get initialized => true;
  @override
  bool get isSetupComplete => true;
  @override
  bool get isWatching => true;
  @override
  int? get freeBytes => 21 * _gb;
  @override
  AppSettings get settings => AppSettings(
    watchFolder: '/Users/emma/Pictures/${_texts[language]!.$4}',
    apiKey: 'example-key-example-7f3a',
    linkId: 'A',
    eventTitle: _texts[language]!.$1,
    albumId: 'box',
    albumTitle: _texts[language]!.$3,
    languageCode: language,
  );
  @override
  UploadCounters get counters =>
      const UploadCounters(queued: 1, uploading: 1, done: 127, failed: 0);
  @override
  List<UploadQueueItem> get recentItems => [
    for (var i = 0; i < 8; i++)
      UploadQueueItem(
        fingerprint: '$i',
        linkId: 'A',
        albumId: 'box',
        path: '',
        filename: i == 4 ? 'booth_0125.mp4' : 'booth_0${129 - i}.jpg',
        size: 0,
        modifiedMs: 0,
        status: switch (i) {
          0 => UploadStatus.queued,
          1 => UploadStatus.uploading,
          _ => UploadStatus.done,
        },
        attempts: 0,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026, 6, 20, 21, 42 - i),
      ),
  ];
}

class _Window extends StatelessWidget {
  const _Window({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const size = Size(1120, 736);
    const bar = 28.0;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFD9CC), Color(0xFFFF8A73)],
          ),
        ),
        child: Center(
          child: Container(
            width: size.width,
            height: size.height,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFFECECEC),
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(color: Color(0x55000000), blurRadius: 40, offset: Offset(0, 16)),
              ],
            ),
            child: Column(
              children: [
                SizedBox(
                  height: bar,
                  child: Row(
                    children: [
                      const SizedBox(width: 10),
                      for (final color in const [0xFFFF5F57, 0xFFFEBC2E, 0xFF28C840])
                        Container(
                          width: 12,
                          height: 12,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(color: Color(color), shape: BoxShape.circle),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(size: Size(size.width, size.height - bar)),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  final shots = Platform.environment['SHOTS'];

  testWidgets('store screenshots', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    debugDisableShadows = false;
    WidgetsApp.debugAllowBannerOverride = false;
    tester.view.physicalSize = const Size(2560, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('eventpics/system'),
      (_) async => true,
    );

    final icons =
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
    for (final (family, file) in [
      ('.AppleSystemUIFont', '/System/Library/Fonts/SFNS.ttf'),
      ('MaterialIcons', icons),
    ]) {
      final bytes = File(file).readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }

    Future<void> shoot(String name) async {
      await tester.pumpAndSettle();
      await expectLater(find.byType(_Window), matchesGoldenFile('$shots/$name.png'));
    }

    for (final language in _texts.keys) {
      await tester.pumpWidget(
        _Window(
          key: ValueKey(language),
          child: EventpicsApp(controller: _ExampleController(language)),
        ),
      );
      await shoot('${language}_1');
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
      await shoot('${language}_3');
      await tester.tap(find.byIcon(Icons.tune));
      await shoot('${language}_2');
    }
    debugDefaultTargetPlatformOverride = null;
    debugDisableShadows = true;
  }, skip: shots == null);
}
