import 'package:eventpics_folder_uploader/app/app_controller.dart';
import 'package:eventpics_folder_uploader/l10n/app_localizations.dart';
import 'package:eventpics_folder_uploader/l10n/language_names.dart';
import 'package:flutter/material.dart';

class LanguageSettingsPage extends StatefulWidget {
  const LanguageSettingsPage({
    super.key,
    required this.controller,
    required this.onLocaleChanged,
  });

  final AppController controller;
  final ValueChanged<Locale?> onLocaleChanged;

  @override
  State<LanguageSettingsPage> createState() => _LanguageSettingsPageState();
}

class _LanguageSettingsPageState extends State<LanguageSettingsPage> {
  String? _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = widget.controller.settings.languageCode;
  }

  Future<void> _saveLanguage(String languageCode) async {
    await widget.controller.saveSettings(
      widget.controller.settings.copyWith(languageCode: languageCode),
    );
    widget.onLocaleChanged(Locale(languageCode));
    setState(() {
      _selectedLanguage = languageCode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectedLanguage = _selectedLanguage ?? Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.language)),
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
                  child: Column(
                    children: [
                      for (final MapEntry(key: code, value: name) in languageNames.entries)
                        RadioListTile<String>(
                          value: code,
                          groupValue: selectedLanguage,
                          title: Text(name),
                          onChanged: (value) {
                            if (value != null) {
                              _saveLanguage(value);
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
