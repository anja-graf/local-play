import { gameText } from '../settings.js';
import { renderPrivate, renderPlayers, renderCards, renderActions, text, show } from '../widgets.js';

// Keep in sync with lib/core/game/cards/exploding_kittens_cards.dart.
const cardFiles = Object.freeze({
  attack: 'AttackCard.png', exploding_kitten: 'BombCard.png',
  defuse: 'DefuseCard.png', favor: 'FavourCard.png', shuffle: 'ShuffleCard.png',
  see_the_future: 'FutureCard.png', nope: 'NopeCard.png', skip: 'SkipCard.png',
  tacocat: 'CatCard.png', cattermelon: 'CatCard.png', hairy_potato_cat: 'CatCard.png',
  rainbow_ralphing_cat: 'CatCard.png', beard_cat: 'CatCard.png',
});
const cardLabels = Object.freeze({
  tacocat: 'Tacocat', cattermelon: 'Cattermelon', hairy_potato_cat: 'Hairy Potato Cat',
  rainbow_ralphing_cat: 'Rainbow Ralphing Cat', beard_cat: 'Beard Cat',
  see_the_future: 'See the Future', exploding_kitten: 'Exploding Kitten',
});

// Only the image/label uses the card type; actions need the unique card ID.
export const explodingKittensType = id => id.replace(/_\d+$/, '');
export function explodingKittensAsset(id) {
  const file = cardFiles[explodingKittensType(id)];
  return typeof file === 'string' ? `/cards/exploding_kittens/${file}` : null;
}
export function explodingKittensLabel(id) {
  const type = explodingKittensType(id);
  return cardLabels[type] || type.replaceAll('_', ' ').replace(/^./, c => c.toUpperCase());
}

export function createExplodingKittensView() {
  const selected = new Set();
  let selectionKey = null;
  const cardOptions = {
    assetResolver: explodingKittensAsset,
    labelResolver: explodingKittensLabel,
  };
  return {
    reset() { selected.clear(); selectionKey = null; },
    render(state, { busy, onAction, rerender }) {
      const selection = state.phase === 'playing' && state.actions.find(a => a.selection);
      const key = selection ? `${state.you}:${selection.id}` : null;
      if (key !== selectionKey || !selection) selected.clear();
      selectionKey = key;
      for (const id of selected) if (!state.hand.includes(id)) selected.delete(id);

      renderPrivate(state);
      renderPlayers(state.players, state.you);
      show('cardSection', true);
      text('tableLabel', gameText(state.tableLabel));
      renderCards('table', state.table, cardOptions);
      renderCards('hand', state.hand, {
        state, busy, onAction,
        ...cardOptions,
        selected,
        onToggle: selection && !busy ? id => {
          if (selected.has(id)) selected.delete(id); else selected.add(id);
          rerender();
        } : undefined,
      });
      // All actions (including Nope, Defuse reinsertion and target selection)
      // are supplied by the authoritative host; no game rules are duplicated.
      renderActions(state, { busy, selected, onAction });
    },
  };
}
