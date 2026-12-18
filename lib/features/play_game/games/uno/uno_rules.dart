class UnoRules {
  const UnoRules({
    this.startingCards = 7,
    this.identicalNumbers = false,
    this.stackDrawCards = false,
    this.skipAfterPenalty = true,
    this.jumpIn = false,
    this.playAfterDraw = false,
  });
  final int startingCards;
  final bool identicalNumbers;
  final bool stackDrawCards;
  final bool skipAfterPenalty;
  final bool jumpIn;
  final bool playAfterDraw;
}
