import { $, renderPrivate, renderPlayers, renderActions, show } from '../widgets.js';
import { creationDice3D, rollDice3D } from '../dice3d.js'

const color = value => `#${(Number(value) >>> 0).toString(16).padStart(8, '0').slice(-6)}`;
export function createLudoView() {
  let boardSection;
  let lastDice;

  return {
    reset() { boardSection?.remove(); boardSection = undefined; },
    render(state, { busy, onAction }) {
      renderPrivate(state);
      renderPlayers(state.players, state.you);
      show('cardSection', false);
      $('hand').replaceChildren(); $('table').replaceChildren();
      if (!boardSection) {
        boardSection = document.createElement('section');
        boardSection.className = 'ludo-section';
        $('actions').before(boardSection);
      }
      boardSection.replaceChildren();
      const data = state.gameData ?? {};
      const size = data.size ?? 15;
      const board = document.createElement('div');
      board.className = 'ludo-board';
      board.style.gridTemplateColumns = `repeat(${size}, minmax(0, 1fr))`;
      board.style.gridTemplateRows = `repeat(${size}, minmax(0, 1fr))`;
      const cells = (data.cells ?? []).map(value => {
        const cell = document.createElement('div');
        cell.className = 'ludo-cell'; cell.style.backgroundColor = color(value);
        board.append(cell); return cell;
      });
      const legal = new Set(state.actions.map(a => a.id));
      for (const p of data.pieces ?? []) {
        if (p.finished) continue;
        const id = `move_${p.id}`;
        const playable = legal.has(id) && !busy;
        const el = document.createElement(playable ? 'button' : 'span');
        el.className = 'ludo-piece' + (playable ? ' legal' : '');
        el.style.backgroundColor = color(p.color);
        el.textContent = p.number;
        if (playable) { el.type = 'button'; el.onclick = () => onAction({ id, cards: [] }); }
        cells[p.row * size + p.col]?.append(el);
      }
      for (const cell of cells) {
        const count = cell.children.length;
        if (count > 1) {
          const width = `${Math.floor(92 / Math.ceil(Math.sqrt(count)))}%`;
          for (const piece of cell.children) piece.style.width = width;
        }
      }
      const diceChanged = lastDice !== undefined && data.dice != null && data.dice !== lastDice;

      const diceArea = document.createElement('div');
      diceArea.className = 'ludo-dice-area';

      const dice = createDice3D(
        Number.isInteger(data.dice) && data.dice >= 1 && data.dice <= 6
          ? data.dice
          : 1
      );

      if (diceChanged){rollDice3D(dice, data.data); }
     
      diceArea.append(diceLabel, dice);
      lastDice = data.dice;

      const boardWrapper = document.createElement('div');
      boardWrapper.className = 'ludo-board-wrapper';

      boardWrapper.append(board, diceArea);
      boardSection.append(boardWrapper);      
      renderActions(state, { busy, onAction });
    },
  };
}
