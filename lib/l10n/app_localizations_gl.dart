// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Galician (`gl`).
class AppLocalizationsGl extends AppLocalizations {
  AppLocalizationsGl([String locale = 'gl']) : super(locale);

  @override
  String get settings => 'Configuración';

  @override
  String get language => 'Idioma';

  @override
  String get systemDefault => 'Predeterminado do sistema';

  @override
  String get appearance => 'Aparencia';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Escuro';

  @override
  String get system => 'Sistema';

  @override
  String get soundVibration => 'Son e vibración';

  @override
  String get sound => 'Son';

  @override
  String get vibration => 'Vibración';

  @override
  String get profile => 'Perfil';

  @override
  String get playerName => 'Nome do xogador';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Preferencias de xogo';

  @override
  String get cardBack => 'Reverso das cartas';

  @override
  String get classic => 'Clásico';

  @override
  String get blue => 'Azul';

  @override
  String get red => 'Vermello';

  @override
  String get green => 'Verde';

  @override
  String get accessibility => 'Accesibilidade';

  @override
  String get textSize => 'Tamaño do texto';

  @override
  String get highContrast => 'Contraste alto';

  @override
  String get privacy => 'Privacidade';

  @override
  String get camera => 'Cámara';

  @override
  String get cameraAccess =>
      'Solicítase acceso á cámara ao escanear códigos QR.';

  @override
  String get cameraInfo => 'Información da cámara';

  @override
  String get ok => 'Aceptar';

  @override
  String get about => 'Acerca de';

  @override
  String get version => 'Versión 1.0.0';

  @override
  String get licenses => 'Licenzas';

  @override
  String get aboutApp => 'Acerca da aplicación';

  @override
  String get appDescription =>
      'Somos tres estudantes de informática que queriamos crear algo divertido que unise as persoas. Local Play desenvolveuse como parte dun proxecto universitario na Universidade de Örebro, en Suecia.\n\nAgardamos que gocedes xogando tanto como nós gozamos creando a aplicación! Se tedes comentarios, suxestións ou ideas, non dubidedes en contactar connosco.\n\nDesfrutade xogando!';

  @override
  String get enterName => 'Introduce o teu nome';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Gardar';

  @override
  String get hostGame => 'Crear partida';

  @override
  String get selectGame => 'Escolle un xogo';

  @override
  String get playOffline => 'Xogade xuntos sen internet.';

  @override
  String get serverRunning => 'Servidor en funcionamento';

  @override
  String get roomOpen => 'A túa sala permanece aberta';

  @override
  String get stopServer => 'Deter o servidor';

  @override
  String get stopServerDisconnectInfo =>
      'Ao deter o servidor, desconectaranse todos os xogadores conectados.';

  @override
  String get includingBots => '(incluídos os bots)';

  @override
  String get keepServerQuestion => 'Manter o servidor activo?';

  @override
  String get keepServerInfo =>
      'Os xogadores conectados poden unirse á seguinte partida sen volver conectarse.';

  @override
  String get keepServer => 'Manter servidor';

  @override
  String get joinLocalPlay => 'Únete a LocalPlay';

  @override
  String get pleaseWait => 'Agarda, por favor...';

  @override
  String get startServer => 'Iniciar servidor';

  @override
  String get scanWifi => '1. Escanea para conectarte á Wi-Fi';

  @override
  String get openBrowser => '2. Abre o xogo no navegador';

  @override
  String get websiteQr => 'Código QR do sitio web';

  @override
  String get mdnsError => 'Non se puido iniciar mDNS. Usa o enderezo IP.';

  @override
  String get noInternet => 'O aviso de falta de conexión a internet é normal.';

  @override
  String get youHost => 'Ti es o anfitrión';

  @override
  String get removePlayer => 'Eliminar xogador';

  @override
  String get startGame => 'Iniciar partida';

  @override
  String get endGame => 'Rematar a partida?';

  @override
  String get endGameInfo => 'Isto remata a rolda actual para todos.';

  @override
  String get endRound => 'Rematar rolda';

  @override
  String get backSelection => 'Volver á selección de xogos';

  @override
  String get freePlayDescription => 'Sen regras de xogo obrigatorias';

