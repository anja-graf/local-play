// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swiss German Alemannic Alsatian (`gsw`).
class AppLocalizationsGsw extends AppLocalizations {
  AppLocalizationsGsw([String locale = 'gsw']) : super(locale);

  @override
  String get settings => 'Istellige';

  @override
  String get language => 'Sprach';

  @override
  String get systemDefault => 'Systemstandard';

  @override
  String get appearance => 'Usgseh';

  @override
  String get light => 'Häll';

  @override
  String get dark => 'Dunkel';

  @override
  String get system => 'System';

  @override
  String get soundVibration => 'Ton und Vibration';

  @override
  String get sound => 'Ton';

  @override
  String get vibration => 'Vibration';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Spielername';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Spiliistellige';

  @override
  String get cardBack => 'Charterugge';

  @override
  String get classic => 'Klassisch';

  @override
  String get blue => 'Blau';

  @override
  String get red => 'Rot';

  @override
  String get green => 'Grüen';

  @override
  String get accessibility => 'Barrierefreiheit';

  @override
  String get textSize => 'Textgrössi';

  @override
  String get highContrast => 'Hoche Kontrast';

  @override
  String get privacy => 'Privatsphäre';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraAccess =>
      'Bim Scanne vo QR-Codes wird de Kamerazuegriff aagforderet.';

  @override
  String get cameraInfo => 'Kamerainfo';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Über';

  @override
  String get version => 'Version 1.0.0';

  @override
  String get licenses => 'Lizänze';

  @override
  String get aboutApp => 'Über d App';

  @override
  String get appDescription =>
      'Mir sind drü Informatikstudentinne, wo öppis Lustigs wänd erschaffe, wo Mänsche zämebringt. Local Play isch im Rahme vo mene Universitätsprojekt a de Universität Örebro in Schwede entstande.\n\nMir hoffed, dass eu s Spiele genau so viel Spass macht wie eus s Entwickle! Wenn ihr Feedback, Vorschläg oder Idee händ, dörfed ihr eu gern bi eus mälde.\n\nViel Spass bim Spiele!';

  @override
  String get enterName => 'Gib din Name ii';

  @override
  String get cancel => 'Abbräche';

  @override
  String get save => 'Spichere';

  @override
  String get hostGame => 'Spil hoste';

  @override
  String get selectGame => 'Wähl es Spil';

  @override
  String get playOffline => 'Spiled zäme ohni Internet.';

  @override
  String get serverRunning => 'Server lauft';

  @override
  String get roomOpen => 'Din Ruum bliibt offe';

  @override
  String get stopServer => 'Server stoppe';

  @override
  String get stopServerDisconnectInfo =>
      'Wänn du de Server stoppisch, werded alli verbundene Spieler trennt.';

  @override
  String get includingBots => '(mit Bots)';

  @override
  String get keepServerQuestion => 'Server wiiter laufe lah?';

  @override
  String get keepServerInfo =>
      'Verbundeni Spieler chönd bim nächste Spil ohni neui Verbindig mitmache.';

  @override
  String get keepServer => 'Server laufe lah';

  @override
  String get joinLocalPlay => 'Bi LocalPlay mitmache';

  @override
  String get pleaseWait => 'Bitte warte...';

  @override
  String get startServer => 'Server starte';

  @override
  String get scanWifi => '1. Scanne zum Verbinde mit em WLAN';

  @override
  String get openBrowser => '2. Mach s Spil im Browser uf';

  @override
  String get websiteQr => 'QR-Code vo de Website';

  @override
  String get mdnsError => 'mDNS het nöd chönne starte. Bruuch d IP-Adrässe.';

  @override
  String get noInternet =>
      'D Warnig, dass kei Internetverbindig da isch, isch normal.';

  @override
  String get youHost => 'Du bisch de Host';

  @override
  String get removePlayer => 'Spieler entferne';

  @override
  String get startGame => 'Spil starte';

  @override
  String get endGame => 'Spil beände?';

  @override
  String get endGameInfo => 'Das beändet die aktuelli Rundi für alli.';

  @override
  String get endRound => 'Rundi beände';

  @override
  String get backSelection => 'Zrugg zur Spiluswahl';

  @override
  String get freePlayDescription => 'Kei verbindlichi Spilregle';

