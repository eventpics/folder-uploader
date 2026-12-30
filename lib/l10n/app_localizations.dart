import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'EventPics Folder Uploader'**
  String get appTitle;

  /// No description provided for @tabStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get tabStatus;

  /// No description provided for @drawerSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get drawerSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get setupTitle;

  /// No description provided for @setupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Folder, API key and event'**
  String get setupSubtitle;

  /// No description provided for @watchFolderLabel.
  ///
  /// In en, this message translates to:
  /// **'Watch folder'**
  String get watchFolderLabel;

  /// No description provided for @chooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get chooseFolder;

  /// No description provided for @includeSubfolders.
  ///
  /// In en, this message translates to:
  /// **'Include subfolders'**
  String get includeSubfolders;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @videos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get videos;

  /// No description provided for @apiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get apiKeyLabel;

  /// No description provided for @targetEvent.
  ///
  /// In en, this message translates to:
  /// **'Target event'**
  String get targetEvent;

  /// No description provided for @targetAlbumOptional.
  ///
  /// In en, this message translates to:
  /// **'Target album (optional)'**
  String get targetAlbumOptional;

  /// No description provided for @loadEvents.
  ///
  /// In en, this message translates to:
  /// **'Load events'**
  String get loadEvents;

  /// No description provided for @watchingStatus.
  ///
  /// In en, this message translates to:
  /// **'Watching status'**
  String get watchingStatus;

  /// No description provided for @watchingPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get watchingPaused;

  /// No description provided for @watchingActive.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get watchingActive;

  /// No description provided for @startWatching.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startWatching;

  /// No description provided for @pauseWatching.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseWatching;

  /// No description provided for @queueCounters.
  ///
  /// In en, this message translates to:
  /// **'Queue counters'**
  String get queueCounters;

  /// No description provided for @queued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get queued;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get uploading;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @lastItems.
  ///
  /// In en, this message translates to:
  /// **'Last uploads'**
  String get lastItems;

  /// No description provided for @noItems.
  ///
  /// In en, this message translates to:
  /// **'No uploads yet'**
  String get noItems;

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorPrefix;

  /// No description provided for @saveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save settings'**
  String get saveSettings;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSaved;

  /// No description provided for @fetchEventsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load events'**
  String get fetchEventsFailed;

  /// No description provided for @setupIncompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup not completed'**
  String get setupIncompleteTitle;

  /// No description provided for @retryFailed.
  ///
  /// In en, this message translates to:
  /// **'Retry failed'**
  String get retryFailed;

  /// No description provided for @statusAutoRetryAt.
  ///
  /// In en, this message translates to:
  /// **'auto retry at {time}'**
  String statusAutoRetryAt(Object time);

  /// No description provided for @statusMaxRetriesReached.
  ///
  /// In en, this message translates to:
  /// **'max retries reached'**
  String get statusMaxRetriesReached;

  /// No description provided for @errorMissingSetup.
  ///
  /// In en, this message translates to:
  /// **'Missing watch folder, API key, or target event.'**
  String get errorMissingSetup;

  /// No description provided for @errorWatchFolderMissing.
  ///
  /// In en, this message translates to:
  /// **'Watch folder does not exist.'**
  String get errorWatchFolderMissing;

  /// No description provided for @errorWatchFolderNoAccess.
  ///
  /// In en, this message translates to:
  /// **'No access to watch folder. Please reselect the folder.'**
  String get errorWatchFolderNoAccess;

  /// No description provided for @errorNoFileTypesSelected.
  ///
  /// In en, this message translates to:
  /// **'No file types selected.'**
  String get errorNoFileTypesSelected;

  /// No description provided for @errorMissingApiKey.
  ///
  /// In en, this message translates to:
  /// **'Missing API key. Please enter your API key.'**
  String get errorMissingApiKey;

  /// No description provided for @errorApiKeyDisabled.
  ///
  /// In en, this message translates to:
  /// **'The API key is disabled.'**
  String get errorApiKeyDisabled;

  /// No description provided for @errorApiKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid API key. Please check your key.'**
  String get errorApiKeyInvalid;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorServerTryLater.
  ///
  /// In en, this message translates to:
  /// **'EventPics server error. Please try again later.'**
  String get errorServerTryLater;

  /// No description provided for @errorApiConnection.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the API. Please check your internet connection.'**
  String get errorApiConnection;

  /// No description provided for @errorLoadEventsCheckInput.
  ///
  /// In en, this message translates to:
  /// **'Could not load events. Please check your input.'**
  String get errorLoadEventsCheckInput;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @existingFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Files already in the folder'**
  String get existingFilesTitle;

  /// No description provided for @existingFilesBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{There is 1 file in this folder that has not been uploaded to this event yet. Upload it too?} other{There are {count} files in this folder that have not been uploaded to this event yet. Upload them too?}}'**
  String existingFilesBody(int count);

  /// No description provided for @existingFilesUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload existing files too'**
  String get existingFilesUpload;

  /// No description provided for @existingFilesSkip.
  ///
  /// In en, this message translates to:
  /// **'Only new files'**
  String get existingFilesSkip;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @errorFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 95 MB.'**
  String get errorFileTooLarge;

  /// No description provided for @errorFileNotReady.
  ///
  /// In en, this message translates to:
  /// **'The file is still being written.'**
  String get errorFileNotReady;

  /// No description provided for @autostartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with the computer'**
  String get autostartTitle;

  /// No description provided for @autostartSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Opens the app after you log in. If it was watching before, it continues by itself.'**
  String get autostartSubtitle;

  /// No description provided for @storageFullTitle.
  ///
  /// In en, this message translates to:
  /// **'The storage of the event is full'**
  String get storageFullTitle;

  /// No description provided for @storageFullBody.
  ///
  /// In en, this message translates to:
  /// **'The files are waiting and will be uploaded as soon as there is room again.'**
  String get storageFullBody;

  /// No description provided for @retryNow.
  ///
  /// In en, this message translates to:
  /// **'Try again now'**
  String get retryNow;

  /// No description provided for @freeStorage.
  ///
  /// In en, this message translates to:
  /// **'Free storage: {size}'**
  String freeStorage(Object size);

  /// No description provided for @freeStorageLow.
  ///
  /// In en, this message translates to:
  /// **'Only {size} of storage left'**
  String freeStorageLow(Object size);

  /// No description provided for @apiKeyEndsWith.
  ///
  /// In en, this message translates to:
  /// **'Ends in {end}'**
  String apiKeyEndsWith(Object end);

  /// No description provided for @summaryEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get summaryEvent;

  /// No description provided for @summaryAlbum.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get summaryAlbum;

  /// No description provided for @summaryFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get summaryFolder;

  /// No description provided for @summaryFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get summaryFiles;

  /// No description provided for @withSubfolders.
  ///
  /// In en, this message translates to:
  /// **'with subfolders'**
  String get withSubfolders;

  /// No description provided for @withoutSubfolders.
  ///
  /// In en, this message translates to:
  /// **'without subfolders'**
  String get withoutSubfolders;

  /// No description provided for @errorEventMissing.
  ///
  /// In en, this message translates to:
  /// **'The chosen event was not found. Please choose another one in the setup.'**
  String get errorEventMissing;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'pt',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
