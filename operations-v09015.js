/* v0.9015: commit completed game actions once; clarify interrupted turns and results. */
(()=>{
let depth=0,dirty=false;
const saveBase=persist;
persist=function(){if(depth){dirty=true;return true}return saveBase()};
function transaction(fn,ctx,args){
 if(depth||!state||home09)return fn.apply(ctx,args);
 const before=snapshot08(),prior={section8,aim8};
 depth=1;dirty=false;
 let value;
 try{value=fn.apply(ctx,args);window.sd21JointResult?.()}catch(e){
  ({state,battle,mode,tab,selectedCity}=before);section8=prior.section8;aim8=prior.aim8;
  cancelAuto01();depth=0;dirty=false;
  try{render()}catch(redraw){console.error(redraw)}
  toast8('작전 처리 오류 · 변경 전 상태로 복원했습니다');console.error(e);return;
 }
 depth=0;
 if(dirty&&!saveBase())toast8('자동 저장 실패 · 저장 파일 내보내기를 권장합니다');
 dirty=false;return value;
}
function atomic(fn){return function(...args){return transaction(fn,this,args)}}
const measure=()=>({gold:state.gold,fuel:state.fuel,stock:state.stock,ports:ownCount(),ships:state.ships.filter(s=>SHIPS[s.k].side===state.side&&total(s.hp)>0).length});
const baseTurn=endTurn;
endTurn=atomic(function(){
 if(battle||ended())return;
 const turn=state.turn,d=ops07();
 const baseline=d.pendingTurn15?.turn===turn?d.pendingTurn15.before:measure();
 baseTurn();
 if(state.turn>turn){const after=measure();d.lastTurn15={turn:state.turn,delta:Object.fromEntries(Object.keys(after).map(k=>[k,after[k]-baseline[k]]))};delete d.pendingTurn15;persist()}
 else if(battle&&!battle.done){d.pendingTurn15={turn,before:baseline};persist()}
 refresh();
});
begin=atomic(begin);finish=atomic(finish);attack=atomic(attack);enemyTurn=atomic(enemyTurn);
const css=document.createElement('style');css.textContent=`
#sd15Summary{margin:5px 0;padding:7px 9px;border:1px solid #466778;border-radius:7px;background:#142e3d;color:#dbe9ef;font-size:12px;line-height:1.5}
#sd15Summary b{color:#f0d49a}#sd15Summary[hidden]{display:none!important}
#sd15Summary button{min-height:38px;margin-top:4px;font-size:12px}
#sd15Compact,#sd15Stats{display:none}
@media(max-width:760px){
 body:not(.home09) header{padding:3px 0!important;gap:3px!important}
 body:not(.home09) header>div:first-child{display:flex;align-items:center;gap:6px}
 body:not(.home09) header h1{font-size:16px!important}
 body:not(.home09) header .muted{font-size:10px!important;margin:0}
 body:not(.home09) .header8-buttons{gap:3px!important}
 body:not(.home09) .header8-buttons button,body:not(.home09) .header8-buttons summary{font-size:11px!important;padding:5px 6px!important;min-height:38px}
 #saveStatus02{font-size:11px!important;line-height:1.2}
 #sd15Compact{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:3px;margin:4px 0;font-size:12px}
 #sd15Compact span{background:#1b3545;padding:5px 6px;border-radius:5px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
 #sd15Compact span:first-child{grid-column:1/-1;color:#e9d0a0;padding:3px 6px;background:none;font-size:12px}
 body:has(#battleView:not(.hidden)) #sd15Compact{display:none!important}
 #sd15Stats{display:block;margin:5px 0;border:1px solid var(--line);border-radius:7px}
 #sd15Stats>summary{padding:8px;font-size:13px;color:var(--gold);cursor:pointer}
 #sd15Stats #stats{margin:4px!important}
 #sd14Extras #sd10Support{margin:4px!important}
 #mapWork8 .atlas-head>div:first-child{display:none}
 #mapWork8 .atlas-tools button{min-height:38px!important}
 #mapWork8 #sd14MapTools button{min-height:40px!important}
 #mapWork8 .atlas-frame{height:clamp(300px,48dvh,500px)!important}
 body.sd14-map-expanded #mapWork8 .atlas-frame{height:auto!important}
 body.sd14-map-expanded #sd15Stats{display:none!important}
}
@media(max-width:760px){#sd15Summary{font-size:12px;padding:6px 8px}body.sd14-map-expanded #sd15Summary{display:none!important}}
`;document.head.append(css);
const card=document.createElement('section');card.id='sd15Summary';card.hidden=true;card.setAttribute('aria-live','polite');const label=document.createElement('b'),msg=document.createElement('div'),more=document.createElement('button');more.textContent='작전 기록 보기';more.onclick=()=>{const wrap=$('sd14Details');if(wrap)wrap.open=true;const log=$('campaignLog');const fold=log.closest('details');if(fold)fold.open=true;log.scrollIntoView({block:'start'})};card.append(label,msg,more);$('sd10Command').after(card);
const compact=document.createElement('div');compact.id='sd15Compact';for(let i=0;i<4;i++)compact.append(document.createElement('span'));
const stats=$('stats');stats.before(compact);
const statFold=document.createElement('details');statFold.id='sd15Stats';const statLabel=document.createElement('summary');statLabel.textContent='국가 상세 현황 · 자원 · 승리 목표';statFold.append(statLabel);card.after(statFold);
const mq15=matchMedia('(max-width:760px)');
const moved=[[$('stats'),statFold],[$('sd10Support'),$('sd14Extras')],[$('sd10MapTools'),$('sd14Extras')],[$('tradeMap06')?.closest('label'),$('sd14Settings')]].filter(([e,to])=>e&&to).map(([e,to])=>{const anchor=document.createComment('original location');e.before(anchor);return {e,to,anchor}});
function layout(){for(const {e,to,anchor} of moved){if(mq15.matches){if(e.parentNode!==to)to.append(e)}else if(e.previousSibling!==anchor)anchor.after(e)}if(state&&!home09&&!battle&&section8==='map')requestAnimationFrame(()=>drawAtlas())}
mq15.addEventListener('change',layout);layout();
const updateHomeBase=updateHome09;updateHome09=function(){updateHomeBase();const b=document.querySelector('.home-status09 b');if(b)b.textContent='개발 버전 v0.9015'};updateHome09();
const signed=n=>n>0?'+'+n:String(n);
function refresh(){
 if(state&&!home09){const a=compact.children;a[0].textContent=SIDES[state.side]+' · '+startLabel104(Math.floor(date04()/100),date04()%100)+' · '+state.turn+'턴';a[1].textContent='자금 '+money(state.gold);a[2].textContent='연료 '+money(state.fuel);a[3].textContent='항구 '+ownCount()+'/'+portCount9()}
 card.hidden=!state||home09||!!battle||section8!=='map';if(card.hidden)return;
 const d=ops07(),p=d.pendingTurn15,l=d.lastTurn15,available=state.fleets.filter(f=>f.used!==state.turn&&shipsIn(f).length).length;
 if(p?.turn===state.turn&&!ended()){label.textContent='턴 종료 보류 · 예약 전투 처리 완료 후 재개';msg.textContent='아래 턴 종료를 눌러 나머지 예약 작전과 경제 처리를 진행하세요.';more.hidden=true;return}
 if(l?.turn===state.turn&&l.delta){const a=l.delta;label.textContent=state.turn+'턴 시작 · 직전 턴 순변동';msg.textContent='자금 '+signed(a.gold)+' · 연료 '+signed(a.fuel)+' · 군수 '+signed(a.stock)+' · 항구 '+signed(a.ports)+' · 함정 '+signed(a.ships)+'척';more.hidden=false}
 else{label.textContent='작전 준비';msg.textContent='행동 가능 '+available+'함대 · 정찰 후 출정 또는 예약 · 턴 종료 시 생산과 적군 행동 진행';more.hidden=true}
}
const renderBase=render;render=function(){renderBase();refresh()};
let lastClick=0;
$('endTurn').onclick=()=>{
 if(!state||home09||battle||ended()||Date.now()-lastClick<500)return;
 const t=state.turn,continuing=ops07().pendingTurn15?.turn===t;
 const idle=state.fleets.filter(f=>f.used!==t&&shipsIn(f).length).length;
 if(!continuing&&idle&&state.coach9!==false&&!confirm(idle+'개 함대가 아직 행동하지 않았습니다. 예약 작전을 포함해 턴을 종료할까요?\n예상 세입 +'+income()+'금 · 유지비 −'+upkeep02()+'금'))return;
 lastClick=Date.now();endTurn();lastClick=Date.now();
 if(battle)toast8(state.turn===t?'예약 공격 전투 · 복귀 후 턴 종료 재개':'방어전 발생 · '+state.turn+'턴');else if(state.turn>t)toast8(state.turn+'턴 시작');
};
refresh();
})();
