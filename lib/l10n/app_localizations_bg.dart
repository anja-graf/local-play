// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get settings => 'Настройки';

  @override
  String get language => 'Език';

  @override
  String get systemDefault => 'По подразбиране от системата';

  @override
  String get appearance => 'Изглед';

  @override
  String get light => 'Светъл';

  @override
  String get dark => 'Тъмен';

  @override
  String get system => 'Система';

  @override
  String get soundVibration => 'Звук и вибрация';

  @override
  String get sound => 'Звук';

  @override
  String get vibration => 'Вибрация';

  @override
  String get profile => 'Профил';

  @override
  String get playerName => 'Име на играча';

  @override
  String get avatar => 'Аватар';

  @override
  String get gamePreferences => 'Предпочитания за играта';

  @override
  String get cardBack => 'Гръб на картите';

  @override
  String get classic => 'Класически';

  @override
  String get blue => 'Син';

  @override
  String get red => 'Червен';

  @override
  String get green => 'Зелен';

  @override
  String get accessibility => 'Достъпност';

  @override
  String get textSize => 'Размер на текста';

  @override
  String get highContrast => 'Висок контраст';

  @override
  String get privacy => 'Поверителност';

  @override
  String get camera => 'Камера';

  @override
  String get cameraAccess =>
      'Достъп до камерата се изисква при сканиране на QR кодове.';

  @override
  String get cameraInfo => 'Информация за камерата';

  @override
  String get ok => 'ОК';

  @override
  String get about => 'Относно';

  @override
  String get version => 'Версия 1.0.0';

  @override
  String get licenses => 'Лицензи';

  @override
  String get aboutApp => 'За приложението';

  @override
  String get appDescription =>
      'Ние сме три студентки по компютърни науки, които искаха да създадат нещо забавно, обединяващо хората. Local Play беше разработено в рамките на университетски проект в университета в Йоребру, Швеция.\n\nНадяваме се да се забавлявате, докато играете, толкова, колкото ние се забавлявахме, докато създавахме приложението! Ако имате отзиви, предложения или идеи, не се колебайте да се свържете с нас.\n\nПриятна игра!';

  @override
  String get enterName => 'Въведете името си';

  @override
  String get cancel => 'Отказ';

  @override
  String get save => 'Запазване';

  @override
  String get hostGame => 'Създаване на игра';

  @override
  String get selectGame => 'Изберете игра';

  @override
  String get playOffline => 'Играйте заедно без интернет.';

  @override
  String get serverRunning => 'Сървърът работи';

  @override
  String get roomOpen => 'Стаята ви остава отворена';

  @override
  String get stopServer => 'Спиране на сървъра';

  @override
  String get stopServerDisconnectInfo =>
      'Спирането на сървъра ще прекъсне връзката на всички свързани играчи.';

  @override
  String get includingBots => '(включително ботове)';

  @override
  String get keepServerQuestion => 'Да остане ли сървърът включен?';

  @override
  String get keepServerInfo =>
      'Свързаните играчи могат да се присъединят към следващата игра без повторно свързване.';

  @override
  String get keepServer => 'Запазване на сървъра';

  @override
  String get joinLocalPlay => 'Присъединяване към LocalPlay';

  @override
  String get pleaseWait => 'Моля, изчакайте...';

  @override
  String get startServer => 'Стартиране на сървъра';

  @override
  String get scanWifi => '1. Сканирайте за свързване към Wi-Fi';

  @override
  String get openBrowser => '2. Отворете играта в браузъра';

  @override
  String get websiteQr => 'QR код на сайта';

  @override
  String get mdnsError => 'mDNS не може да стартира. Използвайте IP адреса.';

  @override
  String get noInternet => 'Предупреждението за липса на интернет е нормално.';

  @override
  String get youHost => 'Вие сте домакинът';

  @override
  String get removePlayer => 'Премахване на играч';

  @override
  String get startGame => 'Начало на играта';

  @override
  String get endGame => 'Край на играта?';

  @override
  String get endGameInfo => 'Това приключва текущия рунд за всички.';

  @override
  String get endRound => 'Край на рунда';

  @override
  String get backSelection => 'Обратно към избора на игра';

  @override
  String get freePlayDescription => 'Без задължителни правила';

  @override
  String get freePlayLobby =>
      'В свободната игра няма автоматичен противник. Можете да експериментирате сами.';

  @override
  String get presidentDescription =>
      'Класически карти · освободете се от картите си';

  @override
  String get blackjackDescription => 'Теглете карта или спрете срещу дилъра';

  @override
  String get blackjackLobby => 'Дилърът е автоматичен. Можете да играете сами.';

  @override
  String get werewolfDescription => 'Тайни роли и социална дедукция';

  @override
  String get unoDescription => 'Съчетавайте цветове и числа.';

  @override
  String get unoLobby => 'Ботовете допълват масата до двама играчи.';

  @override
  String get ludoDescription => 'Хвърляйте зара и се състезавайте до финала.';

  @override
  String get ludoLobby => 'Ботовете допълват дъската до двама играчи.';

  @override
  String get kittensDescription =>
      'Избягвайте експлодиращото коте и останете последният жив играч.';

  @override
  String get kittensLobby => 'При нужда ботовете се добавят автоматично.';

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
    return 'Парола: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Резервен IP адрес: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Играчи ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return 'Брой играчи: $count';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max играчи';
  }

  @override
  String botsAdded(int count) {
    return 'При стартиране ще бъдат добавени ботове: $count.';
  }

  @override
  String startingCards(int count) {
    return 'Начални карти на играч: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Ботовете допълват масата до $count играчи.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Ботовете допълват селото до $count играчи.';
  }

  @override
  String get chooseColour => 'Изберете цвят';

  @override
  String get close => 'Затваряне';

  @override
  String get deselect => 'Отмяна на избора';

  @override
  String get selectCard => 'Избиране';

  @override
  String get howToPlay => 'Как се играе';

  @override
  String get howToPlayTooltip => 'Как се играе';

  @override
  String get gotIt => 'Разбрах!';

  @override
  String get botDifficulty => 'Трудност на ботовете';

  @override
  String get emptyPile => 'Празно';

  @override
  String get noCards => 'Няма карти';

  @override
  String get drawPileHit => 'Купчина за теглене · Теглене';

  @override
  String get drawPile => 'Купчина за теглене';

  @override
  String get yourHand => 'Вашите карти';

  @override
  String get swipeCard => 'Плъзнете карта нагоре, за да я изиграете';

  @override
  String get waitingPlayers => 'Изчакване на останалите играчи…';

  @override
  String cardsCount(int count) {
    return 'Брой карти: $count';
  }

  @override
  String cardsSelected(int count) {
    return 'Избрани карти: $count';
  }

  @override
  String get you => 'вие';

  @override
  String get galleryBots => 'Ботове';

  @override
  String get galleryAddBot => 'Добавяне на бот';

  @override
  String get galleryRemoveBot => 'Премахване на бот';

  @override
  String get galleryHumanPlayers => 'Играчи хора';

  @override
  String get galleryOtherNames => 'Известна и като';

  @override
  String get lobbyTitle => 'Игрално лоби';

  @override
  String get lobbyPlayers => 'Играчи';

  @override
  String get lobbyInvite => 'Покани играчи';

  @override
  String get lobbyServerOffline => 'Сървърът е офлайн';

  @override
  String get lobbyConnectionDetails => 'Данни за връзката';

  @override
  String get lobbyConnected => 'Свързан';

  @override
  String get lobbyReconnecting => 'Повторно свързване…';

  @override
  String get lobbyDisconnected => 'Прекъсната връзка';

  @override
  String get lobbyReady => 'Готово за игра';

  @override
  String get lobbyCopied => 'Копирано';

  @override
  String get lobbyShowPassword => 'Покажи паролата';

  @override
  String get lobbyHidePassword => 'Скрий паролата';

  @override
  String get lobbySameAddress =>
      'За да се свържеш отново, отвори същия адрес като преди.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Необходими са поне $count играчи.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Максимум $count играчи. Премахни излишните играчи.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Няма наличен уеб адрес. Рестартирай сървъра.';
}
