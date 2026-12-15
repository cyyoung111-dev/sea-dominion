/* v0.9018: balance coalitions, not national assets. */
(()=>{
const sel=$('sd16Mode');
sel.replaceChildren(new Option('역사 기반 전력 · 동맹 균형 (추천)','alliance'),new Option('기존 역사 기반 전력 · 기존 외교','historic'));
sel.value='alliance';
$('sd16Balance').querySelector('small').textContent='기존 역사 시나리오의 국가별 함정·항구·산업·자원을 그대로 사용합니다. 동맹만 재구성하는 대체역사 모드이며 국가 수와 전력 차이는 허용합니다.';
// Optimize the aggregate of the original scenario, without editing any national assets.
function coalition(side,ks,weights,relationOf){
 const rest=ks.filter(k=>k!==side),len=rest.length,all=ks.reduce((v,k)=>v+weights[k],0);let best=null;
 if(ks.length>20){
  // Bounded subset-sum over aggregate integer strength. Keep one deterministic
  // representative per reachable total; choose nearest strength then diplomacy.
  const sums=new Map([[weights[side],[side]]]);
  for(const k of rest){for(const [v,A] of [...sums]){const t=v+weights[k];if(!sums.has(t))sums.set(t,[...A,k])}}
  for(const [a,A] of sums){if(A.length===ks.length)continue;const gap=Math.abs(all-2*a);if(best&&gap>best.gap)continue;const set=new Set(A),B=ks.filter(k=>!set.has(k));let cost=0;
   for(let i=0;i<ks.length;i++)for(let j=i+1;j<ks.length;j++){const x=ks[i],y=ks[j],r=relationOf(x,y),same=set.has(x)===set.has(y);if(r==='ally'&&!same||r==='war'&&same)cost++}
   if(!best||gap<best.gap||gap===best.gap&&cost<best.cost)best={A,B,gap,cost,a,all};
  }return best
 }
 for(let mask=0;mask<(1<<len)-1;mask++){
  let a=weights[side];for(let i=0;i<len;i++)if(mask&(1<<i))a+=weights[rest[i]];
  const gap=Math.abs(all-2*a);if(best&&gap>best.gap)continue;
  const A=[side,...rest.filter((_,i)=>mask&(1<<i))],B=rest.filter((_,i)=>!(mask&(1<<i)));const group=new Set(A);let cost=0;
  for(let i=0;i<ks.length;i++)for(let j=i+1;j<ks.length;j++){let x=ks[i],y=ks[j],r=relationOf(x,y),same=group.has(x)===group.has(y);if(r==='ally'&&!same||r==='war'&&same)cost++}
  if(!best||gap<best.gap||gap===best.gap&&cost<best.cost)best={A,B,gap,cost,a,all};
 }
 return best;
}
function arrange(){
 const ks=(state.activeNations9||nations).slice(),side=state.side;
 const naval=Object.fromEntries(ks.map(k=>[k,state.ships.filter(s=>SHIPS[s.k].side===k).reduce((v,s)=>v+total(s.hp),0)]));
 const industry=Object.fromEntries(ks.map(k=>[k,ownedPorts06(k).reduce((v,i)=>{const c=state.cities[i];return v+3*c.industry+2*c.commerce+c.port},0)]));
 const n=ks.reduce((v,k)=>v+naval[k],0),e=ks.reduce((v,k)=>v+industry[k],0);
 const weights=Object.fromEntries(ks.map(k=>[k,Math.max(1,Math.round(7000*naval[k]/Math.max(1,n)+3000*industry[k]/Math.max(1,e)))]));
 const best=coalition(side,ks,weights,relation);if(!best)return;
 const {A,B,a,all}=best,set=new Set(A);
 for(let i=0;i<ks.length;i++)for(let j=i+1;j<ks.length;j++){const x=ks[i],y=ks[j],key=pair(x,y);state.diplomacy[key]=set.has(x)===set.has(y)?'ally':'war';delete state.truce[key]}
 const share=Math.round(100*a/all);state.alliance18={teamA:A,teamB:B,share};
 log(state.logs,'역사 기반 동맹 균형 · A '+A.map(short03).join(', ')+' / B '+B.map(short03).join(', ')+' · 초기 종합 지수 '+share+':'+(100-share));
}
const previous=fresh;fresh=function(...args){if(sel.value!=='alliance')return previous(...args);const save=persist;persist=()=>true;try{previous(...args);arrange()}finally{persist=save}render();persist()};
const overview=drawOverview03;drawOverview03=function(){overview();const v=state?.alliance18;if(!v)return;const host=$('overview03'),box=document.createElement('div');box.id='sd18Coalitions';const title=document.createElement('b');title.textContent='초기 동맹 구성 · 종합 전력 지수 '+v.share+':'+(100-v.share);box.append(title);for(const [label,team] of [['A 진영',v.teamA],['B 진영',v.teamB]]){const line=document.createElement('div');line.textContent=label+' ('+team.length+'개국) · '+team.map(short03).join(' · ');box.append(line)}const note=document.createElement('small');note.textContent='초기 지수 = 함대 내구력 70% + 항구 산업·상업·군항 30%. 현재 전력은 정찰 기준. '+(Math.abs(50-v.share)>=10?'참가국 구성상 초기 격차가 큽니다. 참가국을 늘리거나 변경할 수 있습니다.':'국가별 전력을 강제 조정하지 않습니다.');box.append(note);host.prepend(box)};
const style=document.createElement('style');style.textContent='#sd18Coalitions{padding:8px;border:1px solid var(--line);border-radius:7px;margin:6px 0;font-size:12px;line-height:1.6}#sd18Coalitions b{color:var(--gold)}#sd18Coalitions small{display:block;color:var(--muted)}';document.head.append(style);
const validation=validate02;validate02=function(d){const x=validation(d),v=x.state.alliance18;if(v!==undefined){const ks=x.state.activeNations9||nations;if(!v||!Array.isArray(v.teamA)||!Array.isArray(v.teamB)||!v.teamA.includes(x.state.side)||!v.teamB.length||v.teamA.length+v.teamB.length!==ks.length||new Set([...v.teamA,...v.teamB]).size!==ks.length||[...v.teamA,...v.teamB].some(k=>!ks.includes(k))||!Number.isInteger(v.share)||v.share<0||v.share>100)throw Error('초기 동맹 데이터 오류')}return x};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9018'};updateHome09();
updateSetup9();
})();
