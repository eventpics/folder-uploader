import 'package:flutter/foundation.dart';

enum UploadStatus { queued, uploading, done, failed }

String uploadItemKey(String linkId, String fingerprint) => '$linkId|$fingerprint';

class UploadQueueItem {
  UploadQueueItem({
    required this.fingerprint,
    required this.linkId,
    required this.albumId,
    required this.path,
    required this.filename,
    required this.size,
    required this.modifiedMs,
    required this.status,
    required this.attempts,
    required this.createdAt,
    required this.updatedAt,
    this.nextRetryAt,
    this.lastError,
    this.uploadUrl,
    this.uploadUrlCreatedAt,
  });

  final String fingerprint;

  /// The target is fixed when the file is found. Choosing another event later must not send
  /// waiting pictures of the old event there.
  final String linkId;
  final String? albumId;
  final String path;
  final String filename;
  final int size;
  final int modifiedMs;
  final UploadStatus status;
  final int attempts;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? nextRetryAt;
  final String? lastError;

  /// Kept for retries: every new upload URL counts as an open upload on the server, which disables
  /// the API key when too many pile up.
  final Uri? uploadUrl;
  final DateTime? uploadUrlCreatedAt;

  String get key => uploadItemKey(linkId, fingerprint);

  bool get canAutoRetry => status == UploadStatus.failed && nextRetryAt != null;

  UploadQueueItem copyWith({
    UploadStatus? status,
    int? attempts,
    DateTime? updatedAt,
    DateTime? nextRetryAt,
    bool clearNextRetryAt = false,
    String? lastError,
    bool clearLastError = false,
    Uri? uploadUrl,
    DateTime? uploadUrlCreatedAt,
  }) {
    return UploadQueueItem(
      fingerprint: fingerprint,
      linkId: linkId,
      albumId: albumId,
      path: path,
      filename: filename,
      size: size,
      modifiedMs: modifiedMs,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      nextRetryAt: clearNextRetryAt ? null : (nextRetryAt ?? this.nextRetryAt),
      lastError: clearLastError ? null : (lastError ?? this.lastError),
      uploadUrl: uploadUrl ?? this.uploadUrl,
      uploadUrlCreatedAt: uploadUrlCreatedAt ?? this.uploadUrlCreatedAt,
    );
  }
}

class UploadCounters {
  const UploadCounters({
    required this.queued,
    required this.uploading,
    required this.done,
    required this.failed,
  });

  final int queued;
  final int uploading;
  final int done;
  final int failed;
}

class UploadQueueRepository extends ChangeNotifier {
  final Map<String, UploadQueueItem> _itemsByKey = {};

  /// True while the file waits, uploads or has failed, no matter for which event.
  bool hasOpenItemForPath(String path) {
    return _itemsByKey.values.any(
      (item) => item.path == path && item.status != UploadStatus.done,
    );
  }

  void remove(String key) {
    if (_itemsByKey.remove(key) != null) {
      notifyListeners();
    }
  }

  /// Forgets all files of an event that are not uploaded yet.
  void removeOpenItems(String linkId) {
    _itemsByKey.removeWhere(
      (_, item) => item.linkId == linkId && item.status != UploadStatus.done,
    );
    notifyListeners();
  }

  void setUploadUrl(String key, Uri uploadUrl) {
    final item = _itemsByKey[key];
    if (item != null) {
      _itemsByKey[key] = item.copyWith(
        uploadUrl: uploadUrl,
        uploadUrlCreatedAt: DateTime.now(),
      );
    }
  }

  void enqueue({
    required String fingerprint,
    required String linkId,
    required String? albumId,
    required String path,
    required String filename,
    required int size,
    required int modifiedMs,
  }) {
    final key = uploadItemKey(linkId, fingerprint);
    if (_itemsByKey.containsKey(key)) {
      return;
    }
    // The file changed while it was waiting (usually because it was still being written). Only the
    // latest state counts, otherwise it would be uploaded twice.
    _itemsByKey.removeWhere(
      (_, item) =>
          item.linkId == linkId &&
          item.path == path &&
          (item.status == UploadStatus.queued || item.status == UploadStatus.failed),
    );

    // A new file queues up behind the ones that already wait for storage.
    final waiting = _itemsByKey.values
        .where((item) => item.linkId == linkId && _waitsForStorage(item))
        .firstOrNull;

    final now = DateTime.now();
    _itemsByKey[key] = UploadQueueItem(
      fingerprint: fingerprint,
      linkId: linkId,
      albumId: albumId,
      path: path,
      filename: filename,
      size: size,
      modifiedMs: modifiedMs,
      status: UploadStatus.queued,
      attempts: 0,
      createdAt: now,
      updatedAt: now,
      nextRetryAt: waiting?.nextRetryAt,
      lastError: waiting?.lastError,
    );
    notifyListeners();
  }

  void markUploading(String key) {
    final item = _itemsByKey[key];
    if (item == null) {
      return;
    }

    _itemsByKey[key] = item.copyWith(
      status: UploadStatus.uploading,
      attempts: item.attempts + 1,
      updatedAt: DateTime.now(),
      clearNextRetryAt: true,
      clearLastError: true,
    );
    notifyListeners();
  }

