// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'EventPics Folder Uploader';

  @override
  String get tabStatus => 'Status';

  @override
  String get drawerSettings => 'Einstellungen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get setupTitle => 'Einrichtung';

  @override
  String get setupSubtitle => 'Ordner, API-Schlüssel und Event';

  @override
  String get watchFolderLabel => 'Überwachter Ordner';

  @override
  String get chooseFolder => 'Ordner wählen';

  @override
  String get includeSubfolders => 'Unterordner einbeziehen';

  @override
  String get photos => 'Fotos';

  @override
  String get videos => 'Videos';

  @override
  String get apiKeyLabel => 'API-Schlüssel';

  @override
  String get targetEvent => 'Ziel-Event';

  @override
  String get targetAlbumOptional => 'Ziel-Album (optional)';

  @override
  String get loadEvents => 'Events laden';

  @override
  String get watchingStatus => 'Überwachungsstatus';

  @override
  String get watchingPaused => 'Pausiert';

  @override
  String get watchingActive => 'Überwacht';

  @override
  String get startWatching => 'Starten';

  @override
  String get pauseWatching => 'Pausieren';

  @override
  String get queueCounters => 'Warteschlangen-Zähler';

  @override
  String get queued => 'Eingereiht';

  @override
  String get uploading => 'Lädt hoch';

  @override
  String get done => 'Erledigt';

  @override
  String get failed => 'Fehlgeschlagen';

  @override
  String get lastItems => 'Letzte Uploads';

  @override
  String get noItems => 'Noch keine Uploads';

  @override
  String get errorPrefix => 'Fehler';

  @override
  String get saveSettings => 'Einstellungen speichern';

  @override
  String get settingsSaved => 'Einstellungen gespeichert';

  @override
  String get fetchEventsFailed => 'Events konnten nicht geladen werden';

  @override
  String get setupIncompleteTitle => 'Einrichtung nicht abgeschlossen';

  @override
  String get retryFailed => 'Fehlgeschlagene erneut versuchen';

  @override
  String statusAutoRetryAt(Object time) {
    return 'Auto-Retry um $time';
  }

  @override
  String get statusMaxRetriesReached => 'Maximale Retry-Versuche erreicht';

  @override
  String get errorMissingSetup =>
      'Überwachter Ordner, API-Schlüssel oder Ziel-Event fehlt.';

  @override
  String get errorWatchFolderMissing => 'Überwachter Ordner existiert nicht.';

  @override
  String get errorWatchFolderNoAccess =>
      'Kein Zugriff auf den überwachten Ordner. Bitte Ordner erneut auswählen.';

  @override
  String get errorNoFileTypesSelected => 'Keine Dateitypen ausgewählt.';

  @override
  String get errorMissingApiKey =>
      'API-Schlüssel fehlt. Bitte API-Schlüssel eintragen.';

  @override
  String get errorApiKeyDisabled => 'Der API-Schlüssel ist deaktiviert.';

  @override
  String get errorApiKeyInvalid => 'Ungültiger API-Schlüssel. Bitte prüfen.';

  @override
  String get errorTooManyRequests =>
      'Zu viele Anfragen. Bitte kurz warten und erneut versuchen.';

  @override
  String get errorServerTryLater =>
      'Serverfehler bei EventPics. Bitte später erneut versuchen.';

  @override
  String get errorApiConnection =>
      'Keine Verbindung zur API. Bitte Internetverbindung prüfen.';

  @override
  String get errorLoadEventsCheckInput =>
      'Events konnten nicht geladen werden. Bitte Eingaben prüfen.';

  @override
  String get language => 'Sprache';

  @override
  String get existingFilesTitle => 'Im Ordner liegen schon Dateien';

  @override
  String existingFilesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'In diesem Ordner liegen $count Dateien, die noch nicht in dieses Event hochgeladen wurden. Sollen sie auch hochgeladen werden?',
      one:
          'In diesem Ordner liegt 1 Datei, die noch nicht in dieses Event hochgeladen wurde. Soll sie auch hochgeladen werden?',
    );
    return '$_temp0';
  }

  @override
  String get existingFilesUpload => 'Vorhandene auch hochladen';

  @override
  String get existingFilesSkip => 'Nur neue Dateien';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get errorFileTooLarge => 'Die Datei ist größer als 95 MB.';

  @override
  String get errorFileNotReady => 'Die Datei wird noch geschrieben.';

  @override
  String get autostartTitle => 'Mit dem Computer starten';

  @override
  String get autostartSubtitle =>
      'Öffnet die App nach der Anmeldung. War die Überwachung aktiv, läuft sie von selbst weiter.';

  @override
  String get storageFullTitle => 'Der Speicher des Events ist voll';

  @override
  String get storageFullBody =>
      'Die Dateien warten und werden hochgeladen, sobald wieder Platz ist.';

  @override
  String get retryNow => 'Jetzt erneut versuchen';

  @override
  String freeStorage(Object size) {
    return 'Freier Speicher: $size';
  }

  @override
  String freeStorageLow(Object size) {
    return 'Nur noch $size Speicher frei';
  }

  @override
  String apiKeyEndsWith(Object end) {
    return 'Endet auf $end';
  }

  @override
  String get summaryEvent => 'Event';

  @override
  String get summaryAlbum => 'Album';

  @override
  String get summaryFolder => 'Ordner';

  @override
  String get summaryFiles => 'Dateien';

  @override
  String get withSubfolders => 'mit Unterordnern';

  @override
  String get withoutSubfolders => 'ohne Unterordner';

  @override
  String get errorEventMissing =>
      'Das gewählte Event wurde nicht gefunden. Bitte wähle in der Einrichtung ein anderes.';
}
