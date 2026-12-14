import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_az.dart';
import 'app_localizations_be.dart';
import 'app_localizations_bg.dart';
import 'app_localizations_bs.dart';
import 'app_localizations_ca.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_cy.dart';
import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_et.dart';
import 'app_localizations_eu.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ga.dart';
import 'app_localizations_gl.dart';
import 'app_localizations_gsw.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_hr.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_hy.dart';
import 'app_localizations_id.dart';
import 'app_localizations_is.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ka.dart';
import 'app_localizations_kk.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_lt.dart';
import 'app_localizations_lv.dart';
import 'app_localizations_mk.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sl.dart';
import 'app_localizations_sq.dart';
import 'app_localizations_sr.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
    Locale('az'),
    Locale('be'),
    Locale('bg'),
    Locale('bs'),
    Locale('ca'),
    Locale('cs'),
    Locale('cy'),
    Locale('da'),
    Locale('de'),
    Locale('el'),
    Locale('es'),
    Locale('et'),
    Locale('eu'),
    Locale('fi'),
    Locale('fr'),
    Locale('ga'),
    Locale('gl'),
    Locale('gsw'),
    Locale('hi'),
    Locale('hr'),
    Locale('hu'),
    Locale('hy'),
    Locale('id'),
    Locale('is'),
    Locale('it'),
    Locale('ja'),
    Locale('ka'),
    Locale('kk'),
    Locale('ko'),
    Locale('lt'),
    Locale('lv'),
    Locale('mk'),
    Locale('nb'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ro'),
    Locale('ru'),
    Locale('sk'),
    Locale('sl'),
    Locale('sq'),
    Locale('sr'),
    Locale('sv'),
    Locale('tr'),
    Locale('uk'),
    Locale('zh'),
  ];

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @soundVibration.
  ///
  /// In en, this message translates to:
  /// **'Sound & vibration'**
  String get soundVibration;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @playerName.
  ///
  /// In en, this message translates to:
  /// **'Player Name'**
  String get playerName;

  /// No description provided for @avatar.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get avatar;

  /// No description provided for @gamePreferences.
  ///
  /// In en, this message translates to:
  /// **'Game Preferences'**
  String get gamePreferences;

  /// No description provided for @cardBack.
  ///
  /// In en, this message translates to:
  /// **'Card Back'**
  String get cardBack;

  /// No description provided for @classic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get classic;

  /// No description provided for @blue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get blue;

  /// No description provided for @red.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get red;

  /// No description provided for @green.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get green;

  /// No description provided for @accessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibility;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text Size'**
  String get textSize;

  /// No description provided for @highContrast.
  ///
  /// In en, this message translates to:
  /// **'High Contrast'**
  String get highContrast;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @cameraAccess.
  ///
  /// In en, this message translates to:
  /// **'Camera access is requested when scanning QR codes.'**
  String get cameraAccess;

  /// No description provided for @cameraInfo.
  ///
  /// In en, this message translates to:
  /// **'Camera info'**
  String get cameraInfo;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0'**
  String get version;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get aboutApp;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'We are three computer science students who wanted to build something fun that brings people together. Local Play was developed as part of a university project at Örebro University in Sweden.\n\nWe hope you enjoy playing as much as we enjoyed creating it! If you have any feedback, suggestions, or ideas, feel free to contact us.\n\nHave fun playing!'**
  String get appDescription;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterName;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @hostGame.
  ///
  /// In en, this message translates to:
  /// **'Host Game'**
  String get hostGame;

  /// No description provided for @selectGame.
  ///
  /// In en, this message translates to:
  /// **'Select a game'**
  String get selectGame;

  /// No description provided for @playOffline.
  ///
  /// In en, this message translates to:
  /// **'Play together without internet.'**
  String get playOffline;

  /// No description provided for @serverRunning.
  ///
  /// In en, this message translates to:
  /// **'Server running'**
  String get serverRunning;

  /// No description provided for @roomOpen.
  ///
  /// In en, this message translates to:
  /// **'Your room remains open'**
  String get roomOpen;

  /// No description provided for @stopServer.
  ///
  /// In en, this message translates to:
  /// **'Stop Server'**
  String get stopServer;

  /// No description provided for @stopServerDisconnectInfo.
  ///
  /// In en, this message translates to:
  /// **'Stopping the server will disconnect all connected players.'**
  String get stopServerDisconnectInfo;

  /// No description provided for @includingBots.
  ///
  /// In en, this message translates to:
  /// **'(including bots)'**
  String get includingBots;

  /// No description provided for @keepServerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Keep the server running?'**
  String get keepServerQuestion;

  /// No description provided for @keepServerInfo.
  ///
  /// In en, this message translates to:
  /// **'Connected players can join your next game without reconnecting.'**
  String get keepServerInfo;

  /// No description provided for @keepServer.
  ///
  /// In en, this message translates to:
  /// **'Keep Server'**
  String get keepServer;

  /// No description provided for @joinLocalPlay.
  ///
  /// In en, this message translates to:
  /// **'Join LocalPlay'**
  String get joinLocalPlay;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get pleaseWait;

  /// No description provided for @startServer.
  ///
  /// In en, this message translates to:
  /// **'Start Server'**
  String get startServer;

  /// No description provided for @scanWifi.
  ///
  /// In en, this message translates to:
  /// **'1. Scan to join the Wi-Fi'**
  String get scanWifi;

  /// No description provided for @openBrowser.
  ///
  /// In en, this message translates to:
  /// **'2. Open the game in your browser'**
  String get openBrowser;

  /// No description provided for @websiteQr.
  ///
  /// In en, this message translates to:
  /// **'Website QR Code'**
  String get websiteQr;

  /// No description provided for @mdnsError.
  ///
  /// In en, this message translates to:
  /// **'mDNS could not start; use the IP address.'**
  String get mdnsError;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'“No Internet Connection” warning is normal.'**
  String get noInternet;

  /// No description provided for @youHost.
  ///
  /// In en, this message translates to:
  /// **'You are the host'**
  String get youHost;

  /// No description provided for @removePlayer.
  ///
  /// In en, this message translates to:
  /// **'Remove player'**
  String get removePlayer;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start Game'**
  String get startGame;

  /// No description provided for @endGame.
  ///
  /// In en, this message translates to:
  /// **'End game?'**
  String get endGame;

  /// No description provided for @endGameInfo.
  ///
  /// In en, this message translates to:
  /// **'This ends the current round for everyone.'**
  String get endGameInfo;

  /// No description provided for @endRound.
  ///
  /// In en, this message translates to:
  /// **'End round'**
  String get endRound;

  /// No description provided for @backSelection.
  ///
  /// In en, this message translates to:
  /// **'Back to game selection'**
  String get backSelection;

  /// No description provided for @freePlayDescription.
  ///
  /// In en, this message translates to:
  /// **'No enforced game rules'**
  String get freePlayDescription;

  /// No description provided for @freePlayLobby.
  ///
  /// In en, this message translates to:
  /// **'Free play has no automatic opponent. You can experiment alone.'**
  String get freePlayLobby;

  /// No description provided for @presidentDescription.
  ///
  /// In en, this message translates to:
  /// **'Classic cards · get rid of your cards'**
  String get presidentDescription;

  /// No description provided for @blackjackDescription.
  ///
  /// In en, this message translates to:
  /// **'Hit or stand against the dealer'**
  String get blackjackDescription;

  /// No description provided for @blackjackLobby.
  ///
  /// In en, this message translates to:
  /// **'The dealer is automatic. You can play alone.'**
  String get blackjackLobby;

  /// No description provided for @werewolfDescription.
  ///
  /// In en, this message translates to:
  /// **'Secret roles and social deduction'**
  String get werewolfDescription;

  /// No description provided for @unoDescription.
  ///
  /// In en, this message translates to:
  /// **'Match colours and numbers.'**
  String get unoDescription;

  /// No description provided for @unoLobby.
  ///
  /// In en, this message translates to:
  /// **'Bots fill the table up to two players.'**
  String get unoLobby;

  /// No description provided for @ludoDescription.
  ///
  /// In en, this message translates to:
  /// **'Roll the dice and race to the finish.'**
  String get ludoDescription;

  /// No description provided for @ludoLobby.
  ///
  /// In en, this message translates to:
  /// **'Bots fill the board up to two players.'**
  String get ludoLobby;

  /// No description provided for @kittensDescription.
  ///
  /// In en, this message translates to:
  /// **'Avoid the Exploding Kitten and be the last player alive.'**
  String get kittensDescription;

  /// No description provided for @kittensLobby.
  ///
  /// In en, this message translates to:
  /// **'Bots will be added automatically if needed.'**
  String get kittensLobby;

  /// No description provided for @errorMessage.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorMessage(String message);

  /// No description provided for @networkName.
  ///
  /// In en, this message translates to:
  /// **'Network: {name}'**
  String networkName(String name);

  /// No description provided for @networkPassword.
  ///
  /// In en, this message translates to:
  /// **'Password: {password}'**
  String networkPassword(String password);

  /// No description provided for @ipFallback.
  ///
  /// In en, this message translates to:
  /// **'IP fallback: {url}'**
  String ipFallback(String url);

  /// No description provided for @playersCount.
  ///
  /// In en, this message translates to:
  /// **'Players ({current}/{max})'**
  String playersCount(int current, int max);

  /// No description provided for @playersSingle.
  ///
  /// In en, this message translates to:
  /// **'{count} players'**
  String playersSingle(int count);

  /// No description provided for @playersRange.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} players'**
  String playersRange(int min, int max);

  /// No description provided for @botsAdded.
  ///
  /// In en, this message translates to:
  /// **'{count} bot(s) will be added when you start.'**
  String botsAdded(int count);

  /// No description provided for @startingCards.
  ///
  /// In en, this message translates to:
  /// **'Starting cards per player: {count}'**
  String startingCards(int count);

  /// No description provided for @presidentLobby.
  ///
  /// In en, this message translates to:
  /// **'Bots fill the table up to {count} players.'**
  String presidentLobby(int count);

  /// No description provided for @werewolfLobby.
  ///
  /// In en, this message translates to:
  /// **'Bots fill the village up to {count} players.'**
  String werewolfLobby(int count);

  /// No description provided for @chooseColour.
  ///
  /// In en, this message translates to:
  /// **'Choose a colour'**
  String get chooseColour;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @deselect.
  ///
  /// In en, this message translates to:
  /// **'Deselect'**
  String get deselect;

  /// No description provided for @selectCard.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectCard;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to Play'**
  String get howToPlay;

  /// No description provided for @howToPlayTooltip.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToPlayTooltip;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it!'**
  String get gotIt;

  /// No description provided for @botDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Bot difficulty'**
  String get botDifficulty;

  /// No description provided for @emptyPile.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get emptyPile;

  /// No description provided for @noCards.
  ///
  /// In en, this message translates to:
  /// **'No cards'**
  String get noCards;

  /// No description provided for @drawPileHit.
  ///
  /// In en, this message translates to:
  /// **'Draw pile · Hit'**
  String get drawPileHit;

  /// No description provided for @drawPile.
  ///
  /// In en, this message translates to:
  /// **'Draw pile'**
  String get drawPile;

  /// No description provided for @yourHand.
  ///
  /// In en, this message translates to:
  /// **'Your hand'**
  String get yourHand;

  /// No description provided for @swipeCard.
  ///
  /// In en, this message translates to:
  /// **'Swipe a card up to play'**
  String get swipeCard;

  /// No description provided for @waitingPlayers.
  ///
  /// In en, this message translates to:
  /// **'Waiting for other players…'**
  String get waitingPlayers;

  /// No description provided for @cardsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} cards'**
  String cardsCount(int count);

  /// No description provided for @cardsSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} card(s) selected'**
  String cardsSelected(int count);

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get you;

  /// No description provided for @galleryBots.
  ///
  /// In en, this message translates to:
  /// **'Bots'**
  String get galleryBots;

  /// No description provided for @galleryAddBot.
  ///
  /// In en, this message translates to:
  /// **'Add bot'**
  String get galleryAddBot;

  /// No description provided for @galleryRemoveBot.
  ///
  /// In en, this message translates to:
  /// **'Remove bot'**
  String get galleryRemoveBot;

  /// No description provided for @galleryHumanPlayers.
  ///
  /// In en, this message translates to:
  /// **'Human players'**
  String get galleryHumanPlayers;

  /// No description provided for @galleryOtherNames.
  ///
  /// In en, this message translates to:
  /// **'Also known as'**
  String get galleryOtherNames;

  /// No description provided for @lobbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Game lobby'**
  String get lobbyTitle;

  /// No description provided for @lobbyPlayers.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get lobbyPlayers;

  /// No description provided for @lobbyInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite players'**
  String get lobbyInvite;

  /// No description provided for @lobbyServerOffline.
  ///
  /// In en, this message translates to:
  /// **'Server offline'**
  String get lobbyServerOffline;

  /// No description provided for @lobbyConnectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Connection details'**
  String get lobbyConnectionDetails;

  /// No description provided for @lobbyConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get lobbyConnected;

  /// No description provided for @lobbyReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get lobbyReconnecting;

  /// No description provided for @lobbyDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get lobbyDisconnected;

  /// No description provided for @lobbyReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to play'**
  String get lobbyReady;

  /// No description provided for @lobbyCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get lobbyCopied;

  /// No description provided for @lobbyShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get lobbyShowPassword;

  /// No description provided for @lobbyHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get lobbyHidePassword;

  /// No description provided for @lobbySameAddress.
  ///
  /// In en, this message translates to:
  /// **'To reconnect, open the same address you used before.'**
  String get lobbySameAddress;

  /// No description provided for @lobbyNeedsPlayers.
  ///
  /// In en, this message translates to:
  /// **'At least {count} players are required.'**
  String lobbyNeedsPlayers(int count);

  /// No description provided for @lobbyTooManyPlayers.
  ///
  /// In en, this message translates to:
  /// **'Maximum {count} players. Remove extra players.'**
  String lobbyTooManyPlayers(int count);

  /// No description provided for @lobbyAddressUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No website address available. Restart the server.'**
  String get lobbyAddressUnavailable;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'az',
    'be',
    'bg',
    'bs',
    'ca',
    'cs',
    'cy',
    'da',
    'de',
    'el',
    'en',
    'es',
    'et',
    'eu',
    'fi',
    'fr',
    'ga',
    'gl',
    'gsw',
    'hi',
    'hr',
    'hu',
    'hy',
    'id',
    'is',
    'it',
    'ja',
    'ka',
    'kk',
    'ko',
    'lt',
    'lv',
    'mk',
    'nb',
    'nl',
    'pl',
    'pt',
    'ro',
    'ru',
    'sk',
    'sl',
    'sq',
    'sr',
    'sv',
    'tr',
    'uk',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'az':
      return AppLocalizationsAz();
    case 'be':
      return AppLocalizationsBe();
    case 'bg':
      return AppLocalizationsBg();
    case 'bs':
      return AppLocalizationsBs();
    case 'ca':
      return AppLocalizationsCa();
    case 'cs':
      return AppLocalizationsCs();
    case 'cy':
      return AppLocalizationsCy();
    case 'da':
      return AppLocalizationsDa();
    case 'de':
      return AppLocalizationsDe();
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'et':
      return AppLocalizationsEt();
    case 'eu':
      return AppLocalizationsEu();
    case 'fi':
      return AppLocalizationsFi();
    case 'fr':
      return AppLocalizationsFr();
    case 'ga':
      return AppLocalizationsGa();
    case 'gl':
      return AppLocalizationsGl();
    case 'gsw':
      return AppLocalizationsGsw();
    case 'hi':
      return AppLocalizationsHi();
    case 'hr':
      return AppLocalizationsHr();
    case 'hu':
      return AppLocalizationsHu();
    case 'hy':
      return AppLocalizationsHy();
    case 'id':
      return AppLocalizationsId();
    case 'is':
      return AppLocalizationsIs();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ka':
      return AppLocalizationsKa();
    case 'kk':
      return AppLocalizationsKk();
    case 'ko':
      return AppLocalizationsKo();
    case 'lt':
      return AppLocalizationsLt();
    case 'lv':
      return AppLocalizationsLv();
    case 'mk':
      return AppLocalizationsMk();
    case 'nb':
      return AppLocalizationsNb();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
    case 'sl':
      return AppLocalizationsSl();
    case 'sq':
      return AppLocalizationsSq();
    case 'sr':
      return AppLocalizationsSr();
    case 'sv':
      return AppLocalizationsSv();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
