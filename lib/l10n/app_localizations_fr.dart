// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get settings => 'Paramètres';

  @override
  String get language => 'Langue';

  @override
  String get systemDefault => 'Langue du système';

  @override
  String get appearance => 'Apparence';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get system => 'Système';

  @override
  String get soundVibration => 'Son et vibrations';

  @override
  String get sound => 'Son';

  @override
  String get vibration => 'Vibrations';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Nom du joueur';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Préférences de jeu';

  @override
  String get cardBack => 'Dos des cartes';

  @override
  String get classic => 'Classique';

  @override
  String get blue => 'Bleu';

  @override
  String get red => 'Rouge';

  @override
  String get green => 'Vert';

  @override
  String get accessibility => 'Accessibilité';

  @override
  String get textSize => 'Taille du texte';

  @override
  String get highContrast => 'Contraste élevé';

  @override
  String get privacy => 'Confidentialité';

  @override
  String get camera => 'Caméra';

  @override
  String get cameraAccess =>
      'L’accès à la caméra est demandé lors du scan des codes QR.';

  @override
  String get cameraInfo => 'À propos de la caméra';

  @override
  String get ok => 'OK';

  @override
  String get about => 'À propos';

  @override
  String get version => 'Version 1.0.0';

  @override
  String get licenses => 'Licences';

  @override
  String get aboutApp => 'À propos de l’application';

  @override
  String get appDescription =>
      'Nous sommes trois étudiantes en informatique qui souhaitaient créer quelque chose d’amusant pour rassembler les gens. Local Play a été développé dans le cadre d’un projet universitaire à l’université d’Örebro, en Suède.\n\nNous espérons que vous prendrez autant de plaisir à jouer que nous en avons pris à créer cette application ! Si vous avez des retours, des suggestions ou des idées, n’hésitez pas à nous contacter.\n\nAmusez-vous bien !';

  @override
  String get enterName => 'Saisissez votre nom';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get hostGame => 'Héberger une partie';

  @override
  String get selectGame => 'Choisir un jeu';

  @override
  String get playOffline => 'Jouez ensemble sans Internet.';

  @override
  String get serverRunning => 'Serveur actif';

  @override
  String get roomOpen => 'Votre salle reste ouverte';

  @override
  String get stopServer => 'Arrêter le serveur';

  @override
  String get stopServerDisconnectInfo =>
      'Arrêter le serveur déconnectera tous les joueurs connectés.';

  @override
  String get includingBots => '(bots inclus)';

  @override
  String get keepServerQuestion => 'Laisser le serveur actif ?';

  @override
  String get keepServerInfo =>
      'Les joueurs connectés peuvent rejoindre votre prochaine partie sans se reconnecter.';

  @override
  String get keepServer => 'Garder le serveur actif';

  @override
  String get joinLocalPlay => 'Rejoindre LocalPlay';

  @override
  String get pleaseWait => 'Veuillez patienter…';

  @override
  String get startServer => 'Démarrer le serveur';

  @override
  String get scanWifi => '1. Scannez pour rejoindre le Wi-Fi';

  @override
  String get openBrowser => '2. Ouvrez le jeu dans votre navigateur';

  @override
  String get websiteQr => 'Code QR du site';

  @override
  String get mdnsError =>
      'Impossible de démarrer mDNS ; utilisez l’adresse IP.';

  @override
  String get noInternet =>
      'L’avertissement « Pas de connexion Internet » est normal.';

  @override
  String get youHost => 'Vous hébergez la partie';

  @override
  String get removePlayer => 'Retirer le joueur';

  @override
  String get startGame => 'Lancer la partie';

  @override
  String get endGame => 'Terminer la partie ?';

  @override
  String get endGameInfo =>
      'Cela met fin à la manche en cours pour tout le monde.';

  @override
  String get endRound => 'Terminer la manche';

  @override
  String get backSelection => 'Retour au choix du jeu';

  @override
  String get freePlayDescription => 'Aucune règle de jeu imposée';

  @override
  String get freePlayLobby =>
      'Le jeu libre n’a pas d’adversaire automatique. Vous pouvez jouer seul.';

  @override
  String get presidentDescription =>
      'Cartes classiques · débarrassez-vous de vos cartes';

  @override
  String get blackjackDescription =>
      'Tirez une carte ou restez contre le croupier';

  @override
  String get blackjackLobby =>
      'Le croupier est automatique. Vous pouvez jouer seul.';

  @override
  String get werewolfDescription => 'Rôles secrets et déduction sociale';

  @override
  String get unoDescription => 'Associez les couleurs et les chiffres.';

  @override
  String get unoLobby => 'Des bots complètent la table jusqu’à deux joueurs.';

  @override
  String get ludoDescription =>
      'Lancez les dés et atteignez l’arrivée en premier.';

  @override
  String get ludoLobby =>
      'Des bots complètent le plateau jusqu’à deux joueurs.';

  @override
  String get kittensDescription =>
      'Évitez le chat explosif et soyez le dernier joueur en vie.';

  @override
  String get kittensLobby =>
      'Des bots seront ajoutés automatiquement si nécessaire.';

  @override
  String errorMessage(String message) {
    return 'Erreur : $message';
  }

  @override
  String networkName(String name) {
    return 'Réseau : $name';
  }

  @override
  String networkPassword(String password) {
    return 'Mot de passe : $password';
  }

  @override
  String ipFallback(String url) {
    return 'Adresse IP de secours : $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Joueurs ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return 'Nombre de joueurs : $count';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max joueurs';
  }

  @override
  String botsAdded(int count) {
    return 'Nombre de bots ajoutés au lancement : $count.';
  }

  @override
  String startingCards(int count) {
    return 'Cartes de départ par joueur : $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Des bots complètent la table jusqu’à $count joueurs.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Des bots complètent le village jusqu’à $count joueurs.';
  }

  @override
  String get chooseColour => 'Choisir une couleur';

  @override
  String get close => 'Fermer';

  @override
  String get deselect => 'Désélectionner';

  @override
  String get selectCard => 'Sélectionner';

  @override
  String get howToPlay => 'Règles du jeu';

  @override
  String get howToPlayTooltip => 'Règles du jeu';

  @override
  String get gotIt => 'Compris !';

  @override
  String get botDifficulty => 'Difficulté des bots';

  @override
  String get emptyPile => 'Vide';

  @override
  String get noCards => 'Aucune carte';

  @override
  String get drawPileHit => 'Pioche · Tirer';

  @override
  String get drawPile => 'Pioche';

  @override
  String get yourHand => 'Votre main';

  @override
  String get swipeCard => 'Faites glisser une carte vers le haut pour la jouer';

  @override
  String get waitingPlayers => 'En attente des autres joueurs…';

  @override
  String cardsCount(int count) {
    return 'Nombre de cartes : $count';
  }

  @override
  String cardsSelected(int count) {
    return 'Cartes sélectionnées : $count';
  }

  @override
  String get you => 'vous';

  @override
  String get galleryBots => 'Bots';

  @override
  String get galleryAddBot => 'Ajouter un bot';

  @override
  String get galleryRemoveBot => 'Retirer un bot';

  @override
  String get galleryHumanPlayers => 'Joueurs humains';

  @override
  String get galleryOtherNames => 'Aussi connu sous le nom de';

  @override
  String get lobbyTitle => 'Salon de jeu';

  @override
  String get lobbyPlayers => 'Joueurs';

  @override
  String get lobbyInvite => 'Inviter des joueurs';

  @override
  String get lobbyServerOffline => 'Serveur hors ligne';

  @override
  String get lobbyConnectionDetails => 'Détails de connexion';

  @override
  String get lobbyConnected => 'Connecté';

  @override
  String get lobbyReconnecting => 'Reconnexion…';

  @override
  String get lobbyDisconnected => 'Déconnecté';

  @override
  String get lobbyReady => 'Prêt à jouer';

  @override
  String get lobbyCopied => 'Copié';

  @override
  String get lobbyShowPassword => 'Afficher le mot de passe';

  @override
  String get lobbyHidePassword => 'Masquer le mot de passe';

  @override
  String get lobbySameAddress =>
      'Pour vous reconnecter, ouvrez la même adresse que précédemment.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Au moins $count joueurs sont nécessaires.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Maximum $count joueurs. Retirez les joueurs en trop.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Adresse web indisponible. Redémarrez le serveur.';
}
