import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/games/uno/uno_table_game.dart';

void main() {
  const players = [
    TablePlayer('bot', 'Bot 1', bot: true),
    TablePlayer('host', 'Host'),
    TablePlayer('guest', 'Guest'),
  ];

  test('UNO announces the first winner before the round ends', () {
    expect(unoResultNotice(players, [], 1), isNull);
    for (final viewer in [1, 2]) {
      final notice = unoResultNotice(players, [0], viewer)!;
      expect(notice['id'], 'uno-winner');
      expect(notice['message'], 'Bot 1 wins!');
      expect(notice['confetti'], isFalse);
    }
  });

  test('Later personal placements never replay the first winner', () {
    final before = unoResultNotice(players, [0], 1)!;
    final after = unoResultNotice(players, [0, 1, 2], 1)!;
    expect(after['id'], isNot(before['id']));
    expect(after['message'], 'You finished #2!');
    expect(after['confetti'], isFalse);
    final last = unoResultNotice(players, [0, 1, 2], 2)!;
    expect(last['message'], 'You placed #3');
    expect(last['confetti'], isFalse);
  });

  test('First human winner has one stable confetti event', () {
    final early = unoResultNotice(players, [1], 1)!;
    expect(early['message'], 'You win!');
    expect(early['confetti'], isTrue);
    expect(unoResultNotice(players, [1, 2, 0], 1), early);
  });
}
