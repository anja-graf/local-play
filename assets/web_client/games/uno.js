import { renderPrivate, renderPlayers, renderCards, renderActions, text, show } from '../widgets.js';

// Keep the full card ID for actions; only the image uses the face name.
export function unoAsset(cardId) {
  const face = cardId.split('_')[0];
  return `/cards/uno/${encodeURIComponent(face)}.svg`;
}

export function createUnoView() {
  const selected = new Set();
  return {
    reset() { selected.clear(); },
    render(state, { busy, onAction, rerender }) {
      for (const id of selected) if (!state.hand.includes(id)) selected.delete(id);
      if (state.phase !== 'playing' || !state.actions.some(a => a.selection)) selected.clear();
      renderPrivate(state);
      renderPlayers(state.players, state.you);
      show('cardSection', state.hand.length > 0 || state.table.length > 0);
      text('tableLabel', state.tableLabel);
      renderCards('table', state.table, { assetResolver: unoAsset });
      const canSelect = !busy && state.actions.some(a => a.selection);
      renderCards('hand', state.hand, {
        selected, assetResolver: unoAsset,
        onToggle: canSelect ? id => {
          const wasSelected = selected.has(id);
          selected.clear();
          if (!wasSelected) selected.add(id);
          rerender();
        } : undefined,
      });
      const card = [...selected][0];
      const wild = card && /^(WC|W4)_/.test(card);
      // Do not show the wrong type of play action for the selected card.
      const actions = state.actions.filter(a => !card || !a.selection ||
        (wild ? a.id.startsWith('play_') : a.id === 'play'));
      renderActions({ ...state, actions }, { busy, selected, onAction });
    },
  };
}
