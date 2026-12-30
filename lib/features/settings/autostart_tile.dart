import 'package:eventpics_folder_uploader/core/platform/system_integration.dart';
import 'package:eventpics_folder_uploader/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Hidden where the system does not support it.
class AutostartTile extends StatefulWidget {
  const AutostartTile({super.key, this.system = const SystemIntegration()});

  final SystemIntegration system;

  @override
  State<AutostartTile> createState() => _AutostartTileState();
}

class _AutostartTileState extends State<AutostartTile> {
  bool? _enabled;

  @override
  void initState() {
    super.initState();
    _update(widget.system.isAutostartEnabled());
  }

  Future<void> _update(Future<bool?> state) async {
    final enabled = await state;
    if (mounted) {
      setState(() => _enabled = enabled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled;
    if (enabled == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: SwitchListTile(
          secondary: const Icon(Icons.power_settings_new),
          title: Text(l10n.autostartTitle),
          subtitle: Text(l10n.autostartSubtitle),
          value: enabled,
          onChanged: (value) => _update(widget.system.setAutostart(value)),
        ),
      ),
    );
  }
}
