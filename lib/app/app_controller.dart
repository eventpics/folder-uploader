import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:eventpics_folder_uploader/core/history/upload_history_store.dart';
import 'package:eventpics_folder_uploader/core/metadata/taken_at_reader.dart';
import 'package:eventpics_folder_uploader/core/platform/folder_access.dart';
import 'package:eventpics_folder_uploader/core/platform/system_integration.dart';
import 'package:eventpics_folder_uploader/core/queue/upload_queue_repository.dart';
import 'package:eventpics_folder_uploader/core/readiness/file_readiness_checker.dart';
import 'package:eventpics_folder_uploader/core/scanner/polling_scanner.dart';
import 'package:eventpics_folder_uploader/core/settings/app_settings.dart';
import 'package:eventpics_folder_uploader/core/settings/settings_repository.dart';
import 'package:eventpics_folder_uploader/core/uploader/eventpics_api_client.dart';
import 'package:eventpics_folder_uploader/core/uploader/eventpics_models.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

const _errMissingSetup = 'err_missing_setup';
const _errWatchFolderMissing = 'err_watch_folder_missing';
const _errWatchFolderNoAccess = 'err_watch_folder_no_access';
const _errNoFileTypesSelected = 'err_no_file_types_selected';

const _errFileTooLarge = 'err_file_too_large';
const _errFileNotReady = 'err_file_not_ready';
const _errConnection = 'err_connection';
const _errStorageFull = 'err_storage_full';
const errEventMissing = 'err_event_missing';

/// Same limit as the server (getUploadUrl).
const _maxFileSizeBytes = 95 * 1024 * 1024;

/// Upload URLs stay valid for 30 minutes.
const _uploadUrlReuseLimit = Duration(minutes: 20);

/// How often a full event is asked again.
const _storageFullRetryDelay = Duration(minutes: 5);

enum ExistingFilesChoice { upload, skip }

/// Asks what to do with files that were in the folder before it was watched for this event.
/// Null means: do not start.
typedef AskExistingFiles = Future<ExistingFilesChoice?> Function(int count);

class AppController extends ChangeNotifier {
  AppController({
    SettingsRepository? settingsRepository,
    EventpicsApiClient? apiClient,
    UploadQueueRepository? queueRepository,
    PollingScanner? scanner,
    FileReadinessChecker? readinessChecker,
    UploadHistoryStore? historyStore,
    FolderAccess folderAccess = const FolderAccess(),
    TakenAtReader takenAtReader = const TakenAtReader(),
    SystemIntegration system = const SystemIntegration(),
    this.pollInterval = const Duration(seconds: 2),
    this.resumeInterval = const Duration(seconds: 10),
    this.storageFullRetryDelay = _storageFullRetryDelay,
  }) : _settingsRepository = settingsRepository ?? SettingsRepository(),
       _apiClient = apiClient ?? EventpicsApiClient(),
       _queueRepository = queueRepository ?? UploadQueueRepository(),
       _scanner = scanner ?? PollingScanner(),
       _readinessChecker = readinessChecker ?? const FileReadinessChecker(),
       _historyStore = historyStore ?? UploadHistoryStore(),
       _folderAccess = folderAccess,
       _takenAtReader = takenAtReader,
       _system = system {
    _queueRepository.addListener(notifyListeners);
  }

  final Duration pollInterval;

  /// How often [resumeWatching] looks for a folder that is not available yet.
  final Duration resumeInterval;
  final Duration storageFullRetryDelay;
  final SettingsRepository _settingsRepository;
  final EventpicsApiClient _apiClient;
  final UploadQueueRepository _queueRepository;
  final PollingScanner _scanner;
  final FileReadinessChecker _readinessChecker;
  final UploadHistoryStore _historyStore;
  final FolderAccess _folderAccess;
  final TakenAtReader _takenAtReader;
  final SystemIntegration _system;

  /// One history per event, because waiting items keep their event when another one is chosen.
  final Map<String, UploadHistory> _historyByLinkId = {};

  final Map<String, int?> _freeBytesByLinkId = {};

  StreamSubscription<ScanCandidate>? _scannerSubscription;
  Timer? _retryTimer;
  Timer? _resumeTimer;
  bool _isProcessing = false;
  bool _initialized = false;
  bool _disposed = false;

  AppSettings _settings = const AppSettings();
  bool _isWatching = false;
  bool _isStarting = false;
  String? _lastError;

