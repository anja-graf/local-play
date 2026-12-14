// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Serbian (`sr`).
class AppLocalizationsSr extends AppLocalizations {
  AppLocalizationsSr([String locale = 'sr']) : super(locale);

  @override
  String get settings => 'Подешавања';

  @override
  String get language => 'Језик';

  @override
  String get systemDefault => 'Подразумевано према систему';

  @override
  String get appearance => 'Изглед';

  @override
  String get light => 'Светло';

  @override
  String get dark => 'Тамно';

  @override
  String get system => 'Систем';

  @override
  String get soundVibration => 'Звук и вибрација';

  @override
  String get sound => 'Звук';

  @override
  String get vibration => 'Вибрација';

  @override
  String get profile => 'Профил';

  @override
  String get playerName => 'Име играча';

  @override
  String get avatar => 'Аватар';

  @override
  String get gamePreferences => 'Подешавања игре';

  @override
  String get cardBack => 'Полеђина карата';

  @override
  String get classic => 'Класична';

  @override
  String get blue => 'Плава';

  @override
  String get red => 'Црвена';

  @override
  String get green => 'Зелена';

  @override
  String get accessibility => 'Приступачност';

  @override
  String get textSize => 'Величина текста';

  @override
  String get highContrast => 'Високи контраст';

  @override
  String get privacy => 'Приватност';

  @override
  String get camera => 'Камера';

  @override
  String get cameraAccess => 'Приступ камери се тражи при скенирању QR кодова.';

  @override
  String get cameraInfo => 'Информације о камери';

  @override
  String get ok => 'У реду';

  @override
  String get about => 'О програму';

  @override
  String get version => 'Верзија 1.0.0';

  @override
  String get licenses => 'Лиценце';

  @override
  String get aboutApp => 'О апликацији';

  @override
  String get appDescription =>
      'Ми смо три студенткиње рачунарства које су желеле да створе нешто забавно што окупља људе. Local Play је развијен у оквиру универзитетског пројекта на Универзитету у Еребру у Шведској.\n\nНадамо се да ћете уживати у игрању колико смо ми уживале у изради апликације! Ако имате повратне информације, предлоге или идеје, слободно нам се јавите.\n\nУживајте у игри!';

  @override
  String get enterName => 'Унеси своје име';

  @override
  String get cancel => 'Откажи';

  @override
  String get save => 'Сачувај';

  @override
  String get hostGame => 'Направи игру';

  @override
  String get selectGame => 'Изабери игру';

  @override
  String get playOffline => 'Играјте заједно без интернета.';

  @override
  String get serverRunning => 'Сервер ради';

  @override
  String get roomOpen => 'Твоја соба остаје отворена';

  @override
  String get stopServer => 'Заустави сервер';

  @override
  String get stopServerDisconnectInfo =>
      'Заустављање сервера ће прекинути везу свих повезаних играча.';

  @override
  String get includingBots => '(укључујући ботове)';

  @override
  String get keepServerQuestion => 'Оставити сервер укљученим?';

  @override
  String get keepServerInfo =>
      'Повезани играчи могу се придружити следећој игри без поновног повезивања.';

  @override
  String get keepServer => 'Задржи сервер';

  @override
  String get joinLocalPlay => 'Придружи се LocalPlay-у';

  @override
  String get pleaseWait => 'Сачекај...';

  @override
  String get startServer => 'Покрени сервер';

  @override
  String get scanWifi => '1. Скенирај за повезивање на Wi-Fi';

  @override
  String get openBrowser => '2. Отвори игру у прегледачу';

  @override
  String get websiteQr => 'QR код веб-сајта';

  @override
  String get mdnsError => 'Није могуће покренути mDNS. Користи IP адресу.';

  @override
  String get noInternet => 'Упозорење о недостатку интернет везе је нормално.';

  @override
  String get youHost => 'Ти си домаћин';

  @override
  String get removePlayer => 'Уклони играча';

  @override
  String get startGame => 'Покрени игру';

  @override
  String get endGame => 'Завршити игру?';

  @override
  String get endGameInfo => 'Ово завршава текућу рунду за све.';

  @override
  String get endRound => 'Заврши рунду';

  @override
  String get backSelection => 'Назад на избор игре';

