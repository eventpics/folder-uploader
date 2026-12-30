import 'package:eventpics_folder_uploader/app/app_controller.dart';
import 'package:eventpics_folder_uploader/features/settings/settings_page.dart';
import 'package:eventpics_folder_uploader/features/status/status_screen.dart';
import 'package:flutter/material.dart';
import 'package:eventpics_folder_uploader/l10n/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.controller, required this.onLocaleChanged});

  final AppController? controller;
  final ValueChanged<Locale?> onLocaleChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AppController _controller = widget.controller ?? AppController();
  late final StatusScreen _statusScreen;

  @override
  void initState() {
    super.initState();
    _statusScreen = StatusScreen(
      controller: _controller,
      onLocaleChanged: widget.onLocaleChanged,
    );
    _controller.initialize().then((_) {
      if (!mounted) {
        return;
      }
      setState(() {});
      final languageCode = _controller.settings.languageCode;
      if (languageCode != null && languageCode.isNotEmpty) {
        widget.onLocaleChanged(Locale(languageCode));
      }
      _controller.resumeWatching();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (!_controller.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(height: 32,),
              Center(
                child: Image.asset(
                  'assets/app_icon.png',
                  fit: BoxFit.contain,
                  width: 128,
                  height: 128,
                  errorBuilder: (_, __, ___) => const Icon(Icons.photo_camera, size: 48),
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.appTitle, textAlign: TextAlign.center),
              Divider(),
              ListTile(
                leading: const Icon(Icons.settings),
                title: Text(l10n.drawerSettings),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsPage(
                        controller: _controller,
                        onLocaleChanged: widget.onLocaleChanged,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: _statusScreen,
            ),
          ),
        ),
      ),
    );
  }
}
