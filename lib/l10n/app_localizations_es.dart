// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get settings => 'Ajustes';

  @override
  String get language => 'Idioma';

  @override
  String get systemDefault => 'Idioma del sistema';

  @override
  String get appearance => 'Apariencia';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get system => 'Sistema';

  @override
  String get soundVibration => 'Sonido y vibración';

  @override
  String get sound => 'Sonido';

  @override
  String get vibration => 'Vibración';

  @override
  String get profile => 'Perfil';

  @override
  String get playerName => 'Nombre del jugador';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Preferencias de juego';

  @override
  String get cardBack => 'Reverso de las cartas';

  @override
  String get classic => 'Clásico';

  @override
  String get blue => 'Azul';

  @override
  String get red => 'Rojo';

  @override
  String get green => 'Verde';

  @override
  String get accessibility => 'Accesibilidad';

  @override
  String get textSize => 'Tamaño del texto';

  @override
  String get highContrast => 'Alto contraste';

  @override
  String get privacy => 'Privacidad';

  @override
  String get camera => 'Cámara';

  @override
  String get cameraAccess =>
      'Se solicita acceso a la cámara al escanear códigos QR.';

  @override
  String get cameraInfo => 'Información de la cámara';

  @override
  String get ok => 'Aceptar';

  @override
  String get about => 'Acerca de';

  @override
  String get version => 'Versión 1.0.0';

  @override
  String get licenses => 'Licencias';

  @override
  String get aboutApp => 'Acerca de la aplicación';

  @override
  String get appDescription =>
      'Somos tres estudiantes de informática que queríamos crear algo divertido que uniera a las personas. Local Play se desarrolló como parte de un proyecto universitario en la Universidad de Örebro, en Suecia.\n\n¡Esperamos que disfrutéis jugando tanto como nosotras disfrutamos creándolo! Si tenéis comentarios, sugerencias o ideas, no dudéis en poneros en contacto con nosotras.\n\n¡Que os divirtáis jugando!';

  @override
  String get enterName => 'Introduce tu nombre';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get hostGame => 'Crear partida';

  @override
  String get selectGame => 'Elige un juego';

  @override
  String get playOffline => 'Juega en compañía sin Internet.';

  @override
  String get serverRunning => 'Servidor activo';

  @override
  String get roomOpen => 'Tu sala sigue abierta';

  @override
  String get stopServer => 'Detener servidor';

  @override
  String get stopServerDisconnectInfo =>
      'Si detienes el servidor, se desconectarán todos los jugadores conectados.';

  @override
  String get includingBots => '(incluidos los bots)';

  @override
  String get keepServerQuestion => '¿Mantener el servidor activo?';

  @override
  String get keepServerInfo =>
      'Los jugadores conectados pueden unirse a tu próxima partida sin volver a conectarse.';

  @override
  String get keepServer => 'Mantener servidor';

  @override
  String get joinLocalPlay => 'Unirse a LocalPlay';

  @override
  String get pleaseWait => 'Espera un momento…';

  @override
  String get startServer => 'Iniciar servidor';

  @override
  String get scanWifi => '1. Escanea para conectarte al Wi-Fi';

  @override
  String get openBrowser => '2. Abre el juego en tu navegador';

  @override
  String get websiteQr => 'Código QR de la web';

  @override
  String get mdnsError => 'No se pudo iniciar mDNS; utiliza la dirección IP.';

  @override
  String get noInternet => 'El aviso «Sin conexión a Internet» es normal.';

  @override
  String get youHost => 'Eres el anfitrión';

  @override
  String get removePlayer => 'Eliminar jugador';

  @override
  String get startGame => 'Iniciar partida';

  @override
  String get endGame => '¿Terminar la partida?';

  @override
  String get endGameInfo => 'Esto termina la ronda actual para todos.';

  @override
  String get endRound => 'Terminar ronda';

  @override
  String get backSelection => 'Volver a la selección de juegos';

  @override
  String get freePlayDescription => 'Sin reglas de juego obligatorias';

  @override
  String get freePlayLobby =>
      'El juego libre no tiene rivales automáticos. Puedes probarlo a solas.';

  @override
  String get presidentDescription => 'Cartas clásicas · deshazte de tus cartas';

  @override
  String get blackjackDescription => 'Pide carta o plántate frente al crupier';

  @override
  String get blackjackLobby =>
      'El crupier es automático. Puedes jugar a solas.';

  @override
  String get werewolfDescription => 'Roles secretos y deducción social';

  @override
  String get unoDescription => 'Combina colores y números.';

  @override
  String get unoLobby =>
      'Los bots completan la mesa hasta llegar a dos jugadores.';

  @override
  String get ludoDescription => 'Lanza los dados y llega primero a la meta.';

  @override
  String get ludoLobby =>
      'Los bots completan el tablero hasta llegar a dos jugadores.';

  @override
  String get kittensDescription =>
      'Evita el gatito explosivo y sé el último jugador con vida.';

  @override
  String get kittensLobby =>
      'Se añadirán bots automáticamente si es necesario.';

  @override
  String errorMessage(String message) {
    return 'Error: $message';
  }

  @override
  String networkName(String name) {
    return 'Red: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Contraseña: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Dirección IP alternativa: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Jugadores ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return 'Número de jugadores: $count';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max jugadores';
  }

  @override
  String botsAdded(int count) {
    return 'Bots que se añadirán al empezar: $count.';
  }

  @override
  String startingCards(int count) {
    return 'Cartas iniciales por jugador: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Los bots completan la mesa hasta llegar a $count jugadores.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Los bots completan la aldea hasta llegar a $count jugadores.';
  }

  @override
  String get chooseColour => 'Elige un color';

  @override
  String get close => 'Cerrar';

  @override
  String get deselect => 'Deseleccionar';

  @override
  String get selectCard => 'Seleccionar';

  @override
  String get howToPlay => 'Cómo jugar';

  @override
  String get howToPlayTooltip => 'Cómo jugar';

  @override
  String get gotIt => '¡Entendido!';

  @override
  String get botDifficulty => 'Dificultad de los bots';

  @override
  String get emptyPile => 'Vacío';

  @override
  String get noCards => 'Sin cartas';

  @override
  String get drawPileHit => 'Mazo · Pedir carta';

  @override
  String get drawPile => 'Mazo';

  @override
  String get yourHand => 'Tu mano';

  @override
  String get swipeCard => 'Desliza una carta hacia arriba para jugarla';

  @override
  String get waitingPlayers => 'Esperando a otros jugadores…';

  @override
  String cardsCount(int count) {
    return 'Número de cartas: $count';
  }

  @override
  String cardsSelected(int count) {
    return 'Cartas seleccionadas: $count';
  }

  @override
  String get you => 'tú';

  @override
  String get galleryBots => 'Bots';

  @override
  String get galleryAddBot => 'Añadir bot';

  @override
  String get galleryRemoveBot => 'Quitar bot';

  @override
  String get galleryHumanPlayers => 'Jugadores humanos';

  @override
  String get galleryOtherNames => 'También conocido como';

  @override
  String get lobbyTitle => 'Sala de juego';

  @override
  String get lobbyPlayers => 'Jugadores';

  @override
  String get lobbyInvite => 'Invitar jugadores';

  @override
  String get lobbyServerOffline => 'Servidor desconectado';

  @override
  String get lobbyConnectionDetails => 'Detalles de conexión';

  @override
  String get lobbyConnected => 'Conectado';

  @override
  String get lobbyReconnecting => 'Reconectando…';

  @override
  String get lobbyDisconnected => 'Desconectado';

  @override
  String get lobbyReady => 'Listo para jugar';

  @override
  String get lobbyCopied => 'Copiado';

  @override
  String get lobbyShowPassword => 'Mostrar contraseña';

  @override
  String get lobbyHidePassword => 'Ocultar contraseña';

  @override
  String get lobbySameAddress =>
      'Para volver a conectarte, abre la misma dirección de antes.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Se necesitan al menos $count jugadores.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Máximo $count jugadores. Elimina los jugadores de más.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'No hay dirección web disponible. Reinicia el servidor.';
}
