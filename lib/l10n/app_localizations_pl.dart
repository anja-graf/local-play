// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get settings => 'Ustawienia';

  @override
  String get language => 'Język';

  @override
  String get systemDefault => 'Domyślny systemowy';

  @override
  String get appearance => 'Wygląd';

  @override
  String get light => 'Jasny';

  @override
  String get dark => 'Ciemny';

  @override
  String get system => 'System';

  @override
  String get soundVibration => 'Dźwięk i wibracje';

  @override
  String get sound => 'Dźwięk';

  @override
  String get vibration => 'Wibracje';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Nazwa gracza';

  @override
  String get avatar => 'Awatar';

  @override
  String get gamePreferences => 'Preferencje gry';

  @override
  String get cardBack => 'Rewers kart';

  @override
  String get classic => 'Klasyczny';

  @override
  String get blue => 'Niebieski';

  @override
  String get red => 'Czerwony';

  @override
  String get green => 'Zielony';

  @override
  String get accessibility => 'Dostępność';

  @override
  String get textSize => 'Rozmiar tekstu';

  @override
  String get highContrast => 'Wysoki kontrast';

  @override
  String get privacy => 'Prywatność';

  @override
  String get camera => 'Aparat';

  @override
  String get cameraAccess =>
      'Dostęp do aparatu jest wymagany podczas skanowania kodów QR.';

  @override
  String get cameraInfo => 'Informacje o aparacie';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Informacje';

  @override
  String get version => 'Wersja 1.0.0';

  @override
  String get licenses => 'Licencje';

  @override
  String get aboutApp => 'O aplikacji';

  @override
  String get appDescription =>
      'Jesteśmy trzema studentkami informatyki, które chciały stworzyć coś zabawnego, co łączy ludzi. Local Play powstało w ramach projektu uniwersyteckiego na Uniwersytecie w Örebro w Szwecji.\n\nMamy nadzieję, że gra sprawi Wam tyle radości, ile nam sprawiło jej tworzenie! Jeśli macie uwagi, sugestie lub pomysły, śmiało się z nami kontaktujcie.\n\nMiłej zabawy!';

  @override
  String get enterName => 'Wpisz swoje imię';

  @override
  String get cancel => 'Anuluj';

  @override
  String get save => 'Zapisz';

  @override
  String get hostGame => 'Utwórz grę';

  @override
  String get selectGame => 'Wybierz grę';

  @override
  String get playOffline => 'Grajcie razem bez internetu.';

  @override
  String get serverRunning => 'Serwer działa';

  @override
  String get roomOpen => 'Twój pokój pozostaje otwarty';

  @override
  String get stopServer => 'Zatrzymaj serwer';

  @override
  String get stopServerDisconnectInfo =>
      'Zatrzymanie serwera rozłączy wszystkich połączonych graczy.';

  @override
  String get includingBots => '(w tym boty)';

  @override
  String get keepServerQuestion => 'Pozostawić serwer uruchomiony?';

  @override
  String get keepServerInfo =>
      'Połączeni gracze mogą dołączyć do następnej gry bez ponownego łączenia.';

  @override
  String get keepServer => 'Pozostaw serwer';

  @override
  String get joinLocalPlay => 'Dołącz do LocalPlay';

  @override
  String get pleaseWait => 'Proszę czekać...';

  @override
  String get startServer => 'Uruchom serwer';

  @override
  String get scanWifi => '1. Zeskanuj kod, aby połączyć się z Wi-Fi';

  @override
  String get openBrowser => '2. Otwórz grę w przeglądarce';

  @override
  String get websiteQr => 'Kod QR strony';

  @override
  String get mdnsError => 'Nie udało się uruchomić mDNS. Użyj adresu IP.';

  @override
  String get noInternet => 'Ostrzeżenie o braku internetu jest normalne.';

  @override
  String get youHost => 'Jesteś gospodarzem';

  @override
  String get removePlayer => 'Usuń gracza';

  @override
  String get startGame => 'Rozpocznij grę';

  @override
  String get endGame => 'Zakończyć grę?';

  @override
  String get endGameInfo =>
      'Spowoduje to zakończenie bieżącej rundy dla wszystkich.';

  @override
  String get endRound => 'Zakończ rundę';

  @override
  String get backSelection => 'Wróć do wyboru gry';

  @override
  String get freePlayDescription => 'Bez narzuconych zasad gry';

  @override
  String get freePlayLobby =>
      'Gra swobodna nie ma automatycznego przeciwnika. Możesz eksperymentować samodzielnie.';

  @override
  String get presidentDescription => 'Klasyczne karty · pozbądź się kart';

  @override
  String get blackjackDescription =>
      'Dobierz kartę lub pasuj w grze z krupierem';

  @override
  String get blackjackLobby =>
      'Krupier działa automatycznie. Możesz grać samodzielnie.';

  @override
  String get werewolfDescription => 'Tajne role i dedukcja społeczna';

  @override
  String get unoDescription => 'Dopasuj kolory i liczby.';

  @override
  String get unoLobby => 'Boty uzupełniają stół do dwóch graczy.';

  @override
  String get ludoDescription => 'Rzuć kostką i ścigaj się do mety.';

  @override
  String get ludoLobby => 'Boty uzupełniają planszę do dwóch graczy.';

  @override
  String get kittensDescription =>
      'Unikaj eksplodującego kotka i przetrwaj jako ostatni gracz.';

  @override
  String get kittensLobby =>
      'Boty zostaną dodane automatycznie w razie potrzeby.';

  @override
  String errorMessage(String message) {
    return 'Błąd: $message';
  }

  @override
  String networkName(String name) {
    return 'Sieć: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Hasło: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Alternatywny adres IP: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Gracze ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return 'Liczba graczy: $count';
  }

  @override
  String playersRange(int min, int max) {
    return 'Gracze: $min–$max';
  }

  @override
  String botsAdded(int count) {
    return 'Na początku dodamy boty: $count.';
  }

  @override
  String startingCards(int count) {
    return 'Karty początkowe na gracza: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Boty uzupełniają stół do $count graczy.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Boty uzupełniają wioskę do $count graczy.';
  }

  @override
  String get chooseColour => 'Wybierz kolor';

  @override
  String get close => 'Zamknij';

  @override
  String get deselect => 'Odznacz';

  @override
  String get selectCard => 'Wybierz';

  @override
  String get howToPlay => 'Zasady gry';

  @override
  String get howToPlayTooltip => 'Zasady gry';

  @override
  String get gotIt => 'Rozumiem!';

  @override
  String get botDifficulty => 'Poziom trudności botów';

  @override
  String get emptyPile => 'Pusto';

  @override
  String get noCards => 'Brak kart';

  @override
  String get drawPileHit => 'Stos dobierania · Dobierz';

  @override
  String get drawPile => 'Stos dobierania';

  @override
  String get yourHand => 'Twoje karty';

  @override
  String get swipeCard => 'Przesuń kartę w górę, aby ją zagrać';

  @override
  String get waitingPlayers => 'Oczekiwanie na innych graczy…';

  @override
  String cardsCount(int count) {
    return 'Liczba kart: $count';
  }

  @override
  String cardsSelected(int count) {
    return 'Wybrane karty: $count';
  }

  @override
  String get you => 'ty';

  @override
  String get galleryBots => 'Boty';

  @override
  String get galleryAddBot => 'Dodaj bota';

  @override
  String get galleryRemoveBot => 'Usuń bota';

  @override
  String get galleryHumanPlayers => 'Gracze ludzcy';

  @override
  String get galleryOtherNames => 'Inne nazwy';

  @override
  String get lobbyTitle => 'Lobby gry';

  @override
  String get lobbyPlayers => 'Gracze';

  @override
  String get lobbyInvite => 'Zaproś graczy';

  @override
  String get lobbyServerOffline => 'Serwer offline';

  @override
  String get lobbyConnectionDetails => 'Szczegóły połączenia';

  @override
  String get lobbyConnected => 'Połączono';

  @override
  String get lobbyReconnecting => 'Ponowne łączenie…';

  @override
  String get lobbyDisconnected => 'Rozłączono';

  @override
  String get lobbyReady => 'Gotowe do gry';

  @override
  String get lobbyCopied => 'Skopiowano';

  @override
  String get lobbyShowPassword => 'Pokaż hasło';

  @override
  String get lobbyHidePassword => 'Ukryj hasło';

  @override
  String get lobbySameAddress =>
      'Aby połączyć się ponownie, otwórz ten sam adres co wcześniej.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Wymaganych jest co najmniej $count graczy.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Maksymalnie $count graczy. Usuń nadmiarowych graczy.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Brak adresu strony. Uruchom serwer ponownie.';
}
