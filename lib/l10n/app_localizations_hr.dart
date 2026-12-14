// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Croatian (`hr`).
class AppLocalizationsHr extends AppLocalizations {
  AppLocalizationsHr([String locale = 'hr']) : super(locale);

  @override
  String get settings => 'Postavke';

  @override
  String get language => 'Jezik';

  @override
  String get systemDefault => 'Zadano prema sustavu';

  @override
  String get appearance => 'Izgled';

  @override
  String get light => 'Svijetlo';

  @override
  String get dark => 'Tamno';

  @override
  String get system => 'Sustav';

  @override
  String get soundVibration => 'Zvuk i vibracija';

  @override
  String get sound => 'Zvuk';

  @override
  String get vibration => 'Vibracija';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Ime igrača';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Postavke igre';

  @override
  String get cardBack => 'Poleđina karata';

  @override
  String get classic => 'Klasična';

  @override
  String get blue => 'Plava';

  @override
  String get red => 'Crvena';

  @override
  String get green => 'Zelena';

  @override
  String get accessibility => 'Pristupačnost';

  @override
  String get textSize => 'Veličina teksta';

  @override
  String get highContrast => 'Visoki kontrast';

  @override
  String get privacy => 'Privatnost';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraAccess =>
      'Pristup kameri traži se pri skeniranju QR kodova.';

  @override
  String get cameraInfo => 'Informacije o kameri';

  @override
  String get ok => 'U redu';

  @override
  String get about => 'O aplikaciji';

  @override
  String get version => 'Verzija 1.0.0';

  @override
  String get licenses => 'Licence';

  @override
  String get aboutApp => 'O aplikaciji';

  @override
  String get appDescription =>
      'Mi smo tri studentice računarstva koje su željele stvoriti nešto zabavno što okuplja ljude. Local Play razvijen je u sklopu sveučilišnog projekta na Sveučilištu u Örebru u Švedskoj.\n\nNadamo se da ćete uživati u igranju jednako kao što smo mi uživale u izradi aplikacije! Ako imate povratne informacije, prijedloge ili ideje, slobodno nam se javite.\n\nUživajte u igri!';

  @override
  String get enterName => 'Unesi svoje ime';

  @override
  String get cancel => 'Odustani';

  @override
  String get save => 'Spremi';

  @override
  String get hostGame => 'Stvori igru';

  @override
  String get selectGame => 'Odaberi igru';

  @override
  String get playOffline => 'Igrajte zajedno bez interneta.';

  @override
  String get serverRunning => 'Poslužitelj radi';

  @override
  String get roomOpen => 'Tvoja soba ostaje otvorena';

  @override
  String get stopServer => 'Zaustavi poslužitelj';

  @override
  String get stopServerDisconnectInfo =>
      'Zaustavljanjem poslužitelja prekinut će se veza svih povezanih igrača.';

  @override
  String get includingBots => '(uključujući botove)';

  @override
  String get keepServerQuestion => 'Ostaviti poslužitelj uključenim?';

  @override
  String get keepServerInfo =>
      'Povezani igrači mogu se pridružiti sljedećoj igri bez ponovnog povezivanja.';

  @override
  String get keepServer => 'Zadrži poslužitelj';

  @override
  String get joinLocalPlay => 'Pridruži se LocalPlayu';

  @override
  String get pleaseWait => 'Pričekaj...';

  @override
  String get startServer => 'Pokreni poslužitelj';

  @override
  String get scanWifi => '1. Skeniraj za povezivanje na Wi-Fi';

  @override
  String get openBrowser => '2. Otvori igru u pregledniku';

  @override
  String get websiteQr => 'QR kod web-stranice';

  @override
  String get mdnsError => 'Nije moguće pokrenuti mDNS. Koristi IP adresu.';

  @override
  String get noInternet =>
      'Upozorenje o nedostatku internetske veze je normalno.';

  @override
  String get youHost => 'Ti si domaćin';

  @override
  String get removePlayer => 'Ukloni igrača';

  @override
  String get startGame => 'Započni igru';

  @override
  String get endGame => 'Završiti igru?';

  @override
  String get endGameInfo => 'Ovo završava trenutnu rundu za sve.';

  @override
  String get endRound => 'Završi rundu';

  @override
  String get backSelection => 'Natrag na odabir igre';

  @override
  String get freePlayDescription => 'Bez obveznih pravila igre';

