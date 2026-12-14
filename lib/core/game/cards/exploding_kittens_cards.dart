/// Shared mapping for native card images and the HTTP asset allowlist.
const explodingKittensCardFiles = <String, String>{
  'attack': 'AttackCard.png',
  'exploding_kitten': 'BombCard.png',
  'defuse': 'DefuseCard.png',
  'favor': 'FavourCard.png',
  'shuffle': 'ShuffleCard.png',
  'see_the_future': 'FutureCard.png',
  'nope': 'NopeCard.png',
  'skip': 'SkipCard.png',
  'tacocat': 'CatCard.png',
  'cattermelon': 'CatCard.png',
  'hairy_potato_cat': 'CatCard.png',
  'rainbow_ralphing_cat': 'CatCard.png',
  'beard_cat': 'CatCard.png',
};

const explodingKittensAssetDirectory = 'assets/cards/exploding_kittens';

String explodingKittensCardType(String card) =>
    card.replaceFirst(RegExp(r'_\d+$'), '');

String explodingKittensAssetPath(String card) {
  final file = explodingKittensCardFiles[explodingKittensCardType(card)];
  return file == null ? '' : '$explodingKittensAssetDirectory/$file';
}
