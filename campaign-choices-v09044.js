/* v0.9044: compare legal campaign choices; show why progress is blocked. */
(()=>{
const oldOptions=()=>sd37Options();
const guard=()=>!!state&&!building9&&!home09&&!battle&&section8==='map'&&!ended();
function homeDistance(i,home){
 if(i===home)return 0;
 const seen=new Set([i]),q=[[i,0]];
 for(let k=0;k<q.length;k++){
  const [j,d]=q[k];
  for(const n of neighbors(j)){
   if(n===home)return d+1;
   if(!seen.has(n)&&portOn9(n)&&friendly(n)){seen.add(n);q.push([n,d+1])}
  }
 }
 return Infinity;
}
function homeOptions(){
 if(!state||battle||ended()||mine(HOMES[state.side]))return [];
 const home=HOMES[state.side];
 return oldOptions().filter(o=>o.kind==='recover'||(friendly(o.i)&&homeDistance(o.i,home)<homeDistance(state.fleets.find(f=>f.id===o.fleet).city,home)))
 .sort((a,b)=>(a.kind==='recover'?0:1)-(b.kind==='recover'?0:1)||homeDistance(a.i,home)-homeDistance(b.i,home)||b.score-a.score||a.fleet-b.fleet||a.i-b.i);
}
window.sd44HomeOptions=homeOptions;
function blocked(){
 const prev=state.active,out=[];
 try{for(const f of state.fleets){state.active=f.id;
  const reasons=new Map();
  for(const i of neighbors(f.city)){
   if(!portOn9(i))continue;
   const reason=launchError(i)||(!friendly(i)&&state.gold-cost(i)<Math.max(0,prefs01().reserve)?'최소 예비 자금 기준 미충족':'');
   if(reason){if(!reasons.has(reason))reasons.set(reason,[]);reasons.get(reason).push(i)}
  }
  for(const [reason,ports] of reasons)out.push({fleet:f.id,reason,ports});
 }}finally{state.active=prev}
 return out;
}
window.sd44Blocked=blocked;
const panel=document.createElement('details');panel.id='sd44Choices';panel.hidden=true;
panel.innerHTML='<summary>전체 작전 후보 · 출정 제한 확인</summary><p id="sd44Hint" class="muted"></p><div id="sd44List"></div><div id="sd44Blocked"></div>';
$('sd37Council').after(panel);
const style=document.createElement('style');style.textContent='#sd44Choices{padding:6px 8px;border:1px solid #657d79;background:#193441;margin:6px 0}#sd44Choices[hidden]{display:none!important}#sd44Choices summary{cursor:pointer;min-height:42px;display:flex;align-items:center;color:var(--gold);font-weight:bold}#sd44List{display:grid;grid-template-columns:repeat(auto-fit,minmax(145px,1fr));gap:5px}#sd44List button,#sd44Blocked button{min-height:42px;text-align:left;white-space:normal}#sd44List small{display:block}#sd44Blocked{display:grid;gap:5px;margin-top:8px}#sd44Choices:not([open])>:not(summary){display:none!important}';document.head.append(style);
let lastState=null;
function paint(){
 panel.hidden=!guard();if(panel.hidden)return;
 if(lastState!==state){lastState=state;panel.open=false}
 const all=oldOptions(),recover=homeOptions(),keys=new Set(recover.map(o=>o.fleet+':'+o.i));
 const sorted=[...recover,...all.filter(o=>!keys.has(o.fleet+':'+o.i))];
 panel.querySelector('summary').textContent='전체 작전 후보 '+all.length+'곳 · 출정 제한 확인';
 $('sd44Hint').textContent=!mine(HOMES[state.side])?(recover.length?'본토 방향의 합법적 다음 항구를 먼저 표시합니다. 선택만 하며 자동 이동하지 않습니다.':'현재 본토까지 연결된 우호 경로가 없습니다. 외교·함대 편성·인접 항구 제한을 확인하세요.'):'예비 자금 기준을 충족하는 인접 작전을 비교할 수 있습니다. 선택 후 직접 출정하세요.';
 const host=$('sd44List');host.replaceChildren();
 for(const o of sorted){const b=document.createElement('button');b.type='button';b.dataset.sd44Fleet=o.fleet;b.dataset.sd44Port=o.i;
 const title=document.createElement('b');title.textContent=(keys.has(o.fleet+':'+o.i)?'본토 방향 · ':'')+name(o.i);
 const info=document.createElement('small');info.textContent='제'+o.fleet+'함대 · '+({recover:'탈환',attack:'출정',defend:'방어',supply:'보급',move:'이동'}[o.kind]||o.kind)+' · 연료 '+o.fuel+(o.gold?' · '+o.gold+'금':'');
 b.append(title,info);b.onclick=()=>{if(!oldOptions().some(x=>x.fleet===o.fleet&&x.i===o.i))return toast8('작전 조건 변경 · 다시 선택');state.active=o.fleet;choosePort(o.i,true)};host.append(b)}
 if(!sorted.length){const p=document.createElement('p');p.textContent='현재 가능한 인접 작전 없음';host.append(p)}
 const blocks=$('sd44Blocked');blocks.replaceChildren();
 for(const x of blocked()){const b=document.createElement('button');b.type='button';b.dataset.sd44Reason=x.reason;b.textContent='제'+x.fleet+'함대 · '+x.reason+' ('+x.ports.length+'곳)';b.title=x.ports.map(i=>name(i)).join(', ');const small=document.createElement('small');small.style.display='block';small.textContent=b.title;b.append(small);
 b.onclick=()=>{state.active=x.fleet;if(x.reason.includes('외교'))sectionSwitch8('dip');else sectionSwitch8('fleet')};blocks.append(b)}
}

// Friendly-port repositioning for the fictional campaign when nearby expansion choices run out.
function stagingPaths(source,first,edges,targets){
 const seen=new Set([source]),q=[],out=[];
 for(const i of first)if(!seen.has(i)){seen.add(i);q.push([i,[i]])}
 for(let n=0;n<q.length;n++){const [i,path]=q[n];
  for(const target of targets(i))out.push({staging:i,target,route:path,steps:path.length});
  for(const j of edges(i))if(!seen.has(j)){seen.add(j);q.push([j,[...path,j]])}
 }
 return out;
}
window.sd52StagingPaths=stagingPaths;
function frontierPlans(exclude=-1){
 if(!state||battle||ended()||!mine(HOMES[state.side]))return [];
 const g=state.national30;
 if(g&&['small','neutral'].includes(g.kind)||state.goal==='survival')return [];
 const goal=goalStatus(),regionMissing=g?.regionTarget&&goal.conditions?.some(x=>x.label.includes('자국·동맹 항구')&&!x.ok);
 const legal=oldOptions(),out=[];
 for(const f of state.fleets){
  const a=shipsIn(f);if(!a.length||f.used===state.turn)continue;
  const first=legal.filter(o=>o.fleet===f.id&&friendly(o.i));if(!first.length)continue;
  const range=range07(f),edges=i=>neighbors(i).filter(j=>portOn9(j)&&friendly(j)&&distance07(i,j)<=range);
  const targets=i=>neighbors(i).filter(j=>j!==exclude&&portOn9(j)&&!friendly(j)&&distance07(i,j)<=range&&a.length<=SIZES[CITIES[j][1]].cap&&(state.cities[j].owner==='neutral'||relation(state.side,state.cities[j].owner)==='war'));
  for(const p of stagingPaths(f.city,first.map(o=>o.i),edges,targets)){
   const o=first.find(x=>x.i===p.route[0]);if(!o)continue;
   const relevant=!!regionMissing&&theaterOf(p.target)===g.region;
   out.push({...p,fleet:f.id,i:o.i,fuel:o.fuel,relevant,score:(relevant?6:0)-p.steps*2+(state.cities[p.target].owner==='neutral'?1:0)})
  }
 }
 return out.sort((a,b)=>b.score-a.score||a.steps-b.steps||a.fuel-b.fuel||a.fleet-b.fleet||a.target-b.target)
}
window.sd52FrontierPlans=frontierPlans;
const staging=document.createElement('details');staging.id='sd52Staging';staging.hidden=true;staging.innerHTML='<summary>새로운 작전 거점 찾기</summary><p class="muted">현재 게임 지도에서 우호 항구를 통해 이동할 수 있는 후보입니다. 이후 이동·출정 조건 및 승리는 보장되지 않습니다.</p><div id="sd52List"></div>';panel.before(staging);
const css52=document.createElement('style');css52.textContent='#sd52Staging{border:1px solid #657d79;background:#193441;margin:6px 0;padding:6px 8px}#sd52Staging[hidden]{display:none!important}#sd52Staging summary{min-height:42px;display:flex;align-items:center;color:var(--gold);font-weight:bold;cursor:pointer}#sd52Staging:not([open])>:not(summary){display:none!important}#sd52List{display:grid;gap:5px;grid-template-columns:repeat(auto-fit,minmax(145px,1fr))}#sd52List button{min-height:46px;text-align:left;white-space:normal}#sd52List small{display:block}';document.head.append(css52);
function paintStaging(){
 staging.hidden=!guard()||!mine(HOMES[state.side]);if(staging.hidden)return;
 const all=oldOptions(),direct=all.some(o=>o.kind==='attack'||o.kind==='recover');
 if(direct&&!staging.open){staging.querySelector('summary').textContent='새로운 작전 거점 찾기';$('sd52List').replaceChildren();return}
 const plans=frontierPlans(),unique=[],seen=new Set();
 for(const o of plans){const key=o.fleet+':'+o.i;if(seen.has(key))continue;seen.add(key);unique.push(o);if(unique.length===4)break}
 staging.querySelector('summary').textContent='새로운 작전 거점 찾기 · '+unique.length+'개 이동 후보';
 const host=$('sd52List');host.replaceChildren();
 for(const o of unique){const b=document.createElement('button');b.type='button';b.dataset.sd52Fleet=o.fleet;b.dataset.sd52Port=o.i;b.dataset.sd52Target=o.target;
 const title=document.createElement('b');title.textContent='제'+o.fleet+'함대 · '+name(o.i);
 const note=document.createElement('small');note.textContent=o.route.map(name).join(' → ')+' · 이후 후보 '+name(o.target)+' · '+o.steps+'회 이동'+(o.relevant?' · 목표 해역':'');
 b.append(title,note);b.onclick=()=>{if(!frontierPlans().some(x=>x.fleet===o.fleet&&x.i===o.i&&x.target===o.target))return toast8('작전 조건 변경');state.active=o.fleet;choosePort(o.i,true)};host.append(b)}
 if(!unique.length){const p=document.createElement('p');p.textContent='현재 우호 항구로 연결된 추가 작전 거점이 없습니다.';host.append(p)}
}
staging.addEventListener('toggle',()=>{if(staging.open)paintStaging()});
const ren=render;render=function(){ren();paint();paintStaging()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const r=ss(...a);paint();paintStaging();return r};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9044'};updateHome09();
})();
