import { renderPrivate, renderPlayers, renderCards, renderActions, text, show, $ } from '../widgets.js';
import { chooseTableAction } from '../table_activity.js';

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
      text('tableLabel', state.tableLabel);
      renderCards('table', state.table);
      const tableOptions = state.actions.filter(a => ['take','flip'].includes(a.id));
      if (!busy && tableOptions.length && state.table.length) {
        const top = $('table').lastElementChild;
        if (top) {
          top.style.cursor = 'pointer'; top.setAttribute('role', 'button'); top.tabIndex = 0;
          const menu = () => chooseTableAction('Top card', tableOptions, id => onAction({ id, cards: [] }));
          top.onclick = menu;
          top.onkeydown = e => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); menu(); } };
        }
      }
      const canSelect = !busy && state.actions.some(a => a.selection);
      renderCards('hand', state.hand, {
        state, busy, onAction, selected, onToggle: canSelect ? id => {
        const toggle = () => { if (selected.has(id)) selected.delete(id); else selected.add(id); rerender(); };
        if (state.actions.some(a => a.id === 'playHidden')) {
          const options = state.actions.filter(a => a.selection &&
            (a.id === 'play' || a.id === 'playHidden' || a.id.startsWith('give:')));
          chooseTableAction(id.replaceAll('_', ' '), [...options, { id: 'select', label: selected.has(id) ? 'Deselect' : 'Select card' }], choice => {
            if (choice === 'select') toggle(); else onAction({ id: choice, cards: [id] });
          });
        } else toggle();
      } : undefined });
      const redundant = a => ['draw', 'hit'].includes(a.id) ||
        (['play','playHidden'].includes(a.id) && !selected.size && state.hand.length > 0) ||
        (a.id.startsWith('give:') && !selected.size && state.actions.some(a => a.id === 'playHidden')) ||
        ['take','flip','shuffle','deal','collect'].includes(a.id);
      const canHide = state.actions.some(a => redundant(a));
      renderActions(showGestureButtons || !canHide ? state : {...state,
        actions: state.actions.filter(a => !redundant(a))}, { busy, selected, onAction });
      if (canHide) {
        if (!showGestureButtons && state.actions.every(redundant)) $('actions').replaceChildren();
        const toggle = document.createElement('button'); toggle.type = 'button';
        toggle.textContent = showGestureButtons ? 'Hide action buttons' : 'Show action buttons';
        toggle.onclick = () => { showGestureButtons = !showGestureButtons; rerender(); };
        $('actions').prepend(toggle);
      }
    },
  };
}