  bool get initialized => _initialized;
  bool get isWatching => _isWatching;
  bool get isStarting => _isStarting;
  bool get isSetupComplete {
    final hasFolder = (_settings.watchFolder ?? '').trim().isNotEmpty;
    final hasApiKey = (_settings.apiKey ?? '').trim().isNotEmpty;
    final hasLinkId = (_settings.linkId ?? '').trim().isNotEmpty;
    return hasFolder && hasApiKey && hasLinkId;
  }
  String? get lastError => _lastError;
  EventpicsApiClient get apiClient => _apiClient;
  AppSettings get settings => _settings;
  UploadCounters get counters => _queueRepository.counters;
  List<UploadQueueItem> get recentItems => _queueRepository.recentItems();
  bool get hasFailedUploads => _queueRepository.hasFailedItems;
  bool get isWaitingForStorage => _queueRepository.hasItemsWaitingForStorage;

  /// Free storage of the current event as last reported by the server. Null when unknown.
  int? get freeBytes => _freeBytesByLinkId[_settings.linkId];

  Future<void> initialize() async {
    _settings = await _settingsRepository.load();
    final watchFolder = _settings.watchFolder;
    if (watchFolder != null) {
      await _folderAccess.restore(watchFolder);
    }
    _initialized = true;
    notifyListeners();
    if (isSetupComplete && _settings.eventTitle == null) {
      // Set up with a version that did not remember the titles.
      unawaited(_loadEvents(_settings.apiKey!));
    }
  }

  /// Continues after an app start if the watching was not paused by the user.
  ///
  /// At login a USB or network drive may not be there yet, so this tries again until it is.
  Future<void> resumeWatching() async {
    if (!isSetupComplete || !await _historyStore.readWatching()) {
      return;
    }
    await _tryToResume();
    if (!_isWatching && !_disposed) {
      _resumeTimer = Timer.periodic(resumeInterval, (_) => _tryToResume());
    }
  }

  Future<void> _tryToResume() async {
    await _folderAccess.restore(_settings.watchFolder!);
    // Nobody may be there to answer, and for the same folder and event there is nothing to ask.
    await startWatching(askExistingFiles: (_) async => null);
  }

  /// Pauses when the folder, the event or the file filters change. The caller starts again, since
  /// that may need a decision about existing files.
  Future<void> saveSettings(AppSettings settings) async {
    if (_sessionId(settings) != _sessionId(_settings)) {
      await pauseWatching();
    }
    _settings = settings;
    final watchFolder = settings.watchFolder;
    if (watchFolder != null) {
      await _folderAccess.remember(watchFolder);
    }
    await _settingsRepository.save(settings);
    _lastError = null;
    notifyListeners();
  }

  String _sessionId(AppSettings settings) => jsonEncode([
    settings.watchFolder,
    settings.linkId,
    settings.includeSubfolders,
    settings.includePhotos,
    settings.includeVideos,
  ]);

  Future<bool> startWatching({required AskExistingFiles askExistingFiles}) async {
    if (_isWatching) {
      return true;
    }
    if (_isStarting) {
      return false;
    }

    _isStarting = true;
    notifyListeners();
    try {
      return await _startWatching(askExistingFiles);
    } catch (error) {
      _lastError = error.toString();
      return false;
    } finally {
      _isStarting = false;
      notifyListeners();
    }
  }

  Future<bool> _startWatching(AskExistingFiles askExistingFiles) async {

    final watchFolder = _settings.watchFolder;
    final apiKey = _settings.apiKey;
    final linkId = _settings.linkId;
    if (watchFolder == null || watchFolder.isEmpty || apiKey == null || apiKey.isEmpty || linkId == null || linkId.isEmpty) {
      _lastError = _errMissingSetup;
      notifyListeners();
      return false;
    }

    final folder = Directory(watchFolder);
    if (!await folder.exists()) {
      _lastError = _errWatchFolderMissing;
      notifyListeners();
      return false;
    }
    try {
      await folder.list(followLinks: false).take(1).drain<void>();
    } on FileSystemException {
      _lastError = _errWatchFolderNoAccess;
      notifyListeners();
      return false;
    }

    final allowedExtensions = <String>{
      if (_settings.includePhotos) '.jpg',
      if (_settings.includePhotos) '.jpeg',
      if (_settings.includePhotos) '.png',
      if (_settings.includePhotos) '.svg',
      if (_settings.includePhotos) '.heic',
      if (_settings.includePhotos) '.heif',
      if (_settings.includePhotos) '.webp',
      if (_settings.includeVideos) '.mp4',
      if (_settings.includeVideos) '.mov',
    };

    if (allowedExtensions.isEmpty) {
      _lastError = _errNoFileTypesSelected;
      notifyListeners();
      return false;
    }

    _lastError = null;
    final config = ScanConfig(
      watchFolder: watchFolder,
      includeSubfolders: _settings.includeSubfolders,
      allowedExtensions: allowedExtensions,
      minSizeBytes: 1 * 1024,
      pollInterval: pollInterval,
    );
    final history = await _historyStore.open(watchFolder: watchFolder, linkId: linkId);

    // Same folder and event as last time: whatever is not in the history was missed while the app
    // was closed or paused, and is uploaded without asking. In a new combination the files may
    // belong to another event, so that needs a decision.
    final session = _sessionId(_settings);
    if (await _historyStore.readLastSession() != session) {
      final waitingForOtherEvent = <String>[];
      final existing = <String>[];
      await for (final file in _scanner.listFiles(config)) {
        if (history.contains(file.fingerprint)) {
          continue;
        }
        (_queueRepository.hasOpenItemForPath(file.path) ? waitingForOtherEvent : existing).add(
          file.fingerprint,
        );
      }
      if (existing.isNotEmpty) {
        final choice = await askExistingFiles(existing.length);
        if (choice == null) {
          return false;
        }
        if (choice == ExistingFilesChoice.skip) {
          await history.addAll(existing);
        }
      }
      await history.addAll(waitingForOtherEvent);
      await _historyStore.writeLastSession(session);
    }
    _historyByLinkId[linkId] = history;

    _scannerSubscription = _scanner.candidates.listen(
      (candidate) => _onCandidateFound(candidate, linkId),
      onError: (error) {
        _lastError = 'Scanner error: $error';
        notifyListeners();
      },
    );
    _scanner.start(config);
    _retryTimer = Timer.periodic(pollInterval, (_) {
      _triggerProcessing();
    });

    _resumeTimer?.cancel();
    _isWatching = true;
    await _historyStore.writeWatching(true);
    await _system.setKeepAwake(true);
    unawaited(_loadEvents(apiKey));
    return true;
  }

