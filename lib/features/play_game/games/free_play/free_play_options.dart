import '../../../../core/game/cards/standard_deck.dart';

class FreePlayOptions {
  const FreePlayOptions({
    this.lowestRank = 2,
    this.jokers = 0,
    this.cardBack = 'classic',
    this.cardSet = 'classic',
    this.stackedTable = true,
  });
  final int lowestRank;
  final int jokers;
  final String cardBack;
  final String cardSet;
  final bool stackedTable;
  static const backs = ['classic', 'blue', 'red', 'green'];
  static const sets = ['classic', 'minimal'];
  int get deckSize => (15 - lowestRank) * 4 + jokers;
  bool get valid =>
      lowestRank >= 2 &&
      lowestRank <= 10 &&
      jokers >= 0 &&
      jokers <= 2 &&
      backs.contains(cardBack) &&
      sets.contains(cardSet);
  List<String> cards() => [
    for (final suit in suits)
      for (final rank in ranks)
        if (rank == 'ace' || ranks.indexOf(rank) + 1 >= lowestRank)
          '${suit}_$rank',
    if (jokers >= 1) 'joker_red',
    if (jokers >= 2) 'joker_black',
  ];
  String asset(String id) {
    if (id == 'back') return backAsset(cardBack);
    if (id == 'joker_red' || id == 'joker_black' || cardSet == 'minimal') {
      return 'assets/cards/free_play/$id.svg';
    }
    return 'assets/cards/standard/$id.svg';
  }

  static String backAsset(String? name) =>
      name == null || name == 'classic' || !backs.contains(name)
      ? 'assets/cards/standard/back.svg'
      : 'assets/cards/free_play/back_$name.svg';
}
