import 'package:eventpics_folder_uploader/app/app_controller.dart';
import 'package:eventpics_folder_uploader/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

Future<void> startWatchingWithPrompt(BuildContext context, AppController controller) async {
  await controller.startWatching(
    askExistingFiles: (count) async {
      if (!context.mounted) {
        return null;
      }
      return showDialog<ExistingFilesChoice>(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return AlertDialog(
            title: Text(l10n.existingFilesTitle),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Text(l10n.existingFilesBody(count)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(ExistingFilesChoice.upload),
                child: Text(l10n.existingFilesUpload),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(ExistingFilesChoice.skip),
                child: Text(l10n.existingFilesSkip),
              ),
            ],
          );
        },
      );
    },
  );
}
