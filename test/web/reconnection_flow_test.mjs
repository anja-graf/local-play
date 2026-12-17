import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import vm from 'node:vm';

const source = (await readFile(new URL('../../assets/web_client/app.js', import.meta.url), 'utf8'))
  .replace(/^import .*;\s*$/gm, '');
function element() {
  return { children: [], style: {}, hidden: false, textContent: '',
    append(...items) { this.children.push(...items); },
    after(item) { this.next = item; }, replaceChildren(...items) { this.children = items; },
    querySelector() { return this.button ??= element(); }, setAttribute() {} };
}
const elements = new Map();
const $ = id => { if (!elements.has(id)) elements.set(id, element()); return elements.get(id); };
const storage = new Map();
let poll, storedToken = '', phase = 'pending', requestCount = 0;
const requestId = 'a'.repeat(64);
const remote = { id: 'player1', name: 'Alice', avatar: '🐱' };
class ClientApi {
  token = '';
  setToken(value) { this.token = value; storedToken = value; }
  async send(type, payload, token) {
    switch (type) {
      case 'reconnectPlayers': return { started: true, players: [remote] };
      case 'requestReconnect': assert.equal(payload.playerId, remote.id); requestCount++; return {requestId};
      case 'reconnectStatus': assert.equal(payload.requestId, requestId); return phase === 'approved' ? {status: phase, token: 'new-token'} : {status: phase};
      case 'cancelReconnect': return {ok: true};
      case 'state': return {version: 3, phase:'lobby', gameType:'freePlay', players:[], you:remote.id, title:'Free Play'};
      default: throw Error(type);
    }
  }
}
const noop = () => {};
const context = vm.createContext({ console, Date, document: {createElement: element, getElementById: () => null},
  sessionStorage: {getItem: k => storage.get(k), setItem:(k,v)=>storage.set(k,v),removeItem:k=>storage.delete(k)},
  $, text:(id,v)=>{$(id).textContent=v},show:(id,v)=>{$(id).hidden=!v},
  ClientApi, Poller: class {constructor(callback){poll=callback;}start(){}},
  initSettings:noop,t:k=>k,currentLanguage:()=> 'en',gameText: value => value,initProfile:()=>({joinPayload:()=>({})}),avatarSymbol:v=>v,
  createGameAnimations:()=>({clear:noop,update:noop}),createTableActivity:()=>({clear:noop,update:noop}),renderDeck:noop,closeColour:noop,captureAction:noop,flyAccepted:noop,
  clearGameWidgets:noop,renderPlayers:noop,
  createDefaultView:noop,createWerewolfView:noop,createUnoView:noop,createLudoView:noop,createExplodingKittensView:noop,createPokerView:noop });
vm.runInContext(source, context);
await poll();
assert.equal($('joinSection').hidden, true);
const recovery = $('joinSection').next;
assert.equal(recovery.hidden, false);
const player = recovery.children.find(x=>x.textContent.includes('Alice'));
assert.ok(player);
await player.onclick();
assert.equal(requestCount, 1);
assert.equal(storedToken, '');
assert.equal(storage.get('localplay-recovery-request'), requestId);
assert.ok(recovery.children.some(x => x.textContent === 'Waiting for the host to approve…'));
assert.ok(!recovery.children.some(x => x.textContent.includes(requestId) || x.textContent.includes(requestId.slice(-6).toUpperCase())));
await poll();
assert.equal(storedToken, '');
phase = 'approved';
await poll();
assert.equal(storedToken, 'new-token');
assert.equal(storage.has('localplay-recovery-request'), false);
assert.equal(recovery.hidden, true);
await poll();
assert.equal($('gameSection').hidden, false);
assert.equal($('title').textContent, 'Free Play');
console.log('Browser recovery flow passed');
