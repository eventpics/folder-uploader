import 'dart:math';

import 'package:eventpics_folder_uploader/features/free_storage_text.dart';
import 'package:eventpics_folder_uploader/app/app_controller.dart';
import 'package:eventpics_folder_uploader/core/settings/app_settings.dart';
import 'package:eventpics_folder_uploader/core/uploader/eventpics_models.dart';
import 'package:eventpics_folder_uploader/features/status/start_watching.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:eventpics_folder_uploader/l10n/app_localizations.dart';

const _contentWidth = 500.0;

class SetupScreen extends StatefulWidget {
  const SetupScreen({
    super.key,
    required this.controller,
    required this.onLocaleChanged,
  });

  final AppController controller;
  final ValueChanged<Locale?> onLocaleChanged;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _apiKeyController = TextEditingController();
  final _linkIdController = TextEditingController();

  bool _includeSubfolders = true;
  bool _includePhotos = true;
  bool _includeVideos = true;
  bool _isLoadingEvents = false;

  String? _watchFolder;
  String? _selectedAlbumId;
  String? _selectedLanguageCode;
  String? _lastError;

  List<EventpicsEvent> _events = const [];

  @override
  void initState() {
    super.initState();
    final settings = widget.controller.settings;
    _applySettings(settings);
    _loadEventsOnStart();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _linkIdController.dispose();
    super.dispose();
  }

  void _applySettings(AppSettings settings) {
    _watchFolder = settings.watchFolder;
    _includeSubfolders = settings.includeSubfolders;
    _includePhotos = settings.includePhotos;
    _includeVideos = settings.includeVideos;
    _apiKeyController.text = settings.apiKey ?? '';
    _linkIdController.text = settings.linkId ?? '';
    _selectedAlbumId = settings.albumId;
    _selectedLanguageCode = settings.languageCode;
  }

  Future<void> _chooseFolder() async {
    try {
      final folder = await FilePicker.platform.getDirectoryPath(
        dialogTitle: AppLocalizations.of(context).chooseFolder,
        lockParentWindow: true,
      );
      if (folder == null) {
        return;
      }

      setState(() {
        _watchFolder = folder;
        _lastError = null;
      });
    } catch (error) {
      setState(() {
        _lastError = AppLocalizations.of(context).errorWatchFolderNoAccess;
      });
    }
  }

  Future<void> _fetchEvents() async {
    final apiKey = _apiKeyController.text.trim().isNotEmpty
        ? _apiKeyController.text.trim()
        : (widget.controller.settings.apiKey ?? '');
    if (apiKey.isEmpty) {
      return;
    }

    setState(() {
      _isLoadingEvents = true;
      _lastError = null;
    });

    try {
      final events = await widget.controller.apiClient.fetchEventsAndAlbums(apiKey: apiKey);
      widget.controller.updateEvents(events);
      setState(() {
        _events = events;
        final currentLinkId = _linkIdController.text.trim();
        if (_events.isEmpty) {
          _linkIdController.text = '';
          _selectedAlbumId = null;
          return;
        }

        final hasCurrentEvent = _events.any((event) => event.linkId == currentLinkId);
        if (!hasCurrentEvent) {
          _linkIdController.text = _events.first.linkId;
        }

        final selectedEvent = _events.firstWhere(
          (event) => event.linkId == _linkIdController.text.trim(),
          orElse: () => _events.first,
        );
        final hasCurrentAlbum = selectedEvent.albums.any(
          (album) => album.id == _selectedAlbumId,
        );
        if (!hasCurrentAlbum) {
          _selectedAlbumId = null;
        }
      });
    } catch (error) {
      setState(() {
        _lastError = _friendlyFetchEventsError(error);
      });
    } finally {
      setState(() {
        _isLoadingEvents = false;
      });
    }
  }

  Future<void> _loadEventsOnStart() async {
    final hasApiKey = (widget.controller.settings.apiKey ?? '').isNotEmpty;
    if (!hasApiKey) {
      return;
    }
    await _fetchEvents();
  }

  String _friendlyFetchEventsError(Object error) {
    final l10n = AppLocalizations.of(context);
    if (error is DioException) {
      final status = error.response?.statusCode;
      final apiError = _extractApiError(error.response?.data).toLowerCase();

      if (status == 400) {
        return l10n.errorMissingApiKey;
      }

      if (status == 401 || status == 403) {
        if (apiError.contains('disabled')) {
          return l10n.errorApiKeyDisabled;
        }
        return l10n.errorApiKeyInvalid;
      }

      if (status == 429) {
        return l10n.errorTooManyRequests;
      }

      if (status != null && status >= 500) {
        return l10n.errorServerTryLater;
      }

      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout) {
        return l10n.errorApiConnection;
      }
    }