  @override
  String get freePlayLobby =>
      'Slobodna igra nema automatskog protivnika. Možeš eksperimentirati samostalno.';

  @override
  String get presidentDescription => 'Klasične karte · riješi se svojih karata';

  @override
  String get blackjackDescription => 'Povuci kartu ili stani protiv djelitelja';

  @override
  String get blackjackLobby =>
      'Djelitelj je automatski. Možeš igrati samostalno.';

  @override
  String get werewolfDescription => 'Tajne uloge i društvena dedukcija';

  @override
  String get unoDescription => 'Uskladi boje i brojeve.';

  @override
  String get unoLobby => 'Botovi popunjavaju stol do dva igrača.';

  @override
  String get ludoDescription => 'Baci kockicu i utrkuj se do cilja.';

  @override
  String get ludoLobby => 'Botovi popunjavaju ploču do dva igrača.';

  @override
  String get kittensDescription =>
      'Izbjegni eksplozivnog mačića i ostani posljednji živi igrač.';

  @override
  String get kittensLobby => 'Botovi se automatski dodaju po potrebi.';

  @override
  String errorMessage(String message) {
    return 'Pogreška: $message';
  }

  @override
  String networkName(String name) {
    return 'Mreža: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Lozinka: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Rezervna IP adresa: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Igrači ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return 'Broj igrača: $count';
  }

  @override
  String playersRange(int min, int max) {
    return 'Igrači: $min–$max';
  }

  @override
  String botsAdded(int count) {
    return 'Na početku će se dodati botovi: $count.';
  }

  @override
  String startingCards(int count) {
    return 'Početne karte po igraču: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Botovi popunjavaju stol do $count igrača.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Botovi popunjavaju selo do $count igrača.';
  }

  @override
  String get chooseColour => 'Odaberi boju';

  @override
  String get close => 'Zatvori';

  @override
  String get deselect => 'Poništi odabir';

  @override
  String get selectCard => 'Odaberi';

  @override
  String get howToPlay => 'Kako igrati';

  @override
  String get howToPlayTooltip => 'Kako igrati';

  @override
  String get gotIt => 'Razumijem!';

  @override
  String get botDifficulty => 'Težina botova';

  @override
  String get emptyPile => 'Prazno';

  @override
  String get noCards => 'Nema karata';

  @override
  String get drawPileHit => 'Hrpa za izvlačenje · Povuci';

  @override
  String get drawPile => 'Hrpa za izvlačenje';

  @override
  String get yourHand => 'Tvoje karte';

  @override
  String get swipeCard => 'Povuci kartu prema gore da je odigraš';

  @override
  String get waitingPlayers => 'Čekanje drugih igrača…';

  @override
  String cardsCount(int count) {
    return 'Broj karata: $count';
  }

  @override
  String cardsSelected(int count) {
    return 'Odabrane karte: $count';
  }

  @override
  String get you => 'ti';

  @override
  String get galleryBots => 'Botovi';

  @override
  String get galleryAddBot => 'Dodaj bota';

  @override
  String get galleryRemoveBot => 'Ukloni bota';

  @override
  String get galleryHumanPlayers => 'Ljudski igrači';

  @override
  String get galleryOtherNames => 'Poznato i kao';

  @override
  String get lobbyTitle => 'Predvorje igre';

  @override
  String get lobbyPlayers => 'Igrači';

  @override
  String get lobbyInvite => 'Pozovi igrače';

  @override
  String get lobbyServerOffline => 'Poslužitelj nije na mreži';

  @override
  String get lobbyConnectionDetails => 'Pojedinosti veze';

  @override
  String get lobbyConnected => 'Povezan';

  @override
  String get lobbyReconnecting => 'Ponovno povezivanje…';

  @override
  String get lobbyDisconnected => 'Veza prekinuta';

  @override
  String get lobbyReady => 'Spremno za igru';

  @override
  String get lobbyCopied => 'Kopirano';

  @override
  String get lobbyShowPassword => 'Prikaži lozinku';

  @override
  String get lobbyHidePassword => 'Sakrij lozinku';

  @override
  String get lobbySameAddress =>
      'Za ponovno povezivanje otvori istu adresu kao prije.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Potrebno je najmanje $count igrača.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Najviše $count igrača. Ukloni višak igrača.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Web-adresa nije dostupna. Ponovno pokreni poslužitelj.';
}
