/* v0.9031: explicit fleet readiness and recovery decisions, reusing existing legal actions. */
(()=>{
const maxSpecial=s=>specMax(s)+(state.tech.includes('fire')?1:0)+(SHIPS[s.k].abbr==='CV'&&state.tech.includes('aircraft')?1:0);
function plan(f){
 if(!f||!state||battle||ended()||!state.cities[f.city])return null;
 const ss=shipsIn(f),reserve=Math.max(0,prefs01().reserve),budget=Math.max(0,state.gold-reserve),local=mine(f.city),linked=connectedSupply(f.city),idle=f.used!==state.turn;
 const damaged=ss.filter(s=>repairCost(s)>0),repairs=[];let repair=0;
 if(local)for(const s of damaged.sort((a,b)=>repairCost(a)-repairCost(b)))if(repair+repairCost(s)<=budget){repair+=repairCost(s);repairs.push(s.id)}
 const emergency=local&&!linked&&state.cities[f.city].port>=2&&eco06().cities[f.city].damage<40, supplyStock=emergency?12:8,supplyGold=emergency?20:0;
 const need=ss.length>0&&(f.supply<3||ss.some(s=>(s.ammo??ammoMax(s))<ammoMax(s)||(s.special??maxSpecial(s))<maxSpecial(s)));
 const cap=Math.min(4,SIZES[CITIES[f.city][1]].cap),spare=local&&idle?state.ships.filter(s=>!s.fleet&&s.city===f.city&&SHIPS[s.k].side===state.side&&total(s.hp)>0).slice(0,Math.max(0,cap-ss.length)):[];
 const buildable=local&&idle&&ss.length<cap&&!spare.length?Object.keys(SHIPS).filter(k=>SHIPS[k].side===state.side&&SHIPS[k].cost<=budget&&!buildError(k,f.city)).sort((a,b)=>SHIPS[a].cost-SHIPS[b].cost||SHIPS[a].name.localeCompare(SHIPS[b].name)):[],buildKey=buildable[0]||null;
 const old=state.active;let destinations=[];try{state.active=f.id;destinations=neighbors(f.city).filter(i=>!launchError(i))}finally{state.active=old}
 return {f,ss,local,linked,idle,reserve,budget,damaged,repairs,repair,need,emergency,supplyStock,supplyGold,canSupply:(linked||emergency)&&need&&state.stock>=supplyStock&&budget>=supplyGold,spare,buildKey,cap,destinations};
}
function act(kind,id){const f=state.fleets.find(x=>x.id===id),p=plan(f);if(!p)return false;
 if(kind==='repair'&&p.repairs.length){for(const id of p.repairs)repairShip(id);return true}
 if(kind==='supply'&&p.canSupply){state.stock-=p.supplyStock;state.gold-=p.supplyGold;f.supply=3;for(const s of p.ss){s.ammo=ammoMax(s);s.special=maxSpecial(s)}log(state.logs,'제'+f.id+'함대 '+(p.emergency?'현지 긴급 보급':'재보급')+' · 군수 '+p.supplyStock+(p.supplyGold?' · '+p.supplyGold+'금':''));render();persist();return true}
 if(kind==='fill'&&p.spare.length){for(const s of p.spare)transfer(s.id,String(f.id));return true}
 if(kind==='build'&&p.buildKey){build(p.buildKey,f.city);return true}
 return false;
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
 const choices=[['repair','수리 '+p.repairs.length+'척',p.repairs.length?p.repair+'금 · 예산 내 수리':p.damaged.length?'자국 항구 또는 예산 부족':'손상 없음',!!p.repairs.length,'yard'],['supply','재보급',p.canSupply?(p.emergency?'현지 긴급 보급 · 20금 / 군수 12':'군수 8 · 탄약과 보급 회복'):!p.linked&&!p.emergency?'보급선 단절 · 자국 군항 2 이상 필요':!p.need?'보급 양호':'군수 또는 예산 부족',p.canSupply,'fuel'],['fill','예비함 편성',p.spare.length?p.spare.length+'척 · 현재 항구':p.ss.length>=p.cap?'추천 편성 충족':'예비함 없음 또는 행동 완료',!!p.spare.length,'fleet'],['build','함정 건조',p.buildKey?SHIPS[p.buildKey].name+' · '+SHIPS[p.buildKey].cost+'금 · '+buildTime05(SHIPS[p.buildKey])+'턴':p.ss.length>=p.cap?'추천 편성 충족':state.queue.some(q=>q.city===f.city)?'건조 진행 중':'시설·물자·예산 또는 설계 확인',!!p.buildKey,'yard']];
 for(const [key,title,detail,on,icon] of choices){const b=document.createElement('button');b.type='button';b.dataset.sd31=key;b.disabled=!on;b.innerHTML=window.sd28Icon(icon)+'<b>'+html8(title)+'</b><small>'+html8(detail)+'</small>';b.onclick=()=>{if(key==='build'&&!confirm(detail+' · 건조하시겠습니까?'))return;act(key,f.id)};box.querySelector('#sd31Actions').append(b)}
 const go=document.createElement('button');go.type='button';go.innerHTML=window.sd28Icon('map')+'<b>작전 지도</b><small>현재 함대 위치 확인</small>';go.onclick=()=>{sectionSwitch8('map');choosePort(f.city,true)};box.querySelector('#sd31Actions').append(go);
}
const hq=renderHQ;renderHQ=function(){hq();panel()};
const ss=sectionSwitch8;sectionSwitch8=function(...a){const result=ss(...a);panel();return result};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9031'};updateHome09();
})();
