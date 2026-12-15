/// Each contribution level creates a pot. Folded players contribute but cannot
/// win. Unmatched chips are returned, not counted as winnings.
class PokerPot {
  const PokerPot(this.amount, this.eligible);
  final int amount;
  final List<String> eligible;
}

class PokerSettlement {
  const PokerSettlement(this.payouts, this.refunds, this.pots);
  final Map<String, int> payouts;
  final Map<String, int> refunds;
  final List<Map<String, dynamic>> pots;
}

List<PokerPot> pokerPots(Map<String, int> contributions, Set<String> live) {
  final levels = contributions.values.where((n) => n > 0).toSet().toList()
    ..sort();
  var previous = 0;
  final result = <PokerPot>[];
  for (final level in levels) {
    final contributors = contributions.keys
        .where((id) => contributions[id]! >= level)
        .toList();
    final amount = (level - previous) * contributors.length;
    previous = level;
    // A single contributor is handled separately by settlement as a refund.
    if (contributors.length == 1) continue;
    final eligible = contributors.where(live.contains).toList();
    if (eligible.isEmpty) {
      throw StateError('A matched pot must have an eligible player');
    }
    if (result.isNotEmpty &&
        result.last.eligible.length == eligible.length &&
        result.last.eligible.every(eligible.contains)) {
      final last = result.removeLast();
      result.add(PokerPot(last.amount + amount, eligible));
    } else {
      result.add(PokerPot(amount, eligible));
    }
  }
  return result;
}

PokerSettlement settlePokerPots({
  required Map<String, int> contributions,
  required Set<String> live,
  required Map<String, int> scores,
  required List<String> oddChipOrder,
}) {
  final payouts = <String, int>{};
  final refunds = <String, int>{};
  final pots = <Map<String, dynamic>>[];
  final sorted = contributions.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  if (sorted.length >= 2 && sorted.first.value > sorted[1].value) {
    refunds[sorted.first.key] = sorted.first.value - sorted[1].value;
  }
  for (final pot in pokerPots(contributions, live)) {
    final best = pot.eligible
        .map((id) => scores[id]!)
        .reduce((a, b) => a > b ? a : b);
    final winners = oddChipOrder
        .where((id) => pot.eligible.contains(id) && scores[id] == best)
        .toList();
    if (winners.isEmpty) throw StateError('Missing winner in seat order');
    for (var i = 0; i < winners.length; i++) {
      final share =
          pot.amount ~/ winners.length +
          (i < pot.amount % winners.length ? 1 : 0);
      payouts.update(winners[i], (n) => n + share, ifAbsent: () => share);
    }
    pots.add({
      'amount': pot.amount,
      'winnerIds': winners,
      'eligibleIds': pot.eligible,
    });
  }
  return PokerSettlement(payouts, refunds, pots);
}
