import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/cards/exploding_kittens_cards.dart';
import 'package:localplay/core/game/game_message_handler.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/core/networking/communication/web_client_assets.dart';
import 'package:localplay/features/play_game/games/exploding_kittens/exploding_kittens.dart';
import 'package:localplay/features/play_game/games/exploding_kittens/exploding_kittens_definition.dart';

void main() {
  test('each player starts with eight cards including one Defuse', () {
    final game = ExplodingKittensGame(['A', 'B', 'C'], random: Random(4));
    for (var i = 0; i < 3; i++) {
      expect(game.handOf(i), hasLength(8));
      expect(game.handOf(i).map(game.cardType), contains('defuse'));
      expect(
        game.handOf(i).map(game.cardType),
        isNot(contains('exploding_kitten')),
      );
    }
    expect(
      game.deck.map(game.cardType).where((c) => c == 'exploding_kitten'),
      hasLength(2),
    );
  });
  test('Defuse saves a player and reinsertion ends the turn', () {
    final game = ExplodingKittensGame(['A', 'B'], random: Random(4));
    final kitten = game.deck.firstWhere(
      (c) => game.cardType(c) == 'exploding_kitten',
    );
    game.deck.remove(kitten);
    game.deck.add(kitten);
    game.apply(0, const TableAction('draw'));
    expect(game.stage, EkStage.reinsert);
    expect(game.isAlive(0), isTrue);
    game.apply(0, const TableAction('pos_top'));
    expect(game.deck.last, kitten);
    expect(game.currentPlayer, 1);
  });
  test('private hands are not sent to other players and bots cannot be driven via API', () async {
    final session = GameSession(
      const ExplodingKittensDefinition(),
      random: Random(5),
    );
    addTearDown(session.close);
    final token = session.join('Guest');
    final guest = session.authenticate(token);
    session.start();
    final hostView = session.viewState(GameSession.hostId);
    final guestView = session.viewState(guest);
    expect(hostView.hand.toSet().intersection(guestView.hand.toSet()), isEmpty);
    expect(guestView.toJson().toString(), isNot(contains(hostView.hand.first)));
    expect(
      () => session.apply(
        GameSession.hostId,
        const TableAction('bot_step'),
        version: hostView.version,
      ),
      throwsA(isA<RuleError>()),
    );
  });
  testWidgets('bot progresses on the host without a game widget', (
    tester,
  ) async {
    final session = GameSession(
      const ExplodingKittensDefinition(),
      random: Random(5),
    );
    session.start();
    const host = GameSession.hostId;
    var state = session.viewState(host);
    session.apply(host, const TableAction('draw'), version: state.version);
    state = session.viewState(host);
    if (state.actions.any((a) => a.id == 'pos_bottom')) {
      session.apply(
        host,
        const TableAction('pos_bottom'),
        version: state.version,
      );
      state = session.viewState(host);
    }
    expect(state.gameData['botThinking'], isTrue);
    final before = state.version;
    await tester.pump(const Duration(milliseconds: 1500));
    expect(session.viewState(host).version, greaterThan(before));
    session.reset();
    final resetVersion = session.viewState(host).version;
    await tester.pump(const Duration(seconds: 3));
    expect(session.viewState(host).version, resetVersion);
    await session.close();
  });
  test('PNG assets use explicit allowlisted paths and MIME type', () {
    expect(
      explodingKittensCardType('rainbow_ralphing_cat_42'),
      'rainbow_ralphing_cat',
    );
    for (final entry in explodingKittensCardFiles.entries) {
      final url = '/cards/exploding_kittens/${entry.value}';
      expect(
        GameMessageHandler.cardAssets[url],
        explodingKittensAssetPath('${entry.key}_42'),
      );
      expect(staticAssetContentType(url).mimeType, 'image/png');
    }
  });
}
