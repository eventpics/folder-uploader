import 'package:eventpics_folder_uploader/core/format_bytes.dart';
import 'package:eventpics_folder_uploader/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

const _lowStorageBytes = 500 * 1024 * 1024;

/// Free storage of an event, as a warning when it runs low. Shows nothing when it is unknown.
class FreeStorageText extends StatelessWidget {
  const FreeStorageText(this.freeBytes, {super.key});

  final int? freeBytes;

  @override
  Widget build(BuildContext context) {
    final bytes = freeBytes;
    if (bytes == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final size = formatBytes(bytes, l10n.localeName);
    if (bytes >= _lowStorageBytes) {
      return Text(l10n.freeStorage(size));
    }
    final color = Theme.of(context).colorScheme.error;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.warning_amber, size: 18, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            l10n.freeStorageLow(size),
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
