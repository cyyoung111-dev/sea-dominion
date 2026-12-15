/* v0.9056: optional, abstract arcade battle support orders. */
(()=>{
const kinds={repair:{label:'긴급 선체 복구',ap:2,stock:6},scan:{label:'추가 탐지권 확보',ap:1,stock:4}};
function availability(k,c){
 const q=kinds[k];if(!q)return '명령 없음';
 return c.blocked?'현재 실행 불가':c.used?'전투당 지원 명령 1회 사용 완료':c.ap<q.ap?'행동력 부족':c.stock<q.stock?'군수물자 부족':k==='repair'&&!c.repairable?'복구 가능한 손상 구획 없음':''
}
function repairs(ships){
 return ships.filter(s=>s.alive).flatMap(s=>s.hp.map((v,j)=>v>0&&v<s.max?{id:s.id,j,hp:v,max:s.max}:null).filter(Boolean)).sort((a,b)=>(a.hp/a.max-b.hp/b.max)||a.id-b.id||a.j-b.j)
}
function plan(k,id,j){
 const q=kinds[k],b=battle;if(!q||!b)return null;
 const candidates=repairs(b.own.ships.map(s=>({id:s.id,alive:total(s.hp)>0,hp:s.hp,max:SHIPS[s.k].armor+(s.upgrade||0)})));
 const target=k==='repair'?(id==null?candidates[0]:candidates.find(x=>x.id===id&&x.j===j)):null;
 const reason=availability(k,{blocked:b.done||b.deploy01||autoBattle01,used:!!b.support66,ap:b.ap,stock:state.stock,repairable:!!target});
 return {...q,k,target,candidates,ok:!reason,reason}
}
function apply(k,id,j){
 const p=plan(k,id,j);if(!p?.ok)return false;
 const b=battle;state.stock-=p.stock;b.ap-=p.ap;
 if(k==='repair'){const s=b.own.ships.find(x=>x.id===p.target.id);s.hp[p.target.j]++;b.support66={kind:k,round:b.round,stock:p.stock,ship:s.id,part:p.target.j};log(b.logs,p.label+' · '+SHIPS[s.k].name+' · 내구 +1')}
 else{b.sonar++;b.support66={kind:k,round:b.round,stock:p.stock};log(b.logs,p.label+' · 탐지권 +1')}
 afterOrder();return true
}
window.sd66Support={availability,repairs,plan,apply};
const valid=validate02;validate02=function(d){
 const x=valid(d),b=x.battle,p=b?.support66;if(p===undefined)return x;
 if(!p||!Object.hasOwn(kinds,p.kind)||!Number.isInteger(p.round)||p.round<1||p.round>b.round||p.stock!==kinds[p.kind].stock||b.deploy01)throw Error('전투 지원 저장 오류');
 if(p.kind==='repair'){const s=b.own.ships.find(s=>s.id===p.ship);if(!s||!Number.isInteger(p.part)||p.part<0||p.part>=s.hp.length)throw Error('전투 복구 기록 오류')}
 return x
};
const css=document.createElement('style');css.textContent='#sd66Support{margin:6px 0;padding:8px;background:#193441;border:1px solid #657d79}#sd66Support[hidden]{display:none!important}#sd66Support summary{min-height:40px;cursor:pointer;color:var(--gold);font-weight:bold}#sd66Support:not([open])>:not(summary){display:none!important}#sd66Support p{font-size:12px;line-height:1.45;margin:5px 0}#sd66Support select{width:100%;min-height:44px}#sd66Support button{width:100%;min-height:44px;text-align:left;white-space:normal;margin:3px 0}';document.head.append(css);
const box=document.createElement('details');box.id='sd66Support';box.hidden=true;$('sd60BattleReport').after(box);
let session=null,targetKey='';
function paint(){
 const b=battle;box.hidden=!b||!!b.deploy01;if(box.hidden)return;
 if(session!==b){session=b;box.open=false;targetKey=''}
 const used=b.support66;
 box.replaceChildren();const title=document.createElement('summary');title.textContent='전투 지원 · '+(used?'사용 완료':'전투당 1회 선택')+' · 군수 '+state.stock+'점';box.append(title);
 const note=document.createElement('p');note.textContent='게임 전용 지원 명령입니다. 두 명령 중 하나만 사용 가능하며 행동력과 보유 군수물자를 소비합니다. 파괴된 구획·격침된 함정은 복구할 수 없습니다.';box.append(note);
 if(used){const n=document.createElement('p');n.id='sd66Used';n.textContent=kinds[used.kind].label+' · '+used.round+'라운드 · 군수 '+used.stock+'점 소비';box.append(n);return}
 if(b.done){const n=document.createElement('p');n.textContent='지원 명령 미사용';box.append(n);return}
 const p=plan('repair'),picker=document.createElement('select');picker.id='sd66Target';picker.setAttribute('aria-label','복구 대상 구획');
 if(!p.candidates.length){picker.add(new Option('복구 가능한 손상 없음',''));picker.disabled=true}
 else for(const x of p.candidates){const s=b.own.ships.find(s=>s.id===x.id),key=x.id+':'+x.j;picker.add(new Option(SHIPS[s.k].name+' · 구획 '+(x.j+1)+' · '+x.hp+'/'+x.max,key))}
 if([...picker.options].some(o=>o.value===targetKey))picker.value=targetKey;else targetKey=picker.value;
 picker.onchange=()=>{targetKey=picker.value;paint()};box.append(picker);
 for(const k of Object.keys(kinds)){
  const [id,j]=targetKey.split(':').map(Number),q=k==='repair'&&targetKey?plan(k,id,j):plan(k);const button=document.createElement('button');button.type='button';button.dataset.sd66=k;button.disabled=!q.ok;button.textContent=q.label+' · '+q.ap+' AP / 군수 '+q.stock+'점'+(q.reason?' · '+q.reason:'');button.onclick=()=>{if(confirm(button.textContent+' · 지원 명령 사용?'))apply(k,q.target?.id,q.target?.j)};box.append(button)
 }
}
// Reconcile the completed battle with the actual surviving ships in the campaign.
function reconcile(rows){
 const lost=rows.filter(x=>!x.present),survivors=rows.filter(x=>x.present);
 return {total:rows.length,lost:lost.length,survivors:survivors.length,damaged:survivors.filter(x=>x.hp<x.max).length,hp:survivors.reduce((n,x)=>n+x.hp,0),max:survivors.reduce((n,x)=>n+x.max,0),repair:survivors.reduce((n,x)=>n+x.repair,0),localRepair:survivors.filter(x=>x.local).reduce((n,x)=>n+x.repair,0)}
}
function outcome(){
 const b=battle;if(!b?.done)return null;
 const rows=b.own.ships.map(s=>{
  const live=state.ships.find(x=>x.id===s.id&&SHIPS[x.k]?.side===state.side),f=live&&state.fleets.find(f=>f.id===live.fleet),i=live&&(f?.city??live.city);
  return {id:s.id,label:SHIPS[s.k].name,present:!!live,hp:live?total(live.hp):0,max:shipMax(live||s),repair:live?repairCost(live):0,local:!!live&&mine(i),city:live?i:null,fleet:f?.id??null}
 });
 const summary=reconcile(rows),f=state.fleets.find(f=>f.id===b.fleetId)||state.fleets.find(f=>rows.some(x=>x.present&&x.fleet===f.id))||state.fleets[0];
 return {rows,...summary,target:b.target,owner:state.cities[b.target].owner,win:b.win,retreat:b.retreat,round:b.round,fleet:f?.id??null,reserve:Math.max(0,prefs01().reserve),stock:state.stock,repairBudget:Math.max(0,state.gold-Math.max(0,prefs01().reserve))}
}
window.sd66Support.reconcile=reconcile;window.sd66Support.outcome=outcome;
function resultView(){
 const host=$('result');host.querySelector('#sd66AfterAction')?.remove();const o=outcome();if(!o)return;
 const section=document.createElement('section');section.id='sd66AfterAction';section.className='sd34Box';const h=document.createElement('h3');h.textContent='해전 결과 · 전력 재편';section.append(h);
 const p=document.createElement('p');p.id='sd66ResultSummary';p.textContent=name(o.target)+' · 현재 '+SIDES[o.owner]+' · '+o.round+'라운드 · 참가 '+o.total+'척 / 잔존 '+o.survivors+'척 / 손실 '+o.lost+'척 · 손상 '+o.damaged+'척';section.append(p);
 const cost=document.createElement('p');cost.textContent='전체 잔존함 수리 예상 '+money(o.repair)+'금 · 자국 항구에서 수리 가능 '+money(o.localRepair)+'금 · 예비자금 제외 '+money(o.repairBudget)+'금 · 군수 '+money(o.stock)+'점';section.append(cost);
 const ledger=document.createElement('details'),summary=document.createElement('summary');summary.textContent='참가 함정별 결과';ledger.append(summary);for(const x of o.rows){const line=document.createElement('p');line.dataset.sd66Outcome=x.id;line.textContent=x.label+' · '+(x.present?'내구 '+x.hp+'/'+x.max+' · '+name(x.city)+(x.repair?' · 수리 '+x.repair+'금':' · 수리 불필요'):'캠페인 전력에서 손실');ledger.append(line)}section.append(ledger);
 const go=document.createElement('button');go.type='button';go.id='sd66Recovery';go.textContent='해군 통합 관리에서 재편·정비';go.disabled=o.fleet===null||ended();go.onclick=()=>{if(!battle?.done)return;$('returnMap').click();if(battle||ended())return;if(state.fleets.some(f=>f.id===o.fleet))state.active=o.fleet;sectionSwitch8('fleet')};section.append(go);$('returnMap').before(section)
}
const rb=renderBattle;renderBattle=function(){rb();paint();resultView()};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9056'};updateHome09();
})();
