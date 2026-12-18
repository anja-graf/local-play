import { gameText } from './settings.js';
// Presentation only: never advance the game or infer hidden cards.
import { rememberPlayOrigin, consumePlayOrigin, setCardFan } from './table_activity.js';
import { freePlayBack } from './games/free_play_assets.js';
const reduced = () => globalThis.matchMedia?.('(prefers-reduced-motion: reduce)').matches ?? false;
const $ = id => document.getElementById(id);
const cardGames = new Set(['freePlay', 'president', 'blackjack', 'uno', 'explodingKittens']);
const actionById = (state, id) => state.actions.find(a => a.id === id);

export function swipePlan(state, card, selected = new Set()) {
  if (state.phase !== 'playing' || !cardGames.has(state.gameType) || !state.hand.includes(card)) return null;
  if (state.gameType === 'uno' && Array.isArray(state.gameData?.playableCards) && !state.gameData.playableCards.includes(card)) return null;
  if (state.gameType === 'uno' && /^(WC|W4)_/.test(card)) {
    const choices = state.actions.filter(a => a.selection && /^play_(red|blue|green|yellow)$/.test(a.id));
    return choices.length ? { choices, cards: [card] } : null;
  }
  if (state.gameType === 'explodingKittens') {
    if (/^exploding_kitten_\d+$/.test(card)) return null;
    if (/^nope_\d+$/.test(card) && actionById(state, 'nope')) return { id: 'nope', cards: [] };
  }
  const action = actionById(state, 'play') ?? actionById(state, 'jumpIn') ?? (state.gameType === 'explodingKittens' ? actionById(state, 'give') : null);
  if (!action?.selection) return null;
  if (action.id === 'jumpIn' && card.split('_')[0] !== state.table.at(-1)?.split('_')[0]) return null;
  const cards = action.id === 'play' && (state.gameType !== 'uno' || state.gameData?.identicalNumbers === true) && selected.has(card)
    ? [...selected].filter(id => state.hand.includes(id) &&
        (state.gameType !== 'uno' || !Array.isArray(state.gameData?.playableCards) || state.gameData.playableCards.includes(id))) : [card];
  return { id: action.id, cards };
}

// A drop on another player may only submit an action supplied by the host.
export function givePlan(state, card, recipient, selected = new Set()) {
  if (state.phase !== 'playing' || recipient === state.you ||
      !state.hand.includes(card) || !state.players.some(p => p.id === recipient)) return null;
  const action = actionById(state, `give:${recipient}`) ??
    (state.gameData?.giveTargetId === recipient ? actionById(state, 'give') : null);
  if (!action?.selection || (state.gameType === 'explodingKittens' && /^exploding_kitten_\d+$/.test(card))) return null;
  return {id:action.id, cards:action.id === 'give' || !selected.has(card) ? [card] : [...selected].filter(id => state.hand.includes(id))};
}
export function addHeldSelection(state, held, card, selected) {
  if (held === card || !state.hand.includes(held) || !state.hand.includes(card) ||
      !actionById(state, 'play')?.selection) return false;
  if (state.gameType === 'uno' && (!state.gameData?.identicalNumbers ||
      !/^[RYGB][0-9]_/.test(held) || held.split('_')[0] !== card.split('_')[0] ||
      (Array.isArray(state.gameData?.playableCards) && ![held, card].every(id => state.gameData.playableCards.includes(id))))) return false;
  if (state.gameType === 'explodingKittens' && [held, card].some(id => /^exploding_kitten_\d+$/.test(id))) return false;
  if (!selected.has(held)) { selected.clear(); selected.add(held); }
  if (selected.has(card)) selected.delete(card); else selected.add(card);
  return true;
}
export function insideDrop(rect, x, y, margin = 0) {
  return !!rect && x >= rect.left-margin && x <= rect.right+margin && y >= rect.top-margin && y <= rect.bottom+margin;
}
export function deckDropAction(state, point, hand, table, recipient = null) {
  if (state?.phase !== 'playing' || state.gameData?.drawCount === 0) return null;
  if (recipient && recipient !== state.you && actionById(state, `drawGive:${recipient}`)) return `drawGive:${recipient}`;
  const draw = actionById(state, state.gameType === 'blackjack' ? 'hit' : 'draw');
  if (draw && state.gameData?.drawCount !== 0 && insideDrop(hand, point.x, point.y, 12)) return draw.id;
  return actionById(state, 'drawTable') && insideDrop(table, point.x, point.y, 12) ? 'drawTable' : null;
}

