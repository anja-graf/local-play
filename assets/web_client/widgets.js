import { t, gameText } from './settings.js';
import { bindSwipe, swipePlan, chooseColour } from './animations.js';
import { avatarSymbol } from './profile.js';
// Reusable DOM widgets. Insert player-controlled strings as text, never HTML.
export const $ = id => document.getElementById(id);
export const text = (id, value) => { $(id).textContent = value ?? ''; };
export const show = (id, visible) => { $(id).hidden = !visible; };

export function renderPrivate(state) {
  const img = $('privateCard');
  const asset = state?.privateCard;
  const hasCard = typeof asset === 'string' && asset.startsWith('assets/cards/');
  const privateText = state?.privateText ?? '';
  if (hasCard) {
    const src = '/' + asset;
    if (img.getAttribute('src') !== src) img.src = src;
  } else img.removeAttribute('src');
  show('privateCard', hasCard);
  text('privateText', gameText(privateText));
  show('privateText', !!privateText);
  show('privateSection', hasCard || !!privateText);
}

export function renderPlayers(players, you) {
  const box = $('players');
  box.replaceChildren();
  for (const p of players) {
    const el = document.createElement('span');
    el.className = 'chip';
    const avatar = document.createElement('span');
    avatar.className = 'player-avatar';
    avatar.setAttribute('aria-hidden', 'true');
    avatar.textContent = p.bot ? '🤖' : avatarSymbol(p.avatar);
    const label = document.createElement('span');
    label.textContent = (p.turn ? '▶ ' : '') + p.name +
      (p.id === you ? ` (${t('you')})` : '') +
      (p.count != null ? ' · ' + t('cardsCount', { count: p.count }) : '') +
      (p.note ? ' · ' + gameText(p.note) : '');
    el.append(avatar, label);
    box.append(el);
  }
}

export function renderCards(id, values, { selected = new Set(), onToggle, assetResolver, labelResolver, state, busy = false, onAction } = {}) {
  const box = $(id);
  box.replaceChildren();
  if (id === 'hand') {
    document.querySelectorAll?.('.drag-card').forEach(node => node.remove());
    show('swipeHint', false);
  }
  if (!values.length) { box.textContent = t(id === 'hand' ? 'noCards' : 'emptyPile'); return; }
  for (const value of values) {
    const plan = id === 'hand' && state && !busy && onAction ? swipePlan(state, value, selected) : null;
    const selectable = typeof onToggle === 'function';
    const el = document.createElement(selectable || plan ? 'button' : 'span');
    el.dataset.cardId = value;
    if (id === 'hand' && [...(document.querySelectorAll?.('.pending-card-flight') ?? [])].some(n => n.dataset.cardId === value)) el.style.opacity = '.12';
    el.className = 'card' + (selectable && selected.has(value) ? ' selected' : '');
    const label = gameText(labelResolver ? labelResolver(value) : value.replaceAll('_', ' '));
    const src = assetResolver ? assetResolver(value) : '/cards/' + encodeURIComponent(value) + '.svg';
    if (src) {
      const img = document.createElement('img');
      img.alt = label;
      img.draggable = false;
      if (labelResolver) img.addEventListener('error', () => img.remove());
      img.src = src;
      el.append(img);
    }
    if (labelResolver) {
      el.classList.add('card-labeled');
      const caption = document.createElement('span');
      caption.className = 'card-label';
      caption.textContent = label;
      el.append(caption);
    }
    if (selectable) {
      el.type = 'button';
      el.setAttribute('aria-pressed', String(selected.has(value)));
      el.onclick = () => onToggle(value);
    }
    if (plan) {
      el.type = 'button';
      const play = () => plan.choices ? chooseColour(plan.choices, plan.cards, onAction, t) : onAction(plan);
      if (!selectable) el.onclick = play;
      bindSwipe(el, play);
      show('swipeHint', true);
    }
    box.append(el);
  }
  if (id === 'table') box.scrollLeft = box.scrollWidth;
}

export function renderActions(state, { busy, selected = new Set(), onAction }) {
  const box = $('actions');
  box.replaceChildren();
  for (const action of state.actions) {
    const b = document.createElement('button');
    b.type = 'button';
    b.textContent = gameText(action.label);
    b.disabled = busy || (action.selection && !selected.size);
    b.onclick = () => onAction(action.selection ?
      { id: action.id, cards: [...selected] } : { id: action.id, cards: [] });
    box.append(b);
  }
  if (!state.actions.length && state.phase === 'playing') {
    box.textContent = t('waitingPlayers');
  }
}

export function clearGameWidgets() {
  renderPrivate(null);
  for (const id of ['players', 'hand', 'table', 'actions']) $(id).replaceChildren();
  show('cardSection', false);
  show('drawSection', false);
  show('swipeHint', false);
}
