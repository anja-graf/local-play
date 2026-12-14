// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get settings => 'Innstillinger';

  @override
  String get language => 'Språk';

  @override
  String get systemDefault => 'Systemstandard';

  @override
  String get appearance => 'Utseende';

  @override
  String get light => 'Lys';

  @override
  String get dark => 'Mørk';

  @override
  String get system => 'System';

  @override
  String get soundVibration => 'Lyd og vibrasjon';

  @override
  String get sound => 'Lyd';

  @override
  String get vibration => 'Vibrasjon';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Spillernavn';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Spillinnstillinger';

  @override
  String get cardBack => 'Kortbakside';

  @override
  String get classic => 'Klassisk';

  @override
  String get blue => 'Blå';

  @override
  String get red => 'Rød';

  @override
  String get green => 'Grønn';

  @override
  String get accessibility => 'Tilgjengelighet';

  @override
  String get textSize => 'Tekststørrelse';

  @override
  String get highContrast => 'Høy kontrast';

  @override
  String get privacy => 'Personvern';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraAccess =>
      'Kameratilgang etterspørres ved skanning av QR-koder.';

  @override
  String get cameraInfo => 'Kamerainformasjon';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Om';

  @override
  String get version => 'Versjon 1.0.0';

  @override
  String get licenses => 'Lisenser';

  @override
  String get aboutApp => 'Om appen';

  @override
  String get appDescription =>
      'Vi er tre informatikkstudenter som ønsket å lage noe morsomt som bringer mennesker sammen. Local Play ble utviklet som en del av et universitetsprosjekt ved Örebro universitet i Sverige.\n\nVi håper dere har det like gøy med å spille som vi hadde med å lage appen! Har dere tilbakemeldinger, forslag eller ideer, må dere gjerne kontakte oss.\n\nKos dere med spillingen!';

  @override
  String get enterName => 'Skriv inn navnet ditt';

  @override
  String get cancel => 'Avbryt';

  @override
  String get save => 'Lagre';

  @override
  String get hostGame => 'Vær vert for et spill';

  @override
  String get selectGame => 'Velg et spill';

  @override
  String get playOffline => 'Spill sammen uten internett.';

  @override
  String get serverRunning => 'Serveren kjører';

  @override
  String get roomOpen => 'Rommet ditt forblir åpent';

  @override
  String get stopServer => 'Stopp server';

  @override
  String get stopServerDisconnectInfo =>
      'Hvis serveren stoppes, kobles alle tilkoblede spillere fra.';

  @override
  String get includingBots => '(inkludert roboter)';

  @override
  String get keepServerQuestion => 'Skal serveren fortsette å kjøre?';

  @override
  String get keepServerInfo =>
      'Tilkoblede spillere kan bli med i neste spill uten å koble til på nytt.';

  @override
  String get keepServer => 'Behold server';

  @override
  String get joinLocalPlay => 'Bli med i LocalPlay';

  @override
  String get pleaseWait => 'Vent litt...';

  @override
  String get startServer => 'Start server';

  @override
  String get scanWifi => '1. Skann for å koble til Wi-Fi';

  @override
  String get openBrowser => '2. Åpne spillet i nettleseren';

  @override
  String get websiteQr => 'QR-kode til nettsiden';

  @override
  String get mdnsError => 'mDNS kunne ikke startes. Bruk IP-adressen.';

  @override
  String get noInternet =>
      'Advarselen om manglende internettforbindelse er normal.';

  @override
  String get youHost => 'Du er verten';

  @override
  String get removePlayer => 'Fjern spiller';

  @override
  String get startGame => 'Start spill';

  @override
  String get endGame => 'Avslutte spillet?';

  @override
  String get endGameInfo => 'Dette avslutter den nåværende runden for alle.';

  @override
  String get endRound => 'Avslutt runde';

  @override
  String get backSelection => 'Tilbake til spillvalg';

  @override
  String get freePlayDescription => 'Ingen faste spilleregler';

  @override
  String get freePlayLobby =>
      'Fritt spill har ingen automatisk motstander. Du kan eksperimentere alene.';

  @override
  String get presidentDescription => 'Klassiske kort · bli kvitt kortene dine';

  @override
  String get blackjackDescription => 'Trekk kort eller stå mot dealeren';

  @override
  String get blackjackLobby => 'Dealeren er automatisk. Du kan spille alene.';

  @override
  String get werewolfDescription => 'Hemmelige roller og sosial deduksjon';

  @override
  String get unoDescription => 'Match farger og tall.';

  @override
  String get unoLobby => 'Roboter fyller bordet opp til to spillere.';

  @override
  String get ludoDescription => 'Kast terningen og kom først i mål.';

  @override
  String get ludoLobby => 'Roboter fyller brettet opp til to spillere.';

  @override
  String get kittensDescription =>
      'Unngå den eksploderende kattungen og vær den siste overlevende spilleren.';

  @override
  String get kittensLobby => 'Roboter legges til automatisk ved behov.';

  @override
  String errorMessage(String message) {
    return 'Feil: $message';
  }

  @override
  String networkName(String name) {
    return 'Nettverk: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Passord: $password';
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
    return '$count roboter legges til ved start.';
  }

  @override
  String startingCards(int count) {
    return 'Startkort per spiller: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Roboter fyller bordet opp til $count spillere.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Roboter fyller landsbyen opp til $count spillere.';
  }

  @override
  String get chooseColour => 'Velg en farge';

  @override
  String get close => 'Lukk';

  @override
  String get deselect => 'Opphev valg';

  @override
  String get selectCard => 'Velg';

  @override
  String get howToPlay => 'Slik spiller du';

  @override
  String get howToPlayTooltip => 'Slik spiller du';

  @override
  String get gotIt => 'Skjønner!';

  @override
  String get botDifficulty => 'Vanskelighetsgrad for roboter';

  @override
  String get emptyPile => 'Tom';

  @override
  String get noCards => 'Ingen kort';

  @override
  String get drawPileHit => 'Trekkbunke · Trekk kort';

  @override
  String get drawPile => 'Trekkbunke';

  @override
  String get yourHand => 'Hånden din';

  @override
  String get swipeCard => 'Sveip et kort opp for å spille det';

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
  String get you => 'deg';

  @override
  String get galleryBots => 'Boter';

  @override
  String get galleryAddBot => 'Legg til bot';

  @override
  String get galleryRemoveBot => 'Fjern bot';

  @override
  String get galleryHumanPlayers => 'Menneskelige spillere';

  @override
  String get galleryOtherNames => 'Også kjent som';

  @override
  String get lobbyTitle => 'Spillobby';

  @override
  String get lobbyPlayers => 'Spillere';

  @override
  String get lobbyInvite => 'Inviter spillere';

  @override
  String get lobbyServerOffline => 'Serveren er frakoblet';

  @override
  String get lobbyConnectionDetails => 'Tilkoblingsdetaljer';

  @override
  String get lobbyConnected => 'Tilkoblet';

  @override
  String get lobbyReconnecting => 'Kobler til på nytt…';

  @override
  String get lobbyDisconnected => 'Frakoblet';

  @override
  String get lobbyReady => 'Klar til å spille';

  @override
  String get lobbyCopied => 'Kopiert';

  @override
  String get lobbyShowPassword => 'Vis passord';

  @override
  String get lobbyHidePassword => 'Skjul passord';

  @override
  String get lobbySameAddress =>
      'Åpne samme adresse som før for å koble til igjen.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Minst $count spillere kreves.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Maks $count spillere. Fjern ekstra spillere.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Ingen nettadresse tilgjengelig. Start serveren på nytt.';
}
