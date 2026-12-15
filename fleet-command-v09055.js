/* v0.9055: national fleet administration, consolidated budgets and manual selection. */
(()=>{
function allocate(rows,budget,stock){
 let cash=Math.max(0,budget),supplies=Math.max(0,stock);const actions=[];
 const sorted=rows.slice().sort((a,b)=>Number(b.supply===0)-Number(a.supply===0)||a.health-b.health||a.id-b.id);
 for(const r of sorted){
  if(r.needSupply&&r.supplyAllowed&&r.supplyGold<=cash&&r.supplyStock<=supplies){actions.push({id:r.id,kind:'supply',cost:r.supplyGold,stock:r.supplyStock});cash-=r.supplyGold;supplies-=r.supplyStock}
  if(r.local)for(const repair of r.repairs){if(repair.cost>cash)continue;actions.push({id:r.id,kind:'repair',ship:repair.id,cost:repair.cost,stock:0});cash-=repair.cost}
 }
 return {actions,cost:Math.max(0,budget)-cash,stock:Math.max(0,stock)-supplies,cash,supplies}
}
function overview(){
 if(!state||battle||ended())return null;
 const budget=Math.max(0,state.gold-Math.max(0,prefs01().reserve)),rows=state.fleets.map(f=>{
  const p=sd65Readiness(f),crew=sd64Crew.plan(f),ss=p.ss,hp=ss.reduce((n,s)=>n+total(s.hp),0),max=ss.reduce((n,s)=>n+shipMax(s),0);
  return {id:f.id,city:f.city,ships:ss.length,hp,max,health:max?Math.round(100*hp/max):0,ammo:ss.reduce((n,s)=>n+(s.ammo??ammoMax(s)),0),ammoMax:ss.reduce((n,s)=>n+ammoMax(s),0),supply:f.supply,local:p.local,linked:p.linked,used:!p.idle,needSupply:p.need,supplyAllowed:p.linked||p.emergency,supplyGold:p.supplyGold,supplyStock:p.supplyStock,repairs:p.damaged.map(s=>({id:s.id,cost:repairCost(s)})).sort((a,b)=>a.cost-b.cost||a.id-b.id),spares:p.spare.length,queued:state.queue.filter(q=>q.city===f.city).length,legal:p.destinations.length,crew:crew.summary}
 });
 return {rows,budget,stock:state.stock,estimate:allocate(rows,budget,state.stock),repairNeed:rows.filter(r=>r.local).reduce((n,r)=>n+r.repairs.reduce((x,s)=>x+s.cost,0),0),supplyNeed:rows.filter(r=>r.needSupply&&r.supplyAllowed).reduce((n,r)=>n+r.supplyStock,0)}
}
window.sd65FleetCommand={allocate,overview};
const css=document.createElement('style');css.textContent='#sd65Command{background:#193441;border:1px solid #657d79;padding:8px;margin:6px 0}#sd65Command summary{min-height:42px;cursor:pointer;color:var(--gold);font-weight:bold}#sd65Command:not([open])>:not(summary){display:none!important}#sd65Command .sd65Rows{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:6px}#sd65Command .sd65Card{padding:7px;background:#274650;min-width:0}#sd65Command .sd65Card b,#sd65Command .sd65Card small{display:block;overflow-wrap:anywhere}#sd65Command button{min-height:44px;width:100%;white-space:normal;text-align:left;margin-top:4px}#sd65Command p{font-size:12px;line-height:1.5;margin:5px 0}#sd65Command [aria-current="true"]{border:1px solid #dfc68a}';document.head.append(css);
let opened=false,session=null;
function paint(){
 if(!state||building9||home09||battle||section8!=='fleet')return;const host=$('fleetView');host.querySelector('#sd65Command')?.remove();const o=overview();if(!o)return;
 if(session!==state){session=state;opened=false}
 const box=document.createElement('details');box.id='sd65Command';box.open=opened;box.ontoggle=()=>{opened=box.open};const title=document.createElement('summary');title.textContent='해군 통합 관리 · '+o.rows.length+'개 함대 · 행동 가능 '+o.rows.filter(r=>!r.used&&r.ships).length;box.append(title);
 const line=document.createElement('p');line.id='sd65Budget';line.textContent='예비자금 제외 '+money(o.budget)+'금 · 군수 '+o.stock+'점 / 수리 필요 '+money(o.repairNeed)+'금 · 보급 필요 '+o.supplyNeed+'점. 현재 자금·물자 내 정비 예상 '+money(o.estimate.cost)+'금 / 군수 '+o.estimate.stock+'점';box.append(line);
 const note=document.createElement('p');note.className='muted';note.textContent='전국 정비 예산의 단순 추정이며 명령을 자동 실행하지 않습니다. 보급 부족 함대와 내구도 낮은 함대를 먼저 계산합니다. 실제 비용과 가능 여부는 개별 함대의 명령 시점에 다시 판정합니다.';box.append(note);
 const grid=document.createElement('div');grid.className='sd65Rows';for(const r of o.rows){const card=document.createElement('div');card.className='sd65Card';card.dataset.sd65Fleet=r.id;card.setAttribute('aria-current',String(state.active===r.id));const h=document.createElement('b');h.textContent='제'+r.id+'함대 · '+name(r.city);const p=document.createElement('small');p.textContent=r.ships+'척 · 내구 '+r.health+'% · 탄약 '+r.ammo+'/'+r.ammoMax+' · 보급 '+r.supply+'/3';const q=document.createElement('small');q.textContent=(r.used?'행동 완료':r.legal?'이동 후보 '+r.legal+'곳':'현재 이동 후보 없음')+' · '+(r.linked?'보급 연결':r.supplyAllowed?'현지 보급 가능':'보급 단절');const c=document.createElement('small');c.textContent='승조원 피로 '+r.crew.fatigue+' · 예비 '+r.spares+'척 · 건조 '+r.queued+'척';card.append(h,p,q,c);const action=document.createElement('button');action.type='button';action.dataset.sd65Select=r.id;action.textContent='함대 상세 관리';action.onclick=()=>{if(!state.fleets.some(f=>f.id===r.id))return;state.active=r.id;sectionSwitch8('fleet');$('sd31Ready')?.scrollIntoView({block:'nearest'})};card.append(action);grid.append(card)}box.append(grid);host.prepend(box)
}
const hq=renderHQ;renderHQ=function(){hq();paint()};
const ss=sectionSwitch8;sectionSwitch8=function(...a){const r=ss(...a);paint();return r};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9055'};updateHome09();
})();