  @override
  String get freePlayLobby =>
      'Im freie Spil git s kei automatische Gegner. Du chasch allei usprobiere.';

  @override
  String get presidentDescription => 'Klassischi Charte · Werd dini Charte los';

  @override
  String get blackjackDescription =>
      'Zieh e Charte oder bliib stah gege de Dealer';

  @override
  String get blackjackLobby =>
      'De Dealer lauft automatisch. Du chasch allei spiele.';

  @override
  String get werewolfDescription => 'Geheimi Rolle und sozials Schlussfolgere';

  @override
  String get unoDescription => 'Pass Farbe und Zahle a.';

  @override
  String get unoLobby => 'Bots fülled de Tisch uf zwei Spieler uf.';

  @override
  String get ludoDescription => 'Würfle und renn is Ziel.';

  @override
  String get ludoLobby => 'Bots fülled s Spilbrätt uf zwei Spieler uf.';

  @override
  String get kittensDescription =>
      'Wiich em explodierende Chätzli us und bliib als letschte am Läbe.';

  @override
  String get kittensLobby => 'Wenn nötig werded Bots automatisch dezuegfüegt.';

  @override
  String errorMessage(String message) {
    return 'Fähler: $message';
  }

  @override
  String networkName(String name) {
    return 'Netzwerk: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Passwort: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Alternativi IP-Adrässe: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Spieler ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count Spieler';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max Spieler';
  }

  @override
  String botsAdded(int count) {
    return 'Bim Start chömed $count Bots dezue.';
  }

  @override
  String startingCards(int count) {
    return 'Startcharte pro Spieler: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Bots fülled de Tisch uf $count Spieler uf.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Bots fülled s Dorf uf $count Spieler uf.';
  }

  @override
  String get chooseColour => 'Wähl e Farb';

  @override
  String get close => 'Schlüsse';

  @override
  String get deselect => 'Abwähle';

  @override
  String get selectCard => 'Uswähle';

  @override
  String get howToPlay => 'Spilregle';

  @override
  String get howToPlayTooltip => 'Spilregle';

  @override
  String get gotIt => 'Verstande!';

  @override
  String get botDifficulty => 'Bot-Schwierigkeitsgrad';

  @override
  String get emptyPile => 'Leer';

  @override
  String get noCards => 'Kei Charte';

  @override
  String get drawPileHit => 'Ziehstapel · Zieh';

  @override
  String get drawPile => 'Ziehstapel';

  @override
  String get yourHand => 'Dini Charte';

  @override
  String get swipeCard => 'Wüsch e Charte ufe zum Usspiele';

  @override
  String get waitingPlayers => 'Warte uf di andere Spieler…';

  @override
  String cardsCount(int count) {
    return '$count Charte';
  }

  @override
  String cardsSelected(int count) {
    return '$count Charte usgwählt';
  }

  @override
  String get you => 'du';

  @override
  String get galleryBots => 'Bots';

  @override
  String get galleryAddBot => 'Bot dezuefüege';

  @override
  String get galleryRemoveBot => 'Bot entferne';

  @override
  String get galleryHumanPlayers => 'Mänschlichi Spieler';

  @override
  String get galleryOtherNames => 'Au bekannt als';

  @override
  String get lobbyTitle => 'Spiellobby';

  @override
  String get lobbyPlayers => 'Spieler';

  @override
  String get lobbyInvite => 'Spieler ilade';

  @override
  String get lobbyServerOffline => 'Server offline';

  @override
  String get lobbyConnectionDetails => 'Verbindigsdetails';

  @override
  String get lobbyConnected => 'Verbunde';

  @override
  String get lobbyReconnecting => 'Verbindig wird wieder ufbaut…';

  @override
  String get lobbyDisconnected => 'Trennt';

  @override
  String get lobbyReady => 'Bereit zum Spiele';

  @override
  String get lobbyCopied => 'Kopiert';

  @override
  String get lobbyShowPassword => 'Passwort aazeige';

  @override
  String get lobbyHidePassword => 'Passwort verstecke';

  @override
  String get lobbySameAddress =>
      'Zum Wiederverbinde mach die gliich Adräss wie vorher uf.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Mindeschtens $count Spieler nötig.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Maximal $count Spieler. Entferne überzähligi Spieler.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Kei Webadräss verfügbar. Start de Server neu.';
}
