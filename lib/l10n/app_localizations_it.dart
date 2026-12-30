// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'EventPics Folder Uploader';

  @override
  String get tabStatus => 'Stato';

  @override
  String get drawerSettings => 'Impostazioni';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get setupTitle => 'Configurazione';

  @override
  String get setupSubtitle => 'Cartella, API key ed evento';

  @override
  String get watchFolderLabel => 'Cartella monitorata';

  @override
  String get chooseFolder => 'Scegli cartella';

  @override
  String get includeSubfolders => 'Includi sottocartelle';

  @override
  String get photos => 'Foto';

  @override
  String get videos => 'Video';

  @override
  String get apiKeyLabel => 'API key';

  @override
  String get targetEvent => 'Evento di destinazione';

  @override
  String get targetAlbumOptional => 'Album di destinazione (facoltativo)';

  @override
  String get loadEvents => 'Carica eventi';

  @override
  String get watchingStatus => 'Stato del monitoraggio';

  @override
  String get watchingPaused => 'In pausa';

  @override
  String get watchingActive => 'Monitoraggio attivo';

  @override
  String get startWatching => 'Avvia';

  @override
  String get pauseWatching => 'Metti in pausa';

  @override
  String get queueCounters => 'File in coda';

  @override
  String get queued => 'In attesa';

  @override
  String get uploading => 'In caricamento';

  @override
  String get done => 'Completati';

  @override
  String get failed => 'Non riusciti';

  @override
  String get lastItems => 'Ultimi caricamenti';

  @override
  String get noItems => 'Ancora nessun caricamento';

  @override
  String get errorPrefix => 'Errore';

  @override
  String get saveSettings => 'Salva impostazioni';

  @override
  String get settingsSaved => 'Impostazioni salvate';

  @override
  String get fetchEventsFailed => 'Impossibile caricare gli eventi';

  @override
  String get setupIncompleteTitle => 'Configurazione non completata';

  @override
  String get retryFailed => 'Riprova quelli non riusciti';

  @override
  String statusAutoRetryAt(Object time) {
    return 'nuovo tentativo alle $time';
  }

  @override
  String get statusMaxRetriesReached => 'numero massimo di tentativi raggiunto';

  @override
  String get errorMissingSetup =>
      'Manca la cartella monitorata, la API key o l’evento di destinazione.';

  @override
  String get errorWatchFolderMissing => 'La cartella monitorata non esiste.';

  @override
  String get errorWatchFolderNoAccess =>
      'Nessun accesso alla cartella monitorata. Scegli di nuovo la cartella.';

  @override
  String get errorNoFileTypesSelected => 'Nessun tipo di file selezionato.';

  @override
  String get errorMissingApiKey =>
      'Manca la API key. Inserisci la tua API key.';

  @override
  String get errorApiKeyDisabled => 'La API key è disattivata.';

  @override
  String get errorApiKeyInvalid => 'API key non valida. Controllala.';

  @override
  String get errorTooManyRequests =>
      'Troppe richieste. Attendi un momento e riprova.';

  @override
  String get errorServerTryLater =>
      'Errore del server EventPics. Riprova più tardi.';

  @override
  String get errorApiConnection =>
      'Impossibile raggiungere l’API. Controlla la connessione a Internet.';

  @override
  String get errorLoadEventsCheckInput =>
      'Impossibile caricare gli eventi. Controlla i dati inseriti.';

  @override
  String get language => 'Lingua';

  @override
  String get existingFilesTitle => 'Nella cartella ci sono già dei file';

  @override
  String existingFilesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'In questa cartella ci sono $count file non ancora caricati in questo evento. Vuoi caricare anche questi?',
      one:
          'In questa cartella c’è 1 file non ancora caricato in questo evento. Vuoi caricare anche questo?',
    );
    return '$_temp0';
  }

  @override
  String get existingFilesUpload => 'Carica anche i file presenti';

  @override
  String get existingFilesSkip => 'Solo nuovi file';

  @override
  String get cancel => 'Annulla';

  @override
  String get errorFileTooLarge => 'Il file supera i 95 MB.';

  @override
  String get errorFileNotReady => 'Il file è ancora in fase di scrittura.';

  @override
  String get autostartTitle => 'Avvia con il computer';

  @override
  String get autostartSubtitle =>
      'Apre l’app dopo l’accesso. Se il monitoraggio era attivo, riprende da solo.';

  @override
  String get storageFullTitle => 'Lo spazio dell’evento è esaurito';

  @override
  String get storageFullBody =>
      'I file sono in attesa e verranno caricati appena ci sarà di nuovo spazio.';

  @override
  String get retryNow => 'Riprova ora';

  @override
  String freeStorage(Object size) {
    return 'Spazio libero: $size';
  }

  @override
  String freeStorageLow(Object size) {
    return 'Restano solo $size di spazio';
  }

  @override
  String apiKeyEndsWith(Object end) {
    return 'Termina con $end';
  }

  @override
  String get summaryEvent => 'Evento';

  @override
  String get summaryAlbum => 'Album';

  @override
  String get summaryFolder => 'Cartella';

  @override
  String get summaryFiles => 'File';

  @override
  String get withSubfolders => 'con sottocartelle';

  @override
  String get withoutSubfolders => 'senza sottocartelle';

  @override
  String get errorEventMissing =>
      'L’evento scelto non è stato trovato. Scegline un altro nella configurazione.';
}
