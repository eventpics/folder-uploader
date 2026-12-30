import 'package:eventpics_folder_uploader/app/app_controller.dart';
import 'package:eventpics_folder_uploader/core/queue/upload_queue_repository.dart';
import 'package:eventpics_folder_uploader/features/free_storage_text.dart';
import 'package:eventpics_folder_uploader/features/status/setup_summary.dart';
import 'package:eventpics_folder_uploader/features/status/start_watching.dart';
import 'package:eventpics_folder_uploader/features/settings/setup_settings_page.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:eventpics_folder_uploader/l10n/app_localizations.dart';

class StatusScreen extends StatelessWidget {
  const StatusScreen({
    super.key,
    required this.controller,
    required this.onLocaleChanged,
  });

  final AppController controller;
  final ValueChanged<Locale?> onLocaleChanged;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final counters = controller.counters;
        final items = controller.recentItems;
        final watchingColor = controller.isWatching ? Colors.green : Colors.orange;

        return ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (_isFolderError(controller.lastError)) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _localizedControllerError(controller.lastError, l10n),
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                      ),
                      const SizedBox(height: 12),
                      _actionButton(
                        FilledButton(
                          onPressed: () async {
                            final folder =
                                await FilePicker.platform.getDirectoryPath(
                                  dialogTitle: l10n.chooseFolder,
                                  lockParentWindow: true,
                                );
                            if (folder == null) {
                              return;
                            }

                            await controller.saveSettings(
                              controller.settings.copyWith(watchFolder: folder),
                            );
                          },
                          child: Text(l10n.chooseFolder),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (controller.lastError == errEventMissing) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.errorEventMissing,
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                      ),
                      const SizedBox(height: 12),
                      _actionButton(
                        FilledButton(
                          onPressed: () => _openSetup(context),
                          child: Text(l10n.setupTitle),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (controller.isWaitingForStorage) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.storageFullTitle,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(l10n.storageFullBody),
                      const SizedBox(height: 12),
                      _actionButton(
                        FilledButton(
                          onPressed: controller.retryFailedNow,
                          child: Text(l10n.retryNow),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (!controller.isSetupComplete)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.setupIncompleteTitle,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      _actionButton(
                        FilledButton(
                          onPressed: () => _openSetup(context),
                          child: Text(l10n.setupTitle),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.sync, color: watchingColor),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.watchingStatus,
                                  style: TextStyle(
                                    color: watchingColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  controller.isWatching
                                      ? l10n.watchingActive
                                      : l10n.watchingPaused,
                                  style: TextStyle(color: watchingColor),
                                ),
                                FreeStorageText(controller.freeBytes),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(36, 8, 0, 0),
                        child: SetupSummary(controller.settings),
                      ),
                      const SizedBox(height: 12),
                      _actionButton(
                        FilledButton(
                          onPressed: controller.isStarting
                              ? null
                              : () async {
                                  if (controller.isWatching) {
                                    await controller.pauseWatching();
                                  } else {
                                    await startWatchingWithPrompt(context, controller);
                                  }
                                },
                          child: Text(
                            controller.isWatching
                                ? l10n.pauseWatching
                                : l10n.startWatching,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              l10n.queueCounters,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _CounterChip(label: l10n.queued, value: counters.queued),
                _CounterChip(label: l10n.uploading, value: counters.uploading),
                _CounterChip(label: l10n.done, value: counters.done),
                _CounterChip(label: l10n.failed, value: counters.failed),
              ],
            ),
            if (controller.hasFailedUploads) ...[
              const SizedBox(height: 12),
              _actionButton(
                FilledButton.icon(
                  onPressed: () async {
                    await controller.retryFailedNow();
                  },
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retryFailed),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(l10n.lastItems, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.noItems),
                ),
              )
            else
              ...items.map((item) => _itemCard(item, l10n)),
          ],
        );
      },
    );
  }

  void _openSetup(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            SetupSettingsPage(controller: controller, onLocaleChanged: onLocaleChanged),
      ),
    );
  }

  Widget _itemCard(UploadQueueItem item, AppLocalizations l10n) {
    final statusColor = _statusColor(item.status);
    final statusIcon = _statusIcon(item.status);

    return Card(
      child: ListTile(
        leading: Icon(statusIcon, color: statusColor),
        title: Text(item.filename),
        subtitle: Text(
          _statusLabel(item, l10n),
          style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
        ),
        trailing: Text('${item.updatedAt.hour.toString().padLeft(2, '0')}:${item.updatedAt.minute.toString().padLeft(2, '0')}'),
      ),
    );
  }

  String _statusLabel(UploadQueueItem item, AppLocalizations l10n) {
    final status = switch (item.status) {
      UploadStatus.queued => l10n.queued,
      UploadStatus.uploading => l10n.uploading,
      UploadStatus.done => l10n.done,
      UploadStatus.failed => l10n.failed,
    };

    final error = _localizedControllerError(item.lastError, l10n);
    var result = status;
    final retryAt = item.nextRetryAt;
    if (retryAt != null) {
      final hh = retryAt.hour.toString().padLeft(2, '0');
      final mm = retryAt.minute.toString().padLeft(2, '0');
      result = '$status (${l10n.statusAutoRetryAt('$hh:$mm')})';
    } else if (item.status == UploadStatus.failed && item.attempts >= 10) {
      result = '$status (${l10n.statusMaxRetriesReached})';
    }
    return error.isEmpty ? result : '$result: $error';
  }

  bool _isFolderError(String? value) {
    if (value == null || value.isEmpty) {
      return false;
    }
    if (value == 'err_watch_folder_no_access' || value == 'err_watch_folder_missing') {
      return true;
    }
    final normalized = value.toLowerCase();
    return normalized.contains('no access to watch folder') ||
        normalized.contains('operation not permitted') ||
        normalized.contains('pathaccessexception');
  }

  String _localizedControllerError(String? value, AppLocalizations l10n) {
    if (value == null || value.isEmpty) {
      return '';
    }
    if (value == 'err_missing_setup') {
      return l10n.errorMissingSetup;
    }
    if (value == 'err_watch_folder_missing') {
      return l10n.errorWatchFolderMissing;
    }
    if (value == 'err_watch_folder_no_access') {
      return l10n.errorWatchFolderNoAccess;
    }
    if (value == 'err_file_too_large') {
      return l10n.errorFileTooLarge;
    }
    if (value == 'err_file_not_ready') {
      return l10n.errorFileNotReady;
    }
    if (value == 'err_storage_full') {
      return l10n.storageFullTitle;
    }
    if (value == 'err_connection') {
      return l10n.errorApiConnection;
    }
    if (value == 'err_no_file_types_selected') {
      return l10n.errorNoFileTypesSelected;
    }
    return value;
  }

  Color _statusColor(UploadStatus status) {
    switch (status) {
      case UploadStatus.queued:
        return Colors.blueGrey;
      case UploadStatus.uploading:
        return Colors.blue;
      case UploadStatus.done:
        return Colors.green;
      case UploadStatus.failed:
        return Colors.red;
    }
  }

  IconData _statusIcon(UploadStatus status) {
    switch (status) {
      case UploadStatus.queued:
        return Icons.schedule;
      case UploadStatus.uploading:
        return Icons.upload;
      case UploadStatus.done:
        return Icons.check_circle;
      case UploadStatus.failed:
        return Icons.error;
    }
  }

  Widget _actionButton(Widget button) {
    return Align(
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 220),
        child: IntrinsicWidth(child: button),
      ),
    );
  }
}

class _CounterChip extends StatelessWidget {
  const _CounterChip({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text('$label: $value'),
    );
  }
}