  @override
  String get freePlayDescription => 'Без обавезних правила игре';

  @override
  String get freePlayLobby =>
      'Слободна игра нема аутоматског противника. Можеш експериментисати самостално.';

  @override
  String get presidentDescription => 'Класичне карте · реши се својих карата';

  @override
  String get blackjackDescription => 'Извуци карту или стани против делиоца';

  @override
  String get blackjackLobby =>
      'Делилац је аутоматски. Можеш играти самостално.';

  @override
  String get werewolfDescription => 'Тајне улоге и друштвена дедукција';

  @override
  String get unoDescription => 'Усклади боје и бројеве.';

  @override
  String get unoLobby => 'Ботови попуњавају сто до два играча.';

  @override
  String get ludoDescription => 'Баци коцкицу и тркај се до циља.';

  @override
  String get ludoLobby => 'Ботови попуњавају таблу до два играча.';

  @override
  String get kittensDescription =>
      'Избегни експлозивно маче и остани последњи живи играч.';

  @override
  String get kittensLobby => 'Ботови се аутоматски додају по потреби.';

  @override
  String errorMessage(String message) {
    return 'Грешка: $message';
  }

  @override
  String networkName(String name) {
    return 'Мрежа: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Лозинка: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Резервна IP адреса: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Играчи ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return 'Број играча: $count';
  }

  @override
  String playersRange(int min, int max) {
    return 'Играчи: $min–$max';
  }

  @override
  String botsAdded(int count) {
    return 'На почетку ће бити додати ботови: $count.';
  }

  @override
  String startingCards(int count) {
    return 'Почетне карте по играчу: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Ботови попуњавају сто до $count играча.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Ботови попуњавају село до $count играча.';
  }

  @override
  String get chooseColour => 'Изабери боју';

  @override
  String get close => 'Затвори';

  @override
  String get deselect => 'Поништи избор';

  @override
  String get selectCard => 'Изабери';

  @override
  String get howToPlay => 'Како играти';

  @override
  String get howToPlayTooltip => 'Како играти';

  @override
  String get gotIt => 'Разумем!';

  @override
  String get botDifficulty => 'Тежина ботова';

  @override
  String get emptyPile => 'Празно';

  @override
  String get noCards => 'Нема карата';

  @override
  String get drawPileHit => 'Гомила за извлачење · Извуци';

  @override
  String get drawPile => 'Гомила за извлачење';

  @override
  String get yourHand => 'Твоје карте';

  @override
  String get swipeCard => 'Повуци карту нагоре да је одиграш';

  @override
  String get waitingPlayers => 'Чекање осталих играча…';

  @override
  String cardsCount(int count) {
    return 'Број карата: $count';
  }

  @override
  String cardsSelected(int count) {
    return 'Изабране карте: $count';
  }

  @override
  String get you => 'ти';

  @override
  String get galleryBots => 'Ботови';

  @override
  String get galleryAddBot => 'Додај бота';

  @override
  String get galleryRemoveBot => 'Уклони бота';

  @override
  String get galleryHumanPlayers => 'Људски играчи';

  @override
  String get galleryOtherNames => 'Познато и као';

  @override
  String get lobbyTitle => 'Лоби игре';

  @override
  String get lobbyPlayers => 'Играчи';

  @override
  String get lobbyInvite => 'Позови играче';

  @override
  String get lobbyServerOffline => 'Сервер није на мрежи';

  @override
  String get lobbyConnectionDetails => 'Детаљи везе';

  @override
  String get lobbyConnected => 'Повезан';

  @override
  String get lobbyReconnecting => 'Поновно повезивање…';

  @override
  String get lobbyDisconnected => 'Веза прекинута';

  @override
  String get lobbyReady => 'Спремно за игру';

  @override
  String get lobbyCopied => 'Копирано';

  @override
  String get lobbyShowPassword => 'Прикажи лозинку';

  @override
  String get lobbyHidePassword => 'Сакриј лозинку';

  @override
  String get lobbySameAddress =>
      'За поновно повезивање отвори исту адресу као раније.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Најмањи број играча: $count.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Највећи број играча: $count. Уклони вишак играча.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Веб-адреса није доступна. Поново покрени сервер.';
}
