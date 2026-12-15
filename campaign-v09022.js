/* v0.9022: coalition objectives, actual battle-score optimization and mobile/cloud polish. */
(()=>{
const goal=$('goal');goal.add(new Option('동맹 공동 승리','coalition'));
const gs=()=>{const ports=CITIES.map((_,i)=>i).filter(portOn9),count=ports.filter(alliedPort).length,target=state.coalitionGoal22||Math.ceil(ports.length*.75);return {text:'동맹 해상권 '+count+'/'+target+' · 본토 유지',win:count>=target&&mine(HOMES[state.side])}};
window.sd22Goal=gs;
const freshBase=fresh;fresh=function(...a){if(goal.value!=='coalition')return freshBase(...a);const save=persist;persist=()=>true;try{freshBase(...a);const count=CITIES.map((_,i)=>i).filter(i=>portOn9(i)&&alliedPort(i)).length;state.coalitionGoal22=Math.min(portCount9(),Math.max(Math.ceil(portCount9()*.75),count+Math.max(1,Math.ceil(portCount9()*.1))));}finally{persist=save}render();persist()};
const validate=validate02;validate02=function(d){const v=validate(d),s=v.state;if(s.goal==='coalition'&&(!Number.isInteger(s.coalitionGoal22)||s.coalitionGoal22<1||s.coalitionGoal22>(s.activePorts9?.length||CITIES.length)))throw Error('동맹 승리 목표 오류');return v};
// Cache only per-call public knowledge, not hidden positions or mutable game state.
scores02=function(known,n){const scans=[];for(let j=0;j<known.length;j++){const count=known[j].scan;if(count===null)continue;const area=targets('sonar',j,n),unknown=area.filter(x=>!known[x].hit&&!known[x].dead&&!known[x].miss).length,observed=area.filter(x=>known[x].hit||known[x].dead).length;scans.push({j,value:count===0?-1.4:Math.max(0,count-observed)*2/Math.max(1,unknown)})}const range=battle?.terrain16&&n>=10?2:1;return known.map((z,i)=>{if(z.miss||z.dead)return 0;if(z.hit)return 12;let v=1.5;const x=i%n,y=Math.floor(i/n);for(const [dy,dx] of [[-1,0],[1,0],[0,-1],[0,1]])if(inside(n,y+dy,x+dx)){const q=known[(y+dy)*n+x+dx];if(q.hit)v+=4;if(q.dead)v+=1}for(const s of scans)if(Math.abs(x-s.j%n)<=range&&Math.abs(y-Math.floor(s.j/n))<=range)v+=s.value;return Math.max(.08,v)})};
const css=document.createElement('style');css.textContent=`
#sd22Cloud{font-size:12px;line-height:1.5;padding:6px;border:1px solid var(--line);border-radius:6px;margin:5px 0}
#sd22GoalNote{font-size:12px;color:var(--muted);line-height:1.45}#sd22Progress{font-size:12px;color:#d8e5e9;margin:3px 0;line-height:1.4}
body.sd17-mobile #battleView #sd17GridTools .sd17-coordinate{flex:1 1 100%;display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr) auto;gap:4px}body.sd17-mobile #battleView #sd17GridTools .sd17-coordinate[hidden]{display:none!important}body.sd17-mobile:has(#battleView.sd10-engage:not(.hidden)) #toast8{top:5px!important;bottom:auto!important;height:max-content!important;max-height:72px;overflow:hidden;pointer-events:none}
`;document.head.append(css);
const note=document.createElement('small');note.id='sd22GoalNote';note.textContent='동맹 공동 승리는 자국과 현재 동맹의 항구 점유율로 판정합니다. 기존 국가별·세계 제패 목표도 선택할 수 있습니다.';goal.after(note);
const progress=document.createElement('div');progress.id='sd22Progress';$('sd20Budget').after(progress);
const sync=document.createElement('div');sync.id='sd22Cloud';sync.setAttribute('role','status');$('cloudRemote08').after(sync);
function cloudStatus(){sync.textContent=!configOK08()?'클라우드 설정 없음':!SD08.session?'로그인 필요':SD08.conflict?'저장 충돌 · 기존 서버 저장 유지':SD08.busy?'동기화 처리 중':!SD08.ready?'이어하기 또는 업로드 선택 필요':!home09&&state&&sig08()!==SD08.base?'기기 변경 사항 저장 대기':'동기화 확인 · 버전 '+(SD08.rev??0)}
const oldMessage=message08;message08=function(t){oldMessage(t);cloudStatus()};const oldButtons=buttons08;buttons08=function(){oldButtons();cloudStatus()};
document.addEventListener('visibilitychange',()=>{if(!document.hidden&&!home09&&SD08.session&&SD08.ready&&!SD08.conflict){if(sig08()!==SD08.base)schedule08();else poll08()}});
const oldRender=render;render=function(){oldRender();if(!state||home09||battle)return;progress.textContent=state.goal==='coalition'?gs().text:''};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9022'};updateHome09();
})();
