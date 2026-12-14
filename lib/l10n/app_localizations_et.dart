// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Estonian (`et`).
class AppLocalizationsEt extends AppLocalizations {
  AppLocalizationsEt([String locale = 'et']) : super(locale);

  @override
  String get settings => 'Seaded';

  @override
  String get language => 'Keel';

  @override
  String get systemDefault => 'Süsteemi vaikeseade';

  @override
  String get appearance => 'Välimus';

  @override
  String get light => 'Hele';

  @override
  String get dark => 'Tume';

  @override
  String get system => 'Süsteem';

  @override
  String get soundVibration => 'Heli ja vibratsioon';

  @override
  String get sound => 'Heli';

  @override
  String get vibration => 'Vibratsioon';

  @override
  String get profile => 'Profiil';

  @override
  String get playerName => 'Mängija nimi';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Mängueelistused';

  @override
  String get cardBack => 'Kaardi tagakülg';

  @override
  String get classic => 'Klassikaline';

  @override
  String get blue => 'Sinine';

  @override
  String get red => 'Punane';

  @override
  String get green => 'Roheline';

  @override
  String get accessibility => 'Ligipääsetavus';

  @override
  String get textSize => 'Teksti suurus';

  @override
  String get highContrast => 'Suur kontrast';

  @override
  String get privacy => 'Privaatsus';

  @override
  String get camera => 'Kaamera';

  @override
  String get cameraAccess =>
      'QR-koodide skannimisel küsitakse juurdepääsu kaamerale.';

  @override
  String get cameraInfo => 'Kaamera teave';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Teave';

  @override
  String get version => 'Versioon 1.0.0';

  @override
  String get licenses => 'Litsentsid';

  @override
  String get aboutApp => 'Rakenduse teave';

  @override
  String get appDescription =>
      'Oleme kolm informaatikaüliõpilast, kes tahtsid luua midagi lõbusat, mis toob inimesed kokku. Local Play loodi ülikooliprojekti raames Örebro ülikoolis Rootsis.\n\nLoodame, et naudite mängimist sama palju kui meie rakenduse loomist! Kui teil on tagasisidet, ettepanekuid või ideid, võtke meiega julgelt ühendust.\n\nHead mängimist!';

  @override
  String get enterName => 'Sisesta oma nimi';

  @override
  String get cancel => 'Tühista';

  @override
  String get save => 'Salvesta';

  @override
  String get hostGame => 'Loo mäng';

  @override
  String get selectGame => 'Vali mäng';

  @override
  String get playOffline => 'Mängige koos ilma internetita.';

  @override
  String get serverRunning => 'Server töötab';

  @override
  String get roomOpen => 'Sinu tuba jääb avatuks';

  @override
  String get stopServer => 'Peata server';

  @override
  String get stopServerDisconnectInfo =>
      'Serveri peatamine katkestab kõigi ühendatud mängijate ühenduse.';

  @override
  String get includingBots => '(sh robotid)';

  @override
  String get keepServerQuestion => 'Kas jätta server tööle?';

  @override
  String get keepServerInfo =>
      'Ühendatud mängijad saavad liituda järgmise mänguga uuesti ühendamata.';

  @override
  String get keepServer => 'Jäta server tööle';

  @override
  String get joinLocalPlay => 'Liitu LocalPlayga';

  @override
  String get pleaseWait => 'Palun oota...';

  @override
  String get startServer => 'Käivita server';

  @override
  String get scanWifi => '1. Skanni Wi-Fi-ga ühendamiseks';

  @override
  String get openBrowser => '2. Ava mäng brauseris';

  @override
  String get websiteQr => 'Veebilehe QR-kood';

  @override
  String get mdnsError => 'mDNS-i käivitamine ebaõnnestus. Kasuta IP-aadressi.';

  @override
  String get noInternet => 'Internetiühenduse puudumise hoiatus on normaalne.';

  @override
  String get youHost => 'Sina oled võõrustaja';

  @override
  String get removePlayer => 'Eemalda mängija';

  @override
  String get startGame => 'Alusta mängu';

  @override
  String get endGame => 'Lõpetada mäng?';

  @override
  String get endGameInfo => 'See lõpetab praeguse vooru kõigi jaoks.';

  @override
  String get endRound => 'Lõpeta voor';

  @override
  String get backSelection => 'Tagasi mängu valimise juurde';

