import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_message_handler.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_definition.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_options.dart';

void main() {
  test(
    'deck starts at seven, retains aces and includes exactly two jokers',
    () {
      const options = FreePlayOptions(
        lowestRank: 7,
        jokers: 2,
        cardSet: 'minimal',
        cardBack: 'red',
      );
      final cards = options.cards();
      expect(cards.length, 34);
      expect(cards.toSet().length, 34);
      expect(
        cards,
        containsAll(['heart_ace', 'spade_seven', 'joker_red', 'joker_black']),
      );
      expect(cards, isNot(contains('heart_six')));
      expect(options.deckSize, cards.length);
      expect(options.asset('back'), 'assets/cards/free_play/back_red.svg');
      expect(
        GameMessageHandler.cardAssets['/cards/free_play/heart_seven.svg'],
        options.asset('heart_seven'),
      );
      final definition = FreePlayDefinition(options: options);
      expect(definition.initialHandLimit(6), 5);
    },
  );
  test('draw to public table and take any slot into a private hand', () async {
    final session = GameSession(const FreePlayDefinition(), random: Random(12));
    addTearDown(session.close);
    final guest = session.authenticate(session.join('Guest'));
    session.start(initialHandSize: 0);
    const host = GameSession.hostId;
    void act(String id, TableAction action) =>
        session.apply(id, action, version: session.viewState(id).version);
    act(host, const TableAction('drawTable'));
    act(guest, const TableAction('drawTable'));
    final table = session.viewState(host).table;
    expect(table.length, 2);
    expect(session.viewState(host).hand, isEmpty);
    expect(session.viewState(guest).hand, isEmpty);
    expect(session.viewState(host).gameData['drawCount'], 50);
    act(guest, const TableAction('take:0'));
    expect(session.viewState(guest).hand, [table.first]);
    expect(session.viewState(host).table, [table.last]);
    expect(session.viewState(host).hand, isEmpty);
    expect(
      () => act(host, const TableAction('take:5')),
      throwsA(isA<RuleError>()),
    );
  });
  test(
    'hidden table slot and take event do not reveal the private card',
    () async {
      final session = GameSession(
        const FreePlayDefinition(options: FreePlayOptions(jokers: 2)),
        random: Random(1),
      );
      addTearDown(session.close);
      final guest = session.authenticate(session.join('Guest'));
      session.start(initialHandSize: 1);
      const host = GameSession.hostId;
      final hidden = session.viewState(host).hand.single;
      session.apply(
        host,
        TableAction('playHidden', [hidden]),
        version: session.viewState(host).version,
      );
      final remote = session.viewState(guest);
      expect(remote.table, ['back']);
      expect(remote.gameData['tableSlots'], [0]);
      expect(remote.gameData.toString(), isNot(contains(hidden)));
      session.apply(
        guest,
        const TableAction('take:0'),
        version: remote.version,
      );
      expect(session.viewState(guest).hand, contains(hidden));
      final public = session.viewState(host).gameData['activity'] as List;
      expect(public.last.toString(), isNot(contains(hidden)));
    },
  );
}
