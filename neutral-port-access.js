/* Limited peaceful foreign port access. Not an alliance or territorial transfer. */
(()=>{
const duration=6,fee=40,supplyFee=12;
function eligible(s,i){if(!s||!Number.isInteger(i)||!s.cities[i]||(s.activePorts9&&!s.activePorts9.includes(i)))return false;const k=s.cities[i].owner;return nations.includes(k)&&k!==s.side&&(!s.activeNations9||s.activeNations9.includes(k))&&(s.diplomacy[pair(s.side,k)]||'peace')==='peace'}
function active(i){const a=state?.portAccess95?.[i];return !!a&&eligible(state,i)&&!ops07().embargo.includes(a.owner)&&a.owner===state.cities[i].owner&&a.until>state.turn}
function terms(i){const k=state?.cities?.[i]?.owner;const affinity=eligible(state,i)?sd27Affinity(state.side,k):null;const reason=!state||home09||building9||battle||ended()?'현재 실행 불가':!eligible(state,i)?'평화 관계의 참가국 항구 필요':ops07().embargo.includes(k)?'금수 해제 필요':active(i)?'이미 유효한 협정':affinity< -12?'우호도 −12 이상 필요':state.gold-fee<Math.max(0,prefs01().reserve)?'예비자금 부족':'';return {ok:!reason,reason,fee,affinity,until:(state?.turn||0)+duration,owner:k}}
function sign(i,quiet=false){const p=terms(i);if(!p.ok)return false;(state.portAccess95??={})[i]={owner:p.owner,until:p.until};state.gold-=fee;state.aiTreasury[p.owner]=(state.aiTreasury[p.owner]||0)+fee;log(state.logs,name(i)+' · 6턴 기항 협정 체결');if(!quiet){render();persist()}return true}
function supply(i){const f=state&&activeFleet();if(!f||f.city!==i||!active(i)||home09||building9||battle||ended()||f.used===state.turn||!shipsIn(f).length||f.supply>=3||state.gold-supplyFee<Math.max(0,prefs01().reserve))return false;state.gold-=supplyFee;state.aiTreasury[state.cities[i].owner]=(state.aiTreasury[state.cities[i].owner]||0)+supplyFee;f.supply++;f.used=state.turn;log(state.logs,name(i)+' · 민간 보급 1 / '+supplyFee+'금');render();persist();return true}
const activeFleet=()=>state.fleets.find(f=>f.id===state.active);
function guestShip(i,s){return !!state?.portAccess95?.[i]&&!alliedPort(i)&&SHIPS[s.k]?.side===state.side}
function evacuate(i){const ids=ownFleets(i).map(f=>f.id);if(!ids.length&&!cityShips(i).some(s=>guestShip(i,s)))return false;
 relocatePlayer(i);const ops=ops07();for(const id of ids){const f=state.fleets.find(f=>f.id===id);if(f)ops.tasks[id]={kind:'manual',target:f.city};else{delete ops.tasks[id];delete ops.cooldown[id]}for(const r of eco06().routes)if(r.escort===id)r.escort=null}
 log(state.logs,name(i)+' · 외국 기항 함대 긴급 철수');return true
}
function reconcile(){if(!state||battle)return false;let changed=false;for(const [key,a] of Object.entries(state.portAccess95||{})){const i=+key,k=state.cities[i]?.owner;if(k===state.side)continue;if(k!==a.owner||relation(state.side,k)==='war'){if(a.until>state.turn){a.until=state.turn;changed=true}if(!alliedPort(i))changed=evacuate(i)||changed}}return changed}
const cap=capture;capture=function(i,k){if(state?.cities[i]?.owner!==k){for(const a of Object.values(state?.ops07?.aiPortAccess96||{}))if(a.i===i)a.revoked=true}if(state?.portAccess95?.[i]&&state.cities[i].owner!==k&&!mine(i)){if(k!==state.side&&relation(state.side,k)!=='ally')evacuate(i);state.portAccess95[i].until=Math.min(state.portAccess95[i].until,state.turn)}return cap(i,k)};
const ai=aiAction;aiAction=function(){reconcile();return ai()};
const turn=endTurn;endTurn=function(){if(!state||battle||ended())return turn();reconcile();const result=turn();if(!battle&&reconcile()){render();persist()}return result};
function offerCandidates(){if(!state||battle||home09||building9||ended())return [];
 const nearby=new Set(state.fleets.filter(f=>shipsIn(f).length).flatMap(f=>neighbors(f.city)));const choices=[];
 for(const i of nearby){if(!eligible(state,i)||active(i))continue;const p=terms(i),x=eco06().cities[i],k=p.owner;if(!p.ok||p.affinity<20||x.damage>=40||x.order<60)continue;choices.push({i,k,affinity:p.affinity,priority:sd49Doctrine(k).trade+state.cities[i].commerce,active:true,affordable:true,embargo:false,relation:'peace',kind:'access'})}
 return choices.sort((a,b)=>b.affinity-a.affinity||b.priority-a.priority||a.i-b.i)
}
const validate=validate02;validate02=function(d){const x=validate(d),v=x.state.portAccess95;if(v!==undefined){if(!v||typeof v!=='object'||Array.isArray(v)||Object.entries(v).some(([i,a])=>!/^\d+$/.test(i)||String(+i)!==i||!x.state.cities[+i]||!a||!nations.includes(a.owner)||a.owner===x.state.side||!Number.isInteger(a.until)||a.until<1||a.until>x.state.turn+duration))throw Error('기항 협정 저장 오류')}return x};
// Keep the departure restriction even after expiry or withdrawal, until the fleet leaves.
const prior=launchError;launchError=function(i){const f=state&&activeFleet();if(f&&state.portAccess95?.[f.city]&&!alliedPort(f.city)&&!friendly(i))return '외국 기항지에서 공격 불가 · 자국 또는 동맹항으로 이동';return prior(i)};
const renderBase=renderMap;renderMap=function(){renderBase();if(!state||home09||building9||battle)return;const i=selectedCity;if(!eligible(state,i))return;const host=$('cityDetail');if(!host)return;host.querySelector('#sd95PortAccess')?.remove();const panel=document.createElement('section');panel.id='sd95PortAccess';const p=terms(i),title=document.createElement('p');title.textContent=active(i)?'기항 협정 · '+(state.portAccess95[i].until-state.turn)+'턴 남음':'비교전국 기항 협정 · 6턴 / '+fee+'금';panel.append(title);const b=document.createElement('button');b.textContent=active(i)?'민간 보급 +1 · '+supplyFee+'금':'기항 협정 체결'+(p.reason?' · '+p.reason:'');const f=activeFleet();b.disabled=active(i)?!f||f.city!==i||f.used===state.turn||f.supply>=3||state.gold-supplyFee<Math.max(0,prefs01().reserve):!p.ok;b.onclick=()=>{if(active(i))supply(i);else sign(i)};panel.append(b);const n=document.createElement('small');n.textContent='항구 소유권·동맹·본토 보급망은 변경되지 않습니다. 전쟁 또는 소유권 변경 시 이용 중단. 기항지에서 공격 출정 및 탄약 보충 불가. 만료 뒤에는 자국·동맹항 또는 유효한 기항지로 이동해야 합니다.';panel.append(n);host.prepend(panel)};
// Independent AI logistics contracts. Services reach only the buyer’s own adjacent port;
// no foreign basing, allied territorial credit, player balance, or relationship mutation.
const aiLedger=s=>s.ops07?.aiPortAccess96;
const aiReserve=k=>Math.max(0,window.sd40CashReserve?.(k)||0);
const aiNation=k=>nations.includes(k)&&k!==state.side&&nationOn9(k);
const aiHost=(k,i,h)=>aiNation(k)&&aiNation(h)&&k!==h&&portOn9(i)&&state.cities[i]?.owner===h&&relation(k,h)==='peace';
const aiOpen=(h,i)=>{
 const x=eco06().cities[i];
 return x.order>=60&&x.damage<40&&!strat04().blocks.some(b=>b.k===h&&b.r===theaterOf(i)&&blockActive04(b))&&
  !neighbors(i,h).some(j=>portOn9(j)&&relation(h,state.cities[j].owner)==='war'&&state.cities[j].owner!=='neutral');
};
const aiCanSettle=(k,h,cost)=>{
 const buyer=state.aiTreasury[k],host=state.aiTreasury[h]??0;
 return Number.isFinite(buyer)&&Number.isFinite(host)&&host>=0&&host+cost<=500&&buyer-cost>=aiReserve(k)
};
function aiNeeds(k,ports){
 const out=[];
 for(const i of ports){
  if(!portOn9(i)||state.cities[i]?.owner!==k)continue;
  const dock=eco06().cities[i],adjacent=neighbors(i,k),threat=adjacent.filter(j=>portOn9(j)&&state.cities[j].owner!=='neutral'&&relation(k,state.cities[j].owner)==='war').length;
  if(!threat)continue;
  const doctrine=sd49Doctrine(k),priority=threat+(i===HOMES[k]?doctrine.home*3:doctrine.region);
  // The existing capture resolver already inflicts infrastructure damage.
  // A paid emergency repair cannot repeat the same port work or keep repairing minor wear.
  if(dock.damage>=18&&dock.order>=35&&dock.work!==state.turn)
   out.push({kind:'dock',i,adjacent,repair:Math.min(6,dock.damage),score:Math.min(20,dock.damage)+priority});
  if(dock.damage>=40)continue;
  for(const ship of cityShips(i)){
   if(SHIPS[ship.k]?.side!==k||!total(ship.hp))continue;
   const max=SHIPS[ship.k].armor+(ship.upgrade||0),damage=shipMax(ship)-total(ship.hp);
   const segment=ship.hp.findIndex(h=>h>0&&h<max);
   if(segment<0||damage<2)continue;
   out.push({kind:'ship',i,ship,segment,adjacent,score:Math.min(20,damage)*2+priority});
  }
 }
 return out
}
function aiPlan(k,ports,allowNew=true){
 if(!state||battle||ended()||!aiNation(k)||!Number.isFinite(state.aiTreasury[k])||state.aiTreasury[k]-supplyFee<aiReserve(k))return null;
 const ledger=aiLedger(state),prior=ledger?.[k],valid=prior&&!prior.revoked&&prior.until>state.turn&&aiHost(k,prior.i,prior.owner);
 // A canceled/expired contract never bypasses the per-turn service limit.
 if(prior?.last===state.turn||(!valid&&!allowNew))return null;
 const needs=aiNeeds(k,ports??ownedPorts06(k));
 if(!needs.length)return null;
 const candidates=[],open=new Map();
 for(const need of needs){
  for(const i of valid?[prior.i]:need.adjacent){
   const h=state.cities[i]?.owner;
   if(!aiHost(k,i,h)||!need.adjacent.includes(i)||!aiCanSettle(k,h,valid?supplyFee:fee+supplyFee))continue;
   if(!open.has(i))open.set(i,aiOpen(h,i));
   if(!open.get(i))continue;
   if(!valid){
    const trade=sd49Doctrine(h).trade,affinity=sd27Affinity(k,h);
    if(!Number.isFinite(affinity)||affinity<22-4*trade)continue;
    if(Object.entries(ledger||{}).some(([guest,a])=>guest!==k&&!a.revoked&&a.i===i&&a.until>state.turn&&aiHost(guest,i,a.owner)))continue
   }
   candidates.push({...need,port:i,host:h,cost:valid?supplyFee:fee+supplyFee,sign:!valid,
     priority:need.score+sd49Doctrine(h).trade*2+state.cities[i].commerce})
  }
 }
 return candidates.sort((a,b)=>b.priority-a.priority||a.port-b.port||a.i-b.i||(a.ship?.id??0)-(b.ship?.id??0))[0]??null
}
function aiTick(k,ports,allowNew=true){
 if(state&&!battle){const prior=aiLedger(state)?.[k];if(prior&&!aiHost(k,prior.i,prior.owner))prior.revoked=true}
 const p=aiPlan(k,ports,allowNew);if(!p)return false;
 const ledger=ops07().aiPortAccess96??={};
 if(p.sign)ledger[k]={i:p.port,owner:p.host,until:state.turn+duration,last:state.turn};
 else ledger[k].last=state.turn;
 state.aiTreasury[k]-=p.cost;state.aiTreasury[p.host]=(state.aiTreasury[p.host]||0)+p.cost;
 if(p.kind==='dock'){const x=eco06().cities[p.i];x.damage-=p.repair;x.work=state.turn}
 else p.ship.hp[p.segment]++;
 const service=p.kind==='dock'?'항만 응급 복구':'민간 보급';
 log(state.logs,SIDES[k]+' · '+SIDES[p.host]+' '+name(p.port)+' 기항 협정'+(p.sign?' 체결 · ':' · ')+service);
 return true
}
// Existing support is serviced on the normal AI clock, independent of the
// rotating diplomacy budget; large maps cannot starve a paid six-turn contract.
function aiResupply(){
 if(!state||battle)return 0;
 let n=0;
 for(const [k,a] of Object.entries(aiLedger(state)||{}))if(!a.revoked&&a.until>state.turn&&aiTick(k,undefined,false))n++;
 return n
}
function validAiLedger(s){
 const a=aiLedger(s);
 if(a===undefined)return true;
 return !!a&&typeof a==='object'&&!Array.isArray(a)&&Object.keys(a).length<=nations.length-1&&Object.entries(a).every(([guest,x])=>
  nations.includes(guest)&&guest!==s.side&&!!x&&typeof x==='object'&&!Array.isArray(x)&&
  Number.isInteger(x.i)&&!!s.cities[x.i]&&nations.includes(x.owner)&&x.owner!==guest&&x.owner!==s.side&&
  Number.isInteger(x.until)&&Number.isInteger(x.last)&&x.last>=1&&x.last<=s.turn&&x.last<x.until&&x.until<=x.last+duration&&(x.revoked===undefined||x.revoked===true))
}
const aiValidate=validate02;validate02=function(d){const x=aiValidate(d);if(!validAiLedger(x.state))throw Error('AI 기항 협정 저장 오류');return x};
window.sdPortAccess={active,eligible,terms,sign,supply,guestShip,reconcile,offerCandidates,aiTick,aiPlan,aiResupply,validAiLedger};
})();
