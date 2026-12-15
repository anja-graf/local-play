import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createPokerView } from '../../assets/web_client/games/poker.js';

class Element {
  constructor(tag = 'div') {
    this.tagName = tag;
    this.children = [];
    this.dataset = {};
    this.style = {};
    this.attributes = {};
    this.textContent = '';
    this.hidden = false;
  }
  append(...nodes) { this.children.push(...nodes); }
  replaceChildren(...nodes) { this.children = nodes; this.textContent = ''; }
  setAttribute(name, value) { this.attributes[name] = value; }
  getAttribute(name) { return this.attributes[name] ?? null; }
  removeAttribute(name) { delete this.attributes[name]; }
}
function dom() {
  const nodes = new Map();
  globalThis.document = {
    getElementById(id) { if (!nodes.has(id)) nodes.set(id, new Element()); return nodes.get(id); },
    createElement(tag) { return new Element(tag); },
  };
  return id => document.getElementById(id);
}
function state(overrides = {}) {
  return {
    gameType: 'poker', phase: 'playing', version: 1, you: 'a',
    hand: ['spade_ace', 'club_king'], table: ['heart_king', 'diamond_two', 'spade_three'],
    players: [{ id: 'a', name: 'A' }, { id: 'b', name: 'B' }],
    actions: [{ id: 'raise', label: 'Raise' }, { id: 'fold', label: 'Fold' }, { id: 'allIn', label: 'All-in' }],
    gameData: { street: 'Flop', pot: 100, stacks: { a: 900, b: 900 }, minRaiseTo: 40, maxRaiseTo: 920, yourStreetBet: 20 },
    ...overrides,
  };
}

test('range sends a numeric raise-to amount and retains input at same version', () => {
  const $ = dom();
  const view = createPokerView();
  const sent = [];
  const ctx = { busy: false, onAction: action => sent.push(action) };
  const s = state();
  view.render(s, ctx);
  const controls = () => $('actions').children[0].children;
  let input = controls().find(el => el.type === 'range');
  assert.equal(input.min, '40');
  assert.equal(input.max, '920');
  input.value = '250'; input.oninput();
  view.render(s, ctx);
  input = controls().find(el => el.type === 'range');
  assert.equal(input.value, '250');
  controls().find(el => el.textContent === 'Raise 250').onclick();
  controls().find(el => el.textContent === 'All-in').onclick();
  assert.deepEqual(sent, [{id:'raise:250',cards:[]}, {id:'allIn',cards:[]}]);
  view.render({...s,version:2}, ctx);
  assert.equal(controls().find(el => el.type === 'range').value, '40');
});

test('busy disables controls, no action and no slider out of turn', () => {
  const $ = dom();
  const view = createPokerView();
  view.render(state(), { busy: true, onAction: () => {} });
  const controls = () => $('actions').children[0].children;
  assert.ok(controls().filter(el => el.tagName === 'button' || el.tagName === 'input').every(el => el.disabled));
  view.render(state({actions: []}), { busy: false, onAction: () => {} });
  assert.ok(!controls().some(el => el.type === 'range' || el.tagName === 'button'));
  assert.ok(controls().some(el => el.textContent === 'Waiting for players'));
});

test('showdown renders only supplied revealed cards, payouts and next hand', () => {
  const $ = dom();
  const view = createPokerView();
  const sent = [];
  const s = state({actions: [{id:'nextHand',label:'Next hand'}], gameData: {
    handOver:true, pot:450, pots:[{amount:150},{amount:300}], stacks:{a:150,b:300},
    payouts:{a:150,b:300}, revealedHands:{b:['diamond_ace','heart_ace']}, resultHands:{b:'One pair'},
  }});
  view.render(s, {busy:false,onAction:a=>sent.push(a)});
  const controls = $('actions').children[0].children;
  assert.ok(controls.some(el => el.textContent === 'Main: 150 · Side 1: 300'));
  assert.ok(controls.some(el => el.textContent === 'B wins 300 chips'));
  const images = controls.flatMap(el => el.children).filter(el => el.tagName === 'img');
  assert.deepEqual(images.map(el => el.src), ['/cards/diamond_ace.svg','/cards/heart_ace.svg']);
  controls.find(el => el.textContent === 'Next hand').onclick();
  assert.deepEqual(sent,[{id:'nextHand',cards:[]}]);
});
