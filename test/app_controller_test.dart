import 'dart:io';

import 'package:dio/dio.dart';
import 'package:eventpics_folder_uploader/app/app_controller.dart';
import 'package:eventpics_folder_uploader/core/history/upload_history_store.dart';
import 'package:eventpics_folder_uploader/core/platform/folder_access.dart';
import 'package:eventpics_folder_uploader/core/platform/system_integration.dart';
import 'package:eventpics_folder_uploader/core/queue/upload_queue_repository.dart';
import 'package:eventpics_folder_uploader/core/readiness/file_readiness_checker.dart';
import 'package:eventpics_folder_uploader/core/settings/app_settings.dart';
import 'package:eventpics_folder_uploader/core/settings/settings_repository.dart';
import 'package:eventpics_folder_uploader/core/uploader/eventpics_api_client.dart';
import 'package:eventpics_folder_uploader/core/uploader/eventpics_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class FakeSettings extends SettingsRepository {
  FakeSettings(this.settings);
  AppSettings settings;
  @override
  Future<AppSettings> load() async => settings;
  @override
  Future<void> save(AppSettings value) async => settings = value;
}

class FakeApi extends EventpicsApiClient {
  final uploads = <String>[];
  int urlRequests = 0;
  int failingPuts = 0;
  int? freeBytes;
  final events = {'A', 'B'};

  @override
  Future<List<EventpicsEvent>> fetchEventsAndAlbums({required String apiKey}) async => [
    for (final id in events)
      EventpicsEvent(title: id == 'A' ? 'Wedding' : 'Party', linkId: id, albums: const [], freeBytes: freeBytes),
  ];

  @override
  Future<UploadUrlResponse> getUploadUrl({
    required String apiKey,
    required String linkId,
    required String fileName,
    required int fileSize,
    required int takenAtMs,
    String? albumId,
  }) async {
    urlRequests++;
    if (!events.contains(linkId)) {
      final request = RequestOptions(method: 'POST');
      throw DioException(
        requestOptions: request,
        response: Response(
          requestOptions: request,
          statusCode: 404,
          data: {'error': 'Event not found.'},
        ),
      );
    }
    final free = freeBytes;
    if (free != null && fileSize > free) {
      final request = RequestOptions(method: 'POST');
      throw DioException(
        requestOptions: request,
        response: Response(
          requestOptions: request,
          statusCode: 403,
          data: {'error': 'Storage of this event is full.', 'code': 'storage-full', 'freeBytes': free},
        ),
      );
    }
    return UploadUrlResponse(
      uploadUrl: Uri.parse('https://upload.test/$linkId'),
      freeBytes: free == null ? null : free - fileSize,
    );
  }

  @override
  Future<void> uploadFileToPresignedUrl({required File file, required Uri uploadUrl}) async {
    if (failingPuts > 0) {
      failingPuts--;
      throw DioException(requestOptions: RequestOptions(method: 'PUT'));
    }
    uploads.add('${uploadUrl.pathSegments.last}/${p.basename(file.path)}');
  }
}

class NoFolderAccess extends FolderAccess {
  const NoFolderAccess();
  @override
  Future<void> remember(String path) async {}
  @override
  Future<void> restore(String path) async {}
}

class FakeSystem extends SystemIntegration {
  bool awake = false;
  @override
  Future<void> setKeepAwake(bool value) async => awake = value;
}

class ReadyNow extends FileReadinessChecker {
  ReadyNow([this.onWait]);
  final void Function(File file)? onWait;
  @override
  Future<bool> waitUntilReady(
    File file, {
    required MediaType mediaType,
    Duration checkInterval = Duration.zero,
    Duration? timeout,
  }) async {
    onWait?.call(file);
    return file.existsSync();
  }
}

