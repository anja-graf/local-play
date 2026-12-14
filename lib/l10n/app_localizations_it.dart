// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get settings => 'Impostazioni';

  @override
  String get language => 'Lingua';

  @override
  String get systemDefault => 'Predefinita di sistema';

  @override
  String get appearance => 'Aspetto';

  @override
  String get light => 'Chiaro';

  @override
  String get dark => 'Scuro';

  @override
  String get system => 'Sistema';

  @override
  String get soundVibration => 'Suono e vibrazione';

  @override
  String get sound => 'Suono';

  @override
  String get vibration => 'Vibrazione';

  @override
  String get profile => 'Profilo';

  @override
  String get playerName => 'Nome giocatore';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Preferenze di gioco';

  @override
  String get cardBack => 'Dorso delle carte';

  @override
  String get classic => 'Classico';

  @override
  String get blue => 'Blu';

  @override
  String get red => 'Rosso';

  @override
  String get green => 'Verde';

  @override
  String get accessibility => 'Accessibilità';

  @override
  String get textSize => 'Dimensione del testo';

  @override
  String get highContrast => 'Contrasto elevato';

  @override
  String get privacy => 'Privacy';

  @override
  String get camera => 'Fotocamera';

  @override
  String get cameraAccess =>
      'L’accesso alla fotocamera viene richiesto durante la scansione dei codici QR.';

  @override
  String get cameraInfo => 'Informazioni sulla fotocamera';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Informazioni';

  @override
  String get version => 'Versione 1.0.0';

  @override
  String get licenses => 'Licenze';

  @override
  String get aboutApp => 'Informazioni sull’app';

  @override
  String get appDescription =>
      'Siamo tre studentesse di informatica che volevano creare qualcosa di divertente capace di unire le persone. Local Play è stato sviluppato nell’ambito di un progetto universitario presso l’Università di Örebro, in Svezia.\n\nSperiamo che vi divertiate a giocare tanto quanto noi ci siamo divertite a creare l’app! Se avete commenti, suggerimenti o idee, non esitate a contattarci.\n\nBuon divertimento!';

  @override
  String get enterName => 'Inserisci il tuo nome';

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get hostGame => 'Ospita partita';

  @override
  String get selectGame => 'Scegli un gioco';

  @override
  String get playOffline => 'Giocate insieme senza internet.';

  @override
  String get serverRunning => 'Server attivo';

  @override
  String get roomOpen => 'La tua stanza resta aperta';

  @override
  String get stopServer => 'Arresta server';

  @override
  String get stopServerDisconnectInfo =>
      'Arrestando il server, tutti i giocatori connessi verranno disconnessi.';

  @override
  String get includingBots => '(bot inclusi)';

  @override
  String get keepServerQuestion => 'Mantenere attivo il server?';

  @override
  String get keepServerInfo =>
      'I giocatori connessi possono partecipare alla prossima partita senza riconnettersi.';

  @override
  String get keepServer => 'Mantieni server';

  @override
  String get joinLocalPlay => 'Unisciti a LocalPlay';

  @override
  String get pleaseWait => 'Attendi...';

  @override
  String get startServer => 'Avvia server';

  @override
  String get scanWifi => '1. Scansiona per connetterti al Wi-Fi';

  @override
  String get openBrowser => '2. Apri il gioco nel browser';

  @override
  String get websiteQr => 'Codice QR del sito';

  @override
  String get mdnsError => 'Impossibile avviare mDNS. Usa l’indirizzo IP.';

  @override
  String get noInternet =>
      'L’avviso di assenza di connessione a internet è normale.';

  @override
  String get youHost => 'Sei l’host';

  @override
  String get removePlayer => 'Rimuovi giocatore';

  @override
  String get startGame => 'Avvia partita';

  @override
  String get endGame => 'Terminare la partita?';

  @override
  String get endGameInfo => 'Il turno di gioco corrente termina per tutti.';

  @override
  String get endRound => 'Termina manche';

  @override
  String get backSelection => 'Torna alla selezione dei giochi';

  @override
  String get freePlayDescription => 'Nessuna regola obbligatoria';

  @override
  String get freePlayLobby =>
      'Il gioco libero non ha avversari automatici. Puoi sperimentare da solo.';

  @override
  String get presidentDescription =>
      'Carte classiche · liberati delle tue carte';

  @override
  String get blackjackDescription => 'Chiedi carta o stai contro il banco';

  @override
  String get blackjackLobby => 'Il banco è automatico. Puoi giocare da solo.';

  @override
  String get werewolfDescription => 'Ruoli segreti e deduzione sociale';

  @override
  String get unoDescription => 'Abbina colori e numeri.';

  @override
  String get unoLobby => 'I bot completano il tavolo fino a due giocatori.';

  @override
  String get ludoDescription => 'Lancia i dadi e corri al traguardo.';

  @override
  String get ludoLobby => 'I bot completano il tabellone fino a due giocatori.';

  @override
  String get kittensDescription =>
      'Evita il gattino esplosivo e resta l’ultimo giocatore in vita.';

  @override
  String get kittensLobby =>
      'I bot verranno aggiunti automaticamente se necessario.';

  @override
  String errorMessage(String message) {
    return 'Errore: $message';
  }

  @override
  String networkName(String name) {
    return 'Rete: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Password: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Indirizzo IP alternativo: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Giocatori ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count giocatori';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max giocatori';
  }

  @override
  String botsAdded(int count) {
    return 'All’avvio verranno aggiunti $count bot.';
  }

  @override
  String startingCards(int count) {
    return 'Carte iniziali per giocatore: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'I bot completano il tavolo fino a $count giocatori.';
  }

  @override
  String werewolfLobby(int count) {
    return 'I bot completano il villaggio fino a $count giocatori.';
  }

  @override
  String get chooseColour => 'Scegli un colore';

  @override
  String get close => 'Chiudi';

  @override
  String get deselect => 'Deseleziona';

  @override
  String get selectCard => 'Seleziona';

  @override
  String get howToPlay => 'Come si gioca';

  @override
  String get howToPlayTooltip => 'Come si gioca';

  @override
  String get gotIt => 'Capito!';

  @override
  String get botDifficulty => 'Difficoltà dei bot';

  @override
  String get emptyPile => 'Vuoto';

  @override
  String get noCards => 'Nessuna carta';

  @override
  String get drawPileHit => 'Mazzo di pesca · Pesca';

  @override
  String get drawPile => 'Mazzo di pesca';

  @override
  String get yourHand => 'La tua mano';

  @override
  String get swipeCard => 'Scorri una carta verso l’alto per giocarla';

  @override
  String get waitingPlayers => 'In attesa degli altri giocatori…';

  @override
  String cardsCount(int count) {
    return '$count carte';
  }

  @override
  String cardsSelected(int count) {
    return '$count carte selezionate';
  }

  @override
  String get you => 'tu';

  @override
  String get galleryBots => 'Bot';

  @override
  String get galleryAddBot => 'Aggiungi bot';

  @override
  String get galleryRemoveBot => 'Rimuovi bot';

  @override
  String get galleryHumanPlayers => 'Giocatori umani';

  @override
  String get galleryOtherNames => 'Noto anche come';

  @override
  String get lobbyTitle => 'Sala di gioco';

  @override
  String get lobbyPlayers => 'Giocatori';

  @override
  String get lobbyInvite => 'Invita giocatori';

  @override
  String get lobbyServerOffline => 'Server offline';

  @override
  String get lobbyConnectionDetails => 'Dettagli della connessione';

  @override
  String get lobbyConnected => 'Connesso';

  @override
  String get lobbyReconnecting => 'Riconnessione…';

  @override
  String get lobbyDisconnected => 'Disconnesso';

  @override
  String get lobbyReady => 'Pronti a giocare';

  @override
  String get lobbyCopied => 'Copiato';

  @override
  String get lobbyShowPassword => 'Mostra password';

  @override
  String get lobbyHidePassword => 'Nascondi password';

  @override
  String get lobbySameAddress =>
      'Per riconnetterti, apri lo stesso indirizzo di prima.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Sono necessari almeno $count giocatori.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Massimo $count giocatori. Rimuovi i giocatori in eccesso.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Indirizzo web non disponibile. Riavvia il server.';
}
