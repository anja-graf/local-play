// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get settings => 'Einstellungen';

  @override
  String get language => 'Sprache';

  @override
  String get systemDefault => 'Gerätesprache';

  @override
  String get appearance => 'Darstellung';

  @override
  String get light => 'Hell';

  @override
  String get dark => 'Dunkel';

  @override
  String get system => 'System';

  @override
  String get soundVibration => 'Ton & Vibration';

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
  String get gamePreferences => 'Spieleinstellungen';

  @override
  String get cardBack => 'Kartenrückseite';

  @override
  String get classic => 'Klassisch';

  @override
  String get blue => 'Blau';

  @override
  String get red => 'Rot';

  @override
  String get green => 'Grün';

  @override
  String get accessibility => 'Barrierefreiheit';

  @override
  String get textSize => 'Textgröße';

  @override
  String get highContrast => 'Hoher Kontrast';

  @override
  String get privacy => 'Datenschutz';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraAccess =>
      'Beim Scannen von QR-Codes wird der Kamerazugriff angefragt.';

  @override
  String get cameraInfo => 'Kamerainformationen';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Über die App';

  @override
  String get version => 'Version 1.0.0';

  @override
  String get licenses => 'Lizenzen';

  @override
  String get aboutApp => 'Über die App';

  @override
  String get appDescription =>
      'Wir sind drei Informatikstudentinnen, die etwas entwickeln wollten, das Spaß macht und Menschen zusammenbringt. Local Play entstand im Rahmen eines Universitätsprojekts an der Universität Örebro in Schweden.\n\nWir hoffen, dass euch das Spielen genauso viel Spaß macht wie uns die Entwicklung! Wenn ihr Feedback, Vorschläge oder Ideen habt, könnt ihr euch gerne bei uns melden.\n\nViel Spaß beim Spielen!';

  @override
  String get enterName => 'Gib deinen Namen ein';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get hostGame => 'Spiel hosten';

  @override
  String get selectGame => 'Spiel auswählen';

  @override
  String get playOffline => 'Spielt gemeinsam ohne Internet.';

  @override
  String get serverRunning => 'Server läuft';

  @override
  String get roomOpen => 'Dein Spielraum bleibt geöffnet';

  @override
  String get stopServer => 'Server stoppen';

  @override
  String get stopServerDisconnectInfo =>
      'Wenn du den Server stoppst, werden alle verbundenen Spieler getrennt.';

  @override
  String get includingBots => '(inklusive Bots)';

  @override
  String get keepServerQuestion => 'Server weiterlaufen lassen?';

  @override
  String get keepServerInfo =>
      'Verbundene Spieler können dem nächsten Spiel ohne erneute Verbindung beitreten.';

  @override
  String get keepServer => 'Server beibehalten';

  @override
  String get joinLocalPlay => 'LocalPlay beitreten';

  @override
  String get pleaseWait => 'Bitte warten ...';

  @override
  String get startServer => 'Server starten';

  @override
  String get scanWifi => '1. Scannen, um dem WLAN beizutreten';

  @override
  String get openBrowser => '2. Öffne das Spiel im Browser';

  @override
  String get websiteQr => 'QR-Code der Website';

  @override
  String get mdnsError =>
      'mDNS konnte nicht gestartet werden. Verwende die IP-Adresse.';

  @override
  String get noInternet => 'Die Meldung „Keine Internetverbindung“ ist normal.';

  @override
  String get youHost => 'Du bist der Host';

  @override
  String get removePlayer => 'Spieler entfernen';

  @override
  String get startGame => 'Spiel starten';

  @override
  String get endGame => 'Spiel beenden?';

  @override
  String get endGameInfo => 'Dadurch endet die aktuelle Runde für alle.';

  @override
  String get endRound => 'Runde beenden';

  @override
  String get backSelection => 'Zurück zur Spielauswahl';

  @override
  String get freePlayDescription => 'Keine vorgegebenen Spielregeln';

  @override
  String get freePlayLobby =>
      'Freies Spiel hat keine automatischen Gegner. Du kannst allein ausprobieren.';

  @override
  String get presidentDescription =>
      'Klassische Karten · werde deine Karten los';

  @override
  String get blackjackDescription => 'Ziehe Karten oder halte gegen den Dealer';

  @override
  String get blackjackLobby =>
      'Der Dealer spielt automatisch. Du kannst allein spielen.';

  @override
  String get werewolfDescription => 'Geheime Rollen und soziale Deduktion';

  @override
  String get unoDescription => 'Lege passende Farben und Zahlen.';

  @override
  String get unoLobby => 'Bots ergänzen den Tisch auf zwei Spieler.';

  @override
  String get ludoDescription => 'Würfle und erreiche als Erster das Ziel.';

  @override
  String get ludoLobby => 'Bots ergänzen das Spiel auf zwei Spieler.';

  @override
  String get kittensDescription =>
      'Vermeide das Exploding Kitten und überlebe als Letzter.';

  @override
  String get kittensLobby => 'Bots werden bei Bedarf automatisch hinzugefügt.';

  @override
  String errorMessage(String message) {
    return 'Fehler: $message';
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
    return 'Alternative IP-Adresse: $url';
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
    return 'Beim Start werden $count Bot(s) hinzugefügt.';
  }

  @override
  String startingCards(int count) {
    return 'Startkarten pro Spieler: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Bots ergänzen den Tisch auf $count Spieler.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Bots ergänzen das Dorf auf $count Spieler.';
  }

  @override
  String get chooseColour => 'Farbe auswählen';

  @override
  String get close => 'Schließen';

  @override
  String get deselect => 'Auswahl aufheben';

  @override
  String get selectCard => 'Auswählen';

  @override
  String get howToPlay => 'Spielanleitung';

  @override
  String get howToPlayTooltip => 'Spielanleitung';

  @override
  String get gotIt => 'Verstanden!';

  @override
  String get botDifficulty => 'Bot-Schwierigkeit';

  @override
  String get emptyPile => 'Leer';

  @override
  String get noCards => 'Keine Karten';

  @override
  String get drawPileHit => 'Nachziehstapel · Karte ziehen';

  @override
  String get drawPile => 'Nachziehstapel';

  @override
  String get yourHand => 'Deine Karten';

  @override
  String get swipeCard => 'Wische eine Karte nach oben, um sie zu spielen';

  @override
  String get waitingPlayers => 'Warte auf andere Spieler …';

  @override
  String cardsCount(int count) {
    return '$count Karten';
  }

  @override
  String cardsSelected(int count) {
    return '$count Karte(n) ausgewählt';
  }

  @override
  String get you => 'du';

  @override
  String get galleryBots => 'Bots';

  @override
  String get galleryAddBot => 'Bot hinzufügen';

  @override
  String get galleryRemoveBot => 'Bot entfernen';

  @override
  String get galleryHumanPlayers => 'Menschliche Spieler';

  @override
  String get galleryOtherNames => 'Auch bekannt als';

  @override
  String get lobbyTitle => 'Spiellobby';

  @override
  String get lobbyPlayers => 'Spieler';

  @override
  String get lobbyInvite => 'Spieler einladen';

  @override
  String get lobbyServerOffline => 'Server offline';

  @override
  String get lobbyConnectionDetails => 'Verbindungsdetails';

  @override
  String get lobbyConnected => 'Verbunden';

  @override
  String get lobbyReconnecting => 'Verbindung wird wiederhergestellt…';

  @override
  String get lobbyDisconnected => 'Getrennt';

  @override
  String get lobbyReady => 'Bereit zum Spielen';

  @override
  String get lobbyCopied => 'Kopiert';

  @override
  String get lobbyShowPassword => 'Passwort anzeigen';

  @override
  String get lobbyHidePassword => 'Passwort verbergen';

  @override
  String get lobbySameAddress =>
      'Öffne zum Wiederverbinden dieselbe Adresse wie zuvor.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Mindestens $count Spieler erforderlich.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Maximal $count Spieler. Entferne überzählige Spieler.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Keine Webadresse verfügbar. Starte den Server neu.';
}
