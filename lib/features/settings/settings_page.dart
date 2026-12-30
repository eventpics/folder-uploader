import 'package:eventpics_folder_uploader/app/app_controller.dart';
import 'package:eventpics_folder_uploader/features/settings/autostart_tile.dart';
import 'package:eventpics_folder_uploader/features/settings/language_settings_page.dart';
import 'package:eventpics_folder_uploader/features/settings/setup_settings_page.dart';
import 'package:eventpics_folder_uploader/l10n/app_localizations.dart';
import 'package:eventpics_folder_uploader/l10n/language_names.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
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
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SingleChildScrollView(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(l10n.language),
                    subtitle: Text(
                      languageNames[Localizations.localeOf(context).languageCode] ?? '',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LanguageSettingsPage(
                            controller: controller,
                            onLocaleChanged: onLocaleChanged,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.tune),
                    title: Text(l10n.setupTitle),
                    subtitle: Text(l10n.setupSubtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SetupSettingsPage(
                            controller: controller,
                            onLocaleChanged: onLocaleChanged,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const AutostartTile(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