void main() {
  late Directory root;
  late Directory folder;
  late FakeApi api;
  late FakeSettings settings;
  late FakeSystem system;
  late int questions;
  final controllers = <AppController>[];

  void write(String name, [int size = 2000]) =>
      File(p.join(folder.path, name)).writeAsBytesSync(List.filled(size, 1));

  Future<AppController> launch({
    FileReadinessChecker? ready,
    Duration storageRetry = const Duration(minutes: 5),
  }) async {
    final controller = AppController(
      settingsRepository: settings,
      apiClient: api,
      readinessChecker: ready ?? ReadyNow(),
      historyStore: UploadHistoryStore(baseDirectory: () async => root),
      folderAccess: const NoFolderAccess(),
      system: system,
      pollInterval: const Duration(milliseconds: 40),
      resumeInterval: const Duration(milliseconds: 40),
      storageFullRetryDelay: storageRetry,
    );
    controllers.add(controller);
    await controller.initialize();
    return controller;
  }

  Future<bool> start(AppController controller, [ExistingFilesChoice? choice]) =>
      controller.startWatching(
        askExistingFiles: (_) async {
          questions++;
          return choice;
        },
      );

  void quit(AppController controller) {
    controllers.remove(controller);
    controller.dispose();
  }

  Future<void> waitFor(bool Function() done) async {
    final end = DateTime.now().add(const Duration(seconds: 5));
    while (!done() && DateTime.now().isBefore(end)) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(done(), isTrue, reason: 'uploads: ${api.uploads}');
  }

  test('a setup of an older version gets the title of its event', () async {
    final controller = await launch();
    await waitFor(() => controller.settings.eventTitle == 'Wedding');
    expect(settings.settings.eventTitle, 'Wedding');
    expect(settings.settings.apiKey, 'key');
  });

  // Long enough for several scans, to show that nothing further happens.
  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 300));

  setUp(() async {
    root = await Directory.systemTemp.createTemp('uploader_test');
    folder = await Directory(p.join(root.path, 'photos')).create();
    api = FakeApi();
    system = FakeSystem();
    questions = 0;
    settings = FakeSettings(AppSettings(watchFolder: folder.path, apiKey: 'key', linkId: 'A'));
  });

  tearDown(() async {
    for (final controller in controllers) {
      controller.dispose();
    }
    controllers.clear();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    // Windows refuses to delete a file while its last write is still being closed.
    for (var attempt = 1; ; attempt++) {
      try {
        await root.delete(recursive: true);
        break;
      } on FileSystemException {
        if (attempt == 20) {
          rethrow;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
  });

  test('uploads files that arrived while the app was closed, each only once', () async {
    final first = await launch();
    await start(first);
    write('1.jpg');
    await waitFor(() => api.uploads.length == 1);
    await settle();
    quit(first);
    write('2.jpg');

    await start(await launch());
    await waitFor(() => api.uploads.length == 2);
    await settle();
    expect(api.uploads, ['A/1.jpg', 'A/2.jpg']);
    expect(questions, 0);
  });

  test('uploads files that arrived during a pause', () async {
    final app = await launch();
    await start(app);
    await app.pauseWatching();
    write('1.jpg');
    await settle();
    expect(api.uploads, isEmpty);
    await start(app);
    await waitFor(() => api.uploads.length == 1);
  });

  test('continues by itself after an app start, but not after a pause', () async {
    final first = await launch();
    await first.resumeWatching();
    expect(first.isWatching, isFalse);
    await start(first);
    expect(system.awake, isTrue);
    quit(first);
    write('1.jpg');

    final second = await launch();
    await second.resumeWatching();
    await waitFor(() => api.uploads.length == 1);
    await second.pauseWatching();
    expect(system.awake, isFalse);
    quit(second);

    final third = await launch();
    await third.resumeWatching();
    await settle();
    expect(third.isWatching, isFalse);
  });

  test('waits for a folder that is not there yet at the app start', () async {
    final first = await launch();
    await start(first);
    quit(first);
    final unplugged = folder.renameSync('${folder.path}_unplugged');

    final second = await launch();
    await second.resumeWatching();
    expect(second.isWatching, isFalse);
    expect(second.lastError, isNotNull);
    unplugged.renameSync(folder.path);
    write('1.jpg');
    await waitFor(() => api.uploads.length == 1);
    expect(second.lastError, isNull);
  });

  test('a full event keeps the files waiting, with one request for all of them', () async {
    api.freeBytes = 1500;
    final app = await launch();
    write('1.jpg');
    write('2.jpg');
    write('3.jpg');
    await start(app, ExistingFilesChoice.upload);
    await waitFor(() => app.isWaitingForStorage && app.counters.queued == 3);
    await settle();
    expect(api.urlRequests, 1);
    expect(app.freeBytes, 1500);
    expect(app.hasFailedUploads, isFalse);

    // A smaller file would still fit, but must not overtake the others.
    write('small.jpg', 1200);
    await waitFor(() => app.counters.queued == 4);
    await settle();
    expect(api.urlRequests, 1);
    expect(api.uploads, isEmpty);

    api.freeBytes = 100000;
    await app.retryFailedNow();
    await waitFor(() => api.uploads.length == 4);
    expect(api.uploads.last, 'A/small.jpg');
    expect(app.isWaitingForStorage, isFalse);
  });

  test('continues by itself once the event has room again', () async {
    api.freeBytes = 0;
    final app = await launch(storageRetry: const Duration(milliseconds: 200));
    await start(app);
    write('1.jpg');
    write('2.jpg');
    await waitFor(() => app.isWaitingForStorage);
    await settle();
    expect(api.uploads, isEmpty);
    api.freeBytes = 100000;
    await waitFor(() => api.uploads.length == 2);
  });

  test('skipped existing files stay skipped after a restart', () async {
    write('old.jpg');
    final first = await launch();
    await start(first, ExistingFilesChoice.skip);
    write('new.jpg');
    await waitFor(() => api.uploads.isNotEmpty);
    quit(first);
    await start(await launch());
    await settle();
    expect(api.uploads, ['A/new.jpg']);
    expect(questions, 1);
  });

  test('uploads existing files when chosen, and does not start on cancel', () async {
    write('old.jpg');
    final app = await launch();
    expect(await start(app), isFalse);
    expect(app.isWatching, isFalse);
    expect(await start(app, ExistingFilesChoice.upload), isTrue);
    await waitFor(() => api.uploads.length == 1);
    expect(questions, 2);
  });

  test('asks again for another event and never moves waiting files there', () async {
    final app = await launch();
    await start(app);
    api.failingPuts = 1;
    write('a.jpg');
    await waitFor(() => app.hasFailedUploads);

    await app.saveSettings(app.settings.copyWith(linkId: 'B'));
    expect(app.isWatching, isFalse);
    write('missed.jpg');
    await start(app, ExistingFilesChoice.skip);
    expect(questions, 1);
    write('b.jpg');
    await waitFor(() => api.uploads.length == 1);
    await app.retryFailedNow();
    await waitFor(() => api.uploads.length == 2);
    await settle();
    expect(api.uploads, ['B/b.jpg', 'A/a.jpg']);
  });

  test('files of a deleted event are offered to the next one', () async {
    final app = await launch();
    await start(app);
    await settle();
    api.events.remove('A');
    write('1.jpg');
    await waitFor(() => app.lastError == errEventMissing);
    expect(app.isWatching, isFalse);
    expect(app.recentItems, isEmpty);

    await app.saveSettings(app.settings.copyWith(linkId: 'B'));
    expect(app.lastError, isNull);
    await start(app, ExistingFilesChoice.upload);
    expect(questions, 1);
    await waitFor(() => api.uploads.length == 1);
    expect(api.uploads, ['B/1.jpg']);
  });

  test('a deleted event is noticed at the start, without any file', () async {
    api.events.remove('A');
    final app = await launch();
    await start(app);
    await waitFor(() => app.lastError == errEventMissing && !app.isWatching);
  });

  test('a file that is still being written is uploaded once', () async {
    var grow = true;
    final app = await launch(
      ready: ReadyNow((file) {
        if (grow) {
          grow = false;
          file.writeAsBytesSync(List.filled(9000, 1));
        }
      }),
    );
    await start(app);
    write('video.mp4');
    await waitFor(() => api.uploads.isNotEmpty);
    await settle();
    expect(api.uploads, ['A/video.mp4']);
  });

  test('a retry reuses the upload URL', () async {
    api.failingPuts = 1;
    final app = await launch();
    await start(app);
    write('1.jpg');
    await waitFor(() => app.hasFailedUploads);
    await app.retryFailedNow();
    await waitFor(() => api.uploads.length == 1);
    expect(api.urlRequests, 1);
  });

  test('too large files never reach the server', () async {
    final app = await launch();
    await start(app);
    final file = File(p.join(folder.path, 'big.mov')).openSync(mode: FileMode.write);
    file.truncateSync(96 * 1024 * 1024);
    file.closeSync();
    await waitFor(() => app.hasFailedUploads);
    expect(app.recentItems.single.status, UploadStatus.failed);
    expect(app.recentItems.single.nextRetryAt, isNull);
    expect(api.urlRequests, 0);
  });

  test('finds HEIC and WebP', () async {
    final app = await launch();
    await start(app);
    write('a.HEIC');
    write('b.webp');
    await waitFor(() => api.uploads.length == 2);
  });
}
