import 'package:eventpics_folder_uploader/core/settings/app_settings.dart';
import 'package:eventpics_folder_uploader/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// What is uploaded from where to where.
class SetupSummary extends StatelessWidget {
  const SetupSummary(this.settings, {super.key});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasAlbum = (settings.albumId ?? '').isNotEmpty;
    return Column(
      children: [
        _row(l10n.summaryEvent, settings.eventTitle ?? settings.linkId ?? ''),
        if (hasAlbum) _row(l10n.summaryAlbum, settings.albumTitle ?? settings.albumId!),
        _row(l10n.summaryFolder, settings.watchFolder ?? ''),
        _row(
          l10n.summaryFiles,
          [
            if (settings.includePhotos) l10n.photos,
            if (settings.includeVideos) l10n.videos,
            settings.includeSubfolders ? l10n.withSubfolders : l10n.withoutSubfolders,
          ].join(', '),
        ),
      ],
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 96, child: Text(label, style: const TextStyle(color: Colors.black54))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
