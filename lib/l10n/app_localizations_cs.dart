// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get settings => 'Nastavení';

  @override
  String get language => 'Jazyk';

  @override
  String get systemDefault => 'Výchozí nastavení systému';

  @override
  String get appearance => 'Vzhled';

  @override
  String get light => 'Světlý';

  @override
  String get dark => 'Tmavý';

  @override
  String get system => 'Systém';

  @override
  String get soundVibration => 'Zvuk a vibrace';

  @override
  String get sound => 'Zvuk';

  @override
  String get vibration => 'Vibrace';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Jméno hráče';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Předvolby hry';

  @override
  String get cardBack => 'Rub karet';

  @override
  String get classic => 'Klasický';

  @override
  String get blue => 'Modrý';

  @override
  String get red => 'Červený';

  @override
  String get green => 'Zelený';

  @override
  String get accessibility => 'Přístupnost';

  @override
  String get textSize => 'Velikost textu';

  @override
  String get highContrast => 'Vysoký kontrast';

  @override
  String get privacy => 'Soukromí';

  @override
  String get camera => 'Fotoaparát';

  @override
  String get cameraAccess =>
      'Při skenování QR kódů se požaduje přístup k fotoaparátu.';

  @override
  String get cameraInfo => 'Informace o fotoaparátu';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Informace';

  @override
  String get version => 'Verze 1.0.0';

  @override
  String get licenses => 'Licence';

  @override
  String get aboutApp => 'O aplikaci';

  @override
  String get appDescription =>
      'Jsme tři studentky informatiky, které chtěly vytvořit něco zábavného, co spojuje lidi. Local Play vzniklo v rámci univerzitního projektu na univerzitě v Örebro ve Švédsku.\n\nDoufáme, že vás hraní bude bavit stejně jako nás tvorba aplikace! Pokud máte zpětnou vazbu, návrhy nebo nápady, neváhejte se na nás obrátit.\n\nPříjemnou zábavu při hraní!';

  @override
  String get enterName => 'Zadejte své jméno';

  @override
  String get cancel => 'Zrušit';

  @override
  String get save => 'Uložit';

  @override
  String get hostGame => 'Vytvořit hru';

  @override
  String get selectGame => 'Vyberte hru';

  @override
  String get playOffline => 'Hrajte společně bez internetu.';

  @override
  String get serverRunning => 'Server běží';

  @override
  String get roomOpen => 'Vaše místnost zůstává otevřená';

  @override
  String get stopServer => 'Zastavit server';

  @override
  String get stopServerDisconnectInfo =>
      'Zastavení serveru odpojí všechny připojené hráče.';

  @override
  String get includingBots => '(včetně botů)';

  @override
  String get keepServerQuestion => 'Nechat server běžet?';

  @override
  String get keepServerInfo =>
      'Připojení hráči se mohou přidat k další hře bez opětovného připojení.';

  @override
  String get keepServer => 'Ponechat server';

  @override
  String get joinLocalPlay => 'Připojit se k LocalPlay';

  @override
  String get pleaseWait => 'Čekejte prosím...';

  @override
  String get startServer => 'Spustit server';

  @override
  String get scanWifi => '1. Naskenujte kód pro připojení k Wi-Fi';

  @override
  String get openBrowser => '2. Otevřete hru v prohlížeči';

  @override
  String get websiteQr => 'QR kód webu';

  @override
  String get mdnsError => 'Nepodařilo se spustit mDNS. Použijte IP adresu.';

  @override
  String get noInternet => 'Upozornění na chybějící internet je normální.';

  @override
  String get youHost => 'Jste hostitel';

  @override
  String get removePlayer => 'Odebrat hráče';

  @override
  String get startGame => 'Začít hru';

  @override
  String get endGame => 'Ukončit hru?';

  @override
  String get endGameInfo => 'Tím skončí aktuální kolo pro všechny.';

  @override
  String get endRound => 'Ukončit kolo';

  @override
  String get backSelection => 'Zpět k výběru hry';

  @override
  String get freePlayDescription => 'Bez vynucených pravidel hry';

  @override
  String get freePlayLobby =>
      'Volná hra nemá automatického soupeře. Můžete experimentovat sami.';

  @override
  String get presidentDescription => 'Klasické karty · zbavte se svých karet';

  @override
  String get blackjackDescription =>
      'Táhněte kartu nebo zůstaňte proti krupiérovi';

  @override
  String get blackjackLobby => 'Krupiér je automatický. Můžete hrát sami.';

  @override
  String get werewolfDescription => 'Tajné role a sociální dedukce';

  @override
  String get unoDescription => 'Přiřazujte barvy a čísla.';

  @override
  String get unoLobby => 'Boti doplní stůl na dva hráče.';

  @override
  String get ludoDescription => 'Hoďte kostkou a závoďte do cíle.';

  @override
  String get ludoLobby => 'Boti doplní desku na dva hráče.';

  @override
  String get kittensDescription =>
      'Vyhněte se výbušnému kotěti a zůstaňte posledním živým hráčem.';

  @override
  String get kittensLobby => 'Boti budou podle potřeby přidáni automaticky.';

  @override
  String errorMessage(String message) {
    return 'Chyba: $message';
  }

  @override
  String networkName(String name) {
    return 'Síť: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Heslo: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Náhradní IP adresa: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Hráči ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return 'Počet hráčů: $count';
  }

  @override
  String playersRange(int min, int max) {
    return 'Hráči: $min–$max';
  }

  @override
  String botsAdded(int count) {
    return 'Při spuštění budou přidáni boti: $count.';
  }

  @override
  String startingCards(int count) {
    return 'Počáteční karty na hráče: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Boti doplní stůl na $count hráčů.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Boti doplní vesnici na $count hráčů.';
  }

  @override
  String get chooseColour => 'Vyberte barvu';

  @override
  String get close => 'Zavřít';

  @override
  String get deselect => 'Zrušit výběr';

  @override
  String get selectCard => 'Vybrat';

  @override
  String get howToPlay => 'Jak hrát';

  @override
  String get howToPlayTooltip => 'Jak hrát';

  @override
  String get gotIt => 'Rozumím!';

  @override
  String get botDifficulty => 'Obtížnost botů';

  @override
  String get emptyPile => 'Prázdné';

  @override
  String get noCards => 'Žádné karty';

  @override
  String get drawPileHit => 'Dobírací balíček · Dobrat';

  @override
  String get drawPile => 'Dobírací balíček';

  @override
  String get yourHand => 'Vaše karty';

  @override
  String get swipeCard => 'Zahrajte kartu tažením nahoru';

  @override
  String get waitingPlayers => 'Čekání na ostatní hráče…';

  @override
  String cardsCount(int count) {
    return 'Počet karet: $count';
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
  String get galleryAddBot => 'Přidat bota';

  @override
  String get galleryRemoveBot => 'Odebrat bota';

  @override
  String get galleryHumanPlayers => 'Lidští hráči';

  @override
  String get galleryOtherNames => 'Také známé jako';

  @override
  String get lobbyTitle => 'Herní lobby';

  @override
  String get lobbyPlayers => 'Hráči';

  @override
  String get lobbyInvite => 'Pozvat hráče';

  @override
  String get lobbyServerOffline => 'Server je offline';

  @override
  String get lobbyConnectionDetails => 'Podrobnosti připojení';

  @override
  String get lobbyConnected => 'Připojeno';

  @override
  String get lobbyReconnecting => 'Opětovné připojování…';

  @override
  String get lobbyDisconnected => 'Odpojeno';

  @override
  String get lobbyReady => 'Připraveno ke hře';

  @override
  String get lobbyCopied => 'Zkopírováno';

  @override
  String get lobbyShowPassword => 'Zobrazit heslo';

  @override
  String get lobbyHidePassword => 'Skrýt heslo';

  @override
  String get lobbySameAddress =>
      'Pro opětovné připojení otevři stejnou adresu jako předtím.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Minimální počet hráčů: $count.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Maximální počet hráčů: $count. Odeber přebytečné hráče.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Webová adresa není dostupná. Restartuj server.';
}