  Future<void> pauseWatching() async {
    _resumeTimer?.cancel();
    await _historyStore.writeWatching(false);
    if (!_isWatching) {
      return;
    }

    _scanner.stop();
    _retryTimer?.cancel();
    _retryTimer = null;
    await _scannerSubscription?.cancel();
    _scannerSubscription = null;
    _isWatching = false;
    await _system.setKeepAwake(false);
    notifyListeners();
  }

  Future<void> _onCandidateFound(ScanCandidate candidate, String linkId) async {
    if (_historyByLinkId[linkId]!.contains(candidate.fingerprint)) {
      return;
    }
    _enqueue(candidate, linkId, _settings.albumId);
    await _triggerProcessing();
  }

  void _enqueue(ScanCandidate candidate, String linkId, String? albumId) {
    _queueRepository.enqueue(
      fingerprint: candidate.fingerprint,
      linkId: linkId,
      albumId: albumId,
      path: candidate.path,
      filename: candidate.filename,
      size: candidate.size,
      modifiedMs: candidate.modifiedMs,
    );
  }

  Future<void> retryFailedNow() async {
    _queueRepository.retryFailedNow();
    await _triggerProcessing(whilePaused: true);
  }

  Future<void> _triggerProcessing({bool whilePaused = false}) async {
    if (_isProcessing) {
      return;
    }

    _isProcessing = true;
    try {
      while (!_disposed && (_isWatching || whilePaused)) {
        final item = _queueRepository.nextProcessableItem();
        if (item == null) {
          return;
        }
        await _uploadItem(item);
      }
    } finally {
      _isProcessing = false;
    }
  }

  Future<void> _uploadItem(UploadQueueItem item) async {
    final file = File(item.path);
    final isVideo = const {'.mp4', '.mov'}.contains(p.extension(item.path).toLowerCase());

    try {
      final ready = await _readinessChecker.waitUntilReady(
        file,
        mediaType: isVideo ? MediaType.video : MediaType.photo,
      );
      final stat = await file.stat();
      if (stat.type == FileSystemEntityType.notFound) {
        // Deleted or moved away. If it comes back, the scanner reports it again.
        _queueRepository.remove(item.key);
        _scanner.forget(item.path);
        return;
      }
      if (!ready) {
        _queueRepository.markFailed(item.key, _errFileNotReady);
        return;
      }

      final current = ScanCandidate.fromStat(item.path, stat);
      if (current.fingerprint != item.fingerprint) {
        // It was still being written when it was found: continue with the finished file.
        _queueRepository.remove(item.key);
        if (!_historyByLinkId[item.linkId]!.contains(current.fingerprint)) {
          _enqueue(current, item.linkId, item.albumId);
        }
        return;
      }

      if (item.size > _maxFileSizeBytes) {
        _queueRepository.markFailed(item.key, _errFileTooLarge, permanent: true);
        return;
      }

      _queueRepository.markUploading(item.key);
      final takenAt = isVideo ? null : await _takenAtReader.read(file);
      await _apiClient.uploadFileToPresignedUrl(
        file: file,
        uploadUrl: await _uploadUrlFor(item, takenAt?.millisecondsSinceEpoch ?? item.modifiedMs),
      );
      _queueRepository.markDone(item.key);
    } catch (error) {
      final freeBytes = _freeBytesIfStorageFull(error);
      if (freeBytes != null) {
        _freeBytesByLinkId[item.linkId] = freeBytes;
        _queueRepository.markStorageFull(
          item.key,
          error: _errStorageFull,
          retryAt: DateTime.now().add(storageFullRetryDelay),
        );
        return;
      }
      if (_isEventMissing(error)) {
        await _onEventMissing(item.linkId);
        return;
      }
      // A rejected request will be rejected again, for example an unsupported file.
      final rejected =
          error is DioException &&
          error.response?.statusCode == 400 &&
          error.requestOptions.method == 'POST';
      _queueRepository.markFailed(item.key, _describeError(error), permanent: rejected);
      return;
    }

    try {
      await _historyByLinkId[item.linkId]!.addAll([item.fingerprint]);
    } on FileSystemException catch (error) {
      // The upload itself worked, so it must not count as failed.
      _lastError = error.toString();
      notifyListeners();
    }
  }

