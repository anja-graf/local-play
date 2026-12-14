// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get settings => 'Instellingen';

  @override
  String get language => 'Taal';

  @override
  String get systemDefault => 'Systeemtaal';

  @override
  String get appearance => 'Weergave';

  @override
  String get light => 'Licht';

  @override
  String get dark => 'Donker';

  @override
  String get system => 'Systeem';

  @override
  String get soundVibration => 'Geluid en trillen';

  @override
  String get sound => 'Geluid';

  @override
  String get vibration => 'Trillen';

  @override
  String get profile => 'Profiel';

  @override
  String get playerName => 'Spelersnaam';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Spelvoorkeuren';

  @override
  String get cardBack => 'Achterkant van kaarten';

  @override
  String get classic => 'Klassiek';

  @override
  String get blue => 'Blauw';

  @override
  String get red => 'Rood';

  @override
  String get green => 'Groen';

  @override
  String get accessibility => 'Toegankelijkheid';

  @override
  String get textSize => 'Tekstgrootte';

  @override
  String get highContrast => 'Hoog contrast';

  @override
  String get privacy => 'Privacy';

  @override
  String get camera => 'Camera';

  @override
  String get cameraAccess =>
      'Cameratoegang wordt gevraagd bij het scannen van QR-codes.';

  @override
  String get cameraInfo => 'Camera-informatie';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Over';

  @override
  String get version => 'Versie 1.0.0';

  @override
  String get licenses => 'Licenties';

  @override
  String get aboutApp => 'Over de app';

  @override
  String get appDescription =>
      'Wij zijn drie informaticastudenten die iets leuks wilden maken dat mensen samenbrengt. Local Play is ontwikkeld als onderdeel van een universiteitsproject aan de Universiteit van Örebro in Zweden.\n\nWe hopen dat jullie net zoveel plezier beleven aan het spelen als wij aan het maken ervan! Hebben jullie feedback, suggesties of ideeën? Neem gerust contact met ons op.\n\nVeel speelplezier!';

  @override
  String get enterName => 'Voer je naam in';

  @override
  String get cancel => 'Annuleren';

  @override
  String get save => 'Opslaan';

  @override
  String get hostGame => 'Spel hosten';

  @override
  String get selectGame => 'Kies een spel';

  @override
  String get playOffline => 'Speel samen zonder internet.';

  @override
  String get serverRunning => 'Server actief';

  @override
  String get roomOpen => 'Je speelkamer blijft open';

  @override
  String get stopServer => 'Server stoppen';

  @override
  String get stopServerDisconnectInfo =>
      'Als je de server stopt, worden alle verbonden spelers ontkoppeld.';

  @override
  String get includingBots => '(inclusief bots)';

  @override
  String get keepServerQuestion => 'Server actief houden?';

  @override
  String get keepServerInfo =>
      'Verbonden spelers kunnen aan je volgende spel deelnemen zonder opnieuw verbinding te maken.';

  @override
  String get keepServer => 'Server behouden';

  @override
  String get joinLocalPlay => 'Deelnemen aan LocalPlay';

  @override
  String get pleaseWait => 'Even geduld…';

  @override
  String get startServer => 'Server starten';

  @override
  String get scanWifi => '1. Scan om verbinding te maken met wifi';

  @override
  String get openBrowser => '2. Open het spel in je browser';

  @override
  String get websiteQr => 'QR-code van de website';

  @override
  String get mdnsError => 'mDNS kon niet worden gestart; gebruik het IP-adres.';

  @override
  String get noInternet => 'De melding ‘Geen internetverbinding’ is normaal.';

  @override
  String get youHost => 'Je bent de host';

  @override
  String get removePlayer => 'Speler verwijderen';

  @override
  String get startGame => 'Spel starten';

  @override
  String get endGame => 'Spel beëindigen?';

  @override
  String get endGameInfo => 'Hiermee eindigt de huidige ronde voor iedereen.';

  @override
  String get endRound => 'Ronde beëindigen';

  @override
  String get backSelection => 'Terug naar spelkeuze';

  @override
  String get freePlayDescription => 'Geen verplichte spelregels';

  @override
  String get freePlayLobby =>
      'Vrij spelen heeft geen automatische tegenstander. Je kunt alleen experimenteren.';

  @override
  String get presidentDescription =>
      'Klassieke kaarten · raak je kaarten kwijt';

  @override
  String get blackjackDescription => 'Neem een kaart of pas tegen de dealer';

  @override
  String get blackjackLobby =>
      'De dealer speelt automatisch. Je kunt alleen spelen.';

  @override
  String get werewolfDescription => 'Geheime rollen en sociale deductie';

  @override
  String get unoDescription => 'Combineer kleuren en cijfers.';

  @override
  String get unoLobby => 'Bots vullen de tafel aan tot twee spelers.';

  @override
  String get ludoDescription =>
      'Gooi de dobbelstenen en bereik als eerste de finish.';

  @override
  String get ludoLobby => 'Bots vullen het bord aan tot twee spelers.';

  @override
  String get kittensDescription =>
      'Ontwijk het explosieve katje en blijf als laatste over.';

  @override
  String get kittensLobby => 'Indien nodig worden automatisch bots toegevoegd.';

  @override
  String errorMessage(String message) {
    return 'Fout: $message';
  }

  @override
  String networkName(String name) {
    return 'Netwerk: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Wachtwoord: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Alternatief IP-adres: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Spelers ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return 'Aantal spelers: $count';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max spelers';
  }

  @override
  String botsAdded(int count) {
    return 'Aantal bots dat bij de start wordt toegevoegd: $count.';
  }

  @override
  String startingCards(int count) {
    return 'Startkaarten per speler: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Bots vullen de tafel aan tot $count spelers.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Bots vullen het dorp aan tot $count spelers.';
  }

  @override
  String get chooseColour => 'Kies een kleur';

  @override
  String get close => 'Sluiten';

  @override
  String get deselect => 'Deselecteren';

  @override
  String get selectCard => 'Selecteren';

  @override
  String get howToPlay => 'Spelregels';

  @override
  String get howToPlayTooltip => 'Spelregels';

  @override
  String get gotIt => 'Begrepen!';

  @override
  String get botDifficulty => 'Moeilijkheidsgraad bots';

  @override
  String get emptyPile => 'Leeg';

  @override
  String get noCards => 'Geen kaarten';

  @override
  String get drawPileHit => 'Trekstapel · Kaart nemen';

  @override
  String get drawPile => 'Trekstapel';

  @override
  String get yourHand => 'Je hand';

  @override
  String get swipeCard => 'Veeg een kaart omhoog om deze te spelen';

  @override
  String get waitingPlayers => 'Wachten op andere spelers…';

  @override
  String cardsCount(int count) {
    return 'Aantal kaarten: $count';
  }

  @override
  String cardsSelected(int count) {
    return 'Geselecteerde kaarten: $count';
  }

  @override
  String get you => 'jij';

  @override
  String get galleryBots => 'Bots';

  @override
  String get galleryAddBot => 'Bot toevoegen';

  @override
  String get galleryRemoveBot => 'Bot verwijderen';

  @override
  String get galleryHumanPlayers => 'Menselijke spelers';

  @override
  String get galleryOtherNames => 'Ook bekend als';

  @override
  String get lobbyTitle => 'Spellobby';

  @override
  String get lobbyPlayers => 'Spelers';

  @override
  String get lobbyInvite => 'Spelers uitnodigen';

  @override
  String get lobbyServerOffline => 'Server offline';

  @override
  String get lobbyConnectionDetails => 'Verbindingsgegevens';

  @override
  String get lobbyConnected => 'Verbonden';

  @override
  String get lobbyReconnecting => 'Opnieuw verbinden…';

  @override
  String get lobbyDisconnected => 'Verbinding verbroken';

  @override
  String get lobbyReady => 'Klaar om te spelen';

  @override
  String get lobbyCopied => 'Gekopieerd';

  @override
  String get lobbyShowPassword => 'Wachtwoord tonen';

  @override
  String get lobbyHidePassword => 'Wachtwoord verbergen';

  @override
  String get lobbySameAddress =>
      'Open hetzelfde adres als eerder om opnieuw te verbinden.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Minimaal $count spelers vereist.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Maximaal $count spelers. Verwijder extra spelers.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Geen webadres beschikbaar. Herstart de server.';
}
