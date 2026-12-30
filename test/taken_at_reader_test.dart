import 'dart:io';

import 'package:eventpics_folder_uploader/core/metadata/taken_at_reader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the EXIF offset when there is one', () {
    expect(
      TakenAtReader.parse('2026:06:20 18:30:05', '+02:00'),
      DateTime.utc(2026, 6, 20, 16, 30, 5),
    );
    expect(
      TakenAtReader.parse('2026:06:20 18:30:05', '-04:30'),
      DateTime.utc(2026, 6, 20, 23, 0, 5),
    );
  });

  test('reads the time as local without an offset', () {
    expect(TakenAtReader.parse('2026:06:20 18:30:05', null), DateTime(2026, 6, 20, 18, 30, 5));
  });

  test('rejects missing, invalid and future dates', () {
    final now = DateTime(2026, 12, 30);
    for (final value in [null, '', '0000:00:00 00:00:00', '2026:13:01 10:00:00', '2027:03:01 10:00:00']) {
      expect(TakenAtReader.parse(value, null, now: now), isNull, reason: '$value');
    }
  });

  test('a file without EXIF gives null instead of an error', () async {
    final dir = await Directory.systemTemp.createTemp('taken_at');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/a.jpg')..writeAsBytesSync(List.filled(2000, 7));
    expect(await const TakenAtReader().read(file), isNull);
  });
}
