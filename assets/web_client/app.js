import { initSettings, t, currentLanguage, gameText } from './settings.js';
import { initProfile, avatarSymbol } from './profile.js';
import { createGameAnimations, renderDeck, closeColour, captureAction, flyAccepted } from './animations.js';
import { ClientApi, Poller } from './networking.js';
import { createTableActivity, chooseTableAction, consumePlayOrigin } from './table_activity.js';
import { $, text, show, clearGameWidgets, renderPlayers } from './widgets.js';
import { createDefaultView } from './games/default_game.js';
import { createWerewolfView } from './games/werewolf.js';
import { createUnoView } from './games/uno.js';
import { createLudoView } from './games/ludo.js';
import { createExplodingKittensView } from './games/exploding_kittens.js';
import { createPokerView } from './games/poker.js';

const api = new ClientApi();
const profile = initProfile();
const animations = createGameAnimations();
const tableActivity = createTableActivity();
const gameViews = {
  freePlay: createDefaultView,
  president: createDefaultView,
  blackjack: createDefaultView,
  werewolf: createWerewolfView,
  uno: createUnoView,
  ludo: createLudoView,

  poker: createPokerView,
  explodingKittens: createExplodingKittensView,
};
let state = null;
let busy = false;
let operation = 0;
let activeView = null;
let activeType = null;
let connectionKey = api.token ? 'reconnecting' : 'playOffline';
let roomStarted = false;
let recoveryPlayers = [];
const RECOVERY_KEY = 'localplay-recovery-request';
function storedRecoveryRequest() {
  try { return sessionStorage.getItem(RECOVERY_KEY) || ''; } catch { return ''; }
}
let recoveryRequest = api.token ? '' : storedRecoveryRequest();
function setRecoveryRequest(id) {
  recoveryRequest = id;
  try {
    if (id) sessionStorage.setItem(RECOVERY_KEY, id);
    else sessionStorage.removeItem(RECOVERY_KEY);
  } catch { /* Continue without storage. */ }
}
let recoveryNotice = '';
let nextDiscovery = 0;
const recoverySection = document.createElement('section');
recoverySection.hidden = true;
$('joinSection').after(recoverySection);
const recoveryLabels = {
  en: { title: 'Reconnect to your game', waiting: 'Waiting for the host to approve…',
    denied: 'Request declined. Ask the host and try again.', expired: 'Request expired. Try again.',
    running: 'A game is in progress. Reconnect as your previous player.', cancel: 'Cancel',
    empty: 'No disconnected player yet. Please wait a moment.' },
  de: { title: 'Wieder mit dem Spiel verbinden', waiting: 'Warte auf die Bestätigung des Hosts…',
    denied: 'Anfrage abgelehnt. Frage den Host und versuche es erneut.', expired: 'Anfrage abgelaufen. Versuche es erneut.',
    running: 'Ein Spiel läuft bereits. Verbinde dich als dein bisheriger Spieler.', cancel: 'Abbrechen',
    empty: 'Noch kein getrennter Spieler. Bitte warte einen Moment.' },
  sv: { title: 'Återanslut till spelet', waiting: 'Väntar på värdens godkännande…',
    denied: 'Förfrågan avvisades. Fråga värden och försök igen.', expired: 'Förfrågan har gått ut. Försök igen.',
    running: 'Ett spel pågår. Återanslut som din tidigare spelare.', cancel: 'Avbryt',
    empty: 'Ingen frånkopplad spelare än. Vänta ett ögonblick.' },
};
const recoveryText = key => (recoveryLabels[currentLanguage()] ?? recoveryLabels.en)[key] ?? '';
function renderRecovery() {
  const visible = !state && !api.token && (roomStarted || recoveryPlayers.length || recoveryRequest || recoveryNotice);
  recoverySection.hidden = !visible;
  if (!visible) return;
  const heading = document.createElement('h2');
  heading.textContent = recoveryText('title');
  recoverySection.replaceChildren(heading);
  const paragraph = key => {
    const p = document.createElement('p'); p.textContent = recoveryText(key);
    p.setAttribute('role', 'status'); recoverySection.append(p);
  };
  if (recoveryRequest) {
    paragraph('waiting');
    const cancel = document.createElement('button'); cancel.type = 'button';
    cancel.textContent = recoveryText('cancel'); cancel.disabled = busy;
    cancel.onclick = async () => {
      if (busy) return;
      const id = recoveryRequest; busy = true; operation++; render();
      try {
        const result = await api.send('cancelReconnect', {requestId: id}, '');
        if (result.ok) setRecoveryRequest('');
      }
      catch (error) { fail(error.message); }
      finally { busy = false; nextDiscovery = 0; render(); }
    };
    recoverySection.append(cancel); return;
  }
  if (roomStarted) paragraph('running');
  if (recoveryNotice) paragraph(recoveryNotice);
  if (!recoveryPlayers.length) { paragraph('empty'); return; }
  for (const player of recoveryPlayers) {
    const button = document.createElement('button'); button.type = 'button';
    button.textContent = `${avatarSymbol(player.avatar)} ${player.name}`;
    button.style.margin = '0.25rem'; button.disabled = busy;
    button.onclick = async () => {
      if (busy) return;
      busy = true; operation++; recoveryNotice = ''; fail(''); render();
      try {
        const result = await api.send('requestReconnect', {playerId: player.id}, '');
        setRecoveryRequest(result.requestId);
      } catch (error) { fail(error.message); }
      finally { busy = false; render(); }
    };
    recoverySection.append(button);
  }
}

