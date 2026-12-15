/* v0.9054: integrated fleet review, training and crew recovery for fictional campaign play. */
(()=>{
const fallback={xp:20,morale:75,fatigue:0,trained:-1};
const readCrew=s=>state.ops07?.crew?.[s.id]||fallback;
function summarize(items){
 const sum=(k)=>items.reduce((n,x)=>n+x[k],0),avg=k=>items.length?Math.round(sum(k)/items.length):0;
 return {count:items.length,hp:sum('hp'),max:sum('max'),ammo:sum('ammo'),maxAmmo:sum('maxAmmo'),xp:avg('xp'),morale:avg('morale'),fatigue:avg('fatigue'),veterans:items.filter(x=>x.xp>=75&&x.morale>=70).length};
}
function review(id){
 if(!state)return null;const f=state.fleets.find(f=>f.id===id);if(!f)return null;
 const ships=shipsIn(f).filter(s=>SHIPS[s.k]?.side===state.side&&total(s.hp)>0).map(s=>{const c=readCrew(s);return {id:s.id,name:SHIPS[s.k].name,kind:SHIPS[s.k].abbr,hp:total(s.hp),max:shipMax(s),ammo:s.ammo??ammoMax(s),maxAmmo:ammoMax(s),xp:c.xp,morale:c.morale,fatigue:c.fatigue,trained:c.trained}});
 const totals=summarize(ships),local=mine(f.city),idle=f.used!==state.turn,blocked=!!battle||ended(),reserve=Math.max(0,prefs01().reserve),budget=Math.max(0,state.gold-reserve);
 const available=ships.filter(s=>s.trained!==state.turn&&s.xp<100&&s.fatigue<70).sort((a,b)=>a.xp-b.xp||a.id-b.id);
 const trainees=local&&idle&&!blocked?available.slice(0,Math.floor(budget/10)):[];
 const rest=local&&idle&&!blocked&&ships.some(s=>s.fatigue>20||s.morale<95);
 const reason=blocked?'작전 종료 또는 전투 중':!local?'자국 항구 필요':!idle?'이번 턴 행동 완료':!ships.length?'함정 없음':'';
 return {id,city:f.city,local,idle,ships,totals,supply:f.supply,cooldown:(state.ops07?.cooldown?.[f.id]||0)>=state.turn,reason,trainees:trainees.map(s=>s.id),cost:trainees.length*10,rest,restFatigue:ships.length?Math.round(ships.reduce((n,s)=>n+Math.max(0,s.fatigue-35),0)/ships.length):0};
}
function train(id){
 const p=review(id);if(!p?.trainees.length)return false;
 let done=0;for(const j of p.trainees){const s=state.ships.find(s=>s.id===j&&s.fleet===id);if(s&&train07(s))done++}
 if(!done)return false;const message='제'+id+'함대 · 승조원 훈련 '+done+'척 · '+(done*10)+'금';log(state.logs,message);event07('교육',message);render();persist();return true
}
function rest(id){
 const p=review(id);if(!p?.rest)return false;
 const f=state.fleets.find(f=>f.id===id);
 for(const j of p.ships){const s=state.ships.find(s=>s.id===j.id&&s.fleet===id);if(!s)continue;const c=crew07(s);c.fatigue=Math.max(0,c.fatigue-35);c.morale=Math.min(100,c.morale+5)}
 f.used=state.turn;
 const message='제'+id+'함대 · 승조원 집중 휴식 · 이번 턴 행동 소모';log(state.logs,message);event07('정비',message);render();persist();return true
}
window.sd64Fleet={review,summarize,train,rest};
const css=document.createElement('style');css.textContent='#sd64Fleet{padding:8px;margin:6px 0;border:1px solid #657d79;background:#193441}#sd64Fleet h3{margin:0 0 5px;color:var(--gold)}#sd64Fleet .sd64Grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(145px,1fr));gap:5px;margin:6px 0}#sd64Fleet button{min-height:46px;text-align:left;white-space:normal}#sd64Fleet b,#sd64Fleet small{display:block;overflow-wrap:anywhere}#sd64Fleet p{font-size:12px;margin:5px 0}#sd64Fleet [aria-pressed="true"]{border:2px solid #dfc68a}#sd64Fleet details summary{min-height:40px;cursor:pointer;color:var(--gold)}#sd64Fleet .sd64Ship{padding:5px 0;border-top:1px solid var(--line);font-size:12px}';document.head.append(css);
let expanded=false,lastState=null;
function paint(){
 if(!state||building9||home09||battle||section8!=='fleet')return;
 const host=$('fleetView');host.querySelector('#sd64Fleet')?.remove();if(lastState!==state){lastState=state;expanded=false}
 const list=state.fleets.map(f=>review(f.id)).filter(Boolean),p=list.find(x=>x.id===state.active)||list[0];if(!p)return;
 const box=document.createElement('section');box.id='sd64Fleet';
 const title=document.createElement('h3');title.textContent='전국 함대 운영 · '+list.length+'개 함대';box.append(title);
 const note=document.createElement('p');note.className='muted';note.textContent='모든 함대의 선체·보급·승조원 상태를 비교하고 선택합니다. 기존 함대 준비·수리·편성 화면과 같은 함대를 사용합니다.';box.append(note);
 const listBox=document.createElement('div');listBox.className='sd64Grid';
 for(const x of list){const b=document.createElement('button');b.type='button';b.dataset.sd64Fleet=x.id;b.setAttribute('aria-pressed',String(x.id===p.id));const h=document.createElement('b'),info=document.createElement('small');h.textContent='제'+x.id+'함대 · '+name(x.city);info.textContent=x.totals.count+'척 · 선체 '+x.totals.hp+'/'+x.totals.max+' · 보급 '+x.supply+'/3 · 피로 '+x.totals.fatigue+' · '+(x.cooldown?'항해 후 정비':x.idle?'행동 미사용':'행동 완료');b.append(h,info);b.onclick=()=>{if(!state.fleets.some(f=>f.id===x.id))return;state.active=x.id;render();persist()};listBox.append(b)}box.append(listBox);
 const detail=document.createElement('details');detail.open=expanded;detail.ontoggle=()=>{if(detail.isConnected)expanded=detail.open};const summary=document.createElement('summary');summary.textContent='제'+p.id+'함대 승조원 · 경험 '+p.totals.xp+' · 사기 '+p.totals.morale+' · 피로 '+p.totals.fatigue;detail.append(summary);
 const status=document.createElement('p');status.textContent='숙련 기준 충족 '+p.totals.veterans+'/'+p.totals.count+'척 (경험 75·사기 70 이상) · 기존 해전 규칙의 첫 라운드 숙련 보너스 조건';detail.append(status);
 for(const s of p.ships){const row=document.createElement('div');row.className='sd64Ship';row.dataset.sd64Ship=s.id;row.textContent=s.name+' · '+s.kind+' · 선체 '+s.hp+'/'+s.max+' · 탄 '+s.ammo+'/'+s.maxAmmo+' · 경험 '+s.xp+' / 사기 '+s.morale+' / 피로 '+s.fatigue;detail.append(row)}
 const actions=document.createElement('div');actions.className='sd64Grid';
 for(const [kind,label,desc,on,fn] of [['train','함대 승조원 훈련',p.trainees.length?p.trainees.length+'척 · '+p.cost+'금 · 경험 +12 / 사기 +5 / 피로 +5':p.reason||'훈련 한도·피로·예산 확인',p.trainees.length>0,train],['rest','집중 휴식',p.rest?'평균 피로 '+p.totals.fatigue+' → '+p.restFatigue+' · 사기 +5 · 이번 턴 행동 소모':p.reason||'휴식 필요 없음',p.rest,rest]]){const b=document.createElement('button');b.type='button';b.dataset.sd64Action=kind;b.disabled=!on;const h=document.createElement('b'),n=document.createElement('small');h.textContent=label;n.textContent=desc;b.append(h,n);b.onclick=()=>{if(confirm(label+' · '+desc+' · 실행하시겠습니까?')){expanded=true;fn(p.id)}};actions.append(b)}detail.append(actions);box.append(detail);host.prepend(box)
}
const hq=renderHQ;renderHQ=function(){hq();paint()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const r=ss(...a);paint();return r};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9054'};updateHome09();
})();
