// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get settings => 'Indstillinger';

  @override
  String get language => 'Sprog';

  @override
  String get systemDefault => 'Systemstandard';

  @override
  String get appearance => 'Udseende';

  @override
  String get light => 'Lys';

  @override
  String get dark => 'Mørk';

  @override
  String get system => 'System';

  @override
  String get soundVibration => 'Lyd og vibration';

  @override
  String get sound => 'Lyd';

  @override
  String get vibration => 'Vibration';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Spillernavn';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Spilindstillinger';

  @override
  String get cardBack => 'Kortbagside';

  @override
  String get classic => 'Klassisk';

  @override
  String get blue => 'Blå';

  @override
  String get red => 'Rød';

  @override
  String get green => 'Grøn';

  @override
  String get accessibility => 'Tilgængelighed';

  @override
  String get textSize => 'Tekststørrelse';

  @override
  String get highContrast => 'Høj kontrast';

  @override
  String get privacy => 'Privatliv';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraAccess =>
      'Der anmodes om kameraadgang ved scanning af QR-koder.';

  @override
  String get cameraInfo => 'Kamerainfo';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Om';

  @override
  String get version => 'Version 1.0.0';

  @override
  String get licenses => 'Licenser';

  @override
  String get aboutApp => 'Om appen';

  @override
  String get appDescription =>
      'Vi er tre datalogistuderende, der gerne ville skabe noget sjovt, som bringer mennesker sammen. Local Play blev udviklet som en del af et universitetsprojekt på Örebro universitet i Sverige.\n\nVi håber, at I har det lige så sjovt med at spille, som vi havde med at udvikle appen! Hvis I har feedback, forslag eller idéer, er I meget velkomne til at kontakte os.\n\nGod fornøjelse med spillet!';

  @override
  String get enterName => 'Indtast dit navn';

  @override
  String get cancel => 'Annuller';

  @override
  String get save => 'Gem';

  @override
  String get hostGame => 'Vær vært for et spil';

  @override
  String get selectGame => 'Vælg et spil';

  @override
  String get playOffline => 'Spil sammen uden internet.';

  @override
  String get serverRunning => 'Serveren kører';

  @override
  String get roomOpen => 'Dit rum forbliver åbent';

  @override
  String get stopServer => 'Stop server';

  @override
  String get stopServerDisconnectInfo =>
      'Hvis serveren stoppes, afbrydes forbindelsen for alle tilsluttede spillere.';

  @override
  String get includingBots => '(inklusive bots)';

  @override
  String get keepServerQuestion => 'Skal serveren fortsætte med at køre?';

  @override
  String get keepServerInfo =>
      'Tilsluttede spillere kan deltage i dit næste spil uden at oprette forbindelse igen.';

  @override
  String get keepServer => 'Behold server';

  @override
  String get joinLocalPlay => 'Deltag i LocalPlay';

  @override
  String get pleaseWait => 'Vent venligst...';

  @override
  String get startServer => 'Start server';

  @override
  String get scanWifi => '1. Scan for at tilslutte Wi-Fi';

  @override
  String get openBrowser => '2. Åbn spillet i din browser';

  @override
  String get websiteQr => 'QR-kode til hjemmesiden';

  @override
  String get mdnsError => 'mDNS kunne ikke startes. Brug IP-adressen.';

  @override
  String get noInternet =>
      'Advarslen om manglende internetforbindelse er normal.';

  @override
  String get youHost => 'Du er værten';

  @override
  String get removePlayer => 'Fjern spiller';

  @override
  String get startGame => 'Start spil';

  @override
  String get endGame => 'Afslut spil?';

  @override
  String get endGameInfo => 'Dette afslutter den aktuelle runde for alle.';

  @override
  String get endRound => 'Afslut runde';

  @override
  String get backSelection => 'Tilbage til spilvalg';

  @override
  String get freePlayDescription => 'Ingen faste spilleregler';

  @override
  String get freePlayLobby =>
      'Frit spil har ingen automatisk modstander. Du kan eksperimentere alene.';

  @override
  String get presidentDescription => 'Klassiske kort · kom af med dine kort';

  @override
  String get blackjackDescription => 'Træk kort eller stå mod dealeren';

  @override
  String get blackjackLobby => 'Dealeren er automatisk. Du kan spille alene.';

  @override
  String get werewolfDescription => 'Hemmelige roller og social deduktion';

  @override
  String get unoDescription => 'Match farver og tal.';

  @override
  String get unoLobby => 'Bots fylder bordet op til to spillere.';

  @override
  String get ludoDescription => 'Kast terningen og kom først i mål.';

  @override
  String get ludoLobby => 'Bots fylder brættet op til to spillere.';

  @override
  String get kittensDescription =>
      'Undgå den eksploderende killing og vær den sidste overlevende spiller.';

  @override
  String get kittensLobby => 'Bots tilføjes automatisk efter behov.';

  @override
  String errorMessage(String message) {
    return 'Fejl: $message';
  }

  @override
  String networkName(String name) {
    return 'Netværk: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Adgangskode: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Alternativ IP-adresse: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Spillere ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count spillere';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max spillere';
  }

  @override
  String botsAdded(int count) {
    return 'Der tilføjes $count bots ved start.';
  }

  @override
  String startingCards(int count) {
    return 'Startkort pr. spiller: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Bots fylder bordet op til $count spillere.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Bots fylder landsbyen op til $count spillere.';
  }

  @override
  String get chooseColour => 'Vælg en farve';

  @override
  String get close => 'Luk';

  @override
  String get deselect => 'Fravælg';

  @override
  String get selectCard => 'Vælg';

  @override
  String get howToPlay => 'Sådan spiller du';

  @override
  String get howToPlayTooltip => 'Sådan spiller du';

  @override
  String get gotIt => 'Forstået!';

  @override
  String get botDifficulty => 'Bot-sværhedsgrad';

  @override
  String get emptyPile => 'Tom';

  @override
  String get noCards => 'Ingen kort';

  @override
  String get drawPileHit => 'Trækbunke · Træk kort';

  @override
  String get drawPile => 'Trækbunke';

  @override
  String get yourHand => 'Dine kort';

  @override
  String get swipeCard => 'Stryg et kort op for at spille det';

  @override
  String get waitingPlayers => 'Venter på andre spillere…';

  @override
  String cardsCount(int count) {
    return '$count kort';
  }

  @override
  String cardsSelected(int count) {
    return '$count kort valgt';
  }

  @override
  String get you => 'dig';

  @override
  String get galleryBots => 'Bots';

  @override
  String get galleryAddBot => 'Tilføj bot';

  @override
  String get galleryRemoveBot => 'Fjern bot';

  @override
  String get galleryHumanPlayers => 'Menneskelige spillere';

  @override
  String get galleryOtherNames => 'Også kendt som';

  @override
  String get lobbyTitle => 'Spillobby';

  @override
  String get lobbyPlayers => 'Spillere';

  @override
  String get lobbyInvite => 'Inviter spillere';

  @override
  String get lobbyServerOffline => 'Server offline';

  @override
  String get lobbyConnectionDetails => 'Forbindelsesoplysninger';

  @override
  String get lobbyConnected => 'Forbundet';

  @override
  String get lobbyReconnecting => 'Forbinder igen…';

  @override
  String get lobbyDisconnected => 'Afbrudt';

  @override
  String get lobbyReady => 'Klar til at spille';

  @override
  String get lobbyCopied => 'Kopieret';

  @override
  String get lobbyShowPassword => 'Vis adgangskode';

  @override
  String get lobbyHidePassword => 'Skjul adgangskode';

  @override
  String get lobbySameAddress =>
      'Åbn samme adresse som før for at forbinde igen.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Mindst $count spillere kræves.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Maks. $count spillere. Fjern ekstra spillere.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Ingen webadresse tilgængelig. Genstart serveren.';
}
