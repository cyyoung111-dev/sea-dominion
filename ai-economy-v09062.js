/* v0.9062: budget-aware civilian AI growth in the fictional campaign. */
(()=>{
function affordable(cash,price,reserve){return Number.isFinite(cash)&&Number.isFinite(price)&&Number.isFinite(reserve)&&price>=0&&cash-price>=Math.max(0,reserve)}
function pick(rows,ctx){
 if(ctx.turn%6!==0||ctx.blocked)return null;
 const floor=ctx.reserve+({easy:100,normal:75,hard:65,expert:55}[ctx.level]??75);
 return rows.filter(r=>r.safe&&r.order>=60&&r.damage<25&&!r.used&&r.value<r.cap&&affordable(ctx.cash,r.cost,floor))
 .sort((a,b)=>b.priority-a.priority||a.cost-b.cost||a.i-b.i||a.kind.localeCompare(b.kind))[0]??null
}
function repairPick(rows,ctx){if(ctx.turn%6!==0||ctx.blocked)return null;const floor=ctx.reserve+({easy:100,normal:75,hard:65,expert:55}[ctx.level]??75);if(ctx.cash-15<floor)return null;return rows.filter(r=>r.safe&&r.order>=40&&r.damage>=30&&!r.used).sort((a,b)=>b.priority-a.priority||b.damage-a.damage||a.i-b.i)[0]??null}
const reserve=k=>Math.max(0,window.sd40CashReserve?.(k)||0);
function canSpend(k,price,cash=state?.aiTreasury?.[k]||0){return affordable(cash,price,reserve(k))}
function plan(k){
 if(!state||battle||ended()||k===state.side||!nationOn9(k))return null;
 const d=eco06(),doctrine=sd49Doctrine(k),rows=[],repairs=[];
 for(const i of ownedPorts06(k)){
  const c=state.cities[i],x=d.cities[i],cap=profiles05[i].cap;
  const safe=!neighbors(i,k).some(j=>portOn9(j)&&state.cities[j].owner!==k&&relation(k,state.cities[j].owner)==='war');
  repairs.push({i,kind:'repair',safe,order:x.order,damage:x.damage,used:c.developed===state.turn||x.work===state.turn,cost:15,priority:(i===HOMES[k]?doctrine.home+5:0)+(['oil','steel','parts'].includes(specialty06(i))?4:0)+Math.floor(x.damage/10)});
  for(const kind of ['commerce','industry']){
   const priority=(kind==='commerce'?4+doctrine.trade*2:4+(doctrine.trade===0?4:0))+(i===HOMES[k]?2:0)+(kind==='commerce'&&specialty06(i)==='trade'?3:0)+(kind==='industry'&&['steel','parts'].includes(specialty06(i))?3:0);
   rows.push({i,kind,safe,order:x.order,damage:x.damage,used:c.developed===state.turn,value:c[kind],cap:Math.min(5,cap[kind]),cost:devCost(c,kind),priority})
  }
 }
 const ctx={turn:state.turn,cash:state.aiTreasury[k]||0,reserve:reserve(k),level:state.difficulty,blocked:state.ops07?.aiGrowth72?.[k]===state.turn};
 return repairPick(repairs,ctx)||pick(rows,ctx)
}
function invest(k){
 const p=plan(k);if(!p)return false;
 const c=state.cities[p.i];state.aiTreasury[k]-=p.cost;if(p.kind==='repair'){const x=eco06().cities[p.i];x.damage=Math.max(0,x.damage-15);x.work=state.turn}else c[p.kind]++;c.developed=state.turn;
 const d=ops07();(d.aiGrowth72??={})[k]=state.turn;
 log(state.logs,short03(k)+' · 공개 항구 경제 개발 · '+name(p.i)+' '+(p.kind==='repair'?'시설 복구':p.kind==='commerce'?'상업':'공업'));
 return true
}
window.sd72AIEconomy={affordable,pick,repairPick,canSpend,plan,invest};
const validate=validate02;validate02=function(d){
 const x=validate(d),s=x.state,a=s.ops07?.aiGrowth72;
 if(a!==undefined&&(!a||typeof a!=='object'||Array.isArray(a)||Object.keys(a).length>nations.length||Object.entries(a).some(([k,t])=>!nations.includes(k)||!Number.isInteger(t)||t<1||t>s.turn||t%6!==0)))throw Error('AI 경제 개발 기록 오류');return x
};
function paint(){
 if(!state||home09||building9||battle||section8!=='dip')return;
 const host=$('dipView');host.querySelector('#sd72EconomyNote')?.remove();
 const note=document.createElement('p');note.id='sd72EconomyNote';note.className='muted';note.textContent='AI 경제 운영: 기본 예비자금을 유지하며 보급·수리·지원 비용을 지출합니다. 6턴 단위의 경제 검토 시 충분한 잉여자금과 안정된 자국 항구가 있는 국가만 시설 복구 또는 상업·공업 개발을 최대 1회 수행합니다. 본토와 생산 거점의 피해 복구를 우선합니다. 적국 보유 자금은 표시하지 않습니다.';host.prepend(note)
}
const hq=renderHQ;renderHQ=function(){hq();paint()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const r=ss(...a);paint();return r};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9062'};updateHome09();
})();
