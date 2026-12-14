// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get settings => 'Настройки';

  @override
  String get language => 'Язык';

  @override
  String get systemDefault => 'По умолчанию в системе';

  @override
  String get appearance => 'Оформление';

  @override
  String get light => 'Светлое';

  @override
  String get dark => 'Тёмное';

  @override
  String get system => 'Система';

  @override
  String get soundVibration => 'Звук и вибрация';

  @override
  String get sound => 'Звук';

  @override
  String get vibration => 'Вибрация';

  @override
  String get profile => 'Профиль';

  @override
  String get playerName => 'Имя игрока';

  @override
  String get avatar => 'Аватар';

  @override
  String get gamePreferences => 'Настройки игры';

  @override
  String get cardBack => 'Рубашка карт';

  @override
  String get classic => 'Классическая';

  @override
  String get blue => 'Синяя';

  @override
  String get red => 'Красная';

  @override
  String get green => 'Зелёная';

  @override
  String get accessibility => 'Специальные возможности';

  @override
  String get textSize => 'Размер текста';

  @override
  String get highContrast => 'Высокая контрастность';

  @override
  String get privacy => 'Конфиденциальность';

  @override
  String get camera => 'Камера';

  @override
  String get cameraAccess =>
      'Доступ к камере запрашивается при сканировании QR-кодов.';

  @override
  String get cameraInfo => 'Информация о камере';

  @override
  String get ok => 'ОК';

  @override
  String get about => 'Информация';

  @override
  String get version => 'Версия 1.0.0';

  @override
  String get licenses => 'Лицензии';

  @override
  String get aboutApp => 'О приложении';

  @override
  String get appDescription =>
      'Мы — три студентки, изучающие информатику, которые хотели создать что-то увлекательное, объединяющее людей. Local Play было разработано в рамках университетского проекта в университете Эребру в Швеции.\n\nНадеемся, что игра принесёт вам столько же удовольствия, сколько нам принесло её создание! Если у вас есть отзывы, предложения или идеи, смело связывайтесь с нами.\n\nПриятной игры!';

  @override
  String get enterName => 'Введите своё имя';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get hostGame => 'Создать игру';

  @override
  String get selectGame => 'Выберите игру';

  @override
  String get playOffline => 'Играйте вместе без интернета.';

  @override
  String get serverRunning => 'Сервер работает';

  @override
  String get roomOpen => 'Ваша комната остаётся открытой';

  @override
  String get stopServer => 'Остановить сервер';

  @override
  String get stopServerDisconnectInfo =>
      'Остановка сервера отключит всех подключённых игроков.';

  @override
  String get includingBots => '(включая ботов)';

  @override
  String get keepServerQuestion => 'Оставить сервер включённым?';

  @override
  String get keepServerInfo =>
      'Подключённые игроки могут присоединиться к следующей игре без повторного подключения.';

  @override
  String get keepServer => 'Оставить сервер';

  @override
  String get joinLocalPlay => 'Присоединиться к LocalPlay';

  @override
  String get pleaseWait => 'Подождите...';

  @override
  String get startServer => 'Запустить сервер';

  @override
  String get scanWifi => '1. Отсканируйте код для подключения к Wi-Fi';

  @override
  String get openBrowser => '2. Откройте игру в браузере';

  @override
  String get websiteQr => 'QR-код сайта';

  @override
  String get mdnsError => 'Не удалось запустить mDNS. Используйте IP-адрес.';

  @override
  String get noInternet =>
      'Предупреждение об отсутствии интернета — это нормально.';

  @override
  String get youHost => 'Вы — организатор';

  @override
  String get removePlayer => 'Удалить игрока';

  @override
  String get startGame => 'Начать игру';

  @override
  String get endGame => 'Завершить игру?';

  @override
  String get endGameInfo => 'Текущий раунд завершится для всех.';

  @override
  String get endRound => 'Завершить раунд';

  @override
  String get backSelection => 'Вернуться к выбору игры';

  @override
  String get freePlayDescription => 'Без обязательных правил игры';

  @override
  String get freePlayLobby =>
      'В свободной игре нет автоматического соперника. Можно экспериментировать в одиночку.';

  @override
  String get presidentDescription =>
      'Классические карты · избавьтесь от своих карт';

  @override
  String get blackjackDescription =>
      'Возьмите карту или остановитесь в игре против дилера';

  @override
  String get blackjackLobby =>
      'Дилер действует автоматически. Можно играть в одиночку.';

  @override
  String get werewolfDescription => 'Тайные роли и социальная дедукция';

  @override
  String get unoDescription => 'Сопоставляйте цвета и числа.';

  @override
  String get unoLobby => 'Боты дополняют стол до двух игроков.';

  @override
  String get ludoDescription =>
      'Бросайте кубик и наперегонки двигайтесь к финишу.';

  @override
  String get ludoLobby => 'Боты дополняют поле до двух игроков.';

  @override
  String get kittensDescription =>
      'Избегайте взрывного котёнка и останьтесь последним игроком в живых.';

  @override
  String get kittensLobby =>
      'При необходимости боты добавляются автоматически.';

  @override
  String errorMessage(String message) {
    return 'Ошибка: $message';
  }

  @override
  String networkName(String name) {
    return 'Сеть: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Пароль: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Запасной IP-адрес: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Игроки ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return 'Игроков: $count';
  }

  @override
  String playersRange(int min, int max) {
    return 'Игроков: $min–$max';
  }

  @override
  String botsAdded(int count) {
    return 'При запуске будет добавлено ботов: $count.';
  }

  @override
  String startingCards(int count) {
    return 'Начальных карт на игрока: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Боты дополняют стол до $count игроков.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Боты дополняют деревню до $count игроков.';
  }

  @override
  String get chooseColour => 'Выберите цвет';

  @override
  String get close => 'Закрыть';

  @override
  String get deselect => 'Отменить выбор';

  @override
  String get selectCard => 'Выбрать';

  @override
  String get howToPlay => 'Как играть';

  @override
  String get howToPlayTooltip => 'Как играть';

  @override
  String get gotIt => 'Понятно!';

  @override
  String get botDifficulty => 'Сложность ботов';

  @override
  String get emptyPile => 'Пусто';

  @override
  String get noCards => 'Нет карт';

  @override
  String get drawPileHit => 'Колода · Взять карту';

  @override
  String get drawPile => 'Колода для добора';

  @override
  String get yourHand => 'Ваши карты';

  @override
  String get swipeCard => 'Смахните карту вверх, чтобы сыграть её';

  @override
  String get waitingPlayers => 'Ожидание других игроков…';

  @override
  String cardsCount(int count) {
    return 'Карт: $count';
  }

  @override
  String cardsSelected(int count) {
    return 'Выбрано карт: $count';
  }

  @override
  String get you => 'вы';

  @override
  String get galleryBots => 'Боты';

  @override
  String get galleryAddBot => 'Добавить бота';

  @override
  String get galleryRemoveBot => 'Удалить бота';

  @override
  String get galleryHumanPlayers => 'Игроки-люди';

  @override
  String get galleryOtherNames => 'Другие названия';

  @override
  String get lobbyTitle => 'Игровое лобби';

  @override
  String get lobbyPlayers => 'Игроки';

  @override
  String get lobbyInvite => 'Пригласить игроков';

  @override
  String get lobbyServerOffline => 'Сервер не в сети';

  @override
  String get lobbyConnectionDetails => 'Сведения о подключении';

  @override
  String get lobbyConnected => 'Подключено';

  @override
  String get lobbyReconnecting => 'Переподключение…';

  @override
  String get lobbyDisconnected => 'Отключено';

  @override
  String get lobbyReady => 'Всё готово к игре';

  @override
  String get lobbyCopied => 'Скопировано';

  @override
  String get lobbyShowPassword => 'Показать пароль';

  @override
  String get lobbyHidePassword => 'Скрыть пароль';

  @override
  String get lobbySameAddress =>
      'Для повторного подключения открой тот же адрес, что и раньше.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Минимальное число игроков: $count.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Максимальное число игроков: $count. Удали лишних игроков.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Веб-адрес недоступен. Перезапусти сервер.';
}