export function handDropAction(state, card, selected, {recipient, onDeck, swiped}) {
  if (recipient) {
    const give = givePlan(state, card, recipient, selected);
    if (give) return give;
  }
  if (onDeck && actionById(state, 'returnDeck')?.selection && state.hand.includes(card)) {
    return {id:'returnDeck',cards:selected.has(card) ? [...selected].filter(id => state.hand.includes(id)) : [card]};
  }
  const plan = swiped ? swipePlan(state, card, selected) : null;
  return plan?.id === 'give' && state.gameData?.giveTargetId ? null : plan;
}
export function tableDropAction(state, slot, {recipient, onDeck, onHand}) {
  if (state.phase !== 'playing' || !Number.isInteger(slot) || !state.gameData?.tableSlots?.includes(slot)) return null;
  const id = recipient && recipient !== state.you ? `tableGive:${slot}:${recipient}`
    : onDeck ? `tableDeck:${slot}` : onHand ? `take:${slot}` : null;
  return id && actionById(state, id) ? {id,cards:[]} : null;
}

export function addedCards(before, after) {
  const counts = new Map();
  for (const id of before) counts.set(id, (counts.get(id) ?? 0) + 1);
  return after.map(id => {
    const n = counts.get(id) ?? 0;
    if (n) counts.set(id, n - 1);
    return n === 0;
  });
}

// Pointer gestures preserve the existing tap and keyboard actions. A rerender
// removes the old node, so a gesture cannot accidentally use a newer version.
export function dropPlays(start, end, target, elapsed) {
  const dx = Math.abs(end.x - start.x), dy = start.y - end.y;
  const hit = target && end.x >= target.left - 24 && end.x <= target.right + 24 &&
    end.y >= target.top - 24 && end.y <= target.bottom + 24 && Math.hypot(dx, dy) > 12;
  return !!hit || (dy > dx * .65 && (dy >= 70 || (dy > 20 && dy / Math.max(1, elapsed) > .7)));
}
// IDs used only for the local preview. The action resolver still decides
// which cards the host receives.
export function heldFanIds(hand, held, selected) {
  return [...(selected.has(held) ? hand.filter(id => id !== held && selected.has(id)) : []), held];
}
export function bindSwipe(el, play, {onStart, onEnd, resolve, getCards} = {}) {
  el.classList.add('swipe-card');
  let drag = null, suppressClick = false;
  const restore = cards => { for (const card of cards ?? []) card.style.opacity = ''; };
  const reset = () => {
    if (!drag) return;
    restore(drag.cards); drag.ghost?.remove();
    const wasDragging = !!drag.ghost; drag = null;
    if (wasDragging) onEnd?.();
  };
  const refresh = () => {
    if (!drag?.ghost) return;
    restore(drag.cards);
    const cards = getCards?.() ?? [el];
    drag.cards = [...new Set([...cards.filter(card => card !== el), el])];
    const faces = drag.cards.slice(-5).map(card => {
      const face = card.cloneNode(true);
      face.removeAttribute('id'); face.classList.remove('selected','swipe-card');
      face.tabIndex = -1; return face;
    });
    setCardFan(drag.ghost, faces, drag.cards.length);
    drag.ghost.dataset.cardIds = JSON.stringify(drag.cards.map(card => card.dataset.cardId));
    for (const card of drag.cards) card.style.opacity = '.18';
  };
  el.addEventListener('pointerdown', e => {
    if (!e.isPrimary || e.button !== 0) return;
    suppressClick = false;
    drag = { id: e.pointerId, x: e.clientX, y: e.clientY, time: performance.now(), rect: el.getBoundingClientRect() };
    el.setPointerCapture?.(e.pointerId);
  });
  el.addEventListener('pointermove', e => {
    if (drag?.id !== e.pointerId) return;
    const dx = e.clientX - drag.x, dy = e.clientY - drag.y;
    if (!drag.ghost && Math.hypot(dx,dy) > 8) {
      const ghost = document.createElement('div'); ghost.className = 'drag-card';
      ghost.dataset.cardId = el.dataset.cardId; ghost.setAttribute('aria-hidden','true'); ghost.tabIndex = -1;
      Object.assign(ghost.style, {left:`${drag.rect.left}px`,top:`${drag.rect.top}px`,width:`${drag.rect.width}px`,height:`${drag.rect.height}px`});
      document.body.append(ghost); drag.ghost = ghost; refresh(); onStart?.(refresh);
    }
    if (drag.ghost) drag.ghost.style.transform = `translate(${dx}px, ${dy}px)`;
  });
  el.addEventListener('pointerup', e => {
    if (drag?.id !== e.pointerId) return;
    const dx = e.clientX-drag.x, dy = e.clientY-drag.y;
    const start = {x:drag.x,y:drag.y}, end={x:e.clientX,y:e.clientY};
    const target = $('table')?.getBoundingClientRect();
    const swiped = dropPlays(start, end, target, performance.now()-drag.time);
    const movement = Math.hypot(dx,dy)>12;
    const plan = resolve && movement ? resolve(end, swiped) : null;
    const accepted = resolve ? !!plan : swiped;
    const chooseFirst = !!plan?.choices;
    const origin = {x:drag.rect.left+drag.rect.width/2+(chooseFirst?0:dx),y:drag.rect.top+drag.rect.height/2+(chooseFirst?0:dy),
      width:drag.rect.width,height:drag.rect.height,cardId:el.dataset.cardId,cardIds:(drag.cards ?? [el]).map(card => card.dataset.cardId)};
    suppressClick = accepted || movement;
    if (accepted && el.isConnected && drag.ghost) {
      if (chooseFirst) {
        // Never keep a floating card underneath the colour modal. Commit and
        // start the authoritative flight from the hand after colour choice.
        reset();
      } else {
        origin.ghost = drag.ghost;
        drag.ghost.classList.replace('drag-card','pending-card-flight');
        drag.ghost.style.transform = `translate(${dx}px, ${dy}px)`;
        drag = null; onEnd?.();
      }
      rememberPlayOrigin(origin); play(plan);
    } else {
      reset();
      if (accepted && el.isConnected) { rememberPlayOrigin(origin); play(plan); }
    }

  });
  el.addEventListener('pointercancel', reset);
  el.addEventListener('lostpointercapture', reset);
  el.addEventListener('click', e => {
    if (suppressClick && e.detail !== 0) { e.preventDefault(); e.stopImmediatePropagation(); }
    suppressClick = false;
  }, true);
}

