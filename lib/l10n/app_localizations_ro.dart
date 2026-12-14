// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get settings => 'Setări';

  @override
  String get language => 'Limbă';

  @override
  String get systemDefault => 'Implicită a sistemului';

  @override
  String get appearance => 'Aspect';

  @override
  String get light => 'Luminos';

  @override
  String get dark => 'Întunecat';

  @override
  String get system => 'Sistem';

  @override
  String get soundVibration => 'Sunet și vibrații';

  @override
  String get sound => 'Sunet';

  @override
  String get vibration => 'Vibrații';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Numele jucătorului';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Preferințe de joc';

  @override
  String get cardBack => 'Spatele cărților';

  @override
  String get classic => 'Clasic';

  @override
  String get blue => 'Albastru';

  @override
  String get red => 'Roșu';

  @override
  String get green => 'Verde';

  @override
  String get accessibility => 'Accesibilitate';

  @override
  String get textSize => 'Dimensiunea textului';

  @override
  String get highContrast => 'Contrast ridicat';

  @override
  String get privacy => 'Confidențialitate';

  @override
  String get camera => 'Cameră';

  @override
  String get cameraAccess =>
      'Accesul la cameră este solicitat la scanarea codurilor QR.';

  @override
  String get cameraInfo => 'Informații despre cameră';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Despre';

  @override
  String get version => 'Versiunea 1.0.0';

  @override
  String get licenses => 'Licențe';

  @override
  String get aboutApp => 'Despre aplicație';

  @override
  String get appDescription =>
      'Suntem trei studente la informatică și ne-am dorit să creăm ceva distractiv care să aducă oamenii împreună. Local Play a fost dezvoltat în cadrul unui proiect universitar la Universitatea Örebro din Suedia.\n\nSperăm să vă bucurați de joc la fel de mult cum ne-am bucurat noi de realizarea aplicației! Dacă aveți feedback, sugestii sau idei, nu ezitați să ne contactați.\n\nDistracție plăcută!';

  @override
  String get enterName => 'Introdu numele tău';

  @override
  String get cancel => 'Anulează';

  @override
  String get save => 'Salvează';

  @override
  String get hostGame => 'Găzduiește un joc';

  @override
  String get selectGame => 'Alege un joc';

  @override
  String get playOffline => 'Jucați împreună fără internet.';

  @override
  String get serverRunning => 'Serverul funcționează';

  @override
  String get roomOpen => 'Camera ta rămâne deschisă';

  @override
  String get stopServer => 'Oprește serverul';

  @override
  String get stopServerDisconnectInfo =>
      'Oprirea serverului va deconecta toți jucătorii conectați.';

  @override
  String get includingBots => '(inclusiv boții)';

  @override
  String get keepServerQuestion => 'Menții serverul pornit?';

  @override
  String get keepServerInfo =>
      'Jucătorii conectați pot intra în următorul joc fără reconectare.';

  @override
  String get keepServer => 'Menține serverul';

  @override
  String get joinLocalPlay => 'Intră în LocalPlay';

  @override
  String get pleaseWait => 'Te rugăm să aștepți...';

  @override
  String get startServer => 'Pornește serverul';

  @override
  String get scanWifi => '1. Scanează pentru a te conecta la Wi-Fi';

  @override
  String get openBrowser => '2. Deschide jocul în browser';

  @override
  String get websiteQr => 'Cod QR al site-ului';

  @override
  String get mdnsError => 'mDNS nu a putut porni. Folosește adresa IP.';

  @override
  String get noInternet =>
      'Avertismentul privind lipsa internetului este normal.';

  @override
  String get youHost => 'Ești gazda';

  @override
  String get removePlayer => 'Elimină jucătorul';

  @override
  String get startGame => 'Începe jocul';

  @override
  String get endGame => 'Închei jocul?';

  @override
  String get endGameInfo => 'Aceasta încheie runda curentă pentru toți.';

  @override
  String get endRound => 'Încheie runda';

  @override
  String get backSelection => 'Înapoi la alegerea jocului';

  @override
  String get freePlayDescription => 'Fără reguli de joc impuse';

  @override
  String get freePlayLobby =>
      'Jocul liber nu are adversari automați. Poți experimenta singur.';

  @override
  String get presidentDescription => 'Cărți clasice · scapă de cărțile tale';

  @override
  String get blackjackDescription =>
      'Trage o carte sau oprește-te împotriva dealerului';

  @override
  String get blackjackLobby => 'Dealerul este automat. Poți juca singur.';

  @override
  String get werewolfDescription => 'Roluri secrete și deducție socială';

  @override
  String get unoDescription => 'Potrivește culorile și numerele.';

  @override
  String get unoLobby => 'Boții completează masa până la doi jucători.';

  @override
  String get ludoDescription => 'Aruncă zarul și aleargă spre final.';

  @override
  String get ludoLobby => 'Boții completează tabla până la doi jucători.';

  @override
  String get kittensDescription =>
      'Evită pisoiul exploziv și fii ultimul jucător rămas în viață.';

  @override
  String get kittensLobby => 'Boții vor fi adăugați automat dacă este necesar.';

  @override
  String errorMessage(String message) {
    return 'Eroare: $message';
  }

  @override
  String networkName(String name) {
    return 'Rețea: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Parolă: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Adresă IP alternativă: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Jucători ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return 'Număr de jucători: $count';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max jucători';
  }

  @override
  String botsAdded(int count) {
    return 'La pornire se vor adăuga boți: $count.';
  }

  @override
  String startingCards(int count) {
    return 'Cărți inițiale per jucător: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Boții completează masa până la $count jucători.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Boții completează satul până la $count jucători.';
  }

  @override
  String get chooseColour => 'Alege o culoare';

  @override
  String get close => 'Închide';

  @override
  String get deselect => 'Deselectează';

  @override
  String get selectCard => 'Selectează';

  @override
  String get howToPlay => 'Cum se joacă';

  @override
  String get howToPlayTooltip => 'Cum se joacă';

  @override
  String get gotIt => 'Am înțeles!';

  @override
  String get botDifficulty => 'Dificultatea boților';

  @override
  String get emptyPile => 'Gol';

  @override
  String get noCards => 'Nicio carte';

  @override
  String get drawPileHit => 'Teanc de tras · Trage';

  @override
  String get drawPile => 'Teanc de tras';

  @override
  String get yourHand => 'Cărțile tale';

  @override
  String get swipeCard => 'Glisează o carte în sus pentru a o juca';

  @override
  String get waitingPlayers => 'Se așteaptă ceilalți jucători…';

  @override
  String cardsCount(int count) {
    return 'Număr de cărți: $count';
  }

  @override
  String cardsSelected(int count) {
    return 'Cărți selectate: $count';
  }

  @override
  String get you => 'tu';

  @override
  String get galleryBots => 'Boți';

  @override
  String get galleryAddBot => 'Adaugă bot';

  @override
  String get galleryRemoveBot => 'Elimină bot';

  @override
  String get galleryHumanPlayers => 'Jucători umani';

  @override
  String get galleryOtherNames => 'Cunoscut și ca';

  @override
  String get lobbyTitle => 'Lobby de joc';

  @override
  String get lobbyPlayers => 'Jucători';

  @override
  String get lobbyInvite => 'Invită jucători';

  @override
  String get lobbyServerOffline => 'Serverul este offline';

  @override
  String get lobbyConnectionDetails => 'Detalii de conectare';

  @override
  String get lobbyConnected => 'Conectat';

  @override
  String get lobbyReconnecting => 'Reconectare…';

  @override
  String get lobbyDisconnected => 'Deconectat';

  @override
  String get lobbyReady => 'Gata de joc';

  @override
  String get lobbyCopied => 'Copiat';

  @override
  String get lobbyShowPassword => 'Afișează parola';

  @override
  String get lobbyHidePassword => 'Ascunde parola';

  @override
  String get lobbySameAddress =>
      'Pentru reconectare, deschide aceeași adresă pe care ai folosit-o înainte.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Număr minim de jucători: $count.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Număr maxim de jucători: $count. Elimină jucătorii în plus.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Nu există nicio adresă web disponibilă. Repornește serverul.';
}