  @override
  String get freePlayDescription => 'Kohustuslike mängureegliteta';

  @override
  String get freePlayLobby =>
      'Vabas mängus pole automaatset vastast. Võid üksi katsetada.';

  @override
  String get presidentDescription =>
      'Klassikalised kaardid · vabane oma kaartidest';

  @override
  String get blackjackDescription => 'Võta kaart või peatu diileri vastu';

  @override
  String get blackjackLobby =>
      'Diiler tegutseb automaatselt. Võid mängida üksi.';

  @override
  String get werewolfDescription =>
      'Salajased rollid ja sotsiaalne järeldamine';

  @override
  String get unoDescription => 'Sobita värve ja numbreid.';

  @override
  String get unoLobby => 'Robotid täidavad laua kahe mängijani.';

  @override
  String get ludoDescription => 'Veereta täringut ja jõua esimesena finišisse.';

  @override
  String get ludoLobby => 'Robotid täidavad mängulaua kahe mängijani.';

  @override
  String get kittensDescription =>
      'Väldi plahvatavat kassipoega ja jää viimaseks ellujäänuks.';

  @override
  String get kittensLobby => 'Vajadusel lisatakse robotid automaatselt.';

  @override
  String errorMessage(String message) {
    return 'Viga: $message';
  }

  @override
  String networkName(String name) {
    return 'Võrk: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Parool: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Varu-IP-aadress: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Mängijad ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count mängijat';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max mängijat';
  }

  @override
  String botsAdded(int count) {
    return 'Alustamisel lisatakse $count robotit.';
  }

  @override
  String startingCards(int count) {
    return 'Algkaarte mängija kohta: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Robotid täidavad laua $count mängijani.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Robotid täidavad küla $count mängijani.';
  }

  @override
  String get chooseColour => 'Vali värv';

  @override
  String get close => 'Sulge';

  @override
  String get deselect => 'Tühista valik';

  @override
  String get selectCard => 'Vali';

  @override
  String get howToPlay => 'Mängujuhend';

  @override
  String get howToPlayTooltip => 'Mängujuhend';

  @override
  String get gotIt => 'Selge!';

  @override
  String get botDifficulty => 'Robotite raskusaste';

  @override
  String get emptyPile => 'Tühi';

  @override
  String get noCards => 'Kaarte pole';

  @override
  String get drawPileHit => 'Tõmbepakk · Võta kaart';

  @override
  String get drawPile => 'Tõmbepakk';

  @override
  String get yourHand => 'Sinu kaardid';

  @override
  String get swipeCard => 'Kaardi mängimiseks pühi seda üles';

  @override
  String get waitingPlayers => 'Teiste mängijate ootel…';

  @override
  String cardsCount(int count) {
    return '$count kaarti';
  }

  @override
  String cardsSelected(int count) {
    return 'Valitud kaarte: $count';
  }

  @override
  String get you => 'sina';

  @override
  String get galleryBots => 'Botid';

  @override
  String get galleryAddBot => 'Lisa bot';

  @override
  String get galleryRemoveBot => 'Eemalda bot';

  @override
  String get galleryHumanPlayers => 'Inimmängijad';

  @override
  String get galleryOtherNames => 'Tuntud ka nime all';

  @override
  String get lobbyTitle => 'Mängutuba';

  @override
  String get lobbyPlayers => 'Mängijad';

  @override
  String get lobbyInvite => 'Kutsu mängijaid';

  @override
  String get lobbyServerOffline => 'Server on võrguühenduseta';

  @override
  String get lobbyConnectionDetails => 'Ühenduse üksikasjad';

  @override
  String get lobbyConnected => 'Ühendatud';

  @override
  String get lobbyReconnecting => 'Taasühendamine…';

  @override
  String get lobbyDisconnected => 'Ühendus katkenud';

  @override
  String get lobbyReady => 'Mängimiseks valmis';

  @override
  String get lobbyCopied => 'Kopeeritud';

  @override
  String get lobbyShowPassword => 'Kuva parool';

  @override
  String get lobbyHidePassword => 'Peida parool';

  @override
  String get lobbySameAddress =>
      'Uuesti ühendumiseks ava sama aadress, mida varem kasutasid.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Vaja on vähemalt $count mängijat.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Kuni $count mängijat. Eemalda üleliigsed mängijad.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Veebiaadress pole saadaval. Taaskäivita server.';
}
