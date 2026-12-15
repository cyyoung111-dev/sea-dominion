/* v0.9031: explicit fleet readiness and recovery decisions, reusing existing legal actions. */
(()=>{
const maxSpecial=s=>specMax(s)+(state.tech.includes('fire')?1:0)+(SHIPS[s.k].abbr==='CV'&&state.tech.includes('aircraft')?1:0);
function supplyTerms(c){
 if(c.linked&&(c.local||c.allied))return {kind:'linked',stock:8,gold:0};
 if(c.port<2||c.damage>=40)return null;
 if(c.local)return {kind:'local',stock:12,gold:20};
 if(c.allied&&!c.embargo)return {kind:'allied',stock:12,gold:35};
 return null
}
window.sd65SupplyTerms=supplyTerms;
function plan(f){
 if(!f||!state||battle||ended()||!state.cities[f.city])return null;
 const ss=shipsIn(f),reserve=Math.max(0,prefs01().reserve),budget=Math.max(0,state.gold-reserve),local=mine(f.city),linked=connectedSupply(f.city),idle=f.used!==state.turn;
 const damaged=ss.filter(s=>repairCost(s)>0),repairs=[];let repair=0;
 if(local)for(const s of damaged.sort((a,b)=>repairCost(a)-repairCost(b)))if(repair+repairCost(s)<=budget){repair+=repairCost(s);repairs.push(s.id)}
 const owner=state.cities[f.city].owner,allied=!local&&relation(state.side,owner)==='ally',terms=supplyTerms({local,allied,linked,port:state.cities[f.city].port,damage:eco06().cities[f.city].damage,embargo:!!state.ops07?.embargo?.includes(owner)}),emergency=terms?.kind==='local',alliedEmergency=terms?.kind==='allied',supplyStock=terms?.stock??8,supplyGold=terms?.gold??0;
 const need=ss.length>0&&(f.supply<3||ss.some(s=>(s.ammo??ammoMax(s))<ammoMax(s)||(s.special??maxSpecial(s))<maxSpecial(s)));
 const cap=Math.min(4,SIZES[CITIES[f.city][1]].cap),spare=local&&idle?state.ships.filter(s=>!s.fleet&&s.city===f.city&&SHIPS[s.k].side===state.side&&total(s.hp)>0).slice(0,Math.max(0,cap-ss.length)):[];
 const buildable=local&&idle&&ss.length<cap&&!spare.length?Object.keys(SHIPS).filter(k=>SHIPS[k].side===state.side&&SHIPS[k].cost<=budget&&!buildError(k,f.city)).sort((a,b)=>SHIPS[a].cost-SHIPS[b].cost||SHIPS[a].name.localeCompare(SHIPS[b].name)):[],buildKey=buildable[0]||null;
 const old=state.active;let destinations=[];try{state.active=f.id;destinations=neighbors(f.city).filter(i=>!launchError(i))}finally{state.active=old}
 return {f,ss,local,linked,idle,reserve,budget,damaged,repairs,repair,need,emergency,alliedEmergency,owner,supplyStock,supplyGold,canSupply:!!terms&&need&&state.stock>=supplyStock&&budget>=supplyGold,spare,buildKey,cap,destinations};
}
function act(kind,id){const f=state.fleets.find(x=>x.id===id),p=plan(f);if(!p)return false;
 if(kind==='repair'&&p.repairs.length){for(const id of p.repairs)repairShip(id);return true}
 if(kind==='supply'&&p.canSupply){state.stock-=p.supplyStock;state.gold-=p.supplyGold;if(p.alliedEmergency)state.aiTreasury[p.owner]=(state.aiTreasury[p.owner]||0)+p.supplyGold;f.supply=3;for(const s of p.ss){s.ammo=ammoMax(s);s.special=maxSpecial(s)}log(state.logs,'제'+f.id+'함대 '+(p.alliedEmergency?'동맹 군항 긴급 보급':p.emergency?'현지 긴급 보급':'재보급')+' · 군수 '+p.supplyStock+(p.supplyGold?' · '+p.supplyGold+'금':''));render();persist();return true}
 if(kind==='fill'&&p.spare.length){for(const s of p.spare)transfer(s.id,String(f.id));return true}
 if(kind==='build'&&p.buildKey){build(p.buildKey,f.city);return true}
 return false;
}
window.sd65Readiness=plan;
window.sd65ReadinessAction=act;
// Fleet composition planner: use the existing fictional game range rule and existing paid commands.
const baseRange={DD:2800,CL:3800,CA:4500,BB:5200,CV:5500,SS:4800,AO:7000};
const individual=(s,extra=0)=>(baseRange[SHIPS[s.k].abbr]||3500)+(crew07(s).refit+extra)*500;
function rangeOf(ships,refits=[]){if(!ships.length)return 0;return Math.min(...ships.map(s=>individual(s,refits.includes(s.id)?1:0)))+(ships.some(s=>SHIPS[s.k].abbr==='AO')?2200:0)}
function refitProjection(rows,distances){
 if(!rows.length||rows.some(s=>!Number.isFinite(s.base)||!Number.isInteger(s.refit)||s.refit<0||s.refit>2))return null;
 const support=rows.some(s=>s.support)?2200:0,range=Math.min(...rows.map(s=>s.base+500*s.refit))+support;
 const ceiling=Math.min(...rows.map(s=>s.base+1000))+support;
 const future=distances.filter(d=>Number.isFinite(d)&&d>range&&d<=ceiling);
 if(!future.length)return null;
 const low=range-support,ids=rows.filter(s=>s.base+s.refit*500===low&&s.refit<2).map(s=>s.id);
 if(!ids.length)return null;
 const after=Math.min(...rows.map(s=>s.base+500*(s.refit+(ids.includes(s.id)?1:0))))+support;
 return after>range?{ids,range,after,ceiling,future}:null
}
window.sd78RefitProjection=refitProjection;
function rangeBlocked(f){
 if(!state||battle||ended()||!f||!shipsIn(f).length||!mine(f.city)||f.used===state.turn)return [];
 const old=state.active;try{state.active=f.id;return neighbors(f.city).filter(i=>portOn9(i)&&launchError(i).includes('항속거리 부족'))}finally{state.active=old}
}
function refitNeed(f){
 const blocked=rangeBlocked(f);if(!blocked.length||eco06().cities[f.city].damage>=40)return null;
 const ss=shipsIn(f),rows=ss.map(s=>({id:s.id,base:baseRange[SHIPS[s.k].abbr]||3500,refit:crew07(s).refit,support:SHIPS[s.k].abbr==='AO'}));
 const destinations=blocked.filter(i=>friendly(i)||ss.length<=SIZES[CITIES[i][1]].cap),p=refitProjection(rows,destinations.map(i=>distance07(f.city,i)));
 if(!p)return null;return {...p,ports:destinations.filter(i=>p.future.includes(distance07(f.city,i)))}
}
function researchNeed(f){
 const need=refitNeed(f);return need&&!state.tech.includes('engine')&&refitYardReady07(f.city)?need:null;
}
function rangeYard(f){
 const need=refitNeed(f);if(!need||refitYardReady07(f.city))return null;
 const c=state.cities[f.city],max=profiles05[f.city].cap.industry,min=c.port>=3?2:3;
 if(max<min)return null;
 const cost=devCost(c,'industry');return {port:f.city,level:c.industry,need:min,cost,ports:need.ports,
  ok:c.developed!==state.turn&&state.gold-Math.max(0,prefs01().reserve)>=cost};
}
window.sd78RangeYard=rangeYard;
window.sd78RangeNeed=researchNeed;
function rangePlans(f){
 if(!state||battle||ended()||!f||!shipsIn(f).length||!mine(f.city)||f.used===state.turn)return [];
 const ss=shipsIn(f),range=range07(f),reserve=Math.max(0,prefs01().reserve),out=[];
 const blocked=rangeBlocked(f);
 if(!blocked.length)return [];
 const add=(kind,ids,ships,refits=[])=>{const after=rangeOf(ships,refits),ports=blocked.filter(i=>distance07(f.city,i)<=after&& (friendly(i)||ships.length<=SIZES[CITIES[i][1]].cap));if(after>range&&ports.length)out.push({kind,ids,range,after,ports,cost:kind==='refit'?45*ids.length:0,parts:kind==='refit'?8*ids.length:0})};
 if(ss.length<7)for(const s of cityShips(f.city).filter(s=>SHIPS[s.k].side===state.side&&SHIPS[s.k].abbr==='AO'&&total(s.hp)>0))add('join',[s.id],[...ss,s]);
 if(ss.length>1){const weak=ss.filter(s=>individual(s)===Math.min(...ss.map(x=>individual(x))));const remain=ss.filter(s=>!weak.includes(s));if(remain.length&&remain.some(s=>SHIPS[s.k].abbr!=='AO'))add('detach',weak.map(s=>s.id),remain)}
 const lowest=Math.min(...ss.map(s=>individual(s))),refits=ss.filter(s=>individual(s)===lowest);
 if(state.tech.includes('engine')&&refitYardReady07(f.city)&&eco06().cities[f.city].damage<40&&refits.every(s=>crew07(s).refit<2&&crew07(s).trained!==state.turn)&&state.gold-reserve>=45*refits.length&&eco06().res.parts>=8*refits.length){
  const ids=refits.map(s=>s.id);add('refit',ids,ss,ids);
  if(!out.some(x=>x.kind==='refit')){
   const rows=ss.map(s=>({id:s.id,base:baseRange[SHIPS[s.k].abbr]||3500,refit:crew07(s).refit,support:SHIPS[s.k].abbr==='AO'}));
   const eligible=blocked.filter(i=>friendly(i)||ss.length<=SIZES[CITIES[i][1]].cap),p=refitProjection(rows,eligible.map(i=>distance07(f.city,i)));
   if(p&&p.ids.join(',')===ids.join(','))out.push({kind:'refit',ids,range,after:p.after,ports:[],futurePorts:eligible.filter(i=>p.future.includes(distance07(f.city,i))),ceiling:p.ceiling,cost:45*ids.length,parts:8*ids.length});
  }
 }
 return out.sort((a,b)=>b.ports.length-a.ports.length||a.cost-b.cost||a.ids.length-b.ids.length||a.kind.localeCompare(b.kind))
}
window.sd51RangePlans=rangePlans;
function applyRange(f,kind,ids){
 const p=rangePlans(f).find(x=>x.kind===kind&&x.ids.join(',')===ids.join(','));if(!p)return false;
 if(kind==='join')transfer(ids[0],String(f.id));else if(kind==='detach')for(const id of ids)transfer(id,'');else if(kind==='refit')for(const id of ids){const s=state.ships.find(s=>s.id===id);if(!refit07(s))throw Error('항속 개량 조건 변경')}
 render();persist();return range07(f)>=p.after;
}
window.sd51ApplyRange=applyRange;
function paintRange(box,f){
 const ss=shipsIn(f);if(!ss.length)return;
 const host=document.createElement('div');host.id='sd51Range';host.style.cssText='border-top:1px solid #657d79;margin-top:8px;padding-top:8px';
 const title=document.createElement('b');title.textContent='함대 항속거리 · '+money(range07(f))+' 해리';host.append(title);
 const weak=ss.filter(s=>individual(s)===Math.min(...ss.map(individualSafe)));function individualSafe(s){return individual(s)}
 const note=document.createElement('p');note.className='muted';note.textContent='제한 함정: '+weak.map(s=>SHIPS[s.k].name).join(', ')+' · 최단 항속 함정과 보급함 편성에 따라 달라집니다.';host.append(note);
 for(const o of rangePlans(f)){const b=document.createElement('button');b.type='button';b.dataset.sd51=o.kind;b.style.cssText='width:100%;min-height:44px;text-align:left;white-space:normal;margin:3px 0';
 const action={join:'보급함 편성',detach:'단거리 함정 예비 전력 전환',refit:'제한 함정 항속 개량'}[o.kind];b.textContent=action+' · '+money(o.after)+' 해리 · '+(o.ports.length?o.ports.map(name).join(', '):'추가 개량 필요 · 최종 '+money(o.ceiling)+' 해리 · '+o.futurePorts.map(name).join(', '))+(o.cost?' · '+o.cost+'금 / 부품 '+o.parts:'');b.onclick=()=>{if(confirm(b.textContent+' · 실행하시겠습니까?'))applyRange(f,o.kind,o.ids)};host.append(b)}
 const yard=rangeYard(f);if(yard){const b=document.createElement('button');b.type='button';b.id='sd78RangeYard';
 b.disabled=!yard.ok;b.textContent='정비 공업 개발 '+yard.level+'→'+(yard.level+1)+' · '+yard.cost+'금 · '+yard.ports.map(name).join(', ');
 b.onclick=()=>{const now=rangeYard(f);if(now?.ok&&now.level===yard.level&&now.cost===yard.cost&&confirm(b.textContent+' · 기존 공업 개발을 실행하시겠습니까?'))develop(now.port,'industry')};host.append(b)}
 const need=researchNeed(f);if(need){const b=document.createElement('button');b.type='button';b.id='sd78Engine';b.textContent='기관 개량 연구 검토 · 추가 개량 가능 항구 '+need.ports.map(name).join(', ');b.onclick=()=>sectionSwitch8('tech');host.append(b)}
 box.append(host)
}
const css=document.createElement('style');css.textContent=`
#sd31Ready{margin:8px 0;padding:8px;border:1px solid #657d79;background:#193441}#sd31Ready h3{margin:0 0 6px;color:var(--gold)}#sd31Summary{display:grid;gap:5px;grid-template-columns:repeat(auto-fit,minmax(95px,1fr))}.sd31Tile{padding:5px;background:#274650;font-size:12px}.sd31Tile b{display:block;font-size:14px}.sd31Bar{height:5px;background:#40585f;margin:4px 0}.sd31Bar i{display:block;height:100%;background:#79b6a7}#sd31Actions{display:grid;gap:5px;margin-top:6px;grid-template-columns:repeat(auto-fit,minmax(145px,1fr))}#sd31Actions button{min-height:46px;text-align:left;white-space:normal;padding:6px}#sd31Actions small{display:block;line-height:1.35}#sd31Actions button:disabled{opacity:.65}#sd31Ready .sd28Icon{width:26px;height:15px}
`;document.head.append(css);
function panel(){
 if(!state||building9||home09||battle||section8!=='fleet')return;const host=$('fleetView');host.querySelector('#sd31Ready')?.remove();const f=active(),p=plan(f);if(!p)return;
 const box=document.createElement('section');box.id='sd31Ready';box.innerHTML='<h3>함대 준비 태세</h3><div id="sd31Summary"></div><p class="muted" id="sd31Advice"></p><div id="sd31Actions"></div>';host.prepend(box);
 const hpNow=p.ss.reduce((n,s)=>n+total(s.hp),0),hpMax=p.ss.reduce((n,s)=>n+shipMax(s),0),ammo=p.ss.reduce((n,s)=>n+(s.ammo??ammoMax(s)),0),maxAmmo=p.ss.reduce((n,s)=>n+ammoMax(s),0);
 for(const [label,n,d] of [['함정',p.ss.length,p.cap],['선체',hpNow,hpMax],['탄약',ammo,maxAmmo],['보급',f.supply,3]]){const e=document.createElement('div');e.className='sd31Tile';e.innerHTML='<small>'+label+'</small><b>'+n+' / '+d+'</b><div class="sd31Bar"><i style="width:'+Math.min(100,n/Math.max(1,d)*100)+'%"></i></div>';box.querySelector('#sd31Summary').append(e)}
 const status=p.destinations.length?'현재 이동·출정 가능 '+p.destinations.length+'곳':!p.idle?'이번 턴 행동 완료':!p.linked?'보급선 단절 · 우호 항구 및 본토 연결 확인':!p.ss.length?'함정 편성 필요':'출정 조건 미충족 · 정비·보급·인접 외교 확인';
 box.querySelector('#sd31Advice').textContent=name(f.city)+' · '+status+' · 최소 보유 자금 '+money(p.reserve)+'금 유지';
 const choices=[['repair','수리 '+p.repairs.length+'척',p.repairs.length?p.repair+'금 · 예산 내 수리':p.damaged.length?'자국 항구 또는 예산 부족':'손상 없음',!!p.repairs.length,'yard'],['supply','재보급',p.canSupply?(p.alliedEmergency?'동맹 군항 긴급 보급 · 35금 / 군수 12':p.emergency?'현지 긴급 보급 · 20금 / 군수 12':'군수 8 · 탄약과 보급 회복'):!p.linked&&!p.emergency&&!p.alliedEmergency?'보급선 단절 · 자국/동맹 군항 2 이상 및 피해 40% 미만 필요':!p.need?'보급 양호':'군수 또는 예산 부족',p.canSupply,'fuel'],['fill','예비함 편성',p.spare.length?p.spare.length+'척 · 현재 항구':p.ss.length>=p.cap?'추천 편성 충족':'예비함 없음 또는 행동 완료',!!p.spare.length,'fleet'],['build','함정 건조',p.buildKey?SHIPS[p.buildKey].name+' · '+SHIPS[p.buildKey].cost+'금 · '+buildTime05(SHIPS[p.buildKey])+'턴':p.ss.length>=p.cap?'추천 편성 충족':state.queue.some(q=>q.city===f.city)?'건조 진행 중':'시설·물자·예산 또는 설계 확인',!!p.buildKey,'yard']];
 for(const [key,title,detail,on,icon] of choices){const b=document.createElement('button');b.type='button';b.dataset.sd31=key;b.disabled=!on;b.innerHTML=window.sd28Icon(icon)+'<b>'+html8(title)+'</b><small>'+html8(detail)+'</small>';b.onclick=()=>{if(key==='build'&&!confirm(detail+' · 건조하시겠습니까?'))return;act(key,f.id)};box.querySelector('#sd31Actions').append(b)}
 const go=document.createElement('button');go.type='button';go.innerHTML=window.sd28Icon('map')+'<b>작전 지도</b><small>현재 함대 위치 확인</small>';go.onclick=()=>{sectionSwitch8('map');choosePort(f.city,true)};box.querySelector('#sd31Actions').append(go);paintRange(box,f);
}
const hq=renderHQ;renderHQ=function(){hq();panel()};
const ss=sectionSwitch8;sectionSwitch8=function(...a){const result=ss(...a);panel();return result};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9031'};updateHome09();
})();