    return l10n.errorLoadEventsCheckInput;
  }

  String _extractApiError(dynamic data) {
    if (data is Map<String, dynamic>) {
      final value = data['error'] ?? data['message'];
      return value?.toString() ?? '';
    }
    return data?.toString() ?? '';
  }

  Future<void> _saveSettings() async {
    final enteredApiKey = _apiKeyController.text.trim();
    final effectiveApiKey = enteredApiKey.isNotEmpty
        ? enteredApiKey
        : widget.controller.settings.apiKey;

    final linkId = _linkIdController.text.trim();
    final event = _selectedEvent();
    final previous = widget.controller.settings;
    final settings = AppSettings(
      watchFolder: _watchFolder,
      includeSubfolders: _includeSubfolders,
      includePhotos: _includePhotos,
      includeVideos: _includeVideos,
      apiKey: effectiveApiKey,
      linkId: linkId,
      // Without a connection the events are not loaded, but then nothing else can be chosen either.
      eventTitle: event?.title ?? (linkId == previous.linkId ? previous.eventTitle : null),
      albumId: _selectedAlbumId,
      albumTitle:
          event?.albumTitle(_selectedAlbumId) ??
          (_selectedAlbumId == previous.albumId ? previous.albumTitle : null),
      languageCode: _selectedLanguageCode,
    );

    final wasWatching = widget.controller.isWatching;
    await widget.controller.saveSettings(settings);
    if (!mounted) {
      return;
    }
    setState(() {
      _apiKeyController.text = effectiveApiKey ?? '';
    });
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).settingsSaved)),
    );
    if (wasWatching && !widget.controller.isWatching) {
      await startWatchingWithPrompt(context, widget.controller);
    }
  }

  EventpicsEvent? _selectedEvent() {
    for (final event in _events) {
      if (event.linkId == _linkIdController.text.trim()) {
        return event;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectedEvent = _selectedEvent();
    final availableAlbums = selectedEvent?.albums ?? const <EventpicsAlbum>[];
    final selectedLinkId = _events.any(
      (event) => event.linkId == _linkIdController.text.trim(),
    )
        ? _linkIdController.text.trim()
        : null;
    final selectedAlbumId = availableAlbums.any((album) => album.id == _selectedAlbumId)
        ? _selectedAlbumId
        : null;

    return Column(
      children: [
        Expanded(
          // The list takes the whole width, so that its scrollbar is at the edge of the window.
          child: LayoutBuilder(
            builder: (context, constraints) => ListView(
              padding: EdgeInsets.symmetric(
                horizontal: max(16, (constraints.maxWidth - _contentWidth) / 2 + 16),
                vertical: 16,
              ),
              children: [
                Text(l10n.setupTitle, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                _fieldLabel(l10n.watchFolderLabel),
                const SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(context).colorScheme.outline),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(child: Text(_watchFolder ?? '-')),
                      const SizedBox(width: 8),
                      _actionButton(
                        FilledButton(
                          onPressed: _chooseFolder,
                          child: Text(l10n.chooseFolder),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.includeSubfolders),
                  value: _includeSubfolders,
                  onChanged: (value) {
                    setState(() {
                      _includeSubfolders = value;
                    });
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.photos),
                  value: _includePhotos,
                  onChanged: (value) {
                    setState(() {
                      _includePhotos = value ?? true;
                    });
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.videos),
                  value: _includeVideos,
                  onChanged: (value) {
                    setState(() {
                      _includeVideos = value ?? true;
                    });
                  },
                ),
                const SizedBox(height: 8),
                _fieldLabel(l10n.apiKeyLabel),
                const SizedBox(height: 6),
                TextField(
                  controller: _apiKeyController,
                  obscureText: true,
                  keyboardType: TextInputType.visiblePassword,
                  enableSuggestions: false,
                  autocorrect: false,
                  decoration: const InputDecoration(),
                ),
                ValueListenableBuilder(
                  valueListenable: _apiKeyController,
                  builder: (context, value, _) {
                    final key = value.text.trim();
                    // The end of a short text would give away too much of it.
                    if (key.length < 12) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(l10n.apiKeyEndsWith(key.substring(key.length - 4))),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _actionButton(
                  FilledButton.icon(
                    onPressed: _isLoadingEvents ? null : _fetchEvents,
                    icon: _isLoadingEvents
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh),
                    label: Text(l10n.loadEvents),
                  ),
                ),
                const SizedBox(height: 12),
                _fieldLabel(l10n.targetEvent),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: selectedLinkId,
                  decoration: InputDecoration(
                    hintText: _events.isEmpty ? l10n.loadEvents : null,
                  ),
                  items: _events
                      .map(
                        (event) => DropdownMenuItem<String>(
                          value: event.linkId,
                          child: Text(event.title),
                        ),
                      )
                      .toList(),
                  onChanged: _events.isEmpty
                      ? null
                      : (value) {
                          if (value == null) {
                            return;
                          }
                          setState(() {
                            _linkIdController.text = value;
                            _selectedAlbumId = null;
                          });
                        },
                ),
                const SizedBox(height: 6),
                FreeStorageText(selectedEvent?.freeBytes),
                const SizedBox(height: 12),
                _fieldLabel(l10n.targetAlbumOptional),
                const SizedBox(height: 6),
                DropdownButtonFormField<String?>(
                  value: selectedAlbumId,
                  decoration: InputDecoration(
                    hintText: selectedEvent == null ? l10n.targetEvent : null,
                  ),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('-')),
                    ...availableAlbums.map(
                      (album) => DropdownMenuItem<String?>(
                        value: album.id,
                        child: Text(album.title),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedAlbumId = value;
                    });
                  },
                ),
                const SizedBox(height: 8),
                if (_lastError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    '${l10n.errorPrefix}: $_lastError',
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: _actionButton(
            FilledButton(
              onPressed: _saveSettings,
              child: Text(l10n.saveSettings),
            ),
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(String text) {
    return Text(text, style: const TextStyle(fontWeight: FontWeight.w600));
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
