import { gameText } from '../settings.js';
import { $, text, show, renderPrivate, renderPlayers, renderCards } from '../widgets.js';

// State and allowed amounts come from the host. A forged range input cannot
// bypass the authoritative server-side betting rules.
export function createPokerView() {
  let version = null;
  let target = null;
  return {
    reset() { version = null; target = null; },
    render(state, { busy, onAction }) {
      const data = state.gameData ?? {};
      if (version !== state.version) { version = state.version; target = null; }
      renderPrivate(state);
      renderPlayers(state.players, state.you);
      show('cardSection', true);
      text('tableLabel', gameText(`${data.street ?? ''} · Pot: ${data.pot ?? 0} chips`));
      renderCards('table', state.table);
      renderCards('hand', state.hand);
      const winners = new Set(Object.keys(data.payouts ?? {}));
      const winning = new Set([...winners].flatMap(id => data.bestCards?.[id] ?? []));
      if (data.handOver) {
        [...$('table').children].forEach((node, i) => {
          if (winning.has(state.table[i])) node.classList.add('poker-winning-card');
        });
        [...$('hand').children].forEach((node, i) => {
          if (winners.has(state.you) && winning.has(state.hand[i])) node.classList.add('poker-winning-card');
        });
      }
      const actions = $('actions');
      const box = document.createElement('div');
      box.style.width = '100%';
      box.style.display = 'flex';
      box.style.flexWrap = 'wrap';
      box.style.gap = '8px';
      box.style.alignItems = 'center';
      actions.replaceChildren(box);
      const name = id => state.players.find(p => p.id === id)?.name ?? id;
      const line = value => {
        const el = document.createElement('p');
        el.textContent = gameText(value);
        el.style.flexBasis = '100%';
        el.style.margin = '4px 0';
        box.append(el);
        return el;
      };
      const button = (label, callback) => {
        const b = document.createElement('button');
        b.type = 'button'; b.textContent = gameText(label); b.disabled = busy; b.onclick = callback;
        box.append(b);
        return b;
      };
      const send = id => onAction({ id, cards: [] });
      if (state.info) line(state.info);
      line(`Your chips: ${data.stacks?.[state.you] ?? 0}`);
      const bets = Object.entries(data.streetBets ?? {}).filter(([, n]) => n > 0);
      if (bets.length) line(bets.map(([id,n]) => `${name(id)}: ${n}`).join(' · '));
      if ((data.pots?.length ?? 0) > 1) line(data.pots.map((p,i) => `${i ? `Side ${i}` : 'Main'}: ${p.amount}`).join(' · '));
      if (data.handOver) {
        for (const [id,n] of Object.entries(data.payouts ?? {})) {
          const result = line(`${name(id)} wins ${n} chips`);
          result.className = 'poker-winning-result';
          if (data.bestCards?.[id]?.length) line(data.resultHands?.[id] ?? 'Winning hand');
          for (const card of data.bestCards?.[id] ?? []) {
            const img = document.createElement('img');
            img.src = '/cards/' + encodeURIComponent(card) + '.svg'; img.alt = card.replaceAll('_',' ');
            img.width = 42; img.height = 59; img.className = 'poker-winning-card'; result.append(img);
          }
        }
        for (const [id,n] of Object.entries(data.refunds ?? {})) line(`${name(id)}: ${n} uncalled chips returned`);
        for (const [id,cards] of Object.entries(data.revealedHands ?? {})) {
          const panel = document.createElement('div');
          panel.style.flexBasis = '100%';
          const title = document.createElement('p');
          title.textContent = `${name(id)} · ${gameText(data.resultHands?.[id] ?? '')}`;
          panel.append(title);
          for (const card of cards) {
            const img = document.createElement('img');
            img.src = '/cards/' + encodeURIComponent(card) + '.svg';
            img.alt = card.replaceAll('_',' ');
            img.width = 48; img.height = 68;
            panel.append(img);
          }
          box.append(panel);
        }
      }
      if (state.actions.some(a => a.id === 'raise')) {
        const min = data.minRaiseTo, max = data.maxRaiseTo;
        const label = data.betLabel ?? 'Raise';
        target = Math.max(min, Math.min(max, target ?? min));
        const info = line('');
        const input = document.createElement('input');
        input.type = 'range'; input.min = String(min); input.max = String(max); input.step = '1';
        input.value = String(target); input.disabled = busy || min === max;
        input.setAttribute('aria-label', `${label} total chips`);
        input.style.width = '100%';
        box.append(input);
        const refresh = () => {
          info.textContent = gameText(`${label} to ${target} · ${target - (data.yourStreetBet ?? 0)} additional chips`);
          submit.textContent = gameText(`${label} ${target}`);
          input.value = String(target);
        };
        const submit = button('', () => send(`raise:${target}`));
        input.oninput = () => { target = Number(input.value); refresh(); };
        button('Min', () => { target = min; refresh(); });
        button('Max', () => { target = max; refresh(); });
        refresh();
      }
      for (const action of state.actions) if (action.id !== 'raise') button(action.label, () => send(action.id));
      if (!state.actions.length && state.phase === 'playing') line(data.handOver ? 'Waiting for the next hand' : 'Waiting for players');
    },
  };
}
