import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/features/play_game/games/uno/uno_definition.dart';
import 'package:localplay/features/play_game/games/uno/uno_table_game.dart';

const human = TablePlayer('human', 'Human');
const bot = TablePlayer('bot', 'Bot', bot: true);

List<String> actions(GameViewState view) =>
    view.actions.map((action) => action.id).toList();

void main() {
  test(
    'difficulty is shared, defaults to medium, and log keeps six events',
    () {
      final game = UnoTableGame([
        human,
        bot,
        const TablePlayer('guest', 'Guest'),
      ], Random(7));
      expect(game.view('human').gameData['botDifficulty'], 'medium');
      expect(
        actions(game.view('guest')),
        containsAll([
          'difficulty_easy',
          'difficulty_medium',
          'difficulty_hard',
        ]),
      );
      for (final difficulty in [
        'easy',
        'hard',
        'easy',
        'hard',
        'easy',
        'hard',
        'medium',
      ]) {
        game.apply('guest', TableAction('difficulty_$difficulty'));
      }
      final view = game.view('human');
      expect(view.gameData['botDifficulty'], 'medium');
      final log = view.gameData['eventLog'] as List<String>;
      expect(log, hasLength(6));
      expect(log.last, 'Bot difficulty set to Medium');
      expect(game.view('guest').gameData['eventLog'], log);
      expect(
        () => game.apply('human', const TableAction('difficulty_invalid')),
        throwsA(isA<RuleError>()),
      );
      expect(
        () =>
            game.apply('human', const TableAction('difficulty_easy', ['R1_0'])),
        throwsA(isA<RuleError>()),
      );
      expect(
        () => game.apply('bot', const TableAction('difficulty_easy')),
        throwsA(isA<RuleError>()),
      );
      expect(
        () => game.apply('human', const TableAction('bot_step')),
        throwsA(isA<RuleError>()),
      );
    },
  );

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
    for (final difficulty in ['easy', 'medium', 'hard']) {
      for (var seed = 0; seed < 10; seed++) {
        final game = UnoTableGame([bot, human], Random(seed));
        game.apply('human', TableAction('difficulty_$difficulty'));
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