// The controls are regenerated from the current host state; never choose a
// colour automatically. A new render closes any obsolete colour dialog.
export function chooseColour(choices, cards, onAction, t) {
  const dialog = $('swipeColour');
  closeColour();
  const content = $('swipeColourOptions');
  content.replaceChildren();
  $('swipeColourTitle').textContent = t('chooseColour');
  $('swipeColourClose').textContent = t('close');
  for (const choice of choices) {
    const button = document.createElement('button');
    button.type = 'button'; button.textContent = gameText(choice.label);
    button.dataset.colour = choice.id.slice(5);
    button.onclick = () => { closeColour(); onAction({ id: choice.id, cards }); };
    content.append(button);
  }
  $('swipeColourClose').onclick = () => { closeColour(); consumePlayOrigin(); };
  dialog.oncancel = () => consumePlayOrigin();
  if (typeof dialog.showModal === 'function') dialog.showModal();
  else dialog.setAttribute('open', '');
}
export function closeColour() {
  const dialog = $('swipeColour');
  if (dialog.open) { if (typeof dialog.close === 'function') dialog.close(); else dialog.removeAttribute('open'); }
}

function deckTableGesture(button, enabled, state, onAction) {
  let start = null, ghost = null, moved = false;
  const cleanup = () => { ghost?.remove(); ghost = null; start = null; };
  button.onpointerdown = enabled ? e => {
    if (!e.isPrimary || e.button !== 0) return;
    start = {id:e.pointerId,x:e.clientX,y:e.clientY,rect:button.getBoundingClientRect()};
    moved = false; button.setPointerCapture?.(e.pointerId);
  } : null;
  button.onpointermove = enabled ? e => {
    if (start?.id !== e.pointerId) return;
    const dx=e.clientX-start.x,dy=e.clientY-start.y;
    if (!ghost && Math.hypot(dx,dy)>12) {
      moved = true; ghost = button.cloneNode(true); ghost.removeAttribute('id');
      for (const node of ghost.querySelectorAll('[id]')) node.removeAttribute('id');
      ghost.classList.add('drag-card'); ghost.setAttribute('aria-hidden','true'); ghost.tabIndex=-1;
      Object.assign(ghost.style,{left:`${start.rect.left}px`,top:`${start.rect.top}px`,width:`${start.rect.width}px`,height:`${start.rect.height}px`});
      document.body.append(ghost);
    }
    if (ghost) ghost.style.transform=`translate(${dx}px,${dy}px)`;
  } : null;
  button.onpointerup = enabled ? e => {
    if (start?.id !== e.pointerId) return;
    const seat = [...document.querySelectorAll('.activity-player[data-player-id]')].find(node => insideDrop(node.getBoundingClientRect(), e.clientX, e.clientY, 4));
    const action = moved && deckDropAction(state, {x:e.clientX,y:e.clientY}, $('hand')?.getBoundingClientRect(), $('table')?.getBoundingClientRect(), seat?.dataset.playerId);
    cleanup(); if (action) onAction({id:action,cards:[]});
  } : null;
  button.onpointercancel = cleanup; button.onlostpointercapture = cleanup;
  return () => { const was=moved; moved=false; return was; };
}

