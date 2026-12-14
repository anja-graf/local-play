// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get settings => 'Beállítások';

  @override
  String get language => 'Nyelv';

  @override
  String get systemDefault => 'Rendszer alapértelmezése';

  @override
  String get appearance => 'Megjelenés';

  @override
  String get light => 'Világos';

  @override
  String get dark => 'Sötét';

  @override
  String get system => 'Rendszer';

  @override
  String get soundVibration => 'Hang és rezgés';

  @override
  String get sound => 'Hang';

  @override
  String get vibration => 'Rezgés';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Játékos neve';

  @override
  String get avatar => 'Avatár';

  @override
  String get gamePreferences => 'Játékbeállítások';

  @override
  String get cardBack => 'Kártyahátlap';

  @override
  String get classic => 'Klasszikus';

  @override
  String get blue => 'Kék';

  @override
  String get red => 'Piros';

  @override
  String get green => 'Zöld';

  @override
  String get accessibility => 'Akadálymentesítés';

  @override
  String get textSize => 'Szövegméret';

  @override
  String get highContrast => 'Nagy kontraszt';

  @override
  String get privacy => 'Adatvédelem';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraAccess =>
      'A QR-kódok beolvasásakor kamera-hozzáférést kérünk.';

  @override
  String get cameraInfo => 'Kamerainformáció';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Névjegy';

  @override
  String get version => '1.0.0 verzió';

  @override
  String get licenses => 'Licencek';

  @override
  String get aboutApp => 'Az alkalmazásról';

  @override
  String get appDescription =>
      'Három informatikus hallgató vagyunk, akik valami szórakoztatót szerettek volna alkotni, ami összehozza az embereket. A Local Play egy egyetemi projekt keretében készült a svédországi Örebro Egyetemen.\n\nReméljük, hogy legalább annyira élvezitek a játékot, mint amennyire mi élveztük az elkészítését! Ha van visszajelzésetek, javaslatotok vagy ötletetek, bátran keressetek minket.\n\nJó szórakozást a játékhoz!';

  @override
  String get enterName => 'Add meg a neved';

  @override
  String get cancel => 'Mégse';

  @override
  String get save => 'Mentés';

  @override
  String get hostGame => 'Játék létrehozása';

  @override
  String get selectGame => 'Válassz játékot';

  @override
  String get playOffline => 'Játsszatok együtt internet nélkül.';

  @override
  String get serverRunning => 'A szerver fut';

  @override
  String get roomOpen => 'A szobád nyitva marad';

  @override
  String get stopServer => 'Szerver leállítása';

  @override
  String get stopServerDisconnectInfo =>
      'A szerver leállítása megszakítja az összes csatlakozott játékos kapcsolatát.';

  @override
  String get includingBots => '(botokkal együtt)';

  @override
  String get keepServerQuestion => 'Fusson tovább a szerver?';

  @override
  String get keepServerInfo =>
      'A csatlakozott játékosok újracsatlakozás nélkül beléphetnek a következő játékba.';

  @override
  String get keepServer => 'Szerver megtartása';

  @override
  String get joinLocalPlay => 'Csatlakozás a LocalPlayhez';

  @override
  String get pleaseWait => 'Kérjük, várj...';

  @override
  String get startServer => 'Szerver indítása';

  @override
  String get scanWifi => '1. Olvasd be a kódot a Wi-Fi-csatlakozáshoz';

  @override
  String get openBrowser => '2. Nyisd meg a játékot a böngészőben';

  @override
  String get websiteQr => 'A weboldal QR-kódja';

  @override
  String get mdnsError => 'Az mDNS nem indítható. Használd az IP-címet.';

  @override
  String get noInternet =>
      'Az internetkapcsolat hiányára figyelmeztető üzenet normális.';

  @override
  String get youHost => 'Te vagy a házigazda';

  @override
  String get removePlayer => 'Játékos eltávolítása';

  @override
  String get startGame => 'Játék indítása';

  @override
  String get endGame => 'Befejezed a játékot?';

  @override
  String get endGameInfo => 'Ezzel mindenki számára véget ér az aktuális kör.';

  @override
  String get endRound => 'Kör befejezése';

  @override
  String get backSelection => 'Vissza a játékválasztáshoz';

  @override
  String get freePlayDescription => 'Nincsenek kötelező játékszabályok';

  @override
  String get freePlayLobby =>
      'A szabad játékban nincs automatikus ellenfél. Egyedül is kísérletezhetsz.';

  @override
  String get presidentDescription =>
      'Klasszikus kártyák · szabadulj meg a lapjaidtól';

  @override
  String get blackjackDescription => 'Húzz lapot vagy állj meg az osztó ellen';

  @override
  String get blackjackLobby => 'Az osztó automatikus. Egyedül is játszhatsz.';

  @override
  String get werewolfDescription => 'Titkos szerepek és társas következtetés';

  @override
  String get unoDescription => 'Párosíts színeket és számokat.';

  @override
  String get unoLobby => 'A botok két játékosra egészítik ki az asztalt.';

  @override
  String get ludoDescription => 'Dobj a kockával és érj elsőként célba.';

  @override
  String get ludoLobby => 'A botok két játékosra egészítik ki a mezőnyt.';

  @override
  String get kittensDescription =>
      'Kerüld el a robbanó cicát, és maradj utolsóként életben.';

  @override
  String get kittensLobby => 'Szükség esetén automatikusan hozzáadunk botokat.';

  @override
  String errorMessage(String message) {
    return 'Hiba: $message';
  }

  @override
  String networkName(String name) {
    return 'Hálózat: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Jelszó: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Tartalék IP-cím: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Játékosok ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count játékos';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max játékos';
  }

  @override
  String botsAdded(int count) {
    return 'Induláskor $count bot csatlakozik.';
  }

  @override
  String startingCards(int count) {
    return 'Kezdőlapok játékosonként: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'A botok $count játékosra egészítik ki az asztalt.';
  }

  @override
  String werewolfLobby(int count) {
    return 'A botok $count játékosra egészítik ki a falut.';
  }

  @override
  String get chooseColour => 'Válassz színt';

  @override
  String get close => 'Bezárás';

  @override
  String get deselect => 'Kijelölés törlése';

  @override
  String get selectCard => 'Kijelölés';

  @override
  String get howToPlay => 'Játékszabályok';

  @override
  String get howToPlayTooltip => 'Játékszabályok';

  @override
  String get gotIt => 'Értem!';

  @override
  String get botDifficulty => 'Botok nehézségi szintje';

  @override
  String get emptyPile => 'Üres';

  @override
  String get noCards => 'Nincs kártya';

  @override
  String get drawPileHit => 'Húzópakli · Húzás';

  @override
  String get drawPile => 'Húzópakli';

  @override
  String get yourHand => 'Lapjaid';

  @override
  String get swipeCard => 'A kijátszáshoz húzd felfelé a lapot';

  @override
  String get waitingPlayers => 'Várakozás a többi játékosra…';

  @override
  String cardsCount(int count) {
    return '$count kártya';
  }

  @override
  String cardsSelected(int count) {
    return '$count kiválasztott kártya';
  }

  @override
  String get you => 'te';

  @override
  String get galleryBots => 'Botok';

  @override
  String get galleryAddBot => 'Bot hozzáadása';

  @override
  String get galleryRemoveBot => 'Bot eltávolítása';

  @override
  String get galleryHumanPlayers => 'Emberi játékosok';

  @override
  String get galleryOtherNames => 'Más néven';

  @override
  String get lobbyTitle => 'Játéklobbi';

  @override
  String get lobbyPlayers => 'Játékosok';

  @override
  String get lobbyInvite => 'Játékosok meghívása';

  @override
  String get lobbyServerOffline => 'A szerver offline';

  @override
  String get lobbyConnectionDetails => 'Kapcsolat részletei';

  @override
  String get lobbyConnected => 'Csatlakozva';

  @override
  String get lobbyReconnecting => 'Újracsatlakozás…';

  @override
  String get lobbyDisconnected => 'Kapcsolat megszakadt';

  @override
  String get lobbyReady => 'Játékra kész';

  @override
  String get lobbyCopied => 'Másolva';

  @override
  String get lobbyShowPassword => 'Jelszó megjelenítése';

  @override
  String get lobbyHidePassword => 'Jelszó elrejtése';

  @override
  String get lobbySameAddress =>
      'Az újracsatlakozáshoz nyisd meg a korábban használt címet.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Legalább $count játékos szükséges.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Legfeljebb $count játékos. Távolítsd el a felesleges játékosokat.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Nincs elérhető webcím. Indítsd újra a szervert.';
}
