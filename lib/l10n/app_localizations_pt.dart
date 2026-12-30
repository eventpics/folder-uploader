// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'EventPics Folder Uploader';

  @override
  String get tabStatus => 'Estado';

  @override
  String get drawerSettings => 'Definições';

  @override
  String get settingsTitle => 'Definições';

  @override
  String get setupTitle => 'Configuração';

  @override
  String get setupSubtitle => 'Pasta, API key e evento';

  @override
  String get watchFolderLabel => 'Pasta monitorizada';

  @override
  String get chooseFolder => 'Escolher pasta';

  @override
  String get includeSubfolders => 'Incluir subpastas';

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
  String get loadEvents => 'Carregar eventos';

  @override
  String get watchingStatus => 'Estado da monitorização';

  @override
  String get watchingPaused => 'Em pausa';

  @override
  String get watchingActive => 'A monitorizar';

  @override
  String get startWatching => 'Iniciar';

  @override
  String get pauseWatching => 'Pausar';

  @override
  String get queueCounters => 'Ficheiros na fila';

  @override
  String get queued => 'Em espera';

  @override
  String get uploading => 'A enviar';

  @override
  String get done => 'Concluídos';

  @override
  String get failed => 'Falhados';

  @override
  String get lastItems => 'Últimos envios';

  @override
  String get noItems => 'Ainda sem envios';

  @override
  String get errorPrefix => 'Erro';

  @override
  String get saveSettings => 'Guardar definições';

  @override
  String get settingsSaved => 'Definições guardadas';

  @override
  String get fetchEventsFailed => 'Não foi possível carregar os eventos';

  @override
  String get setupIncompleteTitle => 'Configuração por concluir';

  @override
  String get retryFailed => 'Tentar novamente os falhados';

  @override
  String statusAutoRetryAt(Object time) {
    return 'nova tentativa às $time';
  }

  @override
  String get statusMaxRetriesReached => 'número máximo de tentativas atingido';

  @override
  String get errorMissingSetup =>
      'Falta a pasta monitorizada, a API key ou o evento de destino.';

  @override
  String get errorWatchFolderMissing => 'A pasta monitorizada não existe.';

  @override
  String get errorWatchFolderNoAccess =>
      'Sem acesso à pasta monitorizada. Escolha novamente a pasta.';

  @override
  String get errorNoFileTypesSelected => 'Nenhum tipo de ficheiro selecionado.';

  @override
  String get errorMissingApiKey => 'Falta a API key. Introduza a sua API key.';

  @override
  String get errorApiKeyDisabled => 'A API key está desativada.';

  @override
  String get errorApiKeyInvalid => 'API key inválida. Verifique a sua chave.';

  @override
  String get errorTooManyRequests =>
      'Demasiados pedidos. Aguarde um momento e tente novamente.';

  @override
  String get errorServerTryLater =>
      'Erro do servidor do EventPics. Tente novamente mais tarde.';

  @override
  String get errorApiConnection =>
      'Não foi possível contactar a API. Verifique a sua ligação à Internet.';

  @override
  String get errorLoadEventsCheckInput =>
      'Não foi possível carregar os eventos. Verifique os dados introduzidos.';

  @override
  String get language => 'Idioma';

  @override
  String get existingFilesTitle => 'A pasta já contém ficheiros';

  @override
  String existingFilesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Esta pasta contém $count ficheiros que ainda não foram enviados para este evento. Enviar também?',
      one:
          'Esta pasta contém 1 ficheiro que ainda não foi enviado para este evento. Enviar também?',
    );
    return '$_temp0';
  }

  @override
  String get existingFilesUpload => 'Enviar também os existentes';

  @override
  String get existingFilesSkip => 'Apenas ficheiros novos';

  @override
  String get cancel => 'Cancelar';

  @override
  String get errorFileTooLarge => 'O ficheiro tem mais de 95 MB.';

  @override
  String get errorFileNotReady => 'O ficheiro ainda está a ser escrito.';

  @override
  String get autostartTitle => 'Iniciar com o computador';

  @override
  String get autostartSubtitle =>
      'Abre a app depois de iniciar sessão. Se a monitorização estava ativa, continua sozinha.';

  @override
  String get storageFullTitle => 'O armazenamento do evento está cheio';

  @override
  String get storageFullBody =>
      'Os ficheiros aguardam e serão enviados assim que voltar a haver espaço.';

  @override
  String get retryNow => 'Tentar agora';

  @override
  String freeStorage(Object size) {
    return 'Armazenamento livre: $size';
  }

  @override
  String freeStorageLow(Object size) {
    return 'Restam apenas $size de armazenamento';
  }

  @override
  String apiKeyEndsWith(Object end) {
    return 'Termina em $end';
  }

  @override
  String get summaryEvent => 'Evento';

  @override
  String get summaryAlbum => 'Álbum';

  @override
  String get summaryFolder => 'Pasta';

  @override
  String get summaryFiles => 'Ficheiros';

  @override
  String get withSubfolders => 'com subpastas';

  @override
  String get withoutSubfolders => 'sem subpastas';

  @override
  String get errorEventMissing =>
      'O evento escolhido não foi encontrado. Escolha outro na configuração.';
}
