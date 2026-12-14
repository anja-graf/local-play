// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovenian (`sl`).
class AppLocalizationsSl extends AppLocalizations {
  AppLocalizationsSl([String locale = 'sl']) : super(locale);

  @override
  String get settings => 'Nastavitve';

  @override
  String get language => 'Jezik';

  @override
  String get systemDefault => 'Privzeto po sistemu';

  @override
  String get appearance => 'Videz';

  @override
  String get light => 'Svetlo';

  @override
  String get dark => 'Temno';

  @override
  String get system => 'Sistem';

  @override
  String get soundVibration => 'Zvok in vibriranje';

  @override
  String get sound => 'Zvok';

  @override
  String get vibration => 'Vibriranje';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Ime igralca';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Nastavitve igre';

  @override
  String get cardBack => 'Hrbtna stran kart';

  @override
  String get classic => 'Klasična';

  @override
  String get blue => 'Modra';

  @override
  String get red => 'Rdeča';

  @override
  String get green => 'Zelena';

  @override
  String get accessibility => 'Dostopnost';

  @override
  String get textSize => 'Velikost besedila';

  @override
  String get highContrast => 'Visok kontrast';

  @override
  String get privacy => 'Zasebnost';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraAccess =>
      'Pri skeniranju kod QR se zahteva dostop do kamere.';

  @override
  String get cameraInfo => 'Informacije o kameri';

  @override
  String get ok => 'V redu';

  @override
  String get about => 'O aplikaciji';

  @override
  String get version => 'Različica 1.0.0';

  @override
  String get licenses => 'Licence';

  @override
  String get aboutApp => 'O aplikaciji';

  @override
  String get appDescription =>
      'Smo tri študentke računalništva, ki smo želele ustvariti nekaj zabavnega, kar povezuje ljudi. Local Play je nastal v okviru univerzitetnega projekta na Univerzi v Örebru na Švedskem.\n\nUpamo, da boste v igranju uživali tako kot me pri ustvarjanju aplikacije! Če imate povratne informacije, predloge ali ideje, nas brez zadržkov kontaktirajte.\n\nUživajte v igranju!';

  @override
  String get enterName => 'Vnesi svoje ime';

  @override
  String get cancel => 'Prekliči';

  @override
  String get save => 'Shrani';

  @override
  String get hostGame => 'Ustvari igro';

  @override
  String get selectGame => 'Izberi igro';

  @override
  String get playOffline => 'Igrajte skupaj brez interneta.';

  @override
  String get serverRunning => 'Strežnik deluje';

  @override
  String get roomOpen => 'Tvoja soba ostane odprta';

  @override
  String get stopServer => 'Ustavi strežnik';

  @override
  String get stopServerDisconnectInfo =>
      'Zaustavitev strežnika bo odklopila vse povezane igralce.';

  @override
  String get includingBots => '(vključno z boti)';

  @override
  String get keepServerQuestion => 'Naj strežnik ostane zagnan?';

  @override
  String get keepServerInfo =>
      'Povezani igralci se lahko pridružijo naslednji igri brez ponovne povezave.';

  @override
  String get keepServer => 'Ohrani strežnik';

  @override
  String get joinLocalPlay => 'Pridruži se LocalPlayu';

  @override
  String get pleaseWait => 'Počakaj...';

  @override
  String get startServer => 'Zaženi strežnik';

  @override
  String get scanWifi => '1. Skeniraj za povezavo z Wi-Fi';

  @override
  String get openBrowser => '2. Odpri igro v brskalniku';

  @override
  String get websiteQr => 'Koda QR spletne strani';

  @override
  String get mdnsError => 'mDNS se ni mogel zagnati. Uporabi naslov IP.';

  @override
  String get noInternet =>
      'Opozorilo o odsotnosti internetne povezave je normalno.';

  @override
  String get youHost => 'Ti si gostitelj';

  @override
  String get removePlayer => 'Odstrani igralca';

  @override
  String get startGame => 'Začni igro';

  @override
  String get endGame => 'Končati igro?';

  @override
  String get endGameInfo => 'To konča trenutni krog za vse.';

  @override
  String get endRound => 'Končaj krog';

  @override
  String get backSelection => 'Nazaj na izbiro igre';

  @override
  String get freePlayDescription => 'Brez obveznih pravil igre';

