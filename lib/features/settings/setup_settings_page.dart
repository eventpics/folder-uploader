import 'package:eventpics_folder_uploader/app/app_controller.dart';
import 'package:eventpics_folder_uploader/features/setup/setup_screen.dart';
import 'package:eventpics_folder_uploader/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class SetupSettingsPage extends StatelessWidget {
  const SetupSettingsPage({
    super.key,
    required this.controller,
    required this.onLocaleChanged,
  });

  final AppController controller;
  final ValueChanged<Locale?> onLocaleChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.setupTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: SetupScreen(
              controller: controller,
              onLocaleChanged: onLocaleChanged,
            ),
          ),
        ),
      ),
    );
  }
}
