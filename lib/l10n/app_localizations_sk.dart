// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get settings => 'Nastavenia';

  @override
  String get language => 'Jazyk';

  @override
  String get systemDefault => 'Predvolené nastavenie systému';

  @override
  String get appearance => 'Vzhľad';

  @override
  String get light => 'Svetlý';

  @override
  String get dark => 'Tmavý';

  @override
  String get system => 'Systém';

  @override
  String get soundVibration => 'Zvuk a vibrácie';

  @override
  String get sound => 'Zvuk';

  @override
  String get vibration => 'Vibrácie';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Meno hráča';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Predvoľby hry';

  @override
  String get cardBack => 'Rub kariet';

  @override
  String get classic => 'Klasický';

  @override
  String get blue => 'Modrý';

  @override
  String get red => 'Červený';

  @override
  String get green => 'Zelený';

  @override
  String get accessibility => 'Prístupnosť';

  @override
  String get textSize => 'Veľkosť textu';

  @override
  String get highContrast => 'Vysoký kontrast';

  @override
  String get privacy => 'Súkromie';

  @override
  String get camera => 'Fotoaparát';

  @override
  String get cameraAccess =>
      'Pri skenovaní QR kódov sa vyžaduje prístup k fotoaparátu.';

  @override
  String get cameraInfo => 'Informácie o fotoaparáte';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Informácie';

  @override
  String get version => 'Verzia 1.0.0';

  @override
  String get licenses => 'Licencie';

  @override
  String get aboutApp => 'O aplikácii';

  @override
  String get appDescription =>
      'Sme tri študentky informatiky, ktoré chceli vytvoriť niečo zábavné, čo spája ľudí. Local Play vzniklo v rámci univerzitného projektu na univerzite v Örebro vo Švédsku.\n\nDúfame, že vás hranie bude baviť rovnako ako nás tvorba aplikácie! Ak máte spätnú väzbu, návrhy alebo nápady, neváhajte nás kontaktovať.\n\nPríjemnú zábavu pri hraní!';

  @override
  String get enterName => 'Zadajte svoje meno';

  @override
  String get cancel => 'Zrušiť';

  @override
  String get save => 'Uložiť';

  @override
  String get hostGame => 'Vytvoriť hru';

  @override
  String get selectGame => 'Vyberte hru';

  @override
  String get playOffline => 'Hrajte spolu bez internetu.';

  @override
  String get serverRunning => 'Server beží';

  @override
  String get roomOpen => 'Vaša miestnosť zostáva otvorená';

  @override
  String get stopServer => 'Zastaviť server';

  @override
  String get stopServerDisconnectInfo =>
      'Zastavenie servera odpojí všetkých pripojených hráčov.';

  @override
  String get includingBots => '(vrátane botov)';

  @override
  String get keepServerQuestion => 'Nechať server bežať?';

  @override
  String get keepServerInfo =>
      'Pripojení hráči sa môžu pridať k ďalšej hre bez opätovného pripojenia.';

  @override
  String get keepServer => 'Ponechať server';

  @override
  String get joinLocalPlay => 'Pripojiť sa k LocalPlay';

  @override
  String get pleaseWait => 'Čakajte, prosím...';

  @override
  String get startServer => 'Spustiť server';

  @override
  String get scanWifi => '1. Naskenujte kód na pripojenie k Wi-Fi';

  @override
  String get openBrowser => '2. Otvorte hru v prehliadači';

  @override
  String get websiteQr => 'QR kód stránky';

  @override
  String get mdnsError => 'Nepodarilo sa spustiť mDNS. Použite IP adresu.';

  @override
  String get noInternet => 'Upozornenie na chýbajúci internet je normálne.';

  @override
  String get youHost => 'Ste hostiteľ';

  @override
  String get removePlayer => 'Odobrať hráča';

  @override
  String get startGame => 'Začať hru';

  @override
  String get endGame => 'Ukončiť hru?';

  @override
  String get endGameInfo => 'Tým sa ukončí aktuálne kolo pre všetkých.';

  @override
  String get endRound => 'Ukončiť kolo';

  @override
  String get backSelection => 'Späť na výber hry';

  @override
  String get freePlayDescription => 'Bez vynútených pravidiel hry';

  @override
  String get freePlayLobby =>
      'Voľná hra nemá automatického súpera. Môžete experimentovať sami.';

  @override
  String get presidentDescription =>
      'Klasické karty · zbavte sa svojich kariet';

  @override
  String get blackjackDescription =>
      'Potiahnite kartu alebo zostaňte proti krupiérovi';

  @override
  String get blackjackLobby => 'Krupiér je automatický. Môžete hrať sami.';

  @override
  String get werewolfDescription => 'Tajné roly a sociálna dedukcia';

  @override
  String get unoDescription => 'Priraďujte farby a čísla.';

  @override
  String get unoLobby => 'Boty doplnia stôl na dvoch hráčov.';

  @override
  String get ludoDescription => 'Hoďte kockou a pretekajte do cieľa.';

  @override
  String get ludoLobby => 'Boty doplnia hraciu plochu na dvoch hráčov.';

  @override
  String get kittensDescription =>
      'Vyhnite sa výbušnému mačiatku a zostaňte posledným živým hráčom.';

  @override
  String get kittensLobby => 'Boty sa podľa potreby pridajú automaticky.';

  @override
  String errorMessage(String message) {
    return 'Chyba: $message';
  }

  @override
  String networkName(String name) {
    return 'Sieť: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Heslo: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Náhradná IP adresa: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Hráči ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return 'Počet hráčov: $count';
  }

  @override
  String playersRange(int min, int max) {
    return 'Hráči: $min–$max';
  }

  @override
  String botsAdded(int count) {
    return 'Pri spustení sa pridajú boty: $count.';
  }

  @override
  String startingCards(int count) {
    return 'Počiatočné karty na hráča: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Boty doplnia stôl na $count hráčov.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Boty doplnia dedinu na $count hráčov.';
  }

  @override
  String get chooseColour => 'Vyberte farbu';

  @override
  String get close => 'Zavrieť';

  @override
  String get deselect => 'Zrušiť výber';

  @override
  String get selectCard => 'Vybrať';

  @override
  String get howToPlay => 'Ako hrať';

  @override
  String get howToPlayTooltip => 'Ako hrať';

  @override
  String get gotIt => 'Rozumiem!';

  @override
  String get botDifficulty => 'Obtiažnosť botov';

  @override
  String get emptyPile => 'Prázdne';

  @override
  String get noCards => 'Žiadne karty';

  @override
  String get drawPileHit => 'Dobierací balíček · Dobrať';

  @override
  String get drawPile => 'Dobierací balíček';

  @override
  String get yourHand => 'Vaše karty';

  @override
  String get swipeCard => 'Zahrajte kartu potiahnutím nahor';

  @override
  String get waitingPlayers => 'Čakanie na ostatných hráčov…';

  @override
  String cardsCount(int count) {
    return 'Počet kariet: $count';
  }

  @override
  String cardsSelected(int count) {
    return 'Vybrané karty: $count';
  }

  @override
  String get you => 'vy';

  @override
  String get galleryBots => 'Boti';

  @override
  String get galleryAddBot => 'Pridať bota';

  @override
  String get galleryRemoveBot => 'Odobrať bota';

  @override
  String get galleryHumanPlayers => 'Ľudskí hráči';

  @override
  String get galleryOtherNames => 'Známe aj ako';

  @override
  String get lobbyTitle => 'Herná lobby';

  @override
  String get lobbyPlayers => 'Hráči';

  @override
  String get lobbyInvite => 'Pozvať hráčov';

  @override
  String get lobbyServerOffline => 'Server je offline';

  @override
  String get lobbyConnectionDetails => 'Podrobnosti pripojenia';

  @override
  String get lobbyConnected => 'Pripojené';

  @override
  String get lobbyReconnecting => 'Opätovné pripájanie…';

  @override
  String get lobbyDisconnected => 'Odpojené';

  @override
  String get lobbyReady => 'Pripravené na hru';

  @override
  String get lobbyCopied => 'Skopírované';

  @override
  String get lobbyShowPassword => 'Zobraziť heslo';

  @override
  String get lobbyHidePassword => 'Skryť heslo';

  @override
  String get lobbySameAddress =>
      'Na opätovné pripojenie otvor rovnakú adresu ako predtým.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Minimálny počet hráčov: $count.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Maximálny počet hráčov: $count. Odober nadbytočných hráčov.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Webová adresa nie je dostupná. Reštartuj server.';
}
