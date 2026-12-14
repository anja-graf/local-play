// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get settings => 'Asetukset';

  @override
  String get language => 'Kieli';

  @override
  String get systemDefault => 'Järjestelmän oletus';

  @override
  String get appearance => 'Ulkoasu';

  @override
  String get light => 'Vaalea';

  @override
  String get dark => 'Tumma';

  @override
  String get system => 'Järjestelmä';

  @override
  String get soundVibration => 'Ääni ja värinä';

  @override
  String get sound => 'Ääni';

  @override
  String get vibration => 'Värinä';

  @override
  String get profile => 'Profiili';

  @override
  String get playerName => 'Pelaajan nimi';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Peliasetukset';

  @override
  String get cardBack => 'Kortin tausta';

  @override
  String get classic => 'Klassinen';

  @override
  String get blue => 'Sininen';

  @override
  String get red => 'Punainen';

  @override
  String get green => 'Vihreä';

  @override
  String get accessibility => 'Esteettömyys';

  @override
  String get textSize => 'Tekstin koko';

  @override
  String get highContrast => 'Suuri kontrasti';

  @override
  String get privacy => 'Tietosuoja';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraAccess =>
      'Kameran käyttöoikeutta pyydetään QR-koodeja skannattaessa.';

  @override
  String get cameraInfo => 'Kameran tiedot';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Tietoja';

  @override
  String get version => 'Versio 1.0.0';

  @override
  String get licenses => 'Lisenssit';

  @override
  String get aboutApp => 'Tietoja sovelluksesta';

  @override
  String get appDescription =>
      'Olemme kolme tietojenkäsittelytieteen opiskelijaa, jotka halusivat luoda jotain hauskaa, mikä tuo ihmiset yhteen. Local Play kehitettiin osana yliopistoprojektia Örebron yliopistossa Ruotsissa.\n\nToivomme, että pelaaminen on teistä yhtä hauskaa kuin sovelluksen kehittäminen oli meistä! Jos teillä on palautetta, ehdotuksia tai ideoita, ottakaa rohkeasti yhteyttä meihin.\n\nHauskoja pelihetkiä!';

  @override
  String get enterName => 'Anna nimesi';

  @override
  String get cancel => 'Peruuta';

  @override
  String get save => 'Tallenna';

  @override
  String get hostGame => 'Isännöi peliä';

  @override
  String get selectGame => 'Valitse peli';

  @override
  String get playOffline => 'Pelaa yhdessä ilman internetiä.';

  @override
  String get serverRunning => 'Palvelin käynnissä';

  @override
  String get roomOpen => 'Huoneesi pysyy avoinna';

  @override
  String get stopServer => 'Pysäytä palvelin';

  @override
  String get stopServerDisconnectInfo =>
      'Palvelimen pysäyttäminen katkaisee kaikkien yhdistettyjen pelaajien yhteyden.';

  @override
  String get includingBots => '(botit mukaan lukien)';

  @override
  String get keepServerQuestion => 'Pidetäänkö palvelin käynnissä?';

  @override
  String get keepServerInfo =>
      'Yhdistetyt pelaajat voivat liittyä seuraavaan peliin ilman uutta yhteyttä.';

  @override
  String get keepServer => 'Pidä palvelin käynnissä';

  @override
  String get joinLocalPlay => 'Liity LocalPlayhin';

  @override
  String get pleaseWait => 'Odota hetki...';

  @override
  String get startServer => 'Käynnistä palvelin';

  @override
  String get scanWifi => '1. Skannaa liittyäksesi Wi-Fi-verkkoon';

  @override
  String get openBrowser => '2. Avaa peli selaimessa';

  @override
  String get websiteQr => 'Sivuston QR-koodi';

  @override
  String get mdnsError => 'mDNS ei käynnistynyt. Käytä IP-osoitetta.';

  @override
  String get noInternet =>
      'Varoitus internetyhteyden puuttumisesta on normaali.';

  @override
  String get youHost => 'Olet isäntä';

  @override
  String get removePlayer => 'Poista pelaaja';

  @override
  String get startGame => 'Aloita peli';

  @override
  String get endGame => 'Lopetetaanko peli?';

  @override
  String get endGameInfo => 'Tämä päättää nykyisen kierroksen kaikilta.';

  @override
  String get endRound => 'Lopeta kierros';

  @override
  String get backSelection => 'Takaisin pelivalintaan';

  @override
  String get freePlayDescription => 'Ei pakollisia pelisääntöjä';

  @override
  String get freePlayLobby =>
      'Vapaassa pelissä ei ole automaattista vastustajaa. Voit kokeilla yksin.';

  @override
  String get presidentDescription =>
      'Klassiset kortit · hankkiudu eroon korteistasi';

  @override
  String get blackjackDescription => 'Nosta kortti tai jää jakajaa vastaan';

  @override
  String get blackjackLobby =>
      'Jakaja toimii automaattisesti. Voit pelata yksin.';

  @override
  String get werewolfDescription => 'Salaiset roolit ja sosiaalinen päättely';

  @override
  String get unoDescription => 'Yhdistä värejä ja numeroita.';

  @override
  String get unoLobby => 'Botit täydentävät pöydän kahteen pelaajaan.';

  @override
  String get ludoDescription => 'Heitä noppaa ja kilpaile maaliin.';

  @override
  String get ludoLobby => 'Botit täydentävät laudan kahteen pelaajaan.';

  @override
  String get kittensDescription =>
      'Vältä räjähtävää kissanpentua ja jää viimeiseksi henkiin.';

  @override
  String get kittensLobby => 'Botit lisätään automaattisesti tarvittaessa.';

  @override
  String errorMessage(String message) {
    return 'Virhe: $message';
  }

  @override
  String networkName(String name) {
    return 'Verkko: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Salasana: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Vaihtoehtoinen IP-osoite: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Pelaajat ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count pelaajaa';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max pelaajaa';
  }

  @override
  String botsAdded(int count) {
    return 'Aloitettaessa lisätään $count bottia.';
  }

  @override
  String startingCards(int count) {
    return 'Aloituskortteja pelaajaa kohti: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Botit täydentävät pöydän $count pelaajaan.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Botit täydentävät kylän $count pelaajaan.';
  }

  @override
  String get chooseColour => 'Valitse väri';

  @override
  String get close => 'Sulje';

  @override
  String get deselect => 'Poista valinta';

  @override
  String get selectCard => 'Valitse';

  @override
  String get howToPlay => 'Peliohjeet';

  @override
  String get howToPlayTooltip => 'Peliohjeet';

  @override
  String get gotIt => 'Selvä!';

  @override
  String get botDifficulty => 'Bottien vaikeustaso';

  @override
  String get emptyPile => 'Tyhjä';

  @override
  String get noCards => 'Ei kortteja';

  @override
  String get drawPileHit => 'Nostopakka · Nosta kortti';

  @override
  String get drawPile => 'Nostopakka';

  @override
  String get yourHand => 'Korttisi';

  @override
  String get swipeCard => 'Pelaa kortti pyyhkäisemällä ylöspäin';

  @override
  String get waitingPlayers => 'Odotetaan muita pelaajia…';

  @override
  String cardsCount(int count) {
    return '$count korttia';
  }

  @override
  String cardsSelected(int count) {
    return '$count korttia valittu';
  }

  @override
  String get you => 'sinä';

  @override
  String get galleryBots => 'Botit';

  @override
  String get galleryAddBot => 'Lisää botti';

  @override
  String get galleryRemoveBot => 'Poista botti';

  @override
  String get galleryHumanPlayers => 'Ihmispelaajat';

  @override
  String get galleryOtherNames => 'Tunnetaan myös nimellä';

  @override
  String get lobbyTitle => 'Pelihuone';

  @override
  String get lobbyPlayers => 'Pelaajat';

  @override
  String get lobbyInvite => 'Kutsu pelaajia';

  @override
  String get lobbyServerOffline => 'Palvelin ei ole käynnissä';

  @override
  String get lobbyConnectionDetails => 'Yhteystiedot';

  @override
  String get lobbyConnected => 'Yhdistetty';

  @override
  String get lobbyReconnecting => 'Yhdistetään uudelleen…';

  @override
  String get lobbyDisconnected => 'Yhteys katkennut';

  @override
  String get lobbyReady => 'Valmis pelaamaan';

  @override
  String get lobbyCopied => 'Kopioitu';

  @override
  String get lobbyShowPassword => 'Näytä salasana';

  @override
  String get lobbyHidePassword => 'Piilota salasana';

  @override
  String get lobbySameAddress =>
      'Avaa sama osoite kuin aiemmin yhdistääksesi uudelleen.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Tarvitaan vähintään $count pelaajaa.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Enintään $count pelaajaa. Poista ylimääräiset pelaajat.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Verkko-osoitetta ei ole saatavilla. Käynnistä palvelin uudelleen.';
}
