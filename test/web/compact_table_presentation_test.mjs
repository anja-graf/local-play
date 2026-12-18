import test from 'node:test';
import assert from 'node:assert/strict';
import { swipePlan, addHeldSelection } from '../../assets/web_client/animations.js';
import { gameMessages } from '../../assets/web_client/localizations.js';
import { createTableActivity } from '../../assets/web_client/table_activity.js';
import { createUnoView } from '../../assets/web_client/games/uno.js';
import { renderActions } from '../../assets/web_client/widgets.js';

const state = {
  phase:'playing',gameType:'uno',you:'host',status:'Your turn',version:1,
  hand:['R7_0','R7_1'],table:['R2_0'],tableLabel:'Discard pile',
  players:[{id:'host',name:'Host',turn:true},{id:'bot',name:'Bot',bot:true,turn:false,count:3}],
  gameData:{activityRound:1,activity:[],drawCount:5,identicalNumbers:true,playableCards:['R7_1']},
  actions:[{id:'play',label:'Play card',selection:true},{id:'pass',label:'Pass'}],
};
class Node {
  constructor() {
    this.children=[]; this.dataset={}; this.style={}; this.hidden=false;
    this.className=''; this.textContent=''; this.parent=null;
    this.classList={toggle(){},add(){},remove(){}};
  }
  append(...nodes) { for(const n of nodes){n.parent=this;this.children.push(n);} }
  prepend(...nodes) { for(const n of nodes)n.parent=this;this.children.unshift(...nodes); }
  before(node) { const i=this.parent.children.indexOf(this);this.parent.children.splice(i,0,node);node.parent=this.parent; }
  replaceChildren(...nodes) { this.children=[];this.textContent='';this.append(...nodes); }
  remove() { if(this.parent)this.parent.children=this.parent.children.filter(n=>n!==this); }
  setAttribute() {} removeAttribute() {} getAttribute() { return null; }
  addEventListener() {}
}
function dom(t) {
  const body=new Node();
  const ids = new Map(['gameSection','status','players','cardSection','tableLabel','table','hand','swipeHint','actions','privateCard','privateText','privateSection'].map(id=>[id,new Node()]));
  body.append(...ids.values());
  globalThis.document={body,createElement:()=>new Node(),getElementById:id=>ids.get(id)??null,querySelectorAll:()=>[]};
  t.after(()=>delete globalThis.document);
  return ids;
}
test('only the freshly drawn card is swipable, including stale multiselection',()=>{
  assert.equal(swipePlan(state,'R7_0'),null);
  assert.deepEqual(swipePlan(state,'R7_1',new Set(state.hand)),{id:'play',cards:['R7_1']});
  assert.equal(addHeldSelection(state,'R7_1','R7_0',new Set()),false);
});
test('UNO pass remains accessible and hints are enabled only by expanding actions',t=>{
  const ids=dom(t);
  const view=createUnoView();
  let ui; let sent;
  const render=()=>{ui=view.render(state,{busy:false,onAction:a=>sent=a,rerender:render});};
  render();
  assert.equal(ui.showGestureHints,false);
  const actions=ids.get('actions');
  assert.equal(actions.children.some(n=>n.textContent==='Pass'),true);
  actions.children.find(n=>n.textContent==='Pass').onclick();
  assert.deepEqual(sent,{id:'pass',cards:[]});
  actions.children[0].onclick();
  assert.equal(ui.showGestureHints,true);
  actions.children[0].onclick();
  assert.equal(ui.showGestureHints,false);
});
test('turn text is visually hidden and spinner attaches to the bot avatar',t=>{
  const ids=dom(t), activity=createTableActivity();
  activity.update(state);
  const header=ids.get('status').parent.children.find(n=>n.className==='table-activity');
  assert.ok(header.children[0].children[0].className.includes('visually-hidden'));
  assert.equal(header.children[1].children[1].children[0].className,'activity-avatar');
  activity.update({...state,version:2,players:state.players.map(p=>({...p,turn:p.bot===true})),gameData:{...state.gameData,botThinking:true},actions:[]});
  assert.equal(header.children[1].children[1].children[0].className,'activity-avatar thinking');
  assert.equal(header.children.length,2);
});
test('completed Blackjack does not say waiting for other players',t=>{
  const ids=dom(t);
  renderActions({...state,gameType:'blackjack',actions:[],gameData:{roundComplete:true}},{busy:false,onAction:()=>{}});
  assert.equal(ids.get('actions').textContent,'');
});
test('new UNO option is translated in all 48 locales',()=>{
  assert.equal(Object.keys(gameMessages).length,48);
  for(const [lang,catalogue] of Object.entries(gameMessages)) {
    assert.ok(catalogue['Play the drawn card or pass'],lang);
  }
});
