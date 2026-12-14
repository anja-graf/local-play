// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get settings => 'Inställningar';

  @override
  String get language => 'Språk';

  @override
  String get systemDefault => 'Systemspråk';

  @override
  String get appearance => 'Utseende';

  @override
  String get light => 'Ljust';

  @override
  String get dark => 'Mörkt';

  @override
  String get system => 'System';

  @override
  String get soundVibration => 'Ljud och vibration';

  @override
  String get sound => 'Ljud';

  @override
  String get vibration => 'Vibration';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Spelarnamn';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Spelinställningar';

  @override
  String get cardBack => 'Kortbaksida';

  @override
  String get classic => 'Klassisk';

  @override
  String get blue => 'Blå';

  @override
  String get red => 'Röd';

  @override
  String get green => 'Grön';

  @override
  String get accessibility => 'Tillgänglighet';

  @override
  String get textSize => 'Textstorlek';

  @override
  String get highContrast => 'Hög kontrast';

  @override
  String get privacy => 'Integritet';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraAccess => 'Kameraåtkomst begärs när QR-koder skannas.';

  @override
  String get cameraInfo => 'Kamerainformation';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Om appen';

  @override
  String get version => 'Version 1.0.0';

  @override
  String get licenses => 'Licenser';

  @override
  String get aboutApp => 'Om appen';

  @override
  String get appDescription =>
      'Vi är tre datavetenskapsstudenter som ville skapa något roligt som för människor samman. Local Play utvecklades som en del av ett universitetsprojekt vid Örebro universitet i Sverige.\n\nVi hoppas att ni har lika roligt när ni spelar som vi hade när vi utvecklade appen! Om ni har feedback, förslag eller idéer får ni gärna kontakta oss.\n\nHa så kul när ni spelar!';

  @override
  String get enterName => 'Ange ditt namn';

  @override
  String get cancel => 'Avbryt';

  @override
  String get save => 'Spara';

  @override
  String get hostGame => 'Starta spelserver';

  @override
  String get selectGame => 'Välj ett spel';

  @override
  String get playOffline => 'Spela tillsammans utan internet.';

  @override
  String get serverRunning => 'Servern är igång';

  @override
  String get roomOpen => 'Ditt spelrum är fortfarande öppet';

  @override
  String get stopServer => 'Stoppa servern';

  @override
  String get stopServerDisconnectInfo =>
      'Om du stoppar servern kopplas alla anslutna spelare från.';

  @override
  String get includingBots => '(inklusive botar)';

  @override
  String get keepServerQuestion => 'Låta servern fortsätta köra?';

  @override
  String get keepServerInfo =>
      'Anslutna spelare kan gå med i nästa spel utan att ansluta igen.';

  @override
  String get keepServer => 'Behåll servern';

  @override
  String get joinLocalPlay => 'Gå med i LocalPlay';

  @override
  String get pleaseWait => 'Vänta ...';

  @override
  String get startServer => 'Starta servern';

  @override
  String get scanWifi => '1. Skanna för att ansluta till Wi-Fi';

  @override
  String get openBrowser => '2. Öppna spelet i webbläsaren';

  @override
  String get websiteQr => 'QR-kod för webbsidan';

  @override
  String get mdnsError => 'mDNS kunde inte startas. Använd IP-adressen.';

  @override
  String get noInternet => 'Varningen ”Ingen internetanslutning” är normal.';

  @override
  String get youHost => 'Du är värd';

  @override
  String get removePlayer => 'Ta bort spelare';

  @override
  String get startGame => 'Starta spelet';

  @override
  String get endGame => 'Avsluta spelet?';

  @override
  String get endGameInfo => 'Detta avslutar den pågående omgången för alla.';

  @override
  String get endRound => 'Avsluta omgången';

  @override
  String get backSelection => 'Tillbaka till spelvalet';

  @override
  String get freePlayDescription => 'Inga tvingande spelregler';

  @override
  String get freePlayLobby =>
      'Fritt spel har inga automatiska motståndare. Du kan prova på egen hand.';

  @override
  String get presidentDescription => 'Klassiska kort · bli av med dina kort';

  @override
  String get blackjackDescription => 'Ta kort eller stanna mot dealern';

  @override
  String get blackjackLobby =>
      'Dealern spelar automatiskt. Du kan spela ensam.';

  @override
  String get werewolfDescription => 'Hemliga roller och social deduktion';

  @override
  String get unoDescription => 'Matcha färger och siffror.';

  @override
  String get unoLobby => 'Botar fyller bordet upp till två spelare.';

  @override
  String get ludoDescription => 'Slå tärningen och tävla till målet.';

  @override
  String get ludoLobby => 'Botar fyller spelet upp till två spelare.';

  @override
  String get kittensDescription =>
      'Undvik Exploding Kitten och bli den sista överlevande.';

  @override
  String get kittensLobby => 'Botar läggs till automatiskt vid behov.';

  @override
  String errorMessage(String message) {
    return 'Fel: $message';
  }

  @override
  String networkName(String name) {
    return 'Nätverk: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Lösenord: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Alternativ IP-adress: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Spelare ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count spelare';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max spelare';
  }

  @override
  String botsAdded(int count) {
    return '$count bot(ar) läggs till när du startar.';
  }

  @override
  String startingCards(int count) {
    return 'Startkort per spelare: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Botar fyller bordet upp till $count spelare.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Botar fyller byn upp till $count spelare.';
  }

  @override
  String get chooseColour => 'Välj en färg';

  @override
  String get close => 'Stäng';

  @override
  String get deselect => 'Avmarkera';

  @override
  String get selectCard => 'Välj';

  @override
  String get howToPlay => 'Spelregler';

  @override
  String get howToPlayTooltip => 'Spelregler';

  @override
  String get gotIt => 'Jag förstår!';

  @override
  String get botDifficulty => 'Botarnas svårighetsgrad';

  @override
  String get emptyPile => 'Tomt';

  @override
  String get noCards => 'Inga kort';

  @override
  String get drawPileHit => 'Draghög · Ta kort';

  @override
  String get drawPile => 'Draghög';

  @override
  String get yourHand => 'Din hand';

  @override
  String get swipeCard => 'Svep ett kort uppåt för att spela det';

  @override
  String get waitingPlayers => 'Väntar på andra spelare …';

  @override
  String cardsCount(int count) {
    return '$count kort';
  }

  @override
  String cardsSelected(int count) {
    return '$count kort valda';
  }

  @override
  String get you => 'du';

  @override
  String get galleryBots => 'Botar';

  @override
  String get galleryAddBot => 'Lägg till bot';

  @override
  String get galleryRemoveBot => 'Ta bort bot';

  @override
  String get galleryHumanPlayers => 'Mänskliga spelare';

  @override
  String get galleryOtherNames => 'Även känt som';

  @override
  String get lobbyTitle => 'Spellobby';

  @override
  String get lobbyPlayers => 'Spelare';

  @override
  String get lobbyInvite => 'Bjud in spelare';

  @override
  String get lobbyServerOffline => 'Servern är offline';

  @override
  String get lobbyConnectionDetails => 'Anslutningsuppgifter';

  @override
  String get lobbyConnected => 'Ansluten';

  @override
  String get lobbyReconnecting => 'Återansluter…';

  @override
  String get lobbyDisconnected => 'Frånkopplad';

  @override
  String get lobbyReady => 'Redo att spela';

  @override
  String get lobbyCopied => 'Kopierat';

  @override
  String get lobbyShowPassword => 'Visa lösenord';

  @override
  String get lobbyHidePassword => 'Dölj lösenord';

  @override
  String get lobbySameAddress =>
      'Öppna samma adress som tidigare för att återansluta.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Minst $count spelare krävs.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Högst $count spelare. Ta bort extra spelare.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Ingen webbadress tillgänglig. Starta om servern.';
}
