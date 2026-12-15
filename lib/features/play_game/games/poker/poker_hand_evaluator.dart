import '../../../../core/game/cards/standard_deck.dart';

/// Comparable base-15 score: category followed by five tie-break ranks.
class PokerHandEvaluator {
  static const categories = [
    'High card',
    'One pair',
    'Two pair',
    'Three of a kind',
    'Straight',
    'Flush',
    'Full house',
    'Four of a kind',
    'Straight flush',
  ];
  static const _factor = 759375; // 15^5

  static int best(List<String> cards) => _five(bestCards(cards));

  static List<String> bestCards(List<String> cards) {
    if (cards.length < 5 ||
        cards.length > 7 ||
        cards.toSet().length != cards.length) {
      throw ArgumentError('Expected five to seven distinct cards');
    }
    var result = -1;
    var combination = <String>[];
    for (var a = 0; a < cards.length - 4; a++) {
      for (var b = a + 1; b < cards.length - 3; b++) {
        for (var c = b + 1; c < cards.length - 2; c++) {
          for (var d = c + 1; d < cards.length - 1; d++) {
            for (var e = d + 1; e < cards.length; e++) {
              final candidate = [
                cards[a],
                cards[b],
                cards[c],
                cards[d],
                cards[e],
              ];
              final score = _five(candidate);
              if (score > result) {
                result = score;
                combination = candidate;
              }
            }
          }
        }
      }
    }
    return List.unmodifiable(combination);
  }

  static String label(int score) {
    if (score ~/ _factor == 8 && (score % _factor) ~/ 50625 == 14) {
      return 'Royal flush';
    }
    return categories[score ~/ _factor];
  }

  static int _five(List<String> cards) {
    final counts = <int, int>{};
    for (final card in cards) {
      final index = ranks.indexOf(rankOf(card));
      if (index < 0 || !suits.contains(card.split('_').first)) {
        throw ArgumentError('Invalid card: $card');
      }
      final rank = index == 0 ? 14 : index + 1;
      counts.update(rank, (n) => n + 1, ifAbsent: () => 1);
    }
    final high = counts.keys.toList()..sort((a, b) => b.compareTo(a));
    final groups = high.toList()
      ..sort((a, b) {
        final count = counts[b]!.compareTo(counts[a]!);
        return count != 0 ? count : b.compareTo(a);
      });
    final flush = cards.every(
      (c) => c.split('_').first == cards.first.split('_').first,
    );
    var straight = 0;
    if (high.length == 5) {
      if (high.first - high.last == 4) {
        straight = high.first;
      } else if (high.join(',') == '14,5,4,3,2') {
        straight = 5;
      }
    }
    int pack(int category, List<int> values) {
      var score = category;
      for (var i = 0; i < 5; i++) {
        score = score * 15 + (i < values.length ? values[i] : 0);
      }
      return score;
    }

    if (flush && straight > 0) return pack(8, [straight]);
    if (counts[groups[0]] == 4) return pack(7, groups);
    if (counts[groups[0]] == 3 && counts[groups[1]] == 2) {
      return pack(6, groups);
    }
    if (flush) return pack(5, high);
    if (straight > 0) return pack(4, [straight]);
    if (counts[groups[0]] == 3) return pack(3, groups);
    if (counts[groups[0]] == 2 && counts[groups[1]] == 2) {
      return pack(2, groups);
    }
    if (counts[groups[0]] == 2) return pack(1, groups);
    return pack(0, high);
  }
}
