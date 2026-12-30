import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

class ScanConfig {
  const ScanConfig({
    required this.watchFolder,
    required this.includeSubfolders,
    required this.allowedExtensions,
    required this.minSizeBytes,
    required this.pollInterval,
  });

  final String watchFolder;
  final bool includeSubfolders;
  final Set<String> allowedExtensions;
  final int minSizeBytes;
  final Duration pollInterval;
}

class ScanCandidate {
  const ScanCandidate({
    required this.path,
    required this.filename,
    required this.size,
    required this.modifiedMs,
  });

  factory ScanCandidate.fromStat(String path, FileStat stat) => ScanCandidate(
    path: path,
    filename: p.basename(path),
    size: stat.size,
    modifiedMs: stat.modified.millisecondsSinceEpoch,
  );

  final String path;
  final String filename;
  final int size;
  final int modifiedMs;

  String get fingerprint => '$path|$size|$modifiedMs';
}

/// Reports every matching file in the folder once, and again when it changes. Which of them still
/// need an upload is decided by the controller.
class PollingScanner {
  final _controller = StreamController<ScanCandidate>.broadcast();
  final Map<String, String> _fingerprintByPath = {};

  Timer? _timer;
  bool _scanRunning = false;
  ScanConfig? _config;

  Stream<ScanCandidate> get candidates => _controller.stream;

  void start(ScanConfig config) {
    stop();
    _config = config;
    _fingerprintByPath.clear();
    _timer = Timer.periodic(config.pollInterval, (_) {
      _scanOnce();
    });
    unawaited(_scanOnce());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _config = null;
  }

  Future<void> dispose() async {
    stop();
    await _controller.close();
  }

  /// Report the file again if it is still (or once more) there.
  void forget(String path) {
    _fingerprintByPath.remove(path);
  }

  Stream<ScanCandidate> listFiles(ScanConfig config) async* {
    final folder = Directory(config.watchFolder);
    if (!await folder.exists()) {
      return;
    }

    await for (final entity
        in folder.list(recursive: config.includeSubfolders, followLinks: false)) {
      if (entity is! File) {
        continue;
      }
      if (!config.allowedExtensions.contains(p.extension(entity.path).toLowerCase())) {
        continue;
      }
      if (p.basename(entity.path).startsWith('.')) {
        continue;
      }
      final stat = await entity.stat();
      if (stat.size < config.minSizeBytes) {
        continue;
      }
      yield ScanCandidate.fromStat(entity.path, stat);
    }
  }

  Future<void> _scanOnce() async {
    final config = _config;
    if (_scanRunning || config == null) {
      return;
    }

    _scanRunning = true;
    try {
      final seenPaths = <String>{};
      await for (final candidate in listFiles(config)) {
        // Stopped or restarted with other settings while this scan was running.
        if (!identical(config, _config)) {
          return;
        }
        seenPaths.add(candidate.path);
        if (_fingerprintByPath[candidate.path] == candidate.fingerprint) {
          continue;
        }
        _fingerprintByPath[candidate.path] = candidate.fingerprint;
        _controller.add(candidate);
      }
      _fingerprintByPath.removeWhere((path, _) => !seenPaths.contains(path));
    } catch (error, stackTrace) {
      if (!_controller.isClosed) {
        _controller.addError(error, stackTrace);
      }
    } finally {
      _scanRunning = false;
    }
  }
}