  @override
  String get freePlayLobby =>
      'Prosta igra nima samodejnega nasprotnika. Lahko preizkušaš samostojno.';

  @override
  String get presidentDescription => 'Klasične karte · znebi se svojih kart';

  @override
  String get blackjackDescription =>
      'Povleci karto ali se ustavi proti delivcu';

  @override
  String get blackjackLobby => 'Delivec je samodejen. Igraš lahko samostojno.';

  @override
  String get werewolfDescription => 'Skrivne vloge in družbeno sklepanje';

  @override
  String get unoDescription => 'Ujemaj barve in številke.';

  @override
  String get unoLobby => 'Boti dopolnijo mizo do dveh igralcev.';

  @override
  String get ludoDescription => 'Vrzi kocko in tekmuj do cilja.';

  @override
  String get ludoLobby => 'Boti dopolnijo ploščo do dveh igralcev.';

  @override
  String get kittensDescription =>
      'Izogni se eksplozivnemu mucku in ostani zadnji živi igralec.';

  @override
  String get kittensLobby => 'Boti se po potrebi dodajo samodejno.';

  @override
  String errorMessage(String message) {
    return 'Napaka: $message';
  }

  @override
  String networkName(String name) {
    return 'Omrežje: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Geslo: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Nadomestni naslov IP: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Igralci ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return 'Število igralcev: $count';
  }

  @override
  String playersRange(int min, int max) {
    return 'Igralci: $min–$max';
  }

  @override
  String botsAdded(int count) {
    return 'Ob začetku bodo dodani boti: $count.';
  }

  @override
  String startingCards(int count) {
    return 'Začetne karte na igralca: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Boti dopolnijo mizo do $count igralcev.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Boti dopolnijo vas do $count igralcev.';
  }

  @override
  String get chooseColour => 'Izberi barvo';

  @override
  String get close => 'Zapri';

  @override
  String get deselect => 'Prekliči izbiro';

  @override
  String get selectCard => 'Izberi';

  @override
  String get howToPlay => 'Kako igrati';

  @override
  String get howToPlayTooltip => 'Kako igrati';

  @override
  String get gotIt => 'Razumem!';

  @override
  String get botDifficulty => 'Težavnost botov';

  @override
  String get emptyPile => 'Prazno';

  @override
  String get noCards => 'Ni kart';

  @override
  String get drawPileHit => 'Kup za vlečenje · Vleci';

  @override
  String get drawPile => 'Kup za vlečenje';

  @override
  String get yourHand => 'Tvoje karte';

  @override
  String get swipeCard => 'Za igranje povleci karto navzgor';

  @override
  String get waitingPlayers => 'Čakanje na druge igralce…';

  @override
  String cardsCount(int count) {
    return 'Število kart: $count';
  }

  @override
  String cardsSelected(int count) {
    return 'Izbrane karte: $count';
  }

  @override
  String get you => 'ti';

  @override
  String get galleryBots => 'Boti';

  @override
  String get galleryAddBot => 'Dodaj bota';

  @override
  String get galleryRemoveBot => 'Odstrani bota';

  @override
  String get galleryHumanPlayers => 'Človeški igralci';

  @override
  String get galleryOtherNames => 'Znano tudi kot';

  @override
  String get lobbyTitle => 'Igralna soba';

  @override
  String get lobbyPlayers => 'Igralci';

  @override
  String get lobbyInvite => 'Povabi igralce';

  @override
  String get lobbyServerOffline => 'Strežnik ni povezan';

  @override
  String get lobbyConnectionDetails => 'Podrobnosti povezave';

  @override
  String get lobbyConnected => 'Povezano';

  @override
  String get lobbyReconnecting => 'Ponovno povezovanje…';

  @override
  String get lobbyDisconnected => 'Povezava prekinjena';

  @override
  String get lobbyReady => 'Pripravljeno za igro';

  @override
  String get lobbyCopied => 'Kopirano';

  @override
  String get lobbyShowPassword => 'Prikaži geslo';

  @override
  String get lobbyHidePassword => 'Skrij geslo';

  @override
  String get lobbySameAddress =>
      'Za ponovno povezavo odpri isti naslov kot prej.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Najmanjše število igralcev: $count.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Največje število igralcev: $count. Odstrani odvečne igralce.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Spletni naslov ni na voljo. Znova zaženi strežnik.';
}
