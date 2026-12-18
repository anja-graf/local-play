import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/features/play_game/games/uno/uno_definition.dart';
import 'package:localplay/features/play_game/games/uno/uno.dart';
import 'package:localplay/features/play_game/games/uno/uno_table_game.dart';

const human = TablePlayer('human', 'Human');
const bot = TablePlayer('bot', 'Bot', bot: true);

List<String> actions(GameViewState view) =>
    view.actions.map((action) => action.id).toList();

void main() {
  test('difficulty is fixed by the lobby for the whole round', () async {
    final session = GameSession(
      const UnoDefinition(botDifficulty: RobotDifficulty.hard),
      random: Random(7),
    );
    try {
      session.start();
      final view = session.viewState(GameSession.hostId);
      expect(view.gameData['botDifficulty'], 'hard');
      expect(
        actions(view).where((id) => id.startsWith('difficulty_')),
        isEmpty,
      );
      expect(
        () => session.apply(
          GameSession.hostId,
          const TableAction('difficulty_easy'),
          version: view.version,
        ),
        throwsA(isA<RuleError>()),
      );
      session.reset();
      session.selectGame(
        const UnoDefinition(botDifficulty: RobotDifficulty.easy),
      );
      session.start();
      expect(
        session.viewState(GameSession.hostId).gameData['botDifficulty'],
        'easy',
      );
    } finally {
      await session.close();
    }
  });

  test('human-only UNO has no difficulty actions and no automatic step', () {
    final game = UnoTableGame([
      human,
      const TablePlayer('guest', 'Guest'),
    ], Random(7));
    expect(
      actions(game.view('human')).where((id) => id.startsWith('difficulty_')),
      isEmpty,
    );
    expect(game.view('human').gameData.containsKey('botDifficulty'), isFalse);
    expect(game.hasAutomaticStep, isFalse);
    final before = game.view('human').hand;
    game.automaticStep();
    expect(game.view('human').hand, before);
  });

  test('all three difficulties make a legal autonomous move', () {
    for (final difficulty in RobotDifficulty.values) {
      for (var seed = 0; seed < 10; seed++) {
        final game = UnoTableGame(
          [bot, human],
          Random(seed),
          botDifficulty: difficulty,
        );
        final before = game.view('bot');
        final originalTop = before.table.single;
        final face = originalTop.split('_').first;
        final legal = before.hand.where((id) {
          final card = id.split('_').first;
          return card.startsWith('W') ||
              card[0] == face[0] ||
              card.substring(1) == face.substring(1);
        }).toList();
        expect(game.hasAutomaticStep, isTrue);
        game.automaticStep();
        final after = game.view('bot');
        if (legal.isEmpty) {
          expect(after.hand.length, before.hand.length + 1);
          expect(after.table.single, originalTop);
        } else {
          expect(legal, contains(after.table.single));
          expect(after.hand.length, before.hand.length - 1);
        }
        expect((after.gameData['eventLog'] as List).last, contains('Bot'));
      }
    }
  });

  testWidgets(
    'host schedules bot steps, rejects client bot_step, and cancels on reset',
    (tester) async {
      final session = GameSession(const UnoDefinition(), random: Random(7));
      try {
        session.start();
        const host = GameSession.hostId;
        final initial = session.viewState(host);
        session.apply(
          host,
          const TableAction('draw'),
          version: initial.version,
        );
        final thinking = session.viewState(host);
        expect(thinking.gameData['botThinking'], isTrue);
        expect(thinking.status, contains('is thinking'));
        expect(actions(thinking), isNot(contains('bot_step')));
        expect(
          () => session.apply(
            host,
            const TableAction('bot_step'),
            version: thinking.version,
          ),
          throwsA(isA<RuleError>()),
        );
        await tester.pump(const Duration(milliseconds: 1499));
        expect(session.viewState(host).version, thinking.version);
        await tester.pump(const Duration(milliseconds: 1));
        final after = session.viewState(host);
        expect(after.version, greaterThan(thinking.version));
        expect(
          () => session.apply(
            host,
            const TableAction('difficulty_hard'),
            version: thinking.version,
          ),
          throwsA(isA<RuleError>()),
        );
        session.reset();
        session.start();
        final fresh = session.viewState(host);
        session.apply(host, const TableAction('draw'), version: fresh.version);
        expect(session.viewState(host).gameData['botThinking'], isTrue);
        session.reset();
        final resetVersion = session.viewState(host).version;
        await tester.pump(const Duration(seconds: 3));
        expect(session.viewState(host).version, resetVersion);
      } finally {
        await session.close();
      }
    },
  );
}
