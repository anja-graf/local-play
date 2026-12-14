// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get settings => 'Configuració';

  @override
  String get language => 'Idioma';

  @override
  String get systemDefault => 'Per defecte del sistema';

  @override
  String get appearance => 'Aparença';

  @override
  String get light => 'Clar';

  @override
  String get dark => 'Fosc';

  @override
  String get system => 'Sistema';

  @override
  String get soundVibration => 'So i vibració';

  @override
  String get sound => 'So';

  @override
  String get vibration => 'Vibració';

  @override
  String get profile => 'Perfil';

  @override
  String get playerName => 'Nom del jugador';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Preferències de joc';

  @override
  String get cardBack => 'Revers de les cartes';

  @override
  String get classic => 'Clàssic';

  @override
  String get blue => 'Blau';

  @override
  String get red => 'Vermell';

  @override
  String get green => 'Verd';

  @override
  String get accessibility => 'Accessibilitat';

  @override
  String get textSize => 'Mida del text';

  @override
  String get highContrast => 'Contrast alt';

  @override
  String get privacy => 'Privadesa';

  @override
  String get camera => 'Càmera';

  @override
  String get cameraAccess =>
      'Es demana accés a la càmera en escanejar codis QR.';

  @override
  String get cameraInfo => 'Informació de la càmera';

  @override
  String get ok => 'D’acord';

  @override
  String get about => 'Quant a';

  @override
  String get version => 'Versió 1.0.0';

  @override
  String get licenses => 'Llicències';

  @override
  String get aboutApp => 'Quant a l’aplicació';

  @override
  String get appDescription =>
      'Som tres estudiants d’informàtica que volíem crear alguna cosa divertida que unís les persones. Local Play es va desenvolupar com a part d’un projecte universitari a la Universitat d’Örebro, a Suècia.\n\nEsperem que gaudiu jugant tant com nosaltres hem gaudit creant l’aplicació! Si teniu comentaris, suggeriments o idees, no dubteu a posar-vos en contacte amb nosaltres.\n\nQue us ho passeu bé jugant!';

  @override
  String get enterName => 'Introdueix el teu nom';

  @override
  String get cancel => 'Cancel·la';

  @override
  String get save => 'Desa';

  @override
  String get hostGame => 'Crea una partida';

  @override
  String get selectGame => 'Tria un joc';

  @override
  String get playOffline => 'Jugueu junts sense internet.';

  @override
  String get serverRunning => 'Servidor en funcionament';

  @override
  String get roomOpen => 'La teva sala continua oberta';

  @override
  String get stopServer => 'Atura el servidor';

  @override
  String get stopServerDisconnectInfo =>
      'Aturar el servidor desconnectarà tots els jugadors connectats.';

  @override
  String get includingBots => '(bots inclosos)';

  @override
  String get keepServerQuestion => 'Vols mantenir el servidor actiu?';

  @override
  String get keepServerInfo =>
      'Els jugadors connectats poden unir-se a la partida següent sense tornar-se a connectar.';

  @override
  String get keepServer => 'Mantén el servidor';

  @override
  String get joinLocalPlay => 'Uneix-te a LocalPlay';

  @override
  String get pleaseWait => 'Espera, si us plau...';

  @override
  String get startServer => 'Inicia el servidor';

  @override
  String get scanWifi => '1. Escaneja per connectar-te al Wi-Fi';

  @override
  String get openBrowser => '2. Obre el joc al navegador';

  @override
  String get websiteQr => 'Codi QR del web';

  @override
  String get mdnsError => 'No s’ha pogut iniciar mDNS. Fes servir l’adreça IP.';

  @override
  String get noInternet => 'L’avís de manca de connexió a internet és normal.';

  @override
  String get youHost => 'Ets l’amfitrió';

  @override
  String get removePlayer => 'Elimina el jugador';

  @override
  String get startGame => 'Inicia la partida';

  @override
  String get endGame => 'Acabar la partida?';

  @override
  String get endGameInfo => 'Això acaba la ronda actual per a tothom.';

  @override
  String get endRound => 'Acaba la ronda';

  @override
  String get backSelection => 'Torna a la selecció de jocs';

  @override
  String get freePlayDescription => 'Sense regles de joc obligatòries';

  @override
  String get freePlayLobby =>
      'El joc lliure no té cap adversari automàtic. Pots experimentar tot sol.';

  @override
  String get presidentDescription =>
      'Cartes clàssiques · desfés-te de les cartes';

  @override
  String get blackjackDescription =>
      'Demana carta o planta’t contra el crupier';

  @override
  String get blackjackLobby => 'El crupier és automàtic. Pots jugar tot sol.';

  @override
  String get werewolfDescription => 'Rols secrets i deducció social';

  @override
  String get unoDescription => 'Combina colors i números.';

  @override
  String get unoLobby => 'Els bots completen la taula fins a dos jugadors.';

  @override
  String get ludoDescription => 'Tira el dau i corre fins a la meta.';

  @override
  String get ludoLobby => 'Els bots completen el tauler fins a dos jugadors.';

  @override
  String get kittensDescription =>
      'Evita el gatet explosiu i sigues l’últim jugador viu.';

  @override
  String get kittensLobby => 'S’afegiran bots automàticament si cal.';

  @override
  String errorMessage(String message) {
    return 'Error: $message';
  }

  @override
  String networkName(String name) {
    return 'Xarxa: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Contrasenya: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Adreça IP alternativa: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Jugadors ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count jugadors';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max jugadors';
  }

  @override
  String botsAdded(int count) {
    return 'En començar s’afegiran $count bots.';
  }

  @override
  String startingCards(int count) {
    return 'Cartes inicials per jugador: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Els bots completen la taula fins a $count jugadors.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Els bots completen el poble fins a $count jugadors.';
  }

  @override
  String get chooseColour => 'Tria un color';

  @override
  String get close => 'Tanca';

  @override
  String get deselect => 'Desselecciona';

  @override
  String get selectCard => 'Selecciona';

  @override
  String get howToPlay => 'Com es juga';

  @override
  String get howToPlayTooltip => 'Com es juga';

  @override
  String get gotIt => 'Entesos!';

  @override
  String get botDifficulty => 'Dificultat dels bots';

  @override
  String get emptyPile => 'Buit';

  @override
  String get noCards => 'Sense cartes';

  @override
  String get drawPileHit => 'Pila de robatori · Roba';

  @override
  String get drawPile => 'Pila de robatori';

  @override
  String get yourHand => 'La teva mà';

  @override
  String get swipeCard => 'Fes lliscar una carta cap amunt per jugar-la';

  @override
  String get waitingPlayers => 'Esperant els altres jugadors…';

  @override
  String cardsCount(int count) {
    return '$count cartes';
  }

  @override
  String cardsSelected(int count) {
    return '$count cartes seleccionades';
  }

  @override
  String get you => 'tu';

  @override
  String get galleryBots => 'Bots';

  @override
  String get galleryAddBot => 'Afegeix un bot';

  @override
  String get galleryRemoveBot => 'Elimina un bot';

  @override
  String get galleryHumanPlayers => 'Jugadors humans';

  @override
  String get galleryOtherNames => 'També conegut com a';

  @override
  String get lobbyTitle => 'Sala de joc';

  @override
  String get lobbyPlayers => 'Jugadors';

  @override
  String get lobbyInvite => 'Convida jugadors';

  @override
  String get lobbyServerOffline => 'Servidor fora de línia';

  @override
  String get lobbyConnectionDetails => 'Detalls de connexió';

  @override
  String get lobbyConnected => 'Connectat';

  @override
  String get lobbyReconnecting => 'S\'està reconnectant…';

  @override
  String get lobbyDisconnected => 'Desconnectat';

  @override
  String get lobbyReady => 'A punt per jugar';

  @override
  String get lobbyCopied => 'Copiat';

  @override
  String get lobbyShowPassword => 'Mostra la contrasenya';

  @override
  String get lobbyHidePassword => 'Amaga la contrasenya';

  @override
  String get lobbySameAddress =>
      'Per reconnectar-te, obre la mateixa adreça que abans.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Calen almenys $count jugadors.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Màxim de $count jugadors. Elimina els jugadors sobrants.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'No hi ha cap adreça web disponible. Reinicia el servidor.';
}