async function pollRecovery() {
  if (busy || api.token || state) return;
  const generation = operation;
  const id = recoveryRequest;
  if (!id && Date.now() < nextDiscovery) return;
  if (!id) nextDiscovery = Date.now() + 2400;
  try {
    const result = id
      ? await api.send('reconnectStatus', {requestId: id}, '')
      : await api.send('reconnectPlayers', {}, '');
    if (busy || generation !== operation || api.token || id !== recoveryRequest) return;
    if (id) {
      if (result.status === 'approved' && result.token) {
        api.setToken(result.token); setRecoveryRequest(''); recoveryNotice = ''; recoveryPlayers = [];
        operation++; setConnection('reconnecting');
      } else if (result.status !== 'pending') {
        setRecoveryRequest(''); recoveryNotice = result.status === 'denied' ? 'denied' : 'expired';
        nextDiscovery = 0;
      } else return;
    } else {
      const players = Array.isArray(result.players) ? result.players : [];
      if (roomStarted === result.started && JSON.stringify(recoveryPlayers) === JSON.stringify(players)) return;
      roomStarted = result.started === true; recoveryPlayers = players;
    }
    render();
  } catch { /* Offline: keep the current request and retry. */ }
}

function setConnection(key) {
  connectionKey = key;
  text('connection', t(key));
}

function fail(message) { text('error', gameText(message)); }
function isExpired(error) {
  return error.message.includes('Session expired') || error.message.includes('Join first');
}

function reset() {
  operation++;
  api.setToken('');
  roomStarted = false; recoveryPlayers = []; setRecoveryRequest(''); recoveryNotice = ''; nextDiscovery = 0;
  state = null;
  animations.clear();
  tableActivity.clear();
  activeView?.reset();
  activeView = null;
  activeType = null;
  clearGameWidgets();
  for (const id of ['title', 'status', 'info']) text(id, '');
  setConnection('playOffline');
  render();
}

function acceptState(next) {
  if (!state || next.version >= state.version) {
    if (!state || next.version !== state.version) {
      if (document.getElementById('swipeColour')?.open) consumePlayOrigin();
      closeColour();
      document.getElementById('tableActionMenu')?.remove();
    }
    state = next;
  }
}

