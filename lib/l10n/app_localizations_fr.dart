// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'EventPics Folder Uploader';

  @override
  String get tabStatus => 'État';

  @override
  String get drawerSettings => 'Paramètres';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get setupTitle => 'Configuration';

  @override
  String get setupSubtitle => 'Dossier, clé API et événement';

  @override
  String get watchFolderLabel => 'Dossier surveillé';

  @override
  String get chooseFolder => 'Choisir un dossier';

  @override
  String get includeSubfolders => 'Inclure les sous-dossiers';

  @override
  String get photos => 'Photos';

  @override
  String get videos => 'Vidéos';

  @override
  String get apiKeyLabel => 'Clé API';

  @override
  String get targetEvent => 'Événement cible';

  @override
  String get targetAlbumOptional => 'Album cible (facultatif)';

  @override
  String get loadEvents => 'Charger les événements';

  @override
  String get watchingStatus => 'État de la surveillance';

  @override
  String get watchingPaused => 'En pause';

  @override
  String get watchingActive => 'Surveillance active';

  @override
  String get startWatching => 'Démarrer';

  @override
  String get pauseWatching => 'Mettre en pause';

  @override
  String get queueCounters => 'Fichiers en file d’attente';

  @override
  String get queued => 'En attente';

  @override
  String get uploading => 'En cours d’envoi';

  @override
  String get done => 'Terminés';

  @override
  String get failed => 'Échoués';

  @override
  String get lastItems => 'Derniers envois';

  @override
  String get noItems => 'Aucun envoi pour l’instant';

  @override
  String get errorPrefix => 'Erreur';

  @override
  String get saveSettings => 'Enregistrer les paramètres';

  @override
  String get settingsSaved => 'Paramètres enregistrés';

  @override
  String get fetchEventsFailed => 'Impossible de charger les événements';

  @override
  String get setupIncompleteTitle => 'Configuration incomplète';

  @override
  String get retryFailed => 'Réessayer les envois échoués';

  @override
  String statusAutoRetryAt(Object time) {
    return 'nouvel essai à $time';
  }

  @override
  String get statusMaxRetriesReached => 'nombre maximal d’essais atteint';

  @override
  String get errorMissingSetup =>
      'Il manque le dossier surveillé, la clé API ou l’événement cible.';

  @override
  String get errorWatchFolderMissing => 'Le dossier surveillé n’existe pas.';

  @override
  String get errorWatchFolderNoAccess =>
      'Pas d’accès au dossier surveillé. Veuillez choisir à nouveau le dossier.';

  @override
  String get errorNoFileTypesSelected => 'Aucun type de fichier sélectionné.';

  @override
  String get errorMissingApiKey =>
      'Clé API manquante. Veuillez saisir votre clé API.';

  @override
  String get errorApiKeyDisabled => 'La clé API est désactivée.';

  @override
  String get errorApiKeyInvalid => 'Clé API non valide. Veuillez la vérifier.';

  @override
  String get errorTooManyRequests =>
      'Trop de requêtes. Veuillez patienter un instant, puis réessayer.';

  @override
  String get errorServerTryLater =>
      'Erreur du serveur EventPics. Veuillez réessayer plus tard.';

  @override
  String get errorApiConnection =>
      'Impossible de joindre l’API. Veuillez vérifier votre connexion Internet.';

  @override
  String get errorLoadEventsCheckInput =>
      'Impossible de charger les événements. Veuillez vérifier votre saisie.';

  @override
  String get language => 'Langue';

  @override
  String get existingFilesTitle => 'Le dossier contient déjà des fichiers';

  @override
  String existingFilesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ce dossier contient $count fichiers qui n’ont pas encore été envoyés dans cet événement. Les envoyer aussi ?',
      one:
          'Ce dossier contient $count fichier qui n’a pas encore été envoyé dans cet événement. L’envoyer aussi ?',
    );
    return '$_temp0';
  }

  @override
  String get existingFilesUpload => 'Envoyer aussi les fichiers existants';

  @override
  String get existingFilesSkip => 'Nouveaux fichiers uniquement';

  @override
  String get cancel => 'Annuler';

  @override
  String get errorFileTooLarge => 'Le fichier dépasse 95 Mo.';

  @override
  String get errorFileNotReady => 'Le fichier est encore en cours d’écriture.';

  @override
  String get autostartTitle => 'Démarrer avec l’ordinateur';

  @override
  String get autostartSubtitle =>
      'Ouvre l’application après l’ouverture de session. Si la surveillance était active, elle reprend toute seule.';

  @override
  String get storageFullTitle => 'Le stockage de l’événement est plein';

  @override
  String get storageFullBody =>
      'Les fichiers sont en attente et seront envoyés dès qu’il y aura de nouveau de la place.';

  @override
  String get retryNow => 'Réessayer maintenant';

  @override
  String freeStorage(Object size) {
    return 'Stockage libre : $size';
  }

  @override
  String freeStorageLow(Object size) {
    return 'Plus que $size de stockage libre';
  }

  @override
  String apiKeyEndsWith(Object end) {
    return 'Se termine par $end';
  }

  @override
  String get summaryEvent => 'Événement';

  @override
  String get summaryAlbum => 'Album';

  @override
  String get summaryFolder => 'Dossier';

  @override
  String get summaryFiles => 'Fichiers';

  @override
  String get withSubfolders => 'avec sous-dossiers';

  @override
  String get withoutSubfolders => 'sans sous-dossiers';

  @override
  String get errorEventMissing =>
      'L’événement choisi est introuvable. Veuillez en choisir un autre dans la configuration.';
}
