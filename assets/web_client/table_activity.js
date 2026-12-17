import { gameText } from './settings.js';
import { freePlayAsset, freePlayBack } from './games/free_play_assets.js';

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
  return { ready, text: typeof state.gameData?.activityHeadline === 'string' ? state.gameData.activityHeadline : state.phase === 'finished' ? state.status : ready
    ? (turns.some(p => p.id === state.you) ? 'Your turn' : 'You can act')
    : turns.length === 1 ? `${turns[0].name}’s turn` : 'Waiting for players' };
}
// Only local presentation coordinates, never sent to the server.
let playOrigin = null;
function removeGhost(origin) {
  origin?.ghost?.remove();
  if (origin?.cardId && typeof document !== 'undefined') {
    for (const card of document.getElementById('hand')?.children ?? []) {
      if (card.dataset.cardId === origin.cardId) card.style.opacity = '';
    }
  }
}
export function rememberPlayOrigin(point) { removeGhost(playOrigin); playOrigin = point; }
export function consumePlayOrigin({keepGhost = false} = {}) {
  const point = playOrigin; playOrigin = null;
  if (!keepGhost) removeGhost(point);
  return point;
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
// Public IDs only; do not infer a drawn or face-down card from a hand.
export function historyCardName(id) {
  const suits = {heart:'hearts', diamond:'diamonds', club:'clubs', spade:'spades'};
  const parts = id.split('_');
  const cap = s => s ? s[0].toUpperCase() + s.slice(1) : '';
  if (parts.length === 2 && Object.hasOwn(suits, parts[0])) return `${cap(parts[1])} of ${suits[parts[0]]}`;
  const face = parts[0];
  if (face === 'WC') return 'Wild';
  if (face === 'W4') return 'Wild Draw Four';
  const uno = /^([RYGB])([0-9]|A2|S|R)$/.exec(face);
  if (uno) {
    const colors = {R:'Red', Y:'Yellow', G:'Green', B:'Blue'};
    const values = {A2:'Draw Two', S:'Skip', R:'Reverse'};
    return `${colors[uno[1]]} ${values[uno[2]] ?? uno[2]}`;
  }
  return id.replace(/_\d+$/, '').split('_').filter(Boolean).map(cap).join(' ');
}
export function activityHistoryText(state, event, tr = value => value) {
  const name = id => state.players.find(p => p.id === id)?.name ?? '';
  let label = String(event.label ?? '');
  if (Number.isInteger(event.count)) label = label.replaceAll('card(s)', event.count === 1 ? 'card' : 'cards');
  const cards = Array.isArray(event.cards) ? event.cards.filter(c => typeof c === 'string') : [];
  if (cards.length) label = `${tr(label)}: ${cards.map(id => tr(historyCardName(id))).join(', ')}`;
  else if (event.kind === 'play' && Number.isInteger(event.count) && label === 'Played face down')
    label = `Played ${event.count} ${event.count === 1 ? 'card' : 'cards'} face down`;
  if (!cards.length) label = tr(label);
  const target = name(event.target);
  if (target) label += ` ${tr(`to ${target}`)}`;
  return `${name(event.actor)} ${label}`.trim();
}

export function createTableActivity() {
  let cursor = { key: null, id: 0 }, header, queue = [], running = null;
  let generation = 0, latestState = null, controls = {}, landingId = null;
  const players = new Map();
  let noticeTimer;
  function hideNotice() {
    clearTimeout(noticeTimer);
    $('tableCallout')?.remove();
  }
  function showNotice(state, event) {
    hideNotice();
    const name = state.players.find(p => p.id === event.actor)?.name ?? '';
    const node = el('div', 'table-callout'); node.id = 'tableCallout';
    node.setAttribute('role', 'status');
    Object.assign(node.style, {
      position:'fixed', left:'50%', top:'50%', transform:'translate(-50%, -50%)',
      zIndex:'1000', pointerEvents:'none', background:'#c83c2e', color:'white',
      border:'2px solid white', borderRadius:'24px', padding:'18px 24px',
      width:'max-content', maxWidth:'calc(100vw - 48px)', textAlign:'center',
      boxShadow:'0 8px 24px #0005', overflowWrap:'anywhere',
    });
    const title = el('strong', '', gameText(event.label)); title.style.fontSize = '2rem';
    node.append(title, el('div', '', gameText(event.label === 'UNO!' ? `${name} has one card left` : `${name} caught UNO`)));
    document.body.append(node);
    if (!reduced() && node.animate) node.animate([{opacity:0},{opacity:1}], {duration:180});
    noticeTimer = setTimeout(hideNotice, 3000);
  }
  function clear() {
    hideNotice();
    generation++; consumePlayOrigin(); running?.cancel(); running = null; landingId = null;
    if ($('table')?.lastElementChild) $('table').lastElementChild.style.visibility = '';
    for (const e of queue) removeGhost(e.localOrigin);
    queue = [];
    document.querySelectorAll('.table-flight').forEach(n => n.remove());
    header?.remove(); header = null; players.clear(); $('activityHistory')?.remove();
    cursor = { key: null, id: 0 }; latestState = null;
    if ($('players')) $('players').hidden = false;
  }
  function renderHeader(state) {
    if (!header) { header = el('section', 'table-activity'); $('status').before(header); }
    header.replaceChildren(); players.clear(); $('players').hidden = true;
    const turn = turnPresentation(state);
    const banner = el('div', `activity-turn${turn.ready ? ' ready' : ''}`);
    const title = el('span', 'activity-center', gameText(turn.text)); title.setAttribute('role', 'status');
    const history = el('button', 'activity-history-toggle', '◷');
    history.type = 'button'; history.title = gameText('Recent actions'); history.setAttribute('aria-label', gameText('Recent actions'));
    history.onclick = () => showHistory(state);
    banner.append(title, history); header.append(banner);
    const strip = el('div', 'activity-players');
    const difficulty = state.actions.filter(a => a.id.startsWith('difficulty_'));
    for (const p of state.players) {
      const seat = el('div', `activity-player${p.turn || (p.id === state.you && turn.ready) ? ' current' : ''}`);
      const icon = p.bot ? '🤖' : p.avatar && p.avatar !== 'person' ? p.avatar : '👤';
      const canConfigure = p.bot && difficulty.length && typeof controls.onAction === 'function';
      const avatar = el(canConfigure ? 'button' : 'span', 'activity-avatar', icon);
      if (canConfigure) {
        avatar.type = 'button'; avatar.disabled = !!controls.busy;
        avatar.title = gameText('Bot difficulty (all bots)'); avatar.setAttribute('aria-label', `${p.name}: bot difficulty`);
        avatar.append(el('span', 'activity-settings', '⚙'));
        const send = controls.onAction;
        avatar.onclick = () => chooseTableAction('Bot difficulty · Applies to all bots', difficulty,
          id => send({ id, cards: [] }));
      }
      seat.append(avatar, el('strong', '', p.name + (p.id === state.you ? ` (${gameText('you')})` : '')));
      if (p.id !== state.you && Number.isInteger(p.count)) {
        const backs = el('div', 'opponent-hand'); backs.setAttribute('aria-label', gameText(`${p.count} cards`));
        const visible = Math.min(7, Math.max(0, p.count));
        for (let i=0; i<visible; i++) {
          const back = el('span', 'opponent-back', state.gameData?.cardBack ? '' : '◇');
          if (state.gameData?.cardBack) back.style.backgroundImage = `url(${freePlayBack(state.gameData)})`;
          back.setAttribute('aria-hidden', 'true'); backs.append(back);
        }
        if (p.count > visible) backs.append(el('small', 'opponent-overflow', `+${p.count-visible}`));
        seat.append(backs);
      }
      if (p.note) seat.append(el('small', '', gameText(p.note)));
      strip.append(seat); players.set(p.id, avatar);
    }
    header.append(strip);
  }
  function showHistory(state) {
    $('activityHistory')?.remove();
    const dialog = el('dialog', 'table-action-menu'); dialog.id = 'activityHistory';
    dialog.append(el('h3', '', gameText('Recent actions')));
    const list = el('ol', 'activity-history');
    const events = state.gameData?.activity ?? [];
    for (const event of [...events].reverse()) {
      list.append(el('li', '', activityHistoryText(state, event, gameText)));
    }
    if (!events.length) list.append(el('li', '', gameText('No actions yet')));
    dialog.append(list);
    const close = el('button', '', gameText('Close')); close.type = 'button'; close.onclick = () => dialog.remove();
    dialog.append(close); dialog.addEventListener('cancel', () => dialog.remove()); document.body.append(dialog);
    if (dialog.showModal) dialog.showModal(); else dialog.setAttribute('open', '');
  }
  function flight(event) {
    if (reduced()) { removeGhost(event.localOrigin); return; }
    const state = latestState;
    const actor = players.get(event.actor), own = event.actor === state.you;
    const player = own ? $('hand') : actor;
    const target = event.target === state.you ? $('hand') : players.get(event.target);
    const pot = $('tableLabel'), deck = $('drawDeck'), table = $('table');
    const discard = table?.lastElementChild ?? table;
    const kind = event.kind;
    const endpoints = {
      draw: [deck, player], drawTable: [deck, discard], take: [table, player], give: [player, target],
      play: [player, discard], chips: [actor, pot], payout: [pot, actor],
      roll: [actor, document.querySelector('.ludo-dice')], move: [actor, document.querySelector('.ludo-board')],
    }[kind];
    if (!endpoints) { removeGhost(event.localOrigin); return; }
    const from = event.localOrigin ?? point(endpoints[0]) ?? point(actor);
    const to = point(endpoints[1]) ?? (['play','drawTable'].includes(kind) ? point(table) : null);
    if (!from || !to) { removeGhost(event.localOrigin); return; }
    const chip = kind === 'chips' || kind === 'payout';
    const node = el('div', `table-flight${chip ? ' chip-flight' : ''}`, chip || kind === 'roll' ? String(event.count) : kind === 'move' ? '●' : '▤');
    node.setAttribute('aria-hidden', 'true');
    // Clone only a card already visible on the public table, never from hand.
    if (['play','drawTable','take'].includes(kind) && Array.isArray(event.cards) && event.cards.length) {
      const id = event.cards.at(-1);
      const card = [...(table?.children ?? [])].find(c => c.dataset.cardId === id);
      const img = card?.querySelector('img');
      if (img) { node.replaceChildren(img.cloneNode(false)); }
      else if (state.gameType === 'uno' && /^(?:[RYGB](?:[0-9]|A2|S|R)|WC|W4)_\d+$/.test(id)) {
        const image = el('img'); image.src = `/cards/uno/${id.split('_')[0]}.svg`; image.alt = ''; node.replaceChildren(image);
      } else if (state.gameData?.cardSet) {
        const src = freePlayAsset(id, state.gameData);
        if (src) { const image = el('img'); image.src = src; image.alt = ''; node.replaceChildren(image); }
      }
    } else if (state.gameData?.cardBack && ['play','draw','take','give'].includes(kind)) {
      const image = el('img'); image.src = freePlayBack(state.gameData); image.alt = ''; node.replaceChildren(image);
    }
    const isCard = ['play','draw','drawTable','take','give'].includes(kind);
    const sourceRect = endpoints[0]?.getBoundingClientRect();
    const targetRect = endpoints[1]?.getBoundingClientRect();
    const width = isCard ? event.localOrigin?.width ?? (kind === 'draw' || kind === 'drawTable' ? sourceRect?.width || 65 : 48) : 48;
    const height = isCard ? event.localOrigin?.height ?? (kind === 'draw' || kind === 'drawTable' ? sourceRect?.height || 92 : 66) : 48;
    const arriving = ['play','drawTable'].includes(kind);
    const targetWidth = arriving ? targetRect?.width || width : isCard ? 48 : width;
    const targetHeight = arriving ? targetRect?.height || height : isCard ? 66 : height;
    Object.assign(node.style, {left:`${from.x-width/2}px`,top:`${from.y-height/2}px`,width:`${width}px`,height:`${height}px`});
    const last = state.table?.at(-1);
    const hideDestination = arriving && discard && (event.cards?.at(-1) === last || (!event.cards?.length && last === 'back'));
    if (hideDestination) { landingId = last; discard.style.visibility = 'hidden'; }
    document.body.append(node);
    removeGhost(event.localOrigin);
    if (!node.animate) { node.remove(); if (hideDestination) { discard.style.visibility = ''; landingId = null; } return; }
    const dx = to.x - from.x, dy = to.y - from.y;
    const arc = event.localOrigin ? 0 : Math.min(20, Math.hypot(dx,dy) * .08);
    const anim = node.animate([
      { transform: 'translate(0,0)', opacity: 1 },
      { transform: `translate(${dx * .5}px, ${dy * .5 - arc}px) scale(${(1+targetWidth/width)/2},${(1+targetHeight/height)/2})`, opacity: 1 },
      { transform: `translate(${dx}px, ${dy}px) scale(${targetWidth/width},${targetHeight/height})`, opacity: 1 },
    ], { duration: 380, easing: event.localOrigin ? 'cubic-bezier(.2,.7,.25,1)' : 'ease-in-out', fill: 'forwards' });
    running = anim; const epoch = generation;
    anim.finished.catch(() => {}).then(() => {
      node.remove(); if (hideDestination) discard.style.visibility = ''; if (epoch !== generation) return;
      if (hideDestination) {
        if (latestState?.table?.at(-1) === landingId && $('table')?.lastElementChild) $('table').lastElementChild.style.visibility = '';
        landingId = null;
      }
      running = null; drain();
    });
  }
  function drain() {
    if (running) return;
    if (reduced()) { for (const e of queue) removeGhost(e.localOrigin); queue = []; return; }
    while (queue.length && !running) flight(queue.shift());
  }
  function update(state, callbacks = {}) {
    controls = callbacks;
    if (!state || state.phase === 'lobby') { clear(); return; }
    const next = freshEvents(state, cursor);
    if (cursor.key !== next.cursor.key) { clear(); }
    cursor = next.cursor; latestState = state;
    if (landingId !== null && state.table?.at(-1) === landingId && $('table')?.lastElementChild) $('table').lastElementChild.style.visibility = 'hidden';
    renderHeader(state);
    const notice = next.events.filter(e => e.kind === 'notice' && ['UNO!', 'Caught UNO!'].includes(e.label)).at(-1);
    if (notice) showNotice(state, notice);
    queue.push(...next.events.filter(event => event.kind !== 'notice').map(event => event.actor === state.you && event.kind === 'play'
      ? {...event, localOrigin: consumePlayOrigin({keepGhost:true})} : event));
    while (queue.length > 8) removeGhost(queue.shift().localOrigin);
    drain();
  }
  return { update, clear };
}

// Native dialog; the action callback belongs to the displayed state version.
export function chooseTableAction(title, options, onChoice) {
  document.getElementById('tableActionMenu')?.remove();
  const dialog = el('dialog', 'table-action-menu'); dialog.id = 'tableActionMenu';
  dialog.append(el('h3', '', gameText(title)));
  for (const option of options) {
    const b = el('button', '', gameText(option.label)); b.type = 'button';
    b.onclick = () => { dialog.remove(); onChoice(option.id); }; dialog.append(b);
  }
  const cancel = el('button', '', gameText('Cancel')); cancel.type = 'button';
  cancel.onclick = () => dialog.remove(); dialog.append(cancel);
  dialog.addEventListener('cancel', () => dialog.remove());
  document.body.append(dialog);
  if (dialog.showModal) dialog.showModal(); else dialog.setAttribute('open', '');
}
