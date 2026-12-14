// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Basque (`eu`).
class AppLocalizationsEu extends AppLocalizations {
  AppLocalizationsEu([String locale = 'eu']) : super(locale);

  @override
  String get settings => 'Ezarpenak';

  @override
  String get language => 'Hizkuntza';

  @override
  String get systemDefault => 'Sistemaren lehenetsia';

  @override
  String get appearance => 'Itxura';

  @override
  String get light => 'Argia';

  @override
  String get dark => 'Iluna';

  @override
  String get system => 'Sistema';

  @override
  String get soundVibration => 'Soinua eta bibrazioa';

  @override
  String get sound => 'Soinua';

  @override
  String get vibration => 'Bibrazioa';

  @override
  String get profile => 'Profila';

  @override
  String get playerName => 'Jokalariaren izena';

  @override
  String get avatar => 'Avatarra';

  @override
  String get gamePreferences => 'Joko-hobespenak';

  @override
  String get cardBack => 'Karten atzealdea';

  @override
  String get classic => 'Klasikoa';

  @override
  String get blue => 'Urdina';

  @override
  String get red => 'Gorria';

  @override
  String get green => 'Berdea';

  @override
  String get accessibility => 'Irisgarritasuna';

  @override
  String get textSize => 'Testuaren tamaina';

  @override
  String get highContrast => 'Kontraste handia';

  @override
  String get privacy => 'Pribatutasuna';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraAccess =>
      'QR kodeak eskaneatzean kamerarako sarbidea eskatzen da.';

  @override
  String get cameraInfo => 'Kameraren informazioa';

  @override
  String get ok => 'Ados';

  @override
  String get about => 'Honi buruz';

  @override
  String get version => '1.0.0 bertsioa';

  @override
  String get licenses => 'Lizentziak';

  @override
  String get aboutApp => 'Aplikazioari buruz';

  @override
  String get appDescription =>
      'Informatikako hiru ikasle gara, eta jendea elkartuko zuen zerbait dibertigarria sortu nahi genuen. Local Play Suediako Örebroko Unibertsitatean garatu genuen, unibertsitate-proiektu baten barruan.\n\nEspero dugu guk aplikazioa sortzen bezainbeste gozatzea zuek jolasten! Iritzirik, iradokizunik edo ideiarik baduzue, jar zaitezte gurekin harremanetan.\n\nOndo pasa jolasten!';

  @override
  String get enterName => 'Sartu zure izena';

  @override
  String get cancel => 'Utzi';

  @override
  String get save => 'Gorde';

  @override
  String get hostGame => 'Sortu partida';

  @override
  String get selectGame => 'Aukeratu joko bat';

  @override
  String get playOffline => 'Jokatu elkarrekin Internetik gabe.';

  @override
  String get serverRunning => 'Zerbitzaria martxan';

  @override
  String get roomOpen => 'Zure gela irekita mantentzen da';

  @override
  String get stopServer => 'Gelditu zerbitzaria';

  @override
  String get stopServerDisconnectInfo =>
      'Zerbitzaria gelditzean, konektatuta dauden jokalari guztiak deskonektatuko dira.';

  @override
  String get includingBots => '(botak barne)';

  @override
  String get keepServerQuestion => 'Zerbitzaria martxan mantendu?';

  @override
  String get keepServerInfo =>
      'Konektatutako jokalariek hurrengo partidan parte har dezakete berriro konektatu gabe.';

  @override
  String get keepServer => 'Mantendu zerbitzaria';

  @override
  String get joinLocalPlay => 'Sartu LocalPlay-n';

  @override
  String get pleaseWait => 'Itxaron, mesedez...';

  @override
  String get startServer => 'Abiarazi zerbitzaria';

  @override
  String get scanWifi => '1. Eskaneatu Wi-Fi sarera konektatzeko';

  @override
  String get openBrowser => '2. Ireki jokoa arakatzailean';

  @override
  String get websiteQr => 'Webgunearen QR kodea';

  @override
  String get mdnsError => 'Ezin izan da mDNS abiarazi. Erabili IP helbidea.';

  @override
  String get noInternet =>
      'Interneteko konexiorik ez dagoela dioen abisua normala da.';

  @override
  String get youHost => 'Zu zara anfitrioia';

  @override
  String get removePlayer => 'Kendu jokalaria';

  @override
  String get startGame => 'Hasi partida';

  @override
  String get endGame => 'Amaitu partida?';

  @override
  String get endGameInfo => 'Honek uneko txanda amaituko du guztientzat.';

  @override
  String get endRound => 'Amaitu txanda';