function render() {
  $('joinForm').querySelector('button').disabled = busy;
  show('joinSection', !state && !api.token && !roomStarted && !recoveryRequest);
  renderRecovery();
  show('gameSection', !!state);
  if (!state) {
    animations.update(null);
    tableActivity.update(null);
    renderDeck(null, busy, () => {}, t);
    show('botSpinner', false);
    return;
  }
  show('leave', state.phase === 'lobby');
  $('leave').disabled = busy;
  text('title', state.title);
  // Werewolf has no card table: its phase and role instructions are gameplay.
  const showStatus = state.phase === 'lobby' || state.gameType === 'werewolf';
  show('status', showStatus);
  show('info', showStatus);
  text('status', gameText(state.status));
  text('info', gameText(Array.isArray(state.gameData?.eventLog) ? (state.info ?? '').split('\n')[0] : state.info));
  show('botSpinner', false); // Thinking ring is drawn on the bot avatar.
  if (state.phase === 'lobby') {
    activeView?.reset();
    activeView = null;
    activeType = null;
    clearGameWidgets();
    renderPlayers(state.players, state.you);
    animations.update(state);
    tableActivity.update(state);
    renderDeck(state, busy, () => {}, t);
    return;
  }
  if (activeType !== state.gameType || !activeView) {
    activeView?.reset();
    activeType = state.gameType;
    activeView = (gameViews[activeType] ?? createDefaultView)();
  }
  const displayedVersion = state.version;
  const onAction = action => perform(action, displayedVersion);
  const presentation = activeView.render(state, { busy, rerender: render, onAction });
  renderDeck(state, busy, onAction, t);
  const deckOptions = state.actions.filter(a => ['shuffle','deal','collect','drawTable'].includes(a.id) || a.id.startsWith('drawGive:'));
  const openDeckMenu = () => chooseTableAction('Draw pile', deckOptions, id => onAction({ id, cards: [] }));
  $('drawDeck').oncontextmenu = !busy && deckOptions.length ? e => { e.preventDefault(); openDeckMenu(); } : null;
  $('deckActions')?.remove();
  if (deckOptions.length && !$('drawSection').hidden) {
    const menu = document.createElement('button'); menu.type = 'button'; menu.id = 'deckActions';
    menu.textContent = '⋯'; menu.title = gameText('Deck actions'); menu.setAttribute('aria-label', gameText('Deck actions'));
    menu.disabled = busy; menu.onclick = openDeckMenu; $('drawSection').append(menu);
  }
  const hint = [];
  if (!$('swipeHint').hidden) hint.push('Swipe up or drag a card to the table.');
  if (state.actions.some(a => ['draw','hit'].includes(a.id)) && state.gameData?.drawCount !== 0) hint.push('Tap the deck or drag it to your hand to draw.');
  if (state.actions.some(a => a.id.startsWith('give:') || a.id === 'give')) hint.push('Drag a card to a player to give it.');
  if (state.actions.some(a => a.id === 'playHidden')) hint.push('Tap a card for options.');
  if (deckOptions.length) hint.push('Tap ⋯ for deck actions.');
  if (state.actions.some(a => a.id === 'drawTable')) hint.push('Drag the deck to the table, or use its menu.');
  if (state.actions.some(a => a.id === 'returnDeck')) hint.push('Drag a card to the draw pile to shuffle it in.');
  if (state.actions.some(a => a.id.startsWith('tableGive:'))) hint.push('Drag table cards to a player or to the draw pile.');
  if (state.actions.some(a => a.id.startsWith('drawGive:'))) hint.push('Drag the draw pile to a player to deal a card.');
  if (state.gameData?.identicalNumbers) hint.push('Tap identical number cards, then swipe one to play them together.');
  if (state.actions.some(a => ['take','flip'].includes(a.id))) hint.push('Tap a table card to take or flip it.');
  $('swipeHint').textContent = hint.map(gameText).join('  ');
  show('swipeHint', presentation?.showGestureHints === true && hint.length > 0);
  if (!$('drawSection').hidden) show('cardSection', true);
  animations.update(state);
  tableActivity.update(state, {busy, onAction});
}

async function poll() {
  if (busy) return;
  if (!api.token) { await pollRecovery(); return; }
  const requestToken = api.token;
  const requestOperation = operation;
  try {
    const next = await api.send('state', {}, requestToken);
    if (requestToken !== api.token || requestOperation !== operation || busy) return;
    if (!state || next.version > state.version) { acceptState(next); render(); }
    setConnection('connected');
  } catch (error) {
    if (requestToken !== api.token || requestOperation !== operation || busy) return;
    if (isExpired(error)) { reset(); fail(error.message); }
    else setConnection('reconnecting');
  }
}

async function perform(action, version) {
  if (busy || !state || state.version !== version) { consumePlayOrigin(); return; }
  if (action.id !== 'play' && action.id !== 'jumpIn' && action.id !== 'give' && !action.id.startsWith('give:') && !action.id.startsWith('play_')) consumePlayOrigin();
  const flight = Array.isArray(state.gameData?.activity) ? [] : captureAction(action);
  let accepted = false;
  busy = true;
  operation++;
  render();
  fail('');
  try {
    acceptState(await api.send('action', { ...action, version }));
    accepted = true;
    activeView?.reset();
    setConnection('connected');
  } catch (error) {
    fail(error.message);
    if (isExpired(error)) reset();
    else {
      // Do not automatically replay an action; the server may have applied it
      // before the response was lost. Refresh the authoritative state instead.
      try { acceptState(await api.send('state')); }
      catch (refreshError) {
        if (isExpired(refreshError)) reset();
        else setConnection('reconnecting');
      }
    }
  } finally { busy = false; render(); consumePlayOrigin(); if (accepted) flyAccepted(flight); }
}

$('joinForm').onsubmit = async event => {
  event.preventDefault();
  if (busy) return;
  busy = true;
  operation++;
  fail('');
  render();
  try {
    const data = await api.send('join', profile.joinPayload(), '');
    api.setToken(data.token);
    acceptState(await api.send('state'));
    setConnection('connected');
  } catch (error) {
    fail(error.message);
    if (isExpired(error)) reset();
  } finally { busy = false; render(); }
};

$('leave').onclick = async () => {
  if (busy) return;
  busy = true;
  operation++;
  render();
  try { await api.send('leave'); reset(); fail(''); }
  catch (error) { if (isExpired(error)) reset(); fail(error.message); }
  finally { busy = false; render(); }
};

initSettings(() => { setConnection(connectionKey); render(); });
setConnection(connectionKey);
render();
const poller = new Poller(poll);
poller.start();
