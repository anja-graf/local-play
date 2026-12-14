// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System default';

  @override
  String get appearance => 'Appearance';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get system => 'System';

  @override
  String get soundVibration => 'Sound & vibration';

  @override
  String get sound => 'Sound';

  @override
  String get vibration => 'Vibration';

  @override
  String get profile => 'Profile';

  @override
  String get playerName => 'Player Name';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Game Preferences';

  @override
  String get cardBack => 'Card Back';

  @override
  String get classic => 'Classic';

  @override
  String get blue => 'Blue';

  @override
  String get red => 'Red';

  @override
  String get green => 'Green';

  @override
  String get accessibility => 'Accessibility';

  @override
  String get textSize => 'Text Size';

  @override
  String get highContrast => 'High Contrast';

  @override
  String get privacy => 'Privacy';

  @override
  String get camera => 'Camera';

  @override
  String get cameraAccess =>
      'Camera access is requested when scanning QR codes.';

  @override
  String get cameraInfo => 'Camera info';

  @override
  String get ok => 'OK';

  @override
  String get about => 'About';

  @override
  String get version => 'Version 1.0.0';

  @override
  String get licenses => 'Licenses';

  @override
  String get aboutApp => 'About the app';

  @override
  String get appDescription =>
      'We are three computer science students who wanted to build something fun that brings people together. Local Play was developed as part of a university project at Örebro University in Sweden.\n\nWe hope you enjoy playing as much as we enjoyed creating it! If you have any feedback, suggestions, or ideas, feel free to contact us.\n\nHave fun playing!';

  @override
  String get enterName => 'Enter your name';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get hostGame => 'Host Game';

  @override
  String get selectGame => 'Select a game';

  @override
  String get playOffline => 'Play together without internet.';

  @override
  String get serverRunning => 'Server running';

  @override
  String get roomOpen => 'Your room remains open';

  @override
  String get stopServer => 'Stop Server';

  @override
  String get stopServerDisconnectInfo =>
      'Stopping the server will disconnect all connected players.';

  @override
  String get includingBots => '(including bots)';

  @override
  String get keepServerQuestion => 'Keep the server running?';

  @override
  String get keepServerInfo =>
      'Connected players can join your next game without reconnecting.';

  @override
  String get keepServer => 'Keep Server';

  @override
  String get joinLocalPlay => 'Join LocalPlay';

  @override
  String get pleaseWait => 'Please wait...';

  @override
  String get startServer => 'Start Server';

  @override
  String get scanWifi => '1. Scan to join the Wi-Fi';

  @override
  String get openBrowser => '2. Open the game in your browser';

  @override
  String get websiteQr => 'Website QR Code';

  @override
  String get mdnsError => 'mDNS could not start; use the IP address.';

  @override
  String get noInternet => '“No Internet Connection” warning is normal.';

  @override
  String get youHost => 'You are the host';

  @override
  String get removePlayer => 'Remove player';

  @override
  String get startGame => 'Start Game';

  @override
  String get endGame => 'End game?';

  @override
  String get endGameInfo => 'This ends the current round for everyone.';

  @override
  String get endRound => 'End round';

  @override
  String get backSelection => 'Back to game selection';

  @override
  String get freePlayDescription => 'No enforced game rules';

  @override
  String get freePlayLobby =>
      'Free play has no automatic opponent. You can experiment alone.';

  @override
  String get presidentDescription => 'Classic cards · get rid of your cards';

  @override
  String get blackjackDescription => 'Hit or stand against the dealer';

  @override
  String get blackjackLobby => 'The dealer is automatic. You can play alone.';

  @override
  String get werewolfDescription => 'Secret roles and social deduction';

  @override
  String get unoDescription => 'Match colours and numbers.';

  @override
  String get unoLobby => 'Bots fill the table up to two players.';

  @override
  String get ludoDescription => 'Roll the dice and race to the finish.';

  @override
  String get ludoLobby => 'Bots fill the board up to two players.';

  @override
  String get kittensDescription =>
      'Avoid the Exploding Kitten and be the last player alive.';

  @override
  String get kittensLobby => 'Bots will be added automatically if needed.';

  @override
  String errorMessage(String message) {
    return 'Error: $message';
  }

  @override
  String networkName(String name) {
    return 'Network: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Password: $password';
  }

  @override
  String ipFallback(String url) {
    return 'IP fallback: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Players ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count players';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max players';
  }

  @override
  String botsAdded(int count) {
    return '$count bot(s) will be added when you start.';
  }

  @override
  String startingCards(int count) {
    return 'Starting cards per player: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Bots fill the table up to $count players.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Bots fill the village up to $count players.';
  }

  @override
  String get chooseColour => 'Choose a colour';

  @override
  String get close => 'Close';

  @override
  String get deselect => 'Deselect';

  @override
  String get selectCard => 'Select';

  @override
  String get howToPlay => 'How to Play';

  @override
  String get howToPlayTooltip => 'How to play';

  @override
  String get gotIt => 'Got it!';

  @override
  String get botDifficulty => 'Bot difficulty';

  @override
  String get emptyPile => 'Empty';

  @override
  String get noCards => 'No cards';

  @override
  String get drawPileHit => 'Draw pile · Hit';

  @override
  String get drawPile => 'Draw pile';

  @override
  String get yourHand => 'Your hand';

  @override
  String get swipeCard => 'Swipe a card up to play';

  @override
  String get waitingPlayers => 'Waiting for other players…';

  @override
  String cardsCount(int count) {
    return '$count cards';
  }

  @override
  String cardsSelected(int count) {
    return '$count card(s) selected';
  }

  @override
  String get you => 'you';

  @override
  String get galleryBots => 'Bots';

  @override
  String get galleryAddBot => 'Add bot';

  @override
  String get galleryRemoveBot => 'Remove bot';

  @override
  String get galleryHumanPlayers => 'Human players';

  @override
  String get galleryOtherNames => 'Also known as';

  @override
  String get lobbyTitle => 'Game lobby';

  @override
  String get lobbyPlayers => 'Players';

  @override
  String get lobbyInvite => 'Invite players';

  @override
  String get lobbyServerOffline => 'Server offline';

  @override
  String get lobbyConnectionDetails => 'Connection details';

  @override
  String get lobbyConnected => 'Connected';

  @override
  String get lobbyReconnecting => 'Reconnecting…';

  @override
  String get lobbyDisconnected => 'Disconnected';

  @override
  String get lobbyReady => 'Ready to play';

  @override
  String get lobbyCopied => 'Copied';

  @override
  String get lobbyShowPassword => 'Show password';

  @override
  String get lobbyHidePassword => 'Hide password';

  @override
  String get lobbySameAddress =>
      'To reconnect, open the same address you used before.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'At least $count players are required.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Maximum $count players. Remove extra players.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'No website address available. Restart the server.';
}
