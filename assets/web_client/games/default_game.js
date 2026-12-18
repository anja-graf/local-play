import { gameText } from '../settings.js';
import { bindSwipe, insideDrop, tableDropAction } from '../animations.js';
import { renderPrivate, renderPlayers, renderCards, renderActions, text, show, $ } from '../widgets.js';
import { chooseTableAction } from '../table_activity.js';
import { freePlayAsset } from './free_play_assets.js';

// Selection is local UI state, not session or networking state.
export function createDefaultView() {
  const selected = new Set();
  let showGestureButtons = false;
  return {
    reset() { selected.clear(); },
    render(state, { busy, onAction, rerender }) {
      for (const id of selected) if (!state.hand.includes(id)) selected.delete(id);
      if (state.phase !== 'playing') selected.clear();
      renderPrivate(state);
      renderPlayers(state.players, state.you);
      show('cardSection', state.hand.length > 0 || state.table.length > 0 || Number.isInteger(state.gameData?.drawCount));
      text('tableLabel', gameText(state.tableLabel));
      const assetResolver = state.gameData?.cardSet ? id => freePlayAsset(id, state.gameData) : undefined;
      const stacked = state.gameData?.stackedTable === true;
      const visibleTable = stacked ? state.table.slice(-1) : state.table;
      renderCards('table', visibleTable, {assetResolver});
      $('table').classList.toggle('stacked-table', stacked && state.table.length > 1);
      const slots = state.gameData?.tableSlots;
      if (!busy && state.table.length) {
        [...$('table').children].forEach((card, index) => {
          const slot = Array.isArray(slots) ? slots[stacked ? slots.length - 1 : index] : null;
          const suffix = Number.isInteger(slot) ? `:${slot}` : '';
          if (!suffix && index !== visibleTable.length - 1) return;
          const options = state.actions.filter(a => [`take${suffix}`,`flip${suffix}`, `tableDeck${suffix}`].includes(a.id) || (suffix && a.id.startsWith(`tableGive${suffix}:`)));
          if (!options.length) return;
          card.style.cursor = 'pointer'; card.setAttribute('role', 'button'); card.tabIndex = 0;
          const menu = () => chooseTableAction('Table card', options, id => onAction({ id, cards: [] }));
          card.onclick = menu;
          if (Number.isInteger(slot)) bindSwipe(card, plan => onAction(plan), {resolve: point => {
            const seat = [...document.querySelectorAll('.activity-player[data-player-id]')].find(node => insideDrop(node.getBoundingClientRect(), point.x, point.y, 4));
            return tableDropAction(state, slot, {recipient:seat?.dataset.playerId,
              onDeck:insideDrop($('drawDeck')?.getBoundingClientRect(), point.x, point.y, 12),
              onHand:insideDrop($('hand')?.getBoundingClientRect(), point.x, point.y, 12)});
          }});
          card.onkeydown = e => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); menu(); } };
        });
      }
      const canSelect = !busy && state.actions.some(a => a.selection);
      renderCards('hand', state.hand, {
        state, busy, onAction, selected, assetResolver, onToggle: canSelect ? id => {
        const toggle = () => { if (selected.has(id)) selected.delete(id); else selected.add(id); rerender(); };
        if (state.actions.some(a => a.id === 'playHidden')) {
          const options = state.actions.filter(a => a.selection &&
            (a.id === 'play' || a.id === 'playHidden' || a.id === 'returnDeck' || a.id.startsWith('give:')));
          chooseTableAction(id.replaceAll('_', ' '), [...options, { id: 'select', label: selected.has(id) ? 'Deselect' : 'Select card' }], choice => {
            if (choice === 'select') toggle(); else onAction({ id: choice, cards: [id] });
          });
        } else toggle();
      } : undefined });
      const redundant = a => (['draw', 'hit'].includes(a.id) && state.gameData?.drawCount !== 0 && !a.label.toLowerCase().includes('pass')) ||
        (['play','playHidden'].includes(a.id) && !selected.size && state.hand.length > 0) ||
        (a.id.startsWith('give:') && !selected.size && state.actions.some(a => a.id === 'playHidden')) ||
        (a.id === 'returnDeck' && !selected.size) || a.id.startsWith('drawGive:') ||
        ['take','flip','shuffle','deal','collect','drawTable'].includes(a.id);
      const actions = state.actions.filter(a => !/^(take|flip|tableGive|tableDeck):/.test(a.id));
      const canHide = actions.some(a => redundant(a));
      renderActions({...state, actions: showGestureButtons || !canHide ? actions : actions.filter(a => !redundant(a))}, { busy, selected, onAction });
      if (showGestureButtons || canHide) {
        if (!showGestureButtons && actions.every(redundant)) $('actions').replaceChildren();
        const toggle = document.createElement('button'); toggle.type = 'button';
        toggle.textContent = showGestureButtons ? gameText('Hide action buttons') : gameText('Show action buttons');
        toggle.onclick = () => { showGestureButtons = !showGestureButtons; rerender(); };
        $('actions').prepend(toggle);
      }
      return {showGestureHints: showGestureButtons};
    },
  };
}
