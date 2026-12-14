// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get settings => 'Definições';

  @override
  String get language => 'Idioma';

  @override
  String get systemDefault => 'Predefinição do sistema';

  @override
  String get appearance => 'Aparência';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Escuro';

  @override
  String get system => 'Sistema';

  @override
  String get soundVibration => 'Som e vibração';

  @override
  String get sound => 'Som';

  @override
  String get vibration => 'Vibração';

  @override
  String get profile => 'Perfil';

  @override
  String get playerName => 'Nome do jogador';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Preferências de jogo';

  @override
  String get cardBack => 'Verso das cartas';

  @override
  String get classic => 'Clássico';

  @override
  String get blue => 'Azul';

  @override
  String get red => 'Vermelho';

  @override
  String get green => 'Verde';

  @override
  String get accessibility => 'Acessibilidade';

  @override
  String get textSize => 'Tamanho do texto';

  @override
  String get highContrast => 'Alto contraste';

  @override
  String get privacy => 'Privacidade';

  @override
  String get camera => 'Câmara';

  @override
  String get cameraAccess => 'O acesso à câmara é pedido ao ler códigos QR.';

  @override
  String get cameraInfo => 'Informações da câmara';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Sobre';

  @override
  String get version => 'Versão 1.0.0';

  @override
  String get licenses => 'Licenças';

  @override
  String get aboutApp => 'Sobre a aplicação';

  @override
  String get appDescription =>
      'Somos três estudantes de informática que queriam criar algo divertido que aproximasse as pessoas. Local Play foi desenvolvido no âmbito de um projeto universitário na Universidade de Örebro, na Suécia.\n\nEsperamos que se divirtam a jogar tanto como nós nos divertimos a criar a aplicação! Se tiverem comentários, sugestões ou ideias, não hesitem em contactar-nos.\n\nDivirtam-se a jogar!';

  @override
  String get enterName => 'Introduza o seu nome';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get hostGame => 'Criar partida';

  @override
  String get selectGame => 'Escolher um jogo';

  @override
  String get playOffline => 'Joguem juntos sem internet.';

  @override
  String get serverRunning => 'Servidor em execução';

  @override
  String get roomOpen => 'A sua sala permanece aberta';

  @override
  String get stopServer => 'Parar servidor';

  @override
  String get stopServerDisconnectInfo =>
      'Parar o servidor irá desligar todos os jogadores ligados.';

  @override
  String get includingBots => '(incluindo bots)';

  @override
  String get keepServerQuestion => 'Manter o servidor em execução?';

  @override
  String get keepServerInfo =>
      'Os jogadores ligados podem entrar na próxima partida sem voltar a ligar-se.';

  @override
  String get keepServer => 'Manter servidor';

  @override
  String get joinLocalPlay => 'Entrar no LocalPlay';

  @override
  String get pleaseWait => 'Aguarde...';

  @override
  String get startServer => 'Iniciar servidor';

  @override
  String get scanWifi => '1. Leia o código para ligar ao Wi-Fi';

  @override
  String get openBrowser => '2. Abra o jogo no navegador';

  @override
  String get websiteQr => 'Código QR do site';

  @override
  String get mdnsError => 'Não foi possível iniciar o mDNS. Use o endereço IP.';

  @override
  String get noInternet => 'O aviso de falta de ligação à internet é normal.';

  @override
  String get youHost => 'É o anfitrião';

  @override
  String get removePlayer => 'Remover jogador';

  @override
  String get startGame => 'Iniciar partida';

  @override
  String get endGame => 'Terminar partida?';

  @override
  String get endGameInfo => 'Isto termina a ronda atual para todos.';

  @override
  String get endRound => 'Terminar ronda';

  @override
  String get backSelection => 'Voltar à seleção de jogos';

  @override
  String get freePlayDescription => 'Sem regras de jogo obrigatórias';

  @override
  String get freePlayLobby =>
      'O jogo livre não tem adversários automáticos. Pode experimentar sozinho.';

  @override
  String get presidentDescription =>
      'Cartas clássicas · livre-se das suas cartas';

  @override
  String get blackjackDescription => 'Pedir carta ou parar contra a banca';

  @override
  String get blackjackLobby => 'A banca é automática. Pode jogar sozinho.';

  @override
  String get werewolfDescription => 'Papéis secretos e dedução social';

  @override
  String get unoDescription => 'Combine cores e números.';

  @override
  String get unoLobby => 'Os bots completam a mesa até dois jogadores.';

  @override
  String get ludoDescription => 'Lance os dados e corra até à meta.';

  @override
  String get ludoLobby => 'Os bots completam o tabuleiro até dois jogadores.';

  @override
  String get kittensDescription =>
      'Evite o gatinho explosivo e seja o último sobrevivente.';

  @override
  String get kittensLobby =>
      'Os bots serão adicionados automaticamente se necessário.';

  @override
  String errorMessage(String message) {
    return 'Erro: $message';
  }

  @override
  String networkName(String name) {
    return 'Rede: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Palavra-passe: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Endereço IP alternativo: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Jogadores ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count jogadores';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max jogadores';
  }

  @override
  String botsAdded(int count) {
    return 'Serão adicionados $count bots ao iniciar.';
  }

  @override
  String startingCards(int count) {
    return 'Cartas iniciais por jogador: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Os bots completam a mesa até $count jogadores.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Os bots completam a aldeia até $count jogadores.';
  }

  @override
  String get chooseColour => 'Escolher uma cor';

  @override
  String get close => 'Fechar';

  @override
  String get deselect => 'Desmarcar';

  @override
  String get selectCard => 'Selecionar';

  @override
  String get howToPlay => 'Como jogar';

  @override
  String get howToPlayTooltip => 'Como jogar';

  @override
  String get gotIt => 'Entendido!';

  @override
  String get botDifficulty => 'Dificuldade dos bots';

  @override
  String get emptyPile => 'Vazio';

  @override
  String get noCards => 'Sem cartas';

  @override
  String get drawPileHit => 'Monte de compra · Pedir carta';

  @override
  String get drawPile => 'Monte de compra';

  @override
  String get yourHand => 'A sua mão';

  @override
  String get swipeCard => 'Deslize uma carta para cima para a jogar';

  @override
  String get waitingPlayers => 'À espera de outros jogadores…';

  @override
  String cardsCount(int count) {
    return '$count cartas';
  }

  @override
  String cardsSelected(int count) {
    return '$count cartas selecionadas';
  }

  @override
  String get you => 'você';

  @override
  String get galleryBots => 'Bots';

  @override
  String get galleryAddBot => 'Adicionar bot';

  @override
  String get galleryRemoveBot => 'Remover bot';

  @override
  String get galleryHumanPlayers => 'Jogadores humanos';

  @override
  String get galleryOtherNames => 'Também conhecido como';

  @override
  String get lobbyTitle => 'Sala de jogo';

  @override
  String get lobbyPlayers => 'Jogadores';

  @override
  String get lobbyInvite => 'Convidar jogadores';

  @override
  String get lobbyServerOffline => 'Servidor offline';

  @override
  String get lobbyConnectionDetails => 'Detalhes da ligação';

  @override
  String get lobbyConnected => 'Ligado';

  @override
  String get lobbyReconnecting => 'A restabelecer ligação…';

  @override
  String get lobbyDisconnected => 'Desligado';

  @override
  String get lobbyReady => 'Pronto para jogar';

  @override
  String get lobbyCopied => 'Copiado';

  @override
  String get lobbyShowPassword => 'Mostrar palavra-passe';

  @override
  String get lobbyHidePassword => 'Ocultar palavra-passe';

  @override
  String get lobbySameAddress =>
      'Para voltar a ligar, abre o mesmo endereço de antes.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'São necessários pelo menos $count jogadores.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Máximo de $count jogadores. Remove os jogadores a mais.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Endereço web indisponível. Reinicia o servidor.';
}
