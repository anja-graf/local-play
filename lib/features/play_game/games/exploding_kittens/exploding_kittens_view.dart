import 'package:flutter/material.dart';

import '../../../../core/game/game_model.dart';
import '../../../../core/game/cards/exploding_kittens_cards.dart';
import '../../widgets/default_game_view.dart';

/// Exploding Kittens only configures the shared card-table view.
class ExplodingKittensView extends StatelessWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;

  const ExplodingKittensView({
    super.key,
    required this.view,
    required this.onAction,
  });

  static String _cardName(String card) => explodingKittensCardType(card)
      .split('_')
      .map(
        (word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1)}',
      )
      .join(' ');

  static String _cardDescription(String card) {
    switch (explodingKittensCardType(card)) {
      case 'attack':
        return 'End your turn without drawing. The next player must take two turns. If you already owed extra turns, they are added.';
      case 'skip':
        return 'End one of your turns immediately without drawing.';
      case 'favor':
        return 'Choose a player. They must give you a card of their choice.';
      case 'shuffle':
        return 'Shuffle the draw pile. Your turn continues.';
      case 'see_the_future':
        return 'Look at the next three cards in the draw pile.';
      case 'nope':
        return 'Cancel another player\'s action when the reaction window opens. A Nope can itself be Noped.';
      case 'defuse':
        return 'Save yourself when you draw an Exploding Kitten. You choose where it goes back in the draw pile.';
      case 'exploding_kitten':
        return 'If you draw this card without a Defuse card, you are eliminated!';
      case 'tacocat':
      case 'cattermelon':
      case 'hairy_potato_cat':
      case 'rainbow_ralphing_cat':
      case 'beard_cat':
        return 'Play two matching cats to steal a random card from a player. '
            'Play three matching cats to name a card and take it if they have it. '
            'Play five different cards together to take any card from the discard pile.';
      default:
        return 'A game card.';
    }
  }

  static const _kittenRules =
      'Goal: avoid drawing an Exploding Kitten. Be the last player alive.\n\n'
      'Your turn: play any cards you like (swipe a card up, or tap several and press Play). '
      'Then tap the draw pile to draw and end your turn.\n\n'
      '💣 Exploding Kitten: you are out unless you have a Defuse.\n'
      '🛡 Defuse: saves you; you choose where the kitten goes back.\n'
      '⚔ Attack: end your turn; the next player takes two turns.\n'
      '⏭ Skip: end one turn without drawing.\n'
      '❤️ Favor: a player of your choice gives you a card.\n'
      '🔀 Shuffle: shuffle the draw pile.\n'
      '👀 See the Future: look at the top three cards.\n'
      '🐱 Two matching cats: steal a random card. Three: name a card to take.\n'
      '🃏 Five different cards: take any card from the discard pile.\n'
      '🚫 Nope: cancel another action. A Nope can be Noped.';

  @override
  Widget build(BuildContext context) => DefaultGameView(
    key: ValueKey(view.gameType),
    view: view,
    onAction: onAction,
    assetFor: explodingKittensAssetPath,
    labelFor: _cardName,
    descriptionFor: _cardDescription,
    rulesText: _kittenRules,
    showCardNames: true,
    scrollHand: false,
    sortHand: true,
    showDrawPile: true,
    deckAsset: '$explodingKittensAssetDirectory/Back1.png',
    showEventLog: true,
    showDiscardTop: true,
    fallbackSwipeAction: 'give',
    canSelectCard: (card) =>
        explodingKittensCardType(card) != 'exploding_kitten',
    directSwipeAction: (card) =>
        explodingKittensCardType(card) == 'nope' ? 'nope' : null,
  );
}
