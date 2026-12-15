/* v0.9034: meaningful peaceful-turn choices in the existing economy workspace. */
(()=>{
const reserve=()=>Math.max(0,prefs01().reserve);
const resources=['steel','food','oil','parts'];
let selected=null,lastState=null;
function affordable(n){return state.gold-n>=reserve()}
function project(i,k){
 if(!state||battle||ended()||!state.cities[i]||!portOn9(i)||!mine(i))return null;
 const c=state.cities[i],x=eco06().cities[i],cap=profiles05[i].cap;
 if(k==='repair')return {cost:15,ok:x.damage>0&&x.work!==state.turn&&affordable(15),desc:'시설 피해 '+x.damage+'% → '+Math.max(0,x.damage-15)+'%'};
 if(k==='fort'){const limit=Math.min(3,cap.port-1);return {cost:35,ok:x.fort<limit&&x.damage<40&&x.work!==state.turn&&eco06().res.parts>=8&&affordable(35),desc:'방어 '+x.fort+'/'+limit+' · 부품 8'}}
 if(!['commerce','industry','port'].includes(k))return null;
 const cost=devCost(c,k);return {cost,ok:c[k]<cap[k]&&c.developed!==state.turn&&x.damage<40&&affordable(cost),desc:c[k]+'/'+cap[k]+(c.developed===state.turn?' · 이번 턴 개발 완료':x.damage>=40?' · 피해 복구 필요':'')};
}
function act(i,k){const q=project(i,k);if(!q?.ok)return false;const before=state.gold;if(k==='repair'){if(!repairCity06(i))return false;log(state.logs,name(i)+' 시설 복구')}else if(k==='fort'){if(!fortCity06(i))return false;log(state.logs,name(i)+' 방어시설 강화')}else develop(i,k);if(state.gold===before)return false;render();persist();drawEco06();return true}
function forecast(){const d=eco06(),ports=ownedPorts06(state.side),net=Object.fromEntries(resources.map(k=>[k,0]));for(const i of ports){const p=production06(i);for(const k of resources)net[k]+=p[k];net.food-=Math.max(1,Math.ceil(Math.log10(d.cities[i].pop)-3))}
 net.oil-=sdRefinery.plan().capacity;net.parts-=6;return net}

// Estimates use only existing visible game rules, not real-world quantities or hidden fleet information.
function tradeNeed(stock,domestic,inbound,outbound,target=100,floor=40){
 const balance=domestic+inbound-outbound,projected=stock+balance;
 const trigger=Math.min(target,Math.max(floor+10,Math.ceil(target*.5))),warning=Math.ceil(target*.85);
 const buy=Math.max(0,Math.min(20,Math.floor(target-stock-inbound),Math.ceil(Math.max(trigger-projected,balance<0&&projected<warning?-balance:0))));
 const sell=buy?0:Math.max(0,Math.min(20,Math.floor(stock-Math.max(target,floor)-outbound),Math.floor(balance)));
 return {stock,domestic,inbound,outbound,balance,projected,buy,sell,target,floor}
}
window.sd55TradeNeed=tradeNeed;
function resourcePlan(){
 const d=eco06(),net=forecast(),flows=Object.fromEntries(resources.map(r=>[r,{inbound:0,outbound:0}]));
 for(const r of d.routes){if(r.paused39||!flows[r.r])continue;const st=routeStatus06(r);if(!st.path)continue;
  if(r.dir==='buy')flows[r.r].inbound+=r.qty;else flows[r.r].outbound+=r.qty
 }
 const policy=window.sd76Trade?.policy();return resources.map(r=>({r,...tradeNeed(d.res[r],net[r],flows[r].inbound,flows[r].outbound,policy?.target[r]??100,policy?.floor[r]??40)}))
}
window.sd55ResourcePlan=resourcePlan;
function opportunities(){const d=eco06(),ports=ownedPorts06(state.side),offers=[];if(d.routes.length>=d.convoys)return offers;
 const countries=(state.activeNations9||nations).filter(k=>k!==state.side&&['ally','peace','truce'].includes(relation(state.side,k))&&!ops07().embargo.includes(k));
 const committed=d.routes.filter(x=>!x.paused39&&x.dir==='buy'&&routePath06(x.a,x.b,x.k)).reduce((n,x)=>n+x.qty*Math.ceil(({steel:3,food:2,oil:4,parts:4}[x.r]||4)*1.5),0);
 const buffer=(window.sd76Trade?.policy().buffer||0)*upkeep02();const cash=Math.max(0,state.gold-reserve()-buffer-committed);
 for(const p of resourcePlan()){const r=p.r,dir=p.buy?'buy':p.sell?'sell':null;if(!dir)continue;
 const qty=dir==='buy'?Math.min(p.buy,Math.floor(cash/Math.ceil(({steel:3,food:2,oil:4,parts:4}[r])*1.5))):p.sell;if(qty<1)continue;
 let best=null;
 for(const k of countries){const a=ports.includes(HOMES[state.side])?HOMES[state.side]:ports[0];if(a===undefined)continue;for(const b of ownedPorts06(k)){if(d.routes.some(x=>x.a===a&&x.b===b&&x.r===r&&x.dir===dir))continue;const st=routeStatus06({a,b,k,escort:null});if(!st.path)continue;const price=price06(r,k),delivery=qty-st.risk*Math.ceil(qty/2),score=dir==='buy'?delivery/(qty*price):delivery*price;
 const offer={a,b,k,r,dir,qty,price,risk:st.risk,score,delivery,priority:dir==='buy'?1000+Math.max(0,Math.min(p.target,Math.max(p.floor+10,Math.ceil(p.target*.5)))-p.projected)*10+Math.max(0,-p.balance):p.sell*price};if(!best||offer.score>best.score)best=offer}}
 if(best)offers.push(best);
 }const saving=!!state.national30?.gold&&state.gold<state.national30.gold;
 return offers.sort((a,b)=>(saving?Number(b.dir==='sell')-Number(a.dir==='sell'):0)||b.priority-a.priority||b.score-a.score).slice(0,3)}
function tradePlanView(){
 const box=document.createElement('details');box.id='sd55ResourcePlan';box.className='sd34Box';const h=document.createElement('summary');h.textContent='자원 수급 분석 · 생산·교역 의존도';box.append(h);
 const fmt=(r,n)=>window.sd54Units?sd54Units.amount(r,n):money(n)+'점';
 for(const p of resourcePlan()){const row=document.createElement('p');row.dataset.sd55Resource=p.r;row.textContent=RES06[p.r]+' · 국내 순생산 '+(p.domestic>=0?'+':'')+fmt(p.r,p.domestic)+' · 수입 약정 '+fmt(p.r,p.inbound)+' / 수출 약정 '+fmt(p.r,p.outbound)+' · '+(p.buy?'추가 수입 검토':p.sell?'잉여 수출 검토':p.balance<0?'비축량 감소 예상':'수급 유지');box.append(row)}
 const note=document.createElement('small');note.textContent='선택한 국가 비축 정책을 반영한 추천입니다. 계약 전량 이행 가정의 단순 전망입니다. 실제 손실·재고·비축 보호·예산 제약으로 달라질 수 있습니다. 기존 계약을 자동으로 변경하지 않습니다.';box.append(note);return box
}
function contract(o){if(!state||battle||ended()||!opportunities().some(x=>x.a===o.a&&x.b===o.b&&x.k===o.k&&x.r===o.r&&x.dir===o.dir&&x.qty===o.qty))return false;if(!addRoute06(o.a,o.b,o.k,o.r,o.dir,o.qty,null))return false;prefs01().tradeGuard11=true;log(state.logs,'교역 계약 · '+name(o.a)+' / '+name(o.b)+' · '+RES06[o.r]);render();persist();drawEco06();return true}

// Local civil investment for peaceful-turn choices: existing city work slot, resource and treasury constraints.
const civilKinds={
 relief:{label:'민생 지원',gold:25,food:8,parts:0,morale:12,order:0},
 services:{label:'행정 정비',gold:30,food:0,parts:4,morale:0,order:14},
 recovery:{label:'민간 재건',gold:40,food:4,parts:6,morale:7,order:8}
};
function civilPlan(i,k){
 const q=civilKinds[k];if(!q||!state||battle||ended()||!portOn9(i)||!mine(i))return null;
 const d=eco06(),x=d.cities[i],c=state.cities[i],bonus=c.governor==null?0:Math.max(0,Math.min(3,Math.floor((window.sd58Staff?.effective(c.governor,'politics')??PEOPLE[c.governor]?.politics??0)/25)));
 const morale=Math.min(100,x.morale+(q.morale?q.morale+bonus:0)),order=Math.min(100,x.order+(q.order?q.order+bonus:0));
 const reason=x.work===state.turn?'이번 턴 시설·민생 명령 완료':state.gold-q.gold<reserve()?'예비 자금 부족':d.res.food<q.food||d.res.parts<q.parts?'물자 부족':morale===x.morale&&order===x.order?'현재 민심·치안 충분':'';
 return {i,k,...q,morale,order,fromMorale:x.morale,fromOrder:x.order,ok:!reason,reason,shortfall:!!state.national30?.gold&&state.gold-q.gold<state.national30.gold}
}
window.sd53CivilPlan=civilPlan;
function civilApply(i,k){
 const p=civilPlan(i,k);if(!p?.ok)return false;
 const d=eco06(),x=d.cities[i];state.gold-=p.gold;d.res.food-=p.food;d.res.parts-=p.parts;x.morale=p.morale;x.order=p.order;x.work=state.turn;window.sd61RecordCivil?.(i);
 log(state.logs,name(i)+' · '+p.label+' · '+p.gold+'금');render();persist();drawEco06();return true
}
window.sd53CivilApply=civilApply;
function civilView(i){
 const b=box('민생·행정 투자');b.id='sd53Civil';
 const note=document.createElement('p');note.className='muted';note.textContent='민심·치안 회복은 생산과 세입 기반을 지킵니다. 총독 실효 정치력 보너스 적용 · 시설 복구·방어 강화와 같은 항구 작업 한도 공유 · 명령은 선택한 항구에만 적용';b.append(note);
 const grid=document.createElement('div');grid.className='sd34Grid';
 for(const k of Object.keys(civilKinds)){const p=civilPlan(i,k);if(!p)continue;const btn=document.createElement('button');btn.type='button';btn.dataset.sd53=k;btn.disabled=!p.ok;
 const title=document.createElement('b');title.textContent=p.label;
 const info=document.createElement('small');info.textContent=p.gold+'금'+(p.food?' · 식량 '+p.food:'')+(p.parts?' · 부품 '+p.parts:'')+' · 민심 '+p.fromMorale+' → '+p.morale+' / 치안 '+p.fromOrder+' → '+p.order+(p.reason?' · '+p.reason:'')+(p.shortfall?' · 엔딩 목표 자금 미달 예상':'');
 btn.append(title,info);btn.onclick=()=>{if(confirm(title.textContent+' · '+info.textContent+' · 실행하시겠습니까?'))civilApply(i,k)};grid.append(btn)}
 b.append(grid);return b
}
const css=document.createElement('style');css.textContent=`
.sd34Box{border:1px solid #657d79;background:#193441;padding:8px;margin:6px 0}.sd34Box h3{margin:0 0 5px;color:var(--gold)}.sd34Grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(135px,1fr));gap:5px;margin-top:6px}.sd34Grid button{text-align:left;min-height:46px;white-space:normal}.sd34Grid small{display:block;line-height:1.35}.sd34Box select{width:100%;min-width:0;max-width:100%}.sd34Forecast{display:grid;grid-template-columns:repeat(auto-fit,minmax(72px,1fr));gap:4px}.sd34Forecast div{background:#274650;padding:5px;font-size:12px}.sd34Forecast b{display:block}.sd34Box .sd28Icon{width:25px;height:16px}.sd34Row{display:flex;gap:5px;flex-wrap:wrap}.sd34Row span{font-size:12px}.sd34Positive{color:#6bd4a5}.sd34Negative{color:#ff9188}
`;document.head.append(css);
function box(title){const el=document.createElement('section');el.className='sd34Box';const h=document.createElement('h3');h.textContent=title;el.append(h);return el}
function developmentProgram(){
 const g=state.national30,p=g?.program61,status=window.sd61Program?.();if(!p||!status)return null;
 const b=box('국가 발전 계획 · '+status.count+'/'+status.target);b.id='sd61Program';
 const note=document.createElement('p');note.className='muted';note.textContent='다섯 과제 중 '+status.target+'개 선택 달성. 기존 본토·재정·상업 목표도 충족해야 합니다. 같은 과제를 반복해도 중복 인정되지 않습니다.';b.append(note);
 const missing=k=>!status.rows.find(x=>x.k===k)?.ok,ports=p.ports.filter(x=>mine(x.i)&&portOn9(x.i)),choices=[];
 for(const x of ports)for(const k of ['commerce','industry','port','fort']){
  const type=k==='fort'?'defense':'development';if(!missing(type))continue;
  const q=project(x.i,k);if(q?.ok)choices.push({type,i:x.i,k,cost:q.cost,label:name(x.i)+' · '+({commerce:'상업 개발',industry:'공업 개발',port:'군항 개발',fort:'방어 강화'}[k]),run:()=>act(x.i,k)})
 }
 if(missing('civil'))for(const i of ownedPorts06(state.side))for(const k of Object.keys(civilKinds)){const q=civilPlan(i,k);if(q?.ok)choices.push({type:'civil',i,k,cost:q.gold,label:name(i)+' · '+q.label,run:()=>civilApply(i,k)})}
 if(missing('trade')&&state.gold>=reserve()+20)for(const k of (state.activeNations9||nations)){if(k===state.side||!ownedPorts06(k).length||!['ally','peace','truce'].includes(relation(state.side,k))||ops07().embargo.includes(k)||ops07().treaties.some(x=>x.k===k))continue;choices.push({type:'trade',cost:20,label:short03(k)+' · 무역 협정',run:()=>{if(state.gold<reserve()+20||ended()||battle||!treaty07(k,'trade'))return false;render();persist();drawEco06();return true}})}
 for(const row of status.rows){const line=document.createElement('div');line.dataset.sd61Track=row.k;line.style.cssText='padding:5px 0;border-top:1px solid var(--line)';const label=document.createElement('b');label.textContent=(row.ok?'완료 · ':'미완료 · ')+row.label;line.append(label);
  const q=choices.filter(x=>x.type===row.k).sort((a,b)=>a.cost-b.cost||((a.i===g.home?0:1)-(b.i===g.home?0:1)))[0];
  if(!row.ok&&!ended()&&q){const btn=document.createElement('button');btn.type='button';btn.dataset.sd61Action=row.k;btn.style.cssText='display:block;width:100%;min-height:44px;text-align:left;white-space:normal';btn.textContent=q.label+' · '+q.cost+'금';btn.onclick=()=>{if(confirm(btn.textContent+' 실행?'))q.run()};line.append(btn)}
  else if(!row.ok&&!ended()&&row.k==='staff'){const btn=document.createElement('button');btn.type='button';btn.dataset.sd61Action='staff';btn.textContent='인사 본부에서 교육·승진';btn.onclick=()=>sectionSwitch8('people');line.append(btn)}
  else if(!row.ok){const n=document.createElement('small');n.textContent=' · 현재 조건에 맞는 명령 없음';line.append(n)}
  b.append(line)
 }return b
}
function renderEconomy(){if(!state||building9||home09||battle)return;const pane=$('ecoPane06');if(!pane)return;const ports=ownedPorts06(state.side);if(!ports.length)return;
 if(lastState!==state){lastState=state;selected=HOMES[state.side]}
 if(!ports.includes(selected))selected=ports[0];
 if(ecoTab06==='cities'){
 const b=box('항구 내정 · 직접 명령');b.id='sd34City';const select=document.createElement('select');select.id='sd34Port';select.setAttribute('aria-label','관리 항구');for(const i of ports)select.add(new Option(name(i),i));select.value=String(selected);select.onchange=e=>{selected=+e.target.value;drawEco06()};b.append(select);
 const i=selected,x=eco06().cities[i],c=state.cities[i],s=document.createElement('p');s.textContent='민심 '+x.morale+' · 치안 '+x.order+' · 예상 항구 세입 '+baseYield05(i)+'금 · '+(c.governor==null?'총독 공석':PEOPLE[c.governor].name)+' · 최소 자금 '+reserve()+'금 보호';b.append(s);
 const grid=document.createElement('div');grid.className='sd34Grid';for(const [k,title,ic] of [['commerce','상업 개발','eco'],['industry','공업 개발','yard'],['port','군항 개발','fleet'],['repair','시설 복구','yard'],['fort','방어 강화','ops']]){const q=project(i,k);if(!q)continue;const btn=document.createElement('button');btn.type='button';btn.dataset.sd34=k;btn.disabled=!q.ok;btn.innerHTML=window.sd28Icon(ic)+'<b>'+title+'</b><small>'+q.cost+'금 · '+html8(q.desc)+'</small>';btn.onclick=()=>act(i,k);grid.append(btn)}b.append(grid);pane.prepend(b,civilView(i));const agenda=developmentProgram();if(agenda)pane.prepend(agenda)
 }else if(ecoTab06==='trade'){
 const b=box('교역 전망 · 내정 전략');b.id='sd34Trade';const net=forecast(),d=eco06(),tiles=document.createElement('div');tiles.className='sd34Forecast';for(const r of resources){const el=document.createElement('div');el.innerHTML='<small>'+RES06[r]+' '+d.res[r]+'</small><b class="'+(net[r]<0?'sd34Negative':'sd34Positive')+'">'+(net[r]>=0?'+':'')+net[r]+'</b>';tiles.append(el)}b.append(tiles);const note=document.createElement('p');note.className='muted';note.textContent='자체 생산·소비 추정 (교역·손실·상한 제외) · 최소 자금 '+reserve()+'금 · 추천 계약 체결 시 기존 비축 보호 적용';b.append(note);
 const ref=sdRefinery.plan(),fuel=document.createElement('p');fuel.id='sd96Refinery';fuel.textContent='연료 수급 · 기본 보급 '+ref.basicFuel+'점/턴 · 국내 석유 생산 '+ref.production+'점/턴 · 정유 한도 '+ref.capacity+'/'+ref.nominal+'점/턴 · 현재 석유 재고 기준 전환 '+ref.quantity+'점';b.append(fuel);
 const explanation=document.createElement('small');explanation.textContent='석유 1점 → 연료 1점. 시설 피해와 치안 악화는 정유 능력을 감소시킵니다. 정유 한도는 수입·수출·생산 정산 후 실제 재고에 적용됩니다. 기본 보급은 기존 규칙에 따른 별도 연료 수입입니다.';b.append(explanation);

 const grid=document.createElement('div');grid.className='sd34Grid';for(const o of opportunities()){const btn=document.createElement('button');btn.type='button';btn.dataset.sd34Trade=o.r;btn.dataset.direction=o.dir;btn.innerHTML=window.sd28Icon('eco')+'<b>'+RES06[o.r]+' '+(o.dir==='buy'?'수입':'수출')+'</b><small>'+html8(short03(o.k))+' · '+o.qty+'/턴 · 기준 '+o.price+'금/개 · 손실 위험 '+Math.round(o.risk*100)+'%</small>';btn.onclick=()=>{if(confirm('추천 교역 계약을 체결합니까? 비축 보호가 적용됩니다.'))contract(o)};grid.append(btn)}if(!grid.children.length){const p=document.createElement('p');p.className='muted';p.textContent='현재 추천 조건에 맞는 신규 교역 없음 · 직접 계약은 아래에서 설정';grid.append(p)}b.append(grid);pane.prepend(b,tradePlanView())
 }}
const draw=drawEco06;drawEco06=function(){draw();renderEconomy()};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9034'};updateHome09();
})();
