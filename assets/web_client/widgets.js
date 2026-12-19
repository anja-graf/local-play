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
  text('privateText', privateText);
  show('privateText', !!privateText);
  show('privateSection', hasCard || !!privateText);
}

export function renderPlayers(players, you) {
  const box = $('players');
  box.replaceChildren();
  for (const p of players) {
    const el = document.createElement('span');
    el.className = 'chip';
    el.textContent = (p.turn ? '▶ ' : '') + p.name +
      (p.id === you ? ' (you)' : '') + (p.bot ? ' 🤖' : '') +
      (p.count != null ? ' · ' + p.count + ' cards' : '') +
      (p.note ? ' · ' + p.note : '');
    box.append(el);
  }
}

export function renderCards(id, values, {
  selected = new Set(),
  onToggle,
  assetResolver
} = {}) {
  const box = $(id);
  const selectable = typeof onToggle === 'function';

  const existing = new Map(
    [...box.querySelectorAll('.card')]
      .map(card => [card.dataset.cardValue, card])
  );

  const nextCards = [];
  const newCards = [];

  const deck = $('deck');
  const deckRect = id === 'hand' && deck && !deck.hidden
    ? deck.getBoundingClientRect()
    : null;

  for (const value of values) {
    let el = existing.get(value);

    if (el) {
      existing.delete(value);
    } else {
      el = document.createElement(selectable ? 'button' : 'span');
      el.className = 'card';
      el.dataset.cardValue = value;
      newCards.push(el);

      const img = document.createElement('img');
      img.alt = value.replaceAll('_', ' ');
      el.append(img);
    }

    el.style.viewTransitionName =
      'playing-card-' +
      [...value].map(char => char.codePointAt(0).toString(16)).join('-');

    const img = el.querySelector('img');
    const src = assetResolver
      ? assetResolver(value)
      : '/cards/' + encodeURIComponent(value) + '.svg';

    if (img.getAttribute('src') !== src) {
      img.src = src;
    }

    el.classList.toggle(
      'selected',
      selectable && selected.has(value)
    );

    if (selectable) {
      el.type = 'button';
      el.setAttribute('aria-pressed', String(selected.has(value)));
      el.onclick = () => onToggle(value);
    }

    nextCards.push(el);
  }

  for (const removed of existing.values()) {
    removed.remove();
  }

  if (!values.length) {
    box.textContent = id === 'hand' ? 'No cards' : 'Empty';
    return;
  }

  box.replaceChildren(...nextCards);

  if (deckRect && newCards.length) {
    newCards.forEach((card, index) => {
      const cardRect = card.getBoundingClientRect();

      const startX =
        deckRect.left + deckRect.width / 2 -
        (cardRect.left + cardRect.width / 2);

      const startY =
        deckRect.top + deckRect.height / 2 -
        (cardRect.top + cardRect.height / 2);

      card.animate(
        [
          {
            transform: `translate(${startX}px, ${startY}px) scale(${deckRect.width / cardRect.width}) rotate(-8deg)`,
            opacity: 0.85,
          },
          {
            transform: 'translate(0, 0) scale(1) rotate(0)',
            opacity: 1,
          },
        ],
        {
          duration: 500,
          delay: index * 90,
          easing: 'cubic-bezier(0.22, 1, 0.36, 1)',
        }
      );
    });
  }
}


export function renderActions(state, { busy, selected = new Set(), onAction }) {
  const box = $('actions');
  box.replaceChildren();
  for (const action of state.actions) {
    const b = document.createElement('button');
    b.type = 'button';
    b.textContent = action.label;
    b.disabled = busy || (action.selection && !selected.size);
    b.onclick = () => onAction(action.selection ?
      { id: action.id, cards: [...selected] } : { id: action.id, cards: [] });
    box.append(b);
  }
  if (!state.actions.length && state.phase === 'playing') {
    box.textContent = 'Waiting for other players…';
  }
}

export function clearGameWidgets() {
  renderPrivate(null);
  for (const id of ['players', 'hand', 'table', 'actions']) $(id).replaceChildren();
  show('cardSection', false);
}

export function animateCollectToDeck() {
  const table = $('table');
  const deck = $('deck');

  if (!table || !deck || deck.hidden) return;

  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
    return;
  }

  const cards = [...table.querySelectorAll('.card')];
  if (!cards.length) return;
  deck.classList.remove('deck-receiving');
  void deck.offsetWidth;
  deck.classList.add('deck-receiving');

  deck.addEventListener('animationend', () => {
    deck.classList.remove('deck-receiving');
  }, { once: true });
  const deckRect = deck.getBoundingClientRect();
  const targetX = deckRect.left + deckRect.width / 2;
  const targetY = deckRect.top + deckRect.height / 2;

  cards.forEach((card, index) => {
    const rect = card.getBoundingClientRect();
    const clone = card.cloneNode(true);

    clone.classList.remove('selected');
    clone.setAttribute('aria-hidden', 'true');

    Object.assign(clone.style, {
      position: 'fixed',
      left: `${rect.left}px`,
      top: `${rect.top}px`,
      width: `${rect.width}px`,
      height: `${rect.height}px`,
      margin: '0',
      zIndex: '9999',
      pointerEvents: 'none',
      transform: 'none',
    });

    document.body.append(clone);
    card.style.visibility = 'hidden';

    const dx = targetX - (rect.left + rect.width / 2);
    const dy = targetY - (rect.top + rect.height / 2);
    const scale = deckRect.width / rect.width;

    const animation = clone.animate(
      [
        {
          transform: 'translate(0, 0) scale(1) rotate(0deg)',
          opacity: 1,
        },
        {
          transform: `translate(${dx * 0.55}px, ${dy * 0.55}px) scale(${scale * 1.15}) rotate(8deg)`,
          opacity: 0.9,
          offset: 0.65,
        },
        {
          transform: `translate(${dx}px, ${dy}px) scale(${scale}) rotate(0deg)`,
          opacity: 0.2,
        },
      ],
      {
        duration: 650,
        delay: index * 65,
        easing: 'cubic-bezier(0.45, 0, 0.8, 1)',
        fill: 'forwards',
      }
    );

    animation.onfinish = () => clone.remove();
  });
}