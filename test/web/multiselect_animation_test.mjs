import test from 'node:test';
import assert from 'node:assert/strict';
import { bindSwipe, heldFanIds, addHeldSelection, swipePlan } from '../../assets/web_client/animations.js';
import { consumePlayOrigin, rememberPlayOrigin, setCardFan } from '../../assets/web_client/table_activity.js';

// A minimal DOM with the pointer capture/clone methods used by the preview.
class Node {
  constructor(id) {
    this.dataset = id ? {cardId:id} : {}; this.style = {}; this.children = [];
    this.listeners = new Map(); this.isConnected = true; this.classes = new Set();
    this.classList = {add:(...c)=>c.forEach(x=>this.classes.add(x)),remove:(...c)=>c.forEach(x=>this.classes.delete(x)),replace:(a,b)=>{this.classes.delete(a);this.classes.add(b);}};
  }
  append(...nodes) { for (const n of nodes) {n.parent=this;this.children.push(n);} }
  replaceChildren(...nodes) { this.children=[];this.append(...nodes); }
  remove() { if(this.parent)this.parent.children=this.parent.children.filter(n=>n!==this);this.isConnected=false; }
  cloneNode() { const n=new Node(this.dataset.cardId);n.style={...this.style};return n; }
  removeAttribute() {} setAttribute() {} setPointerCapture() {}
  addEventListener(name,fn) { this.listeners.set(name,fn); }
  emit(name,x=100,y=200) { this.listeners.get(name)?.({isPrimary:true,button:0,pointerId:1,clientX:x,clientY:y}); }
  getBoundingClientRect() { return {left:70,top:160,width:60,height:90,right:130,bottom:250}; }
}
const state={phase:'playing',gameType:'uno',you:'host',players:[{id:'host'},{id:'guest'}],hand:['R7_0','R7_1','R7_2'],table:['R2_0'],gameData:{identicalNumbers:true,playableCards:['R7_0','R7_1','R7_2']},actions:[{id:'play',selection:true}]};
function fixture(t) {
  const body=new Node(),hand=new Node();const cards=state.hand.map(id=>new Node(id));hand.append(...cards);
  globalThis.document={body,createElement:()=>new Node(),getElementById:id=>id==='hand'?hand:null};
  t.after(()=>{consumePlayOrigin();delete globalThis.document;});
  return {body,hand,cards};
}
test('held card stays at the front of a preselected fan; unrelated selection is ignored',()=>{
  assert.deepEqual(heldFanIds(state.hand,'R7_0',new Set(['R7_1','R7_0','unknown'])),['R7_1','R7_0']);
  assert.deepEqual(heldFanIds(state.hand,'R7_0',new Set(['R7_1'])),['R7_0']);
});
test('second touch refreshes the actual moving fan, and cancellation restores every source card',t=>{
  const {body,cards}=fixture(t);const selected=new Set();let refresh;let sent=0;
  bindSwipe(cards[0],()=>sent++,{getCards:()=>heldFanIds(state.hand,state.hand[0],selected).map(id=>cards.find(c=>c.dataset.cardId===id)),onStart:fn=>refresh=fn});
  cards[0].emit('pointerdown');cards[0].emit('pointermove',100,170);
  const ghost=body.children[0];assert.equal(ghost.children.length,1);
  assert.equal(addHeldSelection(state,state.hand[0],state.hand[1],selected),true);refresh();
  assert.deepEqual(JSON.parse(ghost.dataset.cardIds),['R7_1','R7_0']);assert.equal(ghost.children.length,3);assert.equal(ghost.children.at(-1).textContent,'2');
  assert.equal(cards[1].style.opacity,'.18');
  addHeldSelection(state,state.hand[0],state.hand[1],selected);refresh();assert.equal(cards[1].style.opacity,'');assert.equal(ghost.children.length,1);
  addHeldSelection(state,state.hand[0],state.hand[2],selected);refresh();cards[0].emit('pointercancel');
  assert.equal(body.children.length,0);assert.equal(sent,0);assert.equal(cards[0].style.opacity,'');assert.equal(cards[2].style.opacity,'');
});
test('accepted multi-card flick hands the whole ghost to the activity animation and cleans it once',t=>{
  const {body,cards}=fixture(t);const selected=new Set(state.hand.slice(0,2));let sent;
  bindSwipe(cards[0],action=>sent=action,{getCards:()=>cards.slice(0,2),resolve:(_,swiped)=>swiped?swipePlan(state,state.hand[0],selected):null});
  cards[0].emit('pointerdown');cards[0].emit('pointermove',100,100);cards[0].emit('pointerup',100,100);
  assert.deepEqual(sent,{id:'play',cards:state.hand.slice(0,2)});
  const origin=consumePlayOrigin({keepGhost:true});assert.equal(origin.ghost,body.children[0]);assert.deepEqual(origin.cardIds,['R7_1','R7_0']);assert.equal(origin.ghost.children.length,3);
  // Put the pending release back to exercise normal cancellation/cleanup.
  rememberPlayOrigin(origin); consumePlayOrigin();
  assert.equal(body.children.length,0);assert.equal(cards[0].style.opacity,'');assert.equal(cards[1].style.opacity,'');
  assert.equal(consumePlayOrigin(),null);
});
test('large group is bounded to five visible cards but reports the full count',t=>{
  fixture(t);const fan=new Node();setCardFan(fan,Array.from({length:9},(_,i)=>new Node(String(i))),9);
  assert.equal(fan.children.length,6);assert.equal(fan.children.at(-1).textContent,'9');assert.equal(fan.children[4].style.transform,'translate(0%, 0%)');
});
