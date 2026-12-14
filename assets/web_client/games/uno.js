import { t } from '../settings.js';
import { renderPrivate, renderPlayers, renderCards, renderActions, text, show, $ } from '../widgets.js';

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
        state, busy, onAction,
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
      const actions = state.actions.filter(a => !a.id.startsWith('difficulty_') &&
        (!card || !a.selection || (wild ? a.id.startsWith('play_') : a.id === 'play')));
      renderActions({ ...state, actions }, { busy, selected, onAction });
      renderDifficulty(state, { busy, onAction });
    },
  };
}

// Keep difficulty controls separate from the actual game actions.
function renderDifficulty(state, { busy, onAction }) {
  const actions = state.actions.filter(a => a.id.startsWith('difficulty_'));
  if (!actions.length) return;
  const group = document.createElement('fieldset');
  group.style.flexBasis = '100%';
  const legend = document.createElement('legend');
  legend.textContent = t('botDifficulty');
  group.append(legend);
  for (const action of actions) {
    const button = document.createElement('button');
    button.type = 'button';
    const active = action.id === `difficulty_${state.gameData?.botDifficulty}`;
    button.textContent = action.label;
    button.setAttribute('aria-pressed', String(active));
    button.disabled = busy || active;
    button.onclick = () => onAction({ id: action.id, cards: [] });
    group.append(button);
  }
  $('actions').append(group);
}
