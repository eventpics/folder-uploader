// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'EventPics Folder Uploader';

  @override
  String get tabStatus => 'Status';

  @override
  String get drawerSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get setupTitle => 'Setup';

  @override
  String get setupSubtitle => 'Folder, API key and event';

  @override
  String get watchFolderLabel => 'Watch folder';

  @override
  String get chooseFolder => 'Choose folder';

  @override
  String get includeSubfolders => 'Include subfolders';

  @override
  String get photos => 'Photos';

  @override
  String get videos => 'Videos';

  @override
  String get apiKeyLabel => 'API key';

  @override
  String get targetEvent => 'Target event';

  @override
  String get targetAlbumOptional => 'Target album (optional)';

  @override
  String get loadEvents => 'Load events';

  @override
  String get watchingStatus => 'Watching status';

  @override
  String get watchingPaused => 'Paused';

  @override
  String get watchingActive => 'Watching';

  @override
  String get startWatching => 'Start';

  @override
  String get pauseWatching => 'Pause';

  @override
  String get queueCounters => 'Queue counters';

  @override
  String get queued => 'Queued';

  @override
  String get uploading => 'Uploading';

  @override
  String get done => 'Done';

  @override
  String get failed => 'Failed';

  @override
  String get lastItems => 'Last uploads';

  @override
  String get noItems => 'No uploads yet';

  @override
  String get errorPrefix => 'Error';

  @override
  String get saveSettings => 'Save settings';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get fetchEventsFailed => 'Could not load events';

  @override
  String get setupIncompleteTitle => 'Setup not completed';

  @override
  String get retryFailed => 'Retry failed';

  @override
  String statusAutoRetryAt(Object time) {
    return 'auto retry at $time';
  }

  @override
  String get statusMaxRetriesReached => 'max retries reached';

  @override
  String get errorMissingSetup =>
      'Missing watch folder, API key, or target event.';

  @override
  String get errorWatchFolderMissing => 'Watch folder does not exist.';

  @override
  String get errorWatchFolderNoAccess =>
      'No access to watch folder. Please reselect the folder.';

  @override
  String get errorNoFileTypesSelected => 'No file types selected.';

  @override
  String get errorMissingApiKey =>
      'Missing API key. Please enter your API key.';

  @override
  String get errorApiKeyDisabled => 'The API key is disabled.';

  @override
  String get errorApiKeyInvalid => 'Invalid API key. Please check your key.';

  @override
  String get errorTooManyRequests =>
      'Too many requests. Please wait and try again.';

  @override
  String get errorServerTryLater =>
      'EventPics server error. Please try again later.';

  @override
  String get errorApiConnection =>
      'Could not reach the API. Please check your internet connection.';

  @override
  String get errorLoadEventsCheckInput =>
      'Could not load events. Please check your input.';

  @override
  String get language => 'Language';

  @override
  String get existingFilesTitle => 'Files already in the folder';

  @override
  String existingFilesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'There are $count files in this folder that have not been uploaded to this event yet. Upload them too?',
      one:
          'There is 1 file in this folder that has not been uploaded to this event yet. Upload it too?',
    );
    return '$_temp0';
  }

  @override
  String get existingFilesUpload => 'Upload existing files too';

  @override
  String get existingFilesSkip => 'Only new files';

  @override
  String get cancel => 'Cancel';

  @override
  String get errorFileTooLarge => 'The file is larger than 95 MB.';

  @override
  String get errorFileNotReady => 'The file is still being written.';

  @override
  String get autostartTitle => 'Start with the computer';

  @override
  String get autostartSubtitle =>
      'Opens the app after you log in. If it was watching before, it continues by itself.';

  @override
  String get storageFullTitle => 'The storage of the event is full';

  @override
  String get storageFullBody =>
      'The files are waiting and will be uploaded as soon as there is room again.';

  @override
  String get retryNow => 'Try again now';

  @override
  String freeStorage(Object size) {
    return 'Free storage: $size';
  }

  @override
  String freeStorageLow(Object size) {
    return 'Only $size of storage left';
  }

  @override
  String apiKeyEndsWith(Object end) {
    return 'Ends in $end';
  }

  @override
  String get summaryEvent => 'Event';

  @override
  String get summaryAlbum => 'Album';

  @override
  String get summaryFolder => 'Folder';

  @override
  String get summaryFiles => 'Files';

  @override
  String get withSubfolders => 'with subfolders';

  @override
  String get withoutSubfolders => 'without subfolders';

  @override
  String get errorEventMissing =>
      'The chosen event was not found. Please choose another one in the setup.';
}