export function renderDeck(state, busy, onAction, t) {
  const box = $('drawSection'), button = $('drawDeck');
  const drawId = state?.gameType === 'blackjack' ? 'hit' : 'draw';
  const action = state?.phase === 'playing' ? actionById(state, drawId) : null;
  const show = state && cardGames.has(state.gameType) && state.phase !== 'lobby' && (action || Number.isInteger(state.gameData?.drawCount) || ['uno', 'explodingKittens'].includes(state.gameType));
  box.hidden = !show;
  if (!show) return;
  const label = t(drawId === 'hit' ? 'drawPileHit' : 'drawPile');
  $('drawLabel').textContent = label;
  button.setAttribute('aria-label', gameText(action?.label ?? label));
  const canDrawTable = !busy && state.actions.some(a => a.id === 'drawTable');
  button.disabled = busy || (!action && !canDrawTable);
  const img = $('drawBack'), fallback = $('drawBackLabel');
  const src = state.gameType === 'explodingKittens' ? '/cards/exploding_kittens/Back1.png' : state.gameType === 'uno' ? null : state.gameData?.cardBack ? freePlayBack(state.gameData) : '/cards/back.svg';
  img.onerror = () => { if (state.gameData?.drawCount !== 0) { img.hidden = true; fallback.hidden = false; fallback.textContent = '🂠'; } };
  if (src && img.getAttribute('src') !== src) { img.src = src; img.hidden = false; }
  if (!src) { img.removeAttribute('src'); img.hidden = true; }
  fallback.hidden = !img.hidden;
  fallback.textContent = state.gameType === 'uno' ? 'UNO' : '🂠';
  const empty = state.gameData?.drawCount === 0;
  button.classList.toggle('empty-deck', empty);
  if (empty) { img.hidden = true; fallback.hidden = false; fallback.textContent = t('emptyPile'); }
  else if (src) { img.hidden = false; fallback.hidden = true; }
  const canDrag = canDrawTable || (!busy && !!action && state.gameData?.drawCount !== 0);
  button.style.touchAction = canDrag ? 'none' : '';
  const consumedDrag = deckTableGesture(button, canDrag, state, onAction);
  button.onclick = action && !busy ? () => { if (!consumedDrag()) onAction({ id: action.id, cards: [] }); } : null;
  $('drawCount').textContent = Number.isInteger(state.gameData?.drawCount) ? t('cardsCount', { count: state.gameData.drawCount }) : '';
}