  @override
  String get backSelection => 'Itzuli jokoen hautaketara';

  @override
  String get freePlayDescription => 'Nahitaezko joko-araurik gabe';

  @override
  String get freePlayLobby =>
      'Joko librean ez dago aurkari automatikorik. Bakarka probatu dezakezu.';

  @override
  String get presidentDescription => 'Karta klasikoak · kendu zure kartak';

  @override
  String get blackjackDescription =>
      'Hartu karta bat edo gelditu banatzailearen aurka';

  @override
  String get blackjackLobby =>
      'Banatzailea automatikoa da. Bakarka joka dezakezu.';

  @override
  String get werewolfDescription => 'Rol sekretuak eta dedukzio soziala';

  @override
  String get unoDescription => 'Lotu koloreak eta zenbakiak.';

  @override
  String get unoLobby => 'Botek mahaia bi jokalarira arte osatzen dute.';

  @override
  String get ludoDescription =>
      'Bota dadoa eta egin lasterketa helmugara arte.';

  @override
  String get ludoLobby => 'Botek taula bi jokalarira arte osatzen dute.';

  @override
  String get kittensDescription =>
      'Saihestu katutxo leherkorra eta izan bizirik dagoen azken jokalaria.';

  @override
  String get kittensLobby =>
      'Beharrezkoa bada, botak automatikoki gehituko dira.';

  @override
  String errorMessage(String message) {
    return 'Errorea: $message';
  }

  @override
  String networkName(String name) {
    return 'Sarea: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Pasahitza: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Ordezko IP helbidea: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Jokalariak ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count jokalari';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max jokalari';
  }

  @override
  String botsAdded(int count) {
    return 'Hasieran $count bot gehituko dira.';
  }

  @override
  String startingCards(int count) {
    return 'Hasierako kartak jokalari bakoitzeko: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Botek mahaia $count jokalarira arte osatzen dute.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Botek herria $count jokalarira arte osatzen dute.';
  }

  @override
  String get chooseColour => 'Aukeratu kolore bat';

  @override
  String get close => 'Itxi';

  @override
  String get deselect => 'Desautatu';

  @override
  String get selectCard => 'Hautatu';

  @override
  String get howToPlay => 'Nola jokatu';

  @override
  String get howToPlayTooltip => 'Nola jokatu';

  @override
  String get gotIt => 'Ulertuta!';

  @override
  String get botDifficulty => 'Boten zailtasuna';

  @override
  String get emptyPile => 'Hutsik';

  @override
  String get noCards => 'Kartarik ez';

  @override
  String get drawPileHit => 'Hartzeko pila · Hartu';

  @override
  String get drawPile => 'Hartzeko pila';

  @override
  String get yourHand => 'Zure kartak';

  @override
  String get swipeCard => 'Irristatu karta gora jokatzeko';

  @override
  String get waitingPlayers => 'Beste jokalarien zain…';

  @override
  String cardsCount(int count) {
    return '$count karta';
  }

  @override
  String cardsSelected(int count) {
    return '$count karta hautatuta';
  }

  @override
  String get you => 'zu';

  @override
  String get galleryBots => 'Botak';

  @override
  String get galleryAddBot => 'Gehitu bota';

  @override
  String get galleryRemoveBot => 'Kendu bota';

  @override
  String get galleryHumanPlayers => 'Giza jokalariak';

  @override
  String get galleryOtherNames => 'Beste izenak';

  @override
  String get lobbyTitle => 'Joko-gela';

  @override
  String get lobbyPlayers => 'Jokalariak';

  @override
  String get lobbyInvite => 'Gonbidatu jokalariak';

  @override
  String get lobbyServerOffline => 'Zerbitzaria lineaz kanpo';

  @override
  String get lobbyConnectionDetails => 'Konexioaren xehetasunak';

  @override
  String get lobbyConnected => 'Konektatuta';

  @override
  String get lobbyReconnecting => 'Berriz konektatzen…';

  @override
  String get lobbyDisconnected => 'Deskonektatuta';

  @override
  String get lobbyReady => 'Jokatzeko prest';

  @override
  String get lobbyCopied => 'Kopiatuta';

  @override
  String get lobbyShowPassword => 'Erakutsi pasahitza';

  @override
  String get lobbyHidePassword => 'Ezkutatu pasahitza';

  @override
  String get lobbySameAddress =>
      'Berriz konektatzeko, ireki lehen erabilitako helbide bera.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Gutxienez $count jokalari behar dira.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Gehienez $count jokalari. Kendu soberako jokalariak.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Ez dago web-helbiderik erabilgarri. Berrabiarazi zerbitzaria.';
}
