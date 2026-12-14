// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Albanian (`sq`).
class AppLocalizationsSq extends AppLocalizations {
  AppLocalizationsSq([String locale = 'sq']) : super(locale);

  @override
  String get settings => 'Cilësimet';

  @override
  String get language => 'Gjuha';

  @override
  String get systemDefault => 'Parazgjedhja e sistemit';

  @override
  String get appearance => 'Pamja';

  @override
  String get light => 'E çelët';

  @override
  String get dark => 'E errët';

  @override
  String get system => 'Sistemi';

  @override
  String get soundVibration => 'Zëri dhe dridhjet';

  @override
  String get sound => 'Zëri';

  @override
  String get vibration => 'Dridhjet';

  @override
  String get profile => 'Profili';

  @override
  String get playerName => 'Emri i lojtarit';

  @override
  String get avatar => 'Avatari';

  @override
  String get gamePreferences => 'Preferencat e lojës';

  @override
  String get cardBack => 'Pjesa e pasme e letrave';

  @override
  String get classic => 'Klasike';

  @override
  String get blue => 'Blu';

  @override
  String get red => 'E kuqe';

  @override
  String get green => 'E gjelbër';

  @override
  String get accessibility => 'Qasshmëria';

  @override
  String get textSize => 'Madhësia e tekstit';

  @override
  String get highContrast => 'Kontrast i lartë';

  @override
  String get privacy => 'Privatësia';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraAccess =>
      'Qasja në kamerë kërkohet gjatë skanimit të kodeve QR.';

  @override
  String get cameraInfo => 'Informacion për kamerën';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Rreth';

  @override
  String get version => 'Versioni 1.0.0';

  @override
  String get licenses => 'Licencat';

  @override
  String get aboutApp => 'Rreth aplikacionit';

  @override
  String get appDescription =>
      'Jemi tri studente të shkencave kompjuterike që dëshironim të krijonim diçka argëtuese që i bashkon njerëzit. Local Play u zhvillua si pjesë e një projekti universitar në Universitetin e Örebros në Suedi.\n\nShpresojmë që të kënaqeni duke luajtur po aq sa u kënaqëm ne duke krijuar aplikacionin! Nëse keni komente, sugjerime ose ide, mos ngurroni të na kontaktoni.\n\nKënaquni duke luajtur!';

  @override
  String get enterName => 'Shkruaj emrin tënd';

  @override
  String get cancel => 'Anulo';

  @override
  String get save => 'Ruaj';

  @override
  String get hostGame => 'Krijo lojë';

  @override
  String get selectGame => 'Zgjidh një lojë';

  @override
  String get playOffline => 'Luani së bashku pa internet.';

  @override
  String get serverRunning => 'Serveri po punon';

  @override
  String get roomOpen => 'Dhoma jote mbetet e hapur';

  @override
  String get stopServer => 'Ndalo serverin';

  @override
  String get stopServerDisconnectInfo =>
      'Ndalimi i serverit do të shkëpusë të gjithë lojtarët e lidhur.';

  @override
  String get includingBots => '(duke përfshirë botët)';

  @override
  String get keepServerQuestion => 'Ta mbajmë serverin aktiv?';

  @override
  String get keepServerInfo =>
      'Lojtarët e lidhur mund të hyjnë në lojën tjetër pa u rilidhur.';

  @override
  String get keepServer => 'Mbaje serverin';

  @override
  String get joinLocalPlay => 'Bashkohu me LocalPlay';

  @override
  String get pleaseWait => 'Të lutem prit...';

  @override
  String get startServer => 'Nis serverin';

  @override
  String get scanWifi => '1. Skano për t’u lidhur me Wi-Fi';

  @override
  String get openBrowser => '2. Hape lojën në shfletues';

  @override
  String get websiteQr => 'Kodi QR i faqes';

  @override
  String get mdnsError => 'mDNS nuk mund të nisej. Përdor adresën IP.';

  @override
  String get noInternet =>
      'Paralajmërimi për mungesën e internetit është normal.';

  @override
  String get youHost => 'Ti je organizatori';

  @override
  String get removePlayer => 'Hiq lojtarin';

  @override
  String get startGame => 'Nis lojën';

  @override
  String get endGame => 'Ta përfundojmë lojën?';

  @override
  String get endGameInfo => 'Kjo përfundon raundin aktual për të gjithë.';

  @override
  String get endRound => 'Përfundo raundin';

  @override
  String get backSelection => 'Kthehu te zgjedhja e lojës';

  @override
  String get freePlayDescription => 'Pa rregulla të detyrueshme';

