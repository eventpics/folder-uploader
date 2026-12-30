import 'package:intl/intl.dart';

String formatBytes(int bytes, String locale) {
  const mb = 1024 * 1024;
  const gb = 1024 * mb;
  return bytes >= gb
      ? '${NumberFormat('#,##0.0', locale).format(bytes / gb)} GB'
      : '${NumberFormat('#,##0', locale).format(bytes ~/ mb)} MB';
}
