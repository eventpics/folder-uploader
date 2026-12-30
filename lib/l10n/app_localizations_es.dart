// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'EventPics Folder Uploader';

  @override
  String get tabStatus => 'Estado';

  @override
  String get drawerSettings => 'Configuración';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get setupTitle => 'Preparación';

  @override
  String get setupSubtitle => 'Carpeta, API key y evento';

  @override
  String get watchFolderLabel => 'Carpeta vigilada';

  @override
  String get chooseFolder => 'Elegir carpeta';

  @override
  String get includeSubfolders => 'Incluir subcarpetas';

  @override
  String get photos => 'Fotos';

  @override
  String get videos => 'Vídeos';

  @override
  String get apiKeyLabel => 'API key';

  @override
  String get targetEvent => 'Evento de destino';

  @override
  String get targetAlbumOptional => 'Álbum de destino (opcional)';

  @override
  String get loadEvents => 'Cargar eventos';

  @override
  String get watchingStatus => 'Estado de la vigilancia';

  @override
  String get watchingPaused => 'En pausa';

  @override
  String get watchingActive => 'Vigilando';

  @override
  String get startWatching => 'Iniciar';

  @override
  String get pauseWatching => 'Pausar';

  @override
  String get queueCounters => 'Archivos en la cola';

  @override
  String get queued => 'En espera';

  @override
  String get uploading => 'Subiendo';

  @override
  String get done => 'Subidos';

  @override
  String get failed => 'Con error';

  @override
  String get lastItems => 'Últimas subidas';

  @override
  String get noItems => 'Aún no hay subidas';

  @override
  String get errorPrefix => 'Error';

  @override
  String get saveSettings => 'Guardar configuración';

  @override
  String get settingsSaved => 'Configuración guardada';

  @override
  String get fetchEventsFailed => 'No se pudieron cargar los eventos';

  @override
  String get setupIncompleteTitle => 'Falta completar la preparación';

  @override
  String get retryFailed => 'Reintentar los fallidos';

  @override
  String statusAutoRetryAt(Object time) {
    return 'nuevo intento a las $time';
  }

  @override
  String get statusMaxRetriesReached => 'se alcanzó el máximo de intentos';

  @override
  String get errorMissingSetup =>
      'Falta la carpeta vigilada, la API key o el evento de destino.';

  @override
  String get errorWatchFolderMissing => 'La carpeta vigilada no existe.';

  @override
  String get errorWatchFolderNoAccess =>
      'Sin acceso a la carpeta vigilada. Vuelve a elegir la carpeta.';

  @override
  String get errorNoFileTypesSelected =>
      'No has seleccionado ningún tipo de archivo.';

  @override
  String get errorMissingApiKey => 'Falta la API key. Introduce tu API key.';

  @override
  String get errorApiKeyDisabled => 'La API key está desactivada.';

  @override
  String get errorApiKeyInvalid => 'La API key no es válida. Compruébala.';

  @override
  String get errorTooManyRequests =>
      'Demasiadas solicitudes. Espera un momento y vuelve a intentarlo.';

  @override
  String get errorServerTryLater =>
      'Error del servidor de EventPics. Vuelve a intentarlo más tarde.';

  @override
  String get errorApiConnection =>
      'No se pudo conectar con la API. Comprueba tu conexión a Internet.';

  @override
  String get errorLoadEventsCheckInput =>
      'No se pudieron cargar los eventos. Comprueba los datos introducidos.';

  @override
  String get language => 'Idioma';

  @override
  String get existingFilesTitle => 'Ya hay archivos en la carpeta';

  @override
  String existingFilesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'En esta carpeta hay $count archivos que aún no se han subido a este evento. ¿Quieres subirlos también?',
      one:
          'En esta carpeta hay 1 archivo que aún no se ha subido a este evento. ¿Quieres subirlo también?',
    );
    return '$_temp0';
  }

  @override
  String get existingFilesUpload => 'Subir también los existentes';

  @override
  String get existingFilesSkip => 'Solo archivos nuevos';

  @override
  String get cancel => 'Cancelar';

  @override
  String get errorFileTooLarge => 'El archivo supera los 95 MB.';

  @override
  String get errorFileNotReady => 'El archivo aún se está escribiendo.';

  @override
  String get autostartTitle => 'Iniciar con el ordenador';

  @override
  String get autostartSubtitle =>
      'Abre la app al iniciar sesión. Si la vigilancia estaba activa, continúa sola.';

  @override
  String get storageFullTitle => 'El almacenamiento del evento está lleno';

  @override
  String get storageFullBody =>
      'Los archivos esperan y se subirán en cuanto vuelva a haber espacio.';

  @override
  String get retryNow => 'Reintentar ahora';

  @override
  String freeStorage(Object size) {
    return 'Almacenamiento libre: $size';
  }

  @override
  String freeStorageLow(Object size) {
    return 'Solo quedan $size de almacenamiento';
  }

  @override
  String apiKeyEndsWith(Object end) {
    return 'Termina en $end';
  }

  @override
  String get summaryEvent => 'Evento';

  @override
  String get summaryAlbum => 'Álbum';

  @override
  String get summaryFolder => 'Carpeta';

  @override
  String get summaryFiles => 'Archivos';

  @override
  String get withSubfolders => 'con subcarpetas';

  @override
  String get withoutSubfolders => 'sin subcarpetas';

  @override
  String get errorEventMissing =>
      'No se ha encontrado el evento elegido. Elige otro en la preparación.';
}