  @override
  String get freePlayLobby =>
      'Loja e lirë nuk ka kundërshtar automatik. Mund të eksperimentosh vetëm.';

  @override
  String get presidentDescription => 'Letra klasike · hiq qafe letrat e tua';

  @override
  String get blackjackDescription =>
      'Tërhiq një letër ose ndalo kundër ndarësit';

  @override
  String get blackjackLobby =>
      'Ndarësi vepron automatikisht. Mund të luash vetëm.';

  @override
  String get werewolfDescription => 'Role sekrete dhe deduksion social';

  @override
  String get unoDescription => 'Përputh ngjyrat dhe numrat.';

  @override
  String get unoLobby => 'Botët plotësojnë tryezën deri në dy lojtarë.';

  @override
  String get ludoDescription => 'Hidh zarin dhe garo deri në fund.';

  @override
  String get ludoLobby => 'Botët plotësojnë tabelën deri në dy lojtarë.';

  @override
  String get kittensDescription =>
      'Shmang kotelen shpërthyese dhe mbetu lojtari i fundit gjallë.';

  @override
  String get kittensLobby => 'Botët shtohen automatikisht sipas nevojës.';

  @override
  String errorMessage(String message) {
    return 'Gabim: $message';
  }

  @override
  String networkName(String name) {
    return 'Rrjeti: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Fjalëkalimi: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Adresë IP rezervë: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Lojtarët ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count lojtarë';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max lojtarë';
  }

  @override
  String botsAdded(int count) {
    return 'Në fillim do të shtohen $count botë.';
  }

  @override
  String startingCards(int count) {
    return 'Letrat fillestare për lojtar: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Botët plotësojnë tryezën deri në $count lojtarë.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Botët plotësojnë fshatin deri në $count lojtarë.';
  }

  @override
  String get chooseColour => 'Zgjidh një ngjyrë';

  @override
  String get close => 'Mbyll';

  @override
  String get deselect => 'Hiq përzgjedhjen';

  @override
  String get selectCard => 'Përzgjidh';

  @override
  String get howToPlay => 'Si të luash';

  @override
  String get howToPlayTooltip => 'Si të luash';

  @override
  String get gotIt => 'E kuptova!';

  @override
  String get botDifficulty => 'Vështirësia e botëve';

  @override
  String get emptyPile => 'Bosh';

  @override
  String get noCards => 'Pa letra';

  @override
  String get drawPileHit => 'Grumbulli i tërheqjes · Tërhiq';

  @override
  String get drawPile => 'Grumbulli i tërheqjes';

  @override
  String get yourHand => 'Letrat e tua';

  @override
  String get swipeCard => 'Rrëshqit një letër lart për ta luajtur';

  @override
  String get waitingPlayers => 'Duke pritur lojtarët e tjerë…';

  @override
  String cardsCount(int count) {
    return '$count letra';
  }

  @override
  String cardsSelected(int count) {
    return '$count letra të përzgjedhura';
  }

  @override
  String get you => 'ti';

  @override
  String get galleryBots => 'Botët';

  @override
  String get galleryAddBot => 'Shto bot';

  @override
  String get galleryRemoveBot => 'Hiq botin';

  @override
  String get galleryHumanPlayers => 'Lojtarë njerëzorë';

  @override
  String get galleryOtherNames => 'Njihet edhe si';

  @override
  String get lobbyTitle => 'Holli i lojës';

  @override
  String get lobbyPlayers => 'Lojtarët';

  @override
  String get lobbyInvite => 'Fto lojtarë';

  @override
  String get lobbyServerOffline => 'Serveri është jashtë linje';

  @override
  String get lobbyConnectionDetails => 'Detajet e lidhjes';

  @override
  String get lobbyConnected => 'I lidhur';

  @override
  String get lobbyReconnecting => 'Duke u rilidhur…';

  @override
  String get lobbyDisconnected => 'Lidhja u ndërpre';

  @override
  String get lobbyReady => 'Gati për të luajtur';

  @override
  String get lobbyCopied => 'U kopjua';

  @override
  String get lobbyShowPassword => 'Shfaq fjalëkalimin';

  @override
  String get lobbyHidePassword => 'Fshih fjalëkalimin';

  @override
  String get lobbySameAddress =>
      'Për t\'u rilidhur, hap të njëjtën adresë që përdore më parë.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Kërkohen të paktën $count lojtarë.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Maksimumi $count lojtarë. Hiq lojtarët e tepërt.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Nuk ka adresë uebi të disponueshme. Rinis serverin.';
}