  void markDone(String key) {
    final item = _itemsByKey[key];
    if (item == null) {
      return;
    }

    _itemsByKey[key] = item.copyWith(
      status: UploadStatus.done,
      updatedAt: DateTime.now(),
      clearNextRetryAt: true,
      clearLastError: true,
    );
    notifyListeners();
  }

  /// The storage of the event is full. All its files wait until [retryAt], also smaller ones that
  /// might still fit: they are uploaded in the order in which they were found.
  void markStorageFull(String key, {required String error, required DateTime retryAt}) {
    final refused = _itemsByKey[key];
    if (refused == null) {
      return;
    }
    for (final item in _itemsByKey.values.toList()) {
      if (item.key == key || (item.linkId == refused.linkId && item.status == UploadStatus.queued)) {
        _itemsByKey[item.key] = item.copyWith(
          status: UploadStatus.queued,
          attempts: 0,
          nextRetryAt: retryAt,
          lastError: error,
        );
      }
    }
    notifyListeners();
  }

  /// The event has room again: its waiting files continue at once.
  void releaseWaiting(String linkId) {
    for (final item in _itemsByKey.values.toList()) {
      if (item.linkId == linkId && _waitsForStorage(item)) {
        _itemsByKey[item.key] = item.copyWith(clearNextRetryAt: true, clearLastError: true);
      }
    }
    notifyListeners();
  }

  bool _waitsForStorage(UploadQueueItem item) =>
      item.status == UploadStatus.queued && item.nextRetryAt != null;

  /// A [permanent] failure is not retried automatically.
  void markFailed(String key, String error, {bool permanent = false}) {
    final item = _itemsByKey[key];
    if (item == null) {
      return;
    }

    final nextRetryAt = !permanent && item.attempts < 10
        ? DateTime.now().add(_retryDelayForAttempt(item.attempts))
        : null;

    _itemsByKey[key] = item.copyWith(
      status: UploadStatus.failed,
      updatedAt: DateTime.now(),
      nextRetryAt: nextRetryAt,
      clearNextRetryAt: nextRetryAt == null,
      lastError: error,
    );
    notifyListeners();
  }

  List<UploadQueueItem> recentItems({int limit = 20}) {
    final list = _itemsByKey.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    if (list.length <= limit) {
      return list;
    }
    return list.take(limit).toList();
  }

  UploadCounters get counters {
    int queued = 0;
    int uploading = 0;
    int done = 0;
    int failed = 0;

    for (final item in _itemsByKey.values) {
      switch (item.status) {
        case UploadStatus.queued:
          queued += 1;
          break;
        case UploadStatus.uploading:
          uploading += 1;
          break;
        case UploadStatus.done:
          done += 1;
          break;
        case UploadStatus.failed:
          failed += 1;
          break;
      }
    }

    return UploadCounters(
      queued: queued,
      uploading: uploading,
      done: done,
      failed: failed,
    );
  }

  UploadQueueItem? nextQueuedItem() {
    UploadQueueItem? result;
    final now = DateTime.now();
    for (final item in _itemsByKey.values) {
      if (item.status != UploadStatus.queued || (item.nextRetryAt?.isAfter(now) ?? false)) {
        continue;
      }

      if (result == null || item.createdAt.isBefore(result.createdAt)) {
        result = item;
      }
    }
    return result;
  }

  UploadQueueItem? nextProcessableItem() {
    final queued = nextQueuedItem();
    if (queued != null) {
      return queued;
    }

    UploadQueueItem? retryDue;
    final now = DateTime.now();
    for (final item in _itemsByKey.values) {
      if (!item.canAutoRetry) {
        continue;
      }
      if (item.nextRetryAt!.isAfter(now)) {
        continue;
      }

      if (retryDue == null || item.updatedAt.isBefore(retryDue.updatedAt)) {
        retryDue = item;
      }
    }
    return retryDue;
  }

  bool get hasItemsWaitingForStorage => _itemsByKey.values.any(_waitsForStorage);

  bool get hasFailedItems {
    for (final item in _itemsByKey.values) {
      if (item.status == UploadStatus.failed) {
        return true;
      }
    }
    return false;
  }

  void retryFailedNow() {
    var changed = false;
    for (final item in _itemsByKey.values.toList()) {
      if (item.status != UploadStatus.failed && !_waitsForStorage(item)) {
        continue;
      }

      // Manual retry also revives permanently failed items: reset the attempt
      // counter so the auto-retry cycle starts over.
      _itemsByKey[item.key] = item.copyWith(
        status: UploadStatus.queued,
        attempts: 0,
        updatedAt: DateTime.now(),
        clearNextRetryAt: true,
      );
      changed = true;
    }

    if (changed) {
      notifyListeners();
    }
  }

  Duration _retryDelayForAttempt(int attempts) {
    if (attempts <= 1) {
      return const Duration(seconds: 10);
    }
    if (attempts == 2) {
      return const Duration(seconds: 30);
    }
    if (attempts == 3) {
      return const Duration(minutes: 2);
    }
    if (attempts == 4) {
      return const Duration(minutes: 10);
    }
    return const Duration(minutes: 30);
  }
}
