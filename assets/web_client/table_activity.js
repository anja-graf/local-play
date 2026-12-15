// Presentation layer: the host publishes only public, accepted events.
// A reconnect establishes a baseline rather than replaying old actions.
export function freshEvents(state, cursor) {
  const events = Array.isArray(state?.gameData?.activity) ? state.gameData.activity : [];
  const round = state?.gameData?.activityRound;
  const key = state && state.phase !== 'lobby' ? `${state.you}:${state.gameType}:${round}` : null;
  const last = events.at(-1)?.id ?? 0;
  if (!key || cursor.key !== key) return { events: [], cursor: { key, id: last } };
  return { events: events.filter(e => Number.isInteger(e.id) && e.id > cursor.id),
    cursor: { key, id: Math.max(cursor.id, last) } };
}
export function turnPresentation(state) {
  const turns = state.players.filter(p => p.turn);
  const ready = state.phase === 'playing' && state.actions.some(a =>
    !a.id.startsWith('difficulty_') && a.id !== 'bot_step');
  return { ready, text: state.phase === 'finished' ? state.status : ready
    ? (turns.some(p => p.id === state.you) ? 'Your turn' : 'You can act')
    : turns.length === 1 ? `${turns[0].name}’s turn` : 'Waiting for players' };
}
const $ = id => document.getElementById(id);
const el = (tag, cls, text) => {
  const node = document.createElement(tag); if (cls) node.className = cls;
  if (text != null) node.textContent = text; return node;
};
const reduced = () => globalThis.matchMedia?.('(prefers-reduced-motion: reduce)').matches ?? false;
const visible = node => node && !node.closest('[hidden]') && node.getBoundingClientRect().width > 0;
const point = node => {
  if (!visible(node)) return null;
  const r = node.getBoundingClientRect(), x = r.left + r.width / 2, y = r.top + r.height / 2;
  return x >= 0 && x <= innerWidth && y >= 0 && y <= innerHeight ? { x, y } : null;
};
export function createTableActivity() {
  let cursor = { key: null, id: 0 }, header, queue = [], running = null, historyOpen = false;
  let generation = 0, latestState = null;
  const players = new Map();
  function clear() {
    generation++; running?.cancel(); running = null; queue = [];
    document.querySelectorAll('.table-flight').forEach(n => n.remove());
    header?.remove(); header = null; players.clear(); historyOpen = false;
    cursor = { key: null, id: 0 }; latestState = null;
    if ($('players')) $('players').hidden = false;
  }
  function renderHeader(state) {
    if (!header) { header = el('section', 'table-activity'); $('status').before(header); }
    const scroll = header.querySelector('.activity-players')?.scrollLeft ?? 0;
    header.replaceChildren(); players.clear(); $('players').hidden = true;
    const turn = turnPresentation(state);
    const banner = el('div', `activity-turn${turn.ready ? ' ready' : ''}`, turn.text);
    banner.setAttribute('role', 'status'); header.append(banner);
    const strip = el('div', 'activity-players');
    const events = state.gameData?.activity ?? [], recent = new Map();
    for (const e of events) { if (e.kind === 'nextHand') recent.clear(); recent.set(e.actor, e.label); }
    for (const p of state.players) {
      const card = el('div', `activity-player${p.turn || (p.id === state.you && turn.ready) ? ' current' : ''}`);
      const avatar = p.bot ? '🤖' : p.avatar && p.avatar !== 'person' ? p.avatar : '👤';
      card.append(el('div', 'activity-avatar', avatar + (p.id !== state.you && p.count > 0 ? `  ▤ ${p.count}` : '')),
        el('strong', '', p.name + (p.id === state.you ? ' (you)' : '')),
        el('small', '', p.note ?? ''), el('small', 'activity-last', recent.get(p.id) ?? (p.turn ? 'Playing' : '')));
      strip.append(card); players.set(p.id, card);
    }
    header.append(strip); strip.scrollLeft = scroll;
    const name = id => state.players.find(p => p.id === id)?.name ?? '';
    const latest = events.at(-1);
    const line = el('div', 'activity-line');
    const last = el('span', 'activity-center', latest ? `${name(latest.actor)} ${latest.label}`.trim() : state.status);
    last.setAttribute('role', 'status'); line.append(last);
    if (events.length) {
      const button = el('button', 'activity-history-toggle', historyOpen ? 'Hide history' : 'History');
      button.type = 'button'; button.onclick = () => { historyOpen = !historyOpen; renderHeader(state); };
      line.append(button);
    }
    header.append(line);
    if (historyOpen && events.length) {
      const log = el('ol', 'activity-history');
      for (const e of [...events].reverse()) log.append(el('li', '', `${name(e.actor)} ${e.label}`.trim()));
      header.append(log);
    }
  }
  function flight(event) {
    if (reduced()) return;
    const state = latestState;
    const actor = players.get(event.actor), own = event.actor === state.you;
    const player = own ? $('hand') : actor;
    const target = event.target === state.you ? $('hand') : players.get(event.target);
    const pot = $('tableLabel'), deck = $('drawDeck'), table = $('table');
    const kind = event.kind;
    const endpoints = {
      draw: [deck, player], take: [table, player], give: [player, target],
      play: [player, table], chips: [actor, pot], payout: [pot, actor],
      roll: [actor, document.querySelector('.ludo-dice')], move: [actor, document.querySelector('.ludo-board')],
    }[kind];
    if (!endpoints) return;
    const fallback = header?.querySelector('.activity-center');
    const from = point(endpoints[0]) ?? point(actor) ?? point(fallback);
    const to = point(endpoints[1]) ?? point(fallback);
    if (!from || !to) return;
    const chip = kind === 'chips' || kind === 'payout';
    const node = el('div', `table-flight${chip ? ' chip-flight' : ''}`, chip || kind === 'roll' ? String(event.count) : kind === 'move' ? '●' : '▤');
    node.setAttribute('aria-hidden', 'true');
    // Clone only a card already visible on the public table, never from hand.
    if (kind === 'play' && Array.isArray(event.cards) && event.cards.length) {
      const id = event.cards.at(-1);
      const card = [...(table?.children ?? [])].find(c => c.dataset.cardId === id);
      const img = card?.querySelector('img');
      if (img) { node.replaceChildren(img.cloneNode(false)); }
    }
    node.style.left = `${from.x - 24}px`; node.style.top = `${from.y - 28}px`;
    document.body.append(node);
    if (!node.animate) { node.remove(); return; }
    const dx = to.x - from.x, dy = to.y - from.y;
    const anim = node.animate([
      { transform: 'translate(0,0) rotate(-8deg)', opacity: 1 },
      { transform: `translate(${dx * .5}px, ${dy * .5 - 35}px) rotate(9deg)`, opacity: 1 },
      { transform: `translate(${dx}px, ${dy}px) scale(.8)`, opacity: 0 },
    ], { duration: 540, easing: 'ease-in-out', fill: 'forwards' });
    running = anim; const epoch = generation;
    anim.finished.catch(() => {}).then(() => {
      node.remove(); if (epoch !== generation) return;
      running = null; drain();
    });
  }
  function drain() {
    if (running) return;
    if (reduced()) { queue = []; return; }
    while (queue.length && !running) flight(queue.shift());
  }
  function update(state) {
    if (!state || state.phase === 'lobby') { clear(); return; }
    const next = freshEvents(state, cursor);
    if (cursor.key !== next.cursor.key) { clear(); }
    cursor = next.cursor; latestState = state;
    renderHeader(state);
    queue.push(...next.events);
    queue = queue.slice(-8); drain();
  }
  return { update, clear };
}

// Native dialog; the action callback belongs to the displayed state version.
export function chooseTableAction(title, options, onChoice) {
  document.getElementById('tableActionMenu')?.remove();
  const dialog = el('dialog', 'table-action-menu'); dialog.id = 'tableActionMenu';
  dialog.append(el('h3', '', title));
  for (const option of options) {
    const b = el('button', '', option.label); b.type = 'button';
    b.onclick = () => { dialog.remove(); onChoice(option.id); }; dialog.append(b);
  }
  const cancel = el('button', '', 'Cancel'); cancel.type = 'button';
  cancel.onclick = () => dialog.remove(); dialog.append(cancel);
  dialog.addEventListener('cancel', () => dialog.remove());
  document.body.append(dialog);
  if (dialog.showModal) dialog.showModal(); else dialog.setAttribute('open', '');
}
