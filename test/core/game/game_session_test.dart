import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_definition.dart';
import 'package:localplay/features/play_game/games/uno/uno_definition.dart';
import 'package:localplay/features/play_game/games/werewolf/werewolf_definition.dart';
import 'package:localplay/features/play_game/games/blackjack/blackjack_definition.dart';
import 'package:localplay/features/play_game/games/blackjack/blackjack.dart';

void main() {
  late GameSession session;
  const host = GameSession.hostId;
  GameViewState view([String id = host]) => session.viewState(id);
  void act(String id, TableAction action, {int? version}) =>
      session.apply(id, action, version: version ?? view(id).version);
  String join(String name) => session.authenticate(session.join(name));

  setUp(() {
    session = GameSession(
      const FreePlayDefinition(),
      random: Random(42),
      hostName: '  Alex  ',
    );
    addTearDown(session.close);
  });

  group('Lobby', () {
    test('Host exists and its configured name is trimmed', () {
      expect(session.humans.single.id, host);
      expect(session.humans.single.name, 'Alex');
      expect(view().phase, GamePhase.lobby);
    });
    test('Blank host name falls back to Host', () async {
      final other = GameSession(const FreePlayDefinition(), hostName: '  ');
      addTearDown(other.close);
      expect(other.humans.single.name, 'Host');
    });
    test('Join trims name and issues distinct tokens and player IDs', () {
      final a = session.join(' Alice ');
      final b = session.join('Bob');
      expect(a, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(a, isNot(b));
      expect(session.authenticate(a), isNot(session.authenticate(b)));
      expect(session.humans[1].name, 'Alice');
      expect(view().players.length, 3);
    });
    test('Rejects empty, long and duplicate names without changing state', () {
      join('Alice');
      final before = view().toJson();
      for (final name in [
        ' ',
        List.filled(25, 'x').join(),
        ' aLiCe ',
        'alex',
      ]) {
        expect(() => session.join(name), throwsA(isA<RuleError>()));
      }
      expect(view().toJson(), before);
    });
    test('Accepts a name of exactly 24 characters', () {
      final name = List.filled(24, 'a').join();
      join(name);
      expect(session.humans.last.name, name);
    });
    test('Enforces maximum including the host', () {
      for (var i = 1; i < session.definition.maxPlayers; i++) {
        join('P$i');
      }
      expect(session.humans.length, session.definition.maxPlayers);
      expect(() => join('Overflow'), throwsA(isA<RuleError>()));
    });
    test('Leaving invalidates only the departing token', () {
      final a = session.join('Alice');
      final b = session.join('Bob');
      session.leave(session.authenticate(a));
      expect(() => session.authenticate(a), throwsA(isA<RuleError>()));
      expect(session.authenticate(b), session.humans.last.id);
      expect(session.humans.length, 2);
    });
    test('Rejects unknown tokens, players and host leaving', () {
      expect(() => session.authenticate('invalid'), throwsA(isA<RuleError>()));
      expect(() => session.leave(host), throwsA(isA<RuleError>()));
      expect(() => view('unknown'), throwsA(isA<RuleError>()));
    });
    test('Players list cannot be modified externally', () {
      expect(() => session.humans.clear(), throwsUnsupportedError);
    });
  });

  group('Lifecycle', () {
    test('Free Play starts with zero or maximum starting cards', () {
      session.start(initialHandSize: 0);
      expect(view().hand, isEmpty);
      session.reset();
      session.start(initialHandSize: session.definition.maxInitialHandSize!);
      expect(view().hand.length, session.definition.maxInitialHandSize);
    });
    test('Rejects invalid initial hand sizes', () {
      for (final size in [-1, session.definition.maxInitialHandSize! + 1]) {
        expect(
          () => session.start(initialHandSize: size),
          throwsA(isA<RuleError>()),
        );
        expect(session.started, isFalse);
      }
    });
    test('UNO fills missing seats with bots', () {
      session.selectGame(const UnoDefinition());
      expect(session.botsNeeded, 1);
      expect(session.canStart, isTrue);
      session.start();
      expect(view().players.where((p) => p.bot).length, 1);
      expect(session.humans.length, 1);
    });
    test('Cannot join, leave, switch or start twice during a round', () {
      final alice = join('Alice');
      session.start();
      expect(session.canStart, isFalse);
      expect(() => join('Bob'), throwsA(isA<RuleError>()));
      expect(() => session.leave(alice), throwsA(isA<RuleError>()));
      expect(
        () => session.selectGame(const UnoDefinition()),
        throwsA(isA<RuleError>()),
      );
      expect(() => session.start(), throwsA(isA<RuleError>()));
    });
    test('Reset and game switch preserve players and tokens', () {
      final token = session.join('Alice');
      final id = session.authenticate(token);
      session.start();
      session.reset();
      session.selectGame(const UnoDefinition());
      expect(view(id).phase, GamePhase.lobby);
      expect(view(id).gameType, GameType.uno);
      expect(session.authenticate(token), id);
      expect(session.humans.length, 2);
      session.start();
      expect(view(id).hand.length, 7);
    });
    test('Switch to smaller game blocks start until excess players leave', () {
      const smallerGame = UnoDefinition();
      final limit = smallerGame.maxPlayers;
      expect(session.definition.maxPlayers, greaterThan(limit));
      // Host plus `limit` guests exceeds the selected game's capacity by one.
      for (var i = 1; i <= limit; i++) {
        join('P$i');
      }
      session.selectGame(smallerGame);
      expect(session.humans.length, limit + 1);
      expect(session.canStart, isFalse);
      expect(() => session.start(), throwsA(isA<RuleError>()));
      expect(() => join('New'), throwsA(isA<RuleError>()));
      session.leave(session.humans.last.id);
      expect(session.humans.length, limit);
      expect(session.canStart, isTrue);
    });
    test('Closed session rejects join and start', () async {
      final other = GameSession(const FreePlayDefinition());
      await other.close();
      expect(other.canStart, isFalse);
      expect(() => other.join('Alice'), throwsA(isA<RuleError>()));
      expect(() => other.start(), throwsA(isA<RuleError>()));
    });
  });

  group('Synchronization and privacy', () {
    test('Accepted changes emit notifications', () async {
      final pending = expectLater(
        session.changes.take(3),
        emitsInOrder([null, null, null]),
      );
      join('Alice');
      session.start();
      act(host, const TableAction('draw'));
      await pending;
    });
    test(
      'Strict versions reject replay, future and previous-round actions',
      () {
        session.start();
        final old = view().version;
        act(host, const TableAction('draw'), version: old);
        final before = view().toJson();
        expect(
          () => act(host, const TableAction('draw'), version: old),
          throwsA(isA<RuleError>()),
        );
        expect(
          () =>
              act(host, const TableAction('draw'), version: view().version + 1),
          throwsA(isA<RuleError>()),
        );
        expect(view().toJson(), before);
        session.reset();
        session.start();
        expect(
          () => act(host, const TableAction('draw'), version: old),
          throwsA(isA<RuleError>()),
        );
      },
    );
    test('Invalid actions do not change state or version', () {
      expect(
        () => act(host, const TableAction('draw')),
        throwsA(isA<RuleError>()),
      );
      session.start();
      final before = view().toJson();
      expect(
        () => act(host, const TableAction('unknown')),
        throwsA(isA<RuleError>()),
      );
      expect(view().toJson(), before);
    });
    test('Each player receives only their own hand and shared table', () {
      final a = join('Alice');
      session.start();
      final own = view().hand;
      final other = view(a).hand;
      expect(own.toSet().intersection(other.toSet()), isEmpty);
      expect(
        view().players.every((p) => !p.toJson().containsKey('hand')),
        isTrue,
      );
      act(host, TableAction('play', [own.first]));
      expect(view(a).table, view().table);
      expect(view(a).hand, other);
    });
    test('Werewolf accepts concurrent votes in one phase, rejects replay and old phase', () {
      session.selectGame(const WerewolfDefinition());
      final ids = [host, for (var i = 1; i < 5; i++) join('P$i')];
      session.start();
      final wolf = ids.singleWhere(
        (id) => view(id).privateCard!.endsWith('/werewolf.svg'),
      );
      final seer = ids.singleWhere(
        (id) => view(id).privateCard!.endsWith('/seer.svg'),
      );
      final victim = ids.firstWhere((id) => id != wolf && id != seer);
      final v = view().version;
      act(wolf, TableAction('vote:$victim'), version: v);
      expect(
        () => act(wolf, TableAction('vote:$victim'), version: v),
        throwsA(isA<RuleError>()),
      );
      act(seer, TableAction('inspect:$wolf'), version: v);
      expect(view().status, contains('DAY 1'));
      expect(
        () => act(wolf, TableAction('vote:$seer'), version: v),
        throwsA(isA<RuleError>()),
      );
    });
    test('Blackjack allows two players to act from the same version', () {
      // Find a reproducible deal where neither player starts at 21.
      final participants = [
        const TablePlayer(host, 'Alex'),
        const TablePlayer('player1', 'Alice'),
      ];
      final seed = Iterable<int>.generate(200).firstWhere((s) {
        final game = Blackjack(participants, Random(s));
        return participants.every(
          (p) => game.view(p.id).actions.any((a) => a.id == 'stand'),
        );
      });
      final bj = GameSession(
        const BlackjackDefinition(),
        random: Random(seed),
        hostName: 'Alex',
      );
      addTearDown(bj.close);
      final a = bj.authenticate(bj.join('Alice'));
      bj.start();
      final v = bj.viewState(host).version;
      bj.apply(host, const TableAction('stand'), version: v);
      expect(
        () => bj.apply(host, const TableAction('stand'), version: v),
        throwsA(isA<RuleError>()),
      );
      bj.apply(a, const TableAction('stand'), version: v);
      expect(bj.viewState(host).phase, GamePhase.playing);
      expect(bj.viewState(host).gameData['roundComplete'], isTrue);
      expect(
        () => bj.apply(
          a,
          const TableAction('hit'),
          version: bj.viewState(a).version,
        ),
        throwsA(isA<RuleError>()),
      );
    });
  });
}