  @override
  String get freePlayLobby =>
      'O xogo libre non ten adversario automático. Podes experimentar en solitario.';

  @override
  String get presidentDescription => 'Cartas clásicas · desfai as túas cartas';

  @override
  String get blackjackDescription => 'Pide carta ou plántate contra o crupier';

  @override
  String get blackjackLobby =>
      'O crupier é automático. Podes xogar en solitario.';

  @override
  String get werewolfDescription => 'Roles secretos e dedución social';

  @override
  String get unoDescription => 'Combina cores e números.';

  @override
  String get unoLobby => 'Os bots completan a mesa ata dous xogadores.';

  @override
  String get ludoDescription => 'Lanza o dado e corre ata a meta.';

  @override
  String get ludoLobby => 'Os bots completan o taboleiro ata dous xogadores.';

  @override
  String get kittensDescription =>
      'Evita o gatiño explosivo e sé o último xogador vivo.';

  @override
  String get kittensLobby => 'Engadiranse bots automaticamente se é necesario.';

  @override
  String errorMessage(String message) {
    return 'Erro: $message';
  }

  @override
  String networkName(String name) {
    return 'Rede: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Contrasinal: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Enderezo IP alternativo: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Xogadores ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count xogadores';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max xogadores';
  }

  @override
  String botsAdded(int count) {
    return 'Ao comezar engadiranse $count bots.';
  }

  @override
  String startingCards(int count) {
    return 'Cartas iniciais por xogador: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Os bots completan a mesa ata $count xogadores.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Os bots completan a aldea ata $count xogadores.';
  }

  @override
  String get chooseColour => 'Escolle unha cor';

  @override
  String get close => 'Pechar';

  @override
  String get deselect => 'Deseleccionar';

  @override
  String get selectCard => 'Seleccionar';

  @override
  String get howToPlay => 'Como xogar';

  @override
  String get howToPlayTooltip => 'Como xogar';

  @override
  String get gotIt => 'Entendido!';

  @override
  String get botDifficulty => 'Dificultade dos bots';

  @override
  String get emptyPile => 'Baleiro';

  @override
  String get noCards => 'Sen cartas';

  @override
  String get drawPileHit => 'Mazo de roubo · Roubar';

  @override
  String get drawPile => 'Mazo de roubo';

  @override
  String get yourHand => 'As túas cartas';

  @override
  String get swipeCard => 'Desliza unha carta cara arriba para xogala';

  @override
  String get waitingPlayers => 'Agardando polos demais xogadores…';

  @override
  String cardsCount(int count) {
    return '$count cartas';
  }

  @override
  String cardsSelected(int count) {
    return '$count cartas seleccionadas';
  }

  @override
  String get you => 'ti';

  @override
  String get galleryBots => 'Bots';

  @override
  String get galleryAddBot => 'Engadir bot';

  @override
  String get galleryRemoveBot => 'Retirar bot';

  @override
  String get galleryHumanPlayers => 'Xogadores humanos';

  @override
  String get galleryOtherNames => 'Tamén coñecido como';

  @override
  String get lobbyTitle => 'Sala de xogo';

  @override
  String get lobbyPlayers => 'Xogadores';

  @override
  String get lobbyInvite => 'Convidar xogadores';

  @override
  String get lobbyServerOffline => 'Servidor sen conexión';

  @override
  String get lobbyConnectionDetails => 'Detalles da conexión';

  @override
  String get lobbyConnected => 'Conectado';

  @override
  String get lobbyReconnecting => 'Reconectando…';

  @override
  String get lobbyDisconnected => 'Desconectado';

  @override
  String get lobbyReady => 'Todo listo para xogar';

  @override
  String get lobbyCopied => 'Copiado';

  @override
  String get lobbyShowPassword => 'Mostrar o contrasinal';

  @override
  String get lobbyHidePassword => 'Agochar o contrasinal';

  @override
  String get lobbySameAddress =>
      'Para volver conectar, abre o mesmo enderezo que utilizaches antes.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Requírense polo menos $count xogadores.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Máximo de $count xogadores. Elimina os xogadores de máis.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Non hai ningún enderezo web dispoñible. Reinicia o servidor.';
}
