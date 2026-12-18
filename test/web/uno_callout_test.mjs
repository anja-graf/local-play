import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createTableActivity } from '../../assets/web_client/table_activity.js';

// A minimal DOM for exercising the real update/clear lifecycle without a browser.
class Element {
  constructor(tag) { this.tag = tag; this.children = []; this.style = {}; this.dataset = {}; }
  append(...nodes) { for (const n of nodes) { n.remove(); n.parent = this; this.children.push(n); } }
  remove() { if (this.parent) this.parent.children = this.parent.children.filter(n => n !== this); this.parent = null; }
  replaceChildren(...nodes) { for (const n of [...this.children]) n.remove(); this.append(...nodes); }
  before(node) { const parent = this.parent; node.remove(); node.parent = parent; parent.children.splice(parent.children.indexOf(this), 0, node); }
  setAttribute(name, value) { this[name] = value; }
  get lastElementChild() { return this.children.at(-1); }
}
function fakeDocument() {
  const body = new Element('body');
  for (const id of ['status', 'players', 'table']) { const e = new Element('div'); e.id = id; body.append(e); }
  const find = (e, id) => e.id === id ? e : e.children.map(c => find(c, id)).find(Boolean);
  return {body, createElement: tag => new Element(tag), getElementById: id => find(body, id), querySelectorAll: () => []};
}
const notice = (id, label = 'UNO!') => ({id, actor: 'b', kind: 'notice', label});
const state = (events, round = 5) => ({you: 'a', gameType: 'uno', phase: 'playing',
  players: [{id:'a',name:'A'}, {id:'b',name:'B',turn:true}], actions: [],
  gameData: {activity: events, activityRound: round}});

test('UNO notice is shown once, catches are shown, and round changes clear stale notices', () => {
  const saved = globalThis.document;
  globalThis.document = fakeDocument();
  const activity = createTableActivity();
  const popup = () => document.getElementById('tableCallout');
  try {
    activity.update(state([notice(1)]));
    assert.equal(popup(), undefined); // Reconnect must not replay old calls.
    activity.update(state([notice(1),notice(2)]));
    const first = popup();
    assert.equal(first.children[0].textContent, 'UNO!');
    assert.equal(first.children[1].textContent, 'B has one card left');
    activity.update(state([notice(1),notice(2)]));
    assert.equal(popup(), first);
    activity.update(state([notice(2),notice(3,'Caught UNO!')]));
    assert.equal(popup().children[0].textContent, 'Caught UNO!');
    activity.update(state([notice(1)],6));
    assert.equal(popup(), undefined);
  } finally { activity.clear(); globalThis.document = saved; }
});
