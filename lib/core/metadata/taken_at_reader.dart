import 'dart:io';
import 'dart:isolate';

import 'package:exif/exif.dart';

/// Reads when a photo was taken from its EXIF data. Returns null when the file does not say.
class TakenAtReader {
  const TakenAtReader();

  Future<DateTime?> read(File file) async {
    final path = file.path;
    try {
      return await Isolate.run(() async {
        final tags = await readExifFromBytes(await File(path).readAsBytes(), details: false);
        return parse(
          tags['EXIF DateTimeOriginal']?.printable ?? tags['EXIF DateTimeDigitized']?.printable,
          tags['EXIF OffsetTimeOriginal']?.printable,
        );
      });
    } catch (_) {
      // Broken metadata must never block an upload.
      return null;
    }
  }

  static DateTime? parse(String? value, String? offset, {DateTime? now}) {
    final match = RegExp(r'^(\d{4}):(\d{2}):(\d{2}) (\d{2}):(\d{2}):(\d{2})').firstMatch(value ?? '');
    if (match == null) {
      return null;
    }
    final n = [for (var i = 1; i <= 6; i++) int.parse(match.group(i)!)];
    final utc = DateTime.utc(n[0], n[1], n[2], n[3], n[4], n[5]);
    // DateTime rolls invalid values over (month 13), so compare what came out.
    if (n[0] < 1990 || utc.month != n[1] || utc.day != n[2] || utc.hour != n[3]) {
      return null;
    }

    final zone = RegExp(r'^([+-])(\d{2}):(\d{2})').firstMatch(offset ?? '');
    final DateTime result;
    if (zone != null) {
      final minutes = int.parse(zone.group(2)!) * 60 + int.parse(zone.group(3)!);
      result = utc.subtract(Duration(minutes: zone.group(1) == '-' ? -minutes : minutes));
    } else {
      // Without an offset, EXIF means the local time of the camera.
      result = DateTime(n[0], n[1], n[2], n[3], n[4], n[5]);
    }
    final latest = (now ?? DateTime.now()).add(const Duration(days: 1));
    return result.isAfter(latest) ? null : result;
  }
}
