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

/// Writes the app screens for the product video, on a Mac: the setup filled in step by step, and
/// the start page while photos arrive one after the other.
/// SHOTS=<folder> flutter test --update-goldens tool/video_screens_test.dart
const _gb = 1024 * 1024 * 1024;

/// The couples of the QR cards that the video shows in each language.
const _users = {'en': 'emma', 'de': 'anna', 'es': 'lucia', 'fr': 'chloe', 'it': 'giulia', 'pt': 'ines'};

/// Event, album, folder.
const _texts = {
  'en': ("Emma & Liam's Wedding", 'Photo booth', 'Photo Booth'),
  'de': ('Hochzeit Anna & Leo', 'Fotobox', 'Fotobox'),
  'es': ('Boda de Lucía y Pablo', 'Fotomatón', 'Fotomatón'),
  'fr': ('Mariage de Chloé et Hugo', 'Photobooth', 'Photobooth'),
  'it': ('Matrimonio di Giulia e Marco', 'Photobooth', 'Photobooth'),
  'pt': ('Casamento da Inês e do Tiago', 'Cabine de fotos', 'Cabine de fotos'),
};

const _files = 5;

class _Api extends EventpicsApiClient {
  _Api(this.language, this.step);
  final String language;
  final int step;

  @override
  Future<List<EventpicsEvent>> fetchEventsAndAlbums({required String apiKey}) async => [
    if (step >= 3)
      EventpicsEvent(
        title: _texts[language]!.$1,
        linkId: 'A',
        albums: [EventpicsAlbum(id: 'box', title: _texts[language]!.$2)],
        freeBytes: 21 * _gb,
      ),
  ];
}

class _Controller extends AppController {
  /// [step] is how much of the setup is done (0 to 3), [progress] counts half files: 3 means that
  /// the first file is done and the second one is uploading. Below zero the app is paused.
  _Controller(this.language, {this.step = 3, this.progress = -1})
    : super(apiClient: _Api(language, step));
  final String language;
  final int step;
  final int progress;

  @override
  Future<void> initialize() async {}
  @override
  Future<void> resumeWatching() async {}
  @override
  bool get initialized => true;
  @override
  bool get isSetupComplete => true;
  @override
  bool get isWatching => progress >= 0;
  @override
  int? get freeBytes => 21 * _gb;
  @override
  AppSettings get settings => AppSettings(
    watchFolder: step >= 1 ? '/Users/${_users[language]}/Pictures/${_texts[language]!.$3}' : null,
    apiKey: step >= 2 ? 'example-key-example-7f3a' : null,
    linkId: step >= 3 ? 'A' : null,
    eventTitle: _texts[language]!.$1,
    albumId: step >= 3 ? 'box' : null,
    albumTitle: _texts[language]!.$2,
    languageCode: language,
  );
  @override
  UploadCounters get counters => UploadCounters(
    queued: 0,
    uploading: progress > 0 && progress.isOdd ? 1 : 0,
    done: progress < 0 ? 0 : progress ~/ 2,
    failed: 0,
  );
  @override
  List<UploadQueueItem> get recentItems => [
    for (var i = (progress + 1) ~/ 2; i > 0; i--)
      UploadQueueItem(
        fingerprint: '$i',
        linkId: 'A',
        albumId: 'box',
        path: '',
        filename: 'booth_000$i.${i == _files ? 'mp4' : 'jpg'}',
        size: 0,
        modifiedMs: 0,
        status: i * 2 > progress ? UploadStatus.uploading : UploadStatus.done,
        attempts: 0,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026, 6, 20, 20, 41 + i),
      ),
  ];
}

class _Window extends StatelessWidget {
  const _Window({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFECECEC),
        child: Column(
          children: [
            SizedBox(
              height: 28,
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
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

void main() {
  final shots = Platform.environment['SHOTS'];

  testWidgets('video screens', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    debugDisableShadows = false;
    WidgetsApp.debugAllowBannerOverride = false;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('eventpics/system'),
      (_) async => true,
    );
    for (final (family, file) in [
      ('.AppleSystemUIFont', '/System/Library/Fonts/SFNS.ttf'),
      (
        'MaterialIcons',
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ),
    ]) {
      final bytes = File(file).readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }

    Future<void> shoot(String name) async {
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(_Window),
        matchesGoldenFile(File('$shots/$name.png').absolute.uri),
      );
    }

    Future<void> open(_Controller controller, String name) async {
      await tester.pumpWidget(
        _Window(key: ValueKey(name), child: EventpicsApp(controller: controller)),
      );
      await tester.pumpAndSettle();
    }

    for (final language in _texts.keys) {
      tester.view.physicalSize = const Size(1240, 1560);
      for (var step = 0; step <= 3; step++) {
        await open(_Controller(language, step: step), '$language$step');
        await tester.tap(find.byIcon(Icons.menu));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.settings));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.tune));
        await shoot('$language/setup$step');
      }
      tester.view.physicalSize = const Size(1400, 1500);
      for (var progress = -1; progress <= _files * 2; progress++) {
        await open(_Controller(language, progress: progress), '$language status $progress');
        await shoot('$language/status${progress + 1}');
      }
    }
    debugDefaultTargetPlatformOverride = null;
    debugDisableShadows = true;
  }, skip: shots == null);
}