function animate(el, frames, options) {
  if (!reduced() && el?.animate) el.animate(frames, options);
}
function snapshotNode(el) {
  if (!el || el.closest('[hidden]')) return null;
  const rect = el.getBoundingClientRect();
  if (!rect.width || !rect.height) return null;
  const copy = document.createElement('div');
  copy.className = 'flight-card';
  const img = el.querySelector('img:not([hidden])');
  if (img) { const image = img.cloneNode(false); image.removeAttribute('id'); image.alt = ''; copy.append(image); }
  else copy.textContent = el.textContent.trim();
  copy.setAttribute('aria-hidden', 'true');
  return { copy, rect };
}
export function captureAction(action) {
  if (reduced()) return [];
  if (['draw', 'hit'].includes(action.id)) return [snapshotNode($('drawDeck'))].filter(Boolean).map(s => ({ ...s, draw: true }));
  if (!(action.id === 'play' || action.id.startsWith('play_') || action.id === 'playHidden' || action.id === 'nope' || action.id === 'give' || action.id.startsWith('give:'))) return [];
  // Never animate the face of a card deliberately played face down.
  if (action.id === 'playHidden') return [];
  const ids = new Set(action.cards ?? []);
  if (action.id === 'nope') {
    const nope = [...$('hand').children].find(el => /^nope_\d+$/.test(el.dataset.cardId ?? ''));
    if (nope) ids.add(nope.dataset.cardId);
  }
  return [...$('hand').children].filter(el => ids.has(el.dataset.cardId)).map(snapshotNode).filter(Boolean);
}
export function flyAccepted(snapshots) {
  if (reduced()) return;
  for (const { copy, rect, draw } of snapshots) {
    Object.assign(copy.style, { left: `${rect.left}px`, top: `${rect.top}px`, width: `${rect.width}px`, height: `${rect.height}px` });
    document.body.append(copy);
    animate(copy, [{ transform: 'translateY(0)', opacity: 1 }, { transform: `translateY(${draw ? 150 : -240}px) scale(.75)`, opacity: 0 }], { duration: draw ? 450 : 200, easing: 'ease-out', fill: 'forwards' });
    setTimeout(() => copy.remove(), 480);
  }
}

export function createGameAnimations() {
  let previous = null;
  let celebratedId = null;
  let confettiTimer;
  const clear = () => {
    clearTimeout(confettiTimer);
    $('confetti').replaceChildren(); $('gameResult').hidden = true;
    for (const el of document.querySelectorAll('.flight-card')) el.remove();
    previous = null; celebratedId = null;
    closeColour();
  };
  function update(state) {
    if (!state || state.phase === 'lobby') { clear(); return; }
    if (previous && (previous.you !== state.you || previous.gameType !== state.gameType || (previous.phase === 'finished' && state.phase === 'playing'))) clear();
    const changed = !previous || previous.version !== state.version;
    if (changed && cardGames.has(state.gameType) && !Array.isArray(state.gameData?.activity)) {
      const flags = addedCards(previous?.hand ?? [], state.hand);
      [...$('hand').children].forEach((el, i) => {
        if (el.dataset.cardId && flags[i]) animate(el, [{ opacity: 0, transform: 'translateY(24px) scale(.88)' }, { opacity: 1, transform: 'none' }], { duration: 380, delay: Math.min(i * 35, 175), easing: 'ease-out', fill: 'backwards' });
      });
      if (previous && ['uno', 'explodingKittens'].includes(state.gameType) && previous.table.at(-1) !== state.table.at(-1)) {
        animate($('table').lastElementChild, [{ opacity: .25, transform: 'scale(.72)' }, { opacity: 1, transform: 'none' }], { duration: 350, easing: 'ease-out' });
      }
    }
    const won = Array.isArray(state.gameData?.winnerIds) && state.gameData.winnerIds.includes(state.you);
    const result = state.gameType === 'uno'
      ? state.gameData?.resultNotice
      : state.phase === 'finished'
        ? { id: 'round-finished', message: state.status, emoji: won ? '🏆' : '🏁', confetti: won }
        : null;
    if (result?.id && result.id !== celebratedId) {
      celebratedId = result.id;
      clearTimeout(confettiTimer);
      $('confetti').replaceChildren();
      $('resultEmoji').textContent = result.emoji;
      $('resultMessage').textContent = gameText(result.message);
      $('gameResult').hidden = false;
      animate($('gameResult'), [{ transform: 'scale(.75)', opacity: 0 }, { transform: 'scale(1.05)', opacity: 1, offset: .7 }, { transform: 'scale(1)', opacity: 1 }], { duration: 700, easing: 'ease-out' });
      if (result.confetti && !reduced()) {
        const layer = $('confetti');
        for (let i = 0; i < 72; i++) {
          const p = document.createElement('i');
          p.style.setProperty('--x', `${Math.random() * 100}%`);
          p.style.setProperty('--drift', `${Math.random() * 180 - 90}px`);
          p.style.setProperty('--delay', `${Math.random() * 650}ms`);
          p.style.background = ['#e5b654', '#30443c', '#ec9caf', '#62b8e3', '#f8f0e2'][i % 5];
          layer.append(p);
        }
        confettiTimer = setTimeout(() => layer.replaceChildren(), 4000);
      }
    }
    previous = state;
  }
  $('dismissResult').onclick = () => { $('gameResult').hidden = true; };
  return { update, clear };
}