  Future<Uri> _uploadUrlFor(UploadQueueItem item, int takenAtMs) async {
    final createdAt = item.uploadUrlCreatedAt;
    if (createdAt != null && DateTime.now().difference(createdAt) < _uploadUrlReuseLimit) {
      return item.uploadUrl!;
    }
    final response = await _apiClient.getUploadUrl(
      apiKey: _settings.apiKey!,
      linkId: item.linkId,
      albumId: item.albumId,
      fileName: item.filename,
      fileSize: item.size,
      takenAtMs: takenAtMs,
    );
    _queueRepository.setUploadUrl(item.key, response.uploadUrl);
    _freeBytesByLinkId[item.linkId] = response.freeBytes;
    _queueRepository.releaseWaiting(item.linkId);
    return response.uploadUrl;
  }

  /// Takes over the free storage of all events and the titles of the chosen one.
  void updateEvents(List<EventpicsEvent> events) {
    for (final event in events) {
      _freeBytesByLinkId[event.linkId] = event.freeBytes;
      if (event.linkId == _settings.linkId) {
        final albumTitle = event.albumTitle(_settings.albumId);
        if (event.title != _settings.eventTitle ||
            (albumTitle != null && albumTitle != _settings.albumTitle)) {
          _settings = _settings.copyWith(eventTitle: event.title, albumTitle: albumTitle);
          unawaited(_settingsRepository.save(_settings));
        }
      }
    }
    notifyListeners();
  }

  /// Shows the free storage and the titles before the first upload, and notices a deleted event.
  Future<void> _loadEvents(String apiKey) async {
    final linkId = _settings.linkId!;
    try {
      final events = await _apiClient.fetchEventsAndAlbums(apiKey: apiKey);
      if (!_disposed) {
        updateEvents(events);
        if (linkId == _settings.linkId && !events.any((event) => event.linkId == linkId)) {
          await _onEventMissing(linkId);
        }
      }
    } catch (_) {
      // The uploads report connection and API key problems themselves.
    }
  }

  bool _isEventMissing(Object error) {
    if (error is! DioException || error.response?.statusCode != 404) {
      return false;
    }
    final data = error.response?.data;
    return data is Map && data['error'] == 'Event not found.';
  }

  /// The event was deleted, so its files can never arrive there. They are not in any history, so
  /// they are offered again once another event is chosen.
  Future<void> _onEventMissing(String linkId) async {
    _queueRepository.removeOpenItems(linkId);
    if (linkId == _settings.linkId) {
      await pauseWatching();
      _lastError = errEventMissing;
      notifyListeners();
    }
  }

  /// Null for every other error. A full event also answers 403, like a wrong API key.
  int? _freeBytesIfStorageFull(Object error) {
    final data = error is DioException ? error.response?.data : null;
    if (data is! Map || data['code'] != 'storage-full') {
      return null;
    }
    return (data['freeBytes'] as num?)?.toInt() ?? 0;
  }

  String _describeError(Object error) {
    if (error is! DioException) {
      return error.toString();
    }
    final response = error.response;
    if (response == null) {
      return _errConnection;
    }
    final data = response.data;
    final message = data is Map ? data['error'] : null;
    return message?.toString() ?? 'HTTP ${response.statusCode}';
  }

  @override
  void dispose() {
    _disposed = true;
    _queueRepository.removeListener(notifyListeners);
    _scanner.stop();
    _retryTimer?.cancel();
    _retryTimer = null;
    _resumeTimer?.cancel();
    unawaited(_scannerSubscription?.cancel());
    unawaited(_scanner.dispose());
    super.dispose();
  }
}
