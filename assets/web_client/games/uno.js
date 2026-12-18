import { t, gameText } from '../settings.js';
import { chooseColour } from '../animations.js';
import { renderPrivate, renderPlayers, renderCards, renderActions, text, show, $ } from '../widgets.js';

// Keep the full card ID for actions; only the image uses the face name.
export function unoAsset(cardId) {
  const face = cardId.split('_')[0];
  return `/cards/uno/${encodeURIComponent(face)}.svg`;
}

export function createUnoView() {
  const selected = new Set();
  let showButtons = false;
  return {
    reset() { selected.clear(); },
    render(state, { busy, onAction, rerender }) {
      for (const id of selected) if (!state.hand.includes(id) || (Array.isArray(state.gameData?.playableCards) && !state.gameData.playableCards.includes(id))) selected.delete(id);
      if (state.actions.some(a => a.id === 'jumpIn') && selected.size > 1) selected.clear();
      if (state.phase !== 'playing' || !state.actions.some(a => a.selection)) selected.clear();
      renderPrivate(state);
      renderPlayers(state.players, state.you);
      show('cardSection', state.hand.length > 0 || state.table.length > 0);
      text('tableLabel', gameText(state.tableLabel));
      renderCards('table', state.table, { assetResolver: unoAsset });
      const canSelect = !busy && state.actions.some(a => a.selection);
      renderCards('hand', state.hand, {
        state, busy, onAction,
        selected, assetResolver: unoAsset,
        onToggle: canSelect ? id => {
          if (Array.isArray(state.gameData?.playableCards) && !state.gameData.playableCards.includes(id)) return;
          if (/^(WC|W4)_/.test(id)) {
            const colours = state.actions.filter(a => a.selection && a.id.startsWith('play_'));
            if (colours.length) { chooseColour(colours, [id], onAction, t); return; }
          }
          const wasSelected = selected.has(id);
          const face = id.split('_')[0];
          if (state.actions.some(a => a.id === 'jumpIn') && face !== state.table.at(-1)?.split('_')[0]) return;
          if (!state.gameData?.identicalNumbers || !/^[RYGB][0-9]$/.test(face) ||
              [...selected].some(c => c.split('_')[0] !== face)) selected.clear();
          if (!wasSelected) selected.add(id); else selected.delete(id);
          rerender();
        } : undefined,
      });
      const card = [...selected][0];
      const wild = card && /^(WC|W4)_/.test(card);
      const actions = state.actions.filter(a => !a.id.startsWith('difficulty_') && !a.id.startsWith('play_') &&
        !(wild && a.id === 'play'));
      const redundant = a => (a.id === 'draw' && state.gameData?.drawCount !== 0 && !a.label.toLowerCase().includes('pass')) || (a.id === 'play' && !card);
      renderActions({...state, actions: showButtons ? actions : actions.filter(a => !redundant(a))}, {busy, selected, onAction});
      if (!showButtons && actions.length && actions.every(redundant)) $('actions').replaceChildren();
      if (showButtons || actions.some(redundant)) {
        const toggle = document.createElement('button'); toggle.type = 'button';
        toggle.textContent = showButtons ? gameText('Hide action buttons') : gameText('Show action buttons');
        toggle.onclick = () => { showButtons = !showButtons; rerender(); };
        $('actions').prepend(toggle);
      }
      return {showGestureHints: showButtons};
    },
  };
}
