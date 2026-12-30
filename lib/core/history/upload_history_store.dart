import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Remembers on disk which files are already dealt with (uploaded, or skipped on purpose).
///
/// Files that are still waiting are not stored: everything in the watch folder that is not in the
/// history is found again by the next scan. So a crash or a restart cannot lose a file.
class UploadHistoryStore {
  UploadHistoryStore({Future<Directory> Function()? baseDirectory})
    : _baseDirectory = baseDirectory ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _baseDirectory;

  Future<Directory> _directory() async {
    final base = await _baseDirectory();
    return Directory(p.join(base.path, 'upload_history')).create(recursive: true);
  }

  Future<UploadHistory> open({required String watchFolder, required String linkId}) async {
    final name = sha1.convert(utf8.encode('$linkId|$watchFolder')).toString();
    final file = File(p.join((await _directory()).path, '$name.jsonl'));
    final known = <String>{};
    if (await file.exists()) {
      final content = utf8.decode(await file.readAsBytes(), allowMalformed: true);
      for (final line in const LineSplitter().convert(content)) {
        try {
          final value = jsonDecode(line);
          if (value is String) {
            known.add(value);
          }
        } on FormatException {
          // A crash can leave a half-written line. That file is simply offered again.
        }
      }
    }
    return UploadHistory._(file, known);
  }

  /// Identifies the folder, event and file filters that were watched last.
  Future<String?> readLastSession() async {
    final file = File(p.join((await _directory()).path, 'last_session'));
    return await file.exists() ? file.readAsString() : null;
  }

  Future<void> writeLastSession(String session) async {
    final file = File(p.join((await _directory()).path, 'last_session'));
    await file.writeAsString(session, flush: true);
  }

  Future<File> _watchingFile() async => File(p.join((await _directory()).path, 'watching'));

  /// Whether the user left the watching switched on, so that the next app start continues it.
  Future<bool> readWatching() async => (await _watchingFile()).exists();

  Future<void> writeWatching(bool watching) async {
    final file = await _watchingFile();
    if (watching) {
      await file.create();
    } else if (await file.exists()) {
      await file.delete();
    }
  }
}

class UploadHistory {
  UploadHistory._(this._file, this._known);

  final File _file;
  final Set<String> _known;
  Future<void> _lastWrite = Future<void>.value();

  bool contains(String fingerprint) => _known.contains(fingerprint);

  Future<void> addAll(Iterable<String> fingerprints) {
    final added = fingerprints.where(_known.add).toList();
    if (added.isEmpty) {
      return Future<void>.value();
    }
    // The leading line break closes a line that a crash may have left unfinished.
    final lines = '\n${added.map(jsonEncode).join('\n')}\n';
    final write = _lastWrite.then(
      (_) => _file.writeAsString(lines, mode: FileMode.append, flush: true),
    );
    _lastWrite = write.then((_) {}, onError: (_) {});
    return write;
  }
}
