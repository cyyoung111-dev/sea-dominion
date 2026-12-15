/* v0.9054: integrated crew management using the existing fictional game experience, morale and fatigue rules. */
(()=>{
const crewDefaults={xp:20,morale:75,fatigue:0,age:0,refit:0,trained:-1};
const read=s=>state.ops07?.crew?.[s.id]||crewDefaults;
function summarize(rows){
 const n=rows.length,avg=k=>n?Math.round(rows.reduce((v,r)=>v+r[k],0)/n):0;
 return {n,xp:avg('xp'),morale:avg('morale'),fatigue:avg('fatigue'),fatiguePenalty:n>0&&rows.reduce((v,r)=>v+r.fatigue,0)/n>=75,veteran:n>0&&rows.every(r=>r.xp>=75&&r.morale>=70)}
}
function options(rows,c){
 const summary=summarize(rows),costRest=rows.length*5,eligible=rows.filter(r=>r.xp<100&&r.trained!==c.turn).sort((a,b)=>a.xp-b.xp||a.id-b.id),count=Math.min(eligible.length,Math.max(0,Math.floor((c.gold-c.reserve)/10))),train=eligible.slice(0,count);
 const common=!rows.length?'함정 편성 필요':!c.owned?'자국 항구에서만 가능':c.blocked?'전투 중 또는 캠페인 종료':c.used?'이번 턴 함대 행동 완료':c.damage>=40?'항구 시설 복구 필요':'';
 const restReason=common||(rows.some(r=>r.trained===c.turn)?'이번 턴 승조원 작업 완료':!rows.some(r=>r.fatigue>=15||r.morale<=92)?'승조원 상태 양호':c.gold-costRest<c.reserve?'예비 자금 부족':'');
 const trainReason=common||(!eligible.length?'훈련 가능 함정 없음':!count?'예비 자금 부족':'');
 return {summary,rest:{ok:!restReason,reason:restReason,cost:costRest,ids:rows.map(r=>r.id)},train:{ok:!trainReason,reason:trainReason,cost:train.length*10,ids:train.map(r=>r.id)}}
}
function plan(f){
 if(!state||!f||!state.fleets.includes(f))return null;
 const rows=shipsIn(f).filter(s=>SHIPS[s.k]?.side===state.side&&total(s.hp)>0).map(s=>({id:s.id,...read(s)}));
 return {...options(rows,{turn:state.turn,owned:mine(f.city),blocked:!!battle||ended(),used:f.used===state.turn,damage:eco06().cities[f.city]?.damage??100,gold:state.gold,reserve:Math.max(0,prefs01().reserve)}),rows,fleet:f.id}
}
function apply(id,kind){
 if(!['rest','train'].includes(kind))return false;
 const f=state?.fleets.find(f=>f.id===id),p=plan(f),q=p?.[kind];if(!q?.ok)return false;
 const ss=q.ids.map(id=>shipsIn(f).find(s=>s.id===id));if(ss.some(s=>!s))return false;
 if(kind==='rest'){
  state.gold-=q.cost;for(const s of ss){const c=crew07(s);c.fatigue=Math.max(0,c.fatigue-35);c.morale=Math.min(100,c.morale+8);c.trained=state.turn}
 }else{
  for(const s of ss)if(!train07(s))throw Error('승조원 교육 조건 변경');
 }
 f.used=state.turn;const label=kind==='rest'?'승조원 집중 휴식':'함대 집단 교육';log(state.logs,'제'+f.id+'함대 · '+label+' · '+ss.length+'척 · '+q.cost+'금');event07('승조원',label+' · 제'+f.id+'함대');render();persist();return true
}
window.sd64Crew={summarize,options,plan,apply};
const css=document.createElement('style');css.textContent='#sd64Crew{padding:8px;margin:6px 0;background:#193441;border:1px solid #657d79}#sd64Crew summary{cursor:pointer;min-height:40px;color:var(--gold);font-weight:bold}#sd64Crew:not([open])>:not(summary){display:none!important}#sd64Crew .sd64Grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(125px,1fr));gap:5px;margin:5px 0}#sd64Crew .sd64Grid button{min-height:48px;white-space:normal;text-align:left}#sd64Crew b,#sd64Crew small{display:block;overflow-wrap:anywhere}#sd64Crew p{line-height:1.45;margin:5px 0;font-size:12px}';document.head.append(css);
let expanded=false,session=null;
function paint(){
 if(!state||home09||building9||battle||section8!=='fleet')return;
 const host=$('fleetView'),f=active(),p=plan(f);host.querySelector('#sd64Crew')?.remove();if(!p)return;
 if(session!==state){session=state;expanded=false}
 const b=document.createElement('details');b.id='sd64Crew';b.open=expanded;b.ontoggle=()=>{expanded=b.open};
 const title=document.createElement('summary');title.textContent='승조원 준비 태세 · 경험 '+p.summary.xp+' · 사기 '+p.summary.morale+' · 피로 '+p.summary.fatigue;b.append(title);
 const note=document.createElement('p');note.className='muted';note.textContent='기존 게임 규칙: 평균 피로 75 이상은 행동력 −1, 생존 승조원 전원이 경험 75·사기 70 이상이면 첫 라운드 행동력 +1 (기존 최소 행동력 규칙 적용). '+(p.summary.fatiguePenalty?'피로 불이익 해당. ': '')+(p.summary.veteran?'숙련 승조원 조건 충족. ':'')+'휴식 또는 집단 교육은 이번 턴 함대 행동을 사용합니다.';b.append(note);
 const grid=document.createElement('div');grid.className='sd64Grid';
 for(const k of ['rest','train']){
  const q=p[k],button=document.createElement('button');button.type='button';button.dataset.sd64=k;button.disabled=!q.ok;const h=document.createElement('b'),small=document.createElement('small');h.textContent=k==='rest'?'집중 휴식':'집단 교육';small.textContent=q.ids.length+'척 · '+q.cost+'금 · '+(k==='rest'?'피로 −35 / 사기 +8':'경험 +12 / 사기 +5 / 피로 +5')+(q.reason?' · '+q.reason:'');button.append(h,small);button.onclick=()=>{if(confirm(h.textContent+' · '+small.textContent+' · 이번 턴 함대 행동 사용?'))apply(f.id,k)};grid.append(button)
 }
 b.append(grid);
 for(const row of p.rows){const s=shipsIn(f).find(s=>s.id===row.id),line=document.createElement('p');line.dataset.sd64Ship=row.id;line.textContent=SHIPS[s.k].name+' · 경험 '+row.xp+' · 사기 '+row.morale+' · 피로 '+row.fatigue+' · '+(row.trained===state.turn?'이번 턴 작업 완료':'교육 가능 여부는 위 명령 참조');b.append(line)}
 const ready=$('sd31Ready');if(ready)ready.after(b);else host.prepend(b)
}
const hq=renderHQ;renderHQ=function(){hq();paint()};
const ss=sectionSwitch8;sectionSwitch8=function(...a){const r=ss(...a);paint();return r};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9054'};updateHome09();
})();
