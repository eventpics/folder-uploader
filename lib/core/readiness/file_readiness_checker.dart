import 'dart:async';
import 'dart:io';

enum MediaType { photo, video }

class FileReadinessChecker {
  const FileReadinessChecker();

  Future<bool> waitUntilReady(
    File file, {
    required MediaType mediaType,
    Duration checkInterval = const Duration(milliseconds: 400),
    Duration? timeout,
  }) async {
    final stableChecksRequired = mediaType == MediaType.photo ? 3 : 7;
    final minStableDuration = mediaType == MediaType.photo
        ? const Duration(milliseconds: 0)
        : const Duration(seconds: 2);
    final effectiveTimeout = timeout ??
        (mediaType == MediaType.photo
            ? const Duration(seconds: 45)
            : const Duration(minutes: 3));

    int stableChecks = 0;
    int? lastSize;
    int? lastModifiedMs;
    DateTime? stableSince;

    final start = DateTime.now();
    while (DateTime.now().difference(start) < effectiveTimeout) {
      if (!await file.exists()) {
        return false;
      }

      final stat = await file.stat();
      final currentSize = stat.size;
      final currentModifiedMs = stat.modified.millisecondsSinceEpoch;

      final unchanged = currentSize == lastSize && currentModifiedMs == lastModifiedMs;
      if (unchanged) {
        stableChecks += 1;
        stableSince ??= DateTime.now();
      } else {
        stableChecks = 1;
        stableSince = DateTime.now();
      }

      lastSize = currentSize;
      lastModifiedMs = currentModifiedMs;

      final stableDuration = DateTime.now().difference(stableSince!);
      if (stableChecks >= stableChecksRequired && stableDuration >= minStableDuration) {
        return true;
      }

      await Future<void>.delayed(checkInterval);
    }

    return false;
  }
}
