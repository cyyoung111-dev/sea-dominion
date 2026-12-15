/* v0.9046: fictional campaign recovery planning, based only on the game's public map. */
(()=>{
// Reverse shortest path with positive edge weights. No game state changes.
function paths(nodes,goal,edges,weight){
 const valid=new Set(nodes),incoming=new Map(nodes.map(i=>[i,[]])),dist=new Map(),next=new Map();
 if(!valid.has(goal))return {dist,next};
 for(const i of nodes)for(const j of edges(i))if(valid.has(j)){const w=weight(i,j);if(Number.isFinite(w)&&w>0)incoming.get(j).push([i,w])}
 dist.set(goal,0);const pending=new Set(nodes);
 while(pending.size){let best=null,d=Infinity;for(const i of pending){const n=dist.get(i)??Infinity;if(n<d){best=i;d=n}}
  if(best===null)break;pending.delete(best);
  for(const [i,w] of incoming.get(best)){if(!pending.has(i))continue;const n=d+w;if(n<(dist.get(i)??Infinity)){dist.set(i,n);next.set(i,best)}}
 }
 return {dist,next};
}
window.sd46Paths=paths;
function choices(){
 if(!state||battle||ended()||mine(HOMES[state.side]))return [];
 const home=HOMES[state.side],all=sd37Options(),out=[],nodes=CITIES.map((_,i)=>i).filter(portOn9);
 for(const f of state.fleets){
  const options=all.filter(o=>o.fleet===f.id);if(!options.length)continue;
  const a=shipsIn(f),range=range07(f),ready=a.reduce((n,s)=>n+total(s.hp),0)/Math.max(1,a.reduce((n,s)=>n+shipMax(s),0));
  const weight=(i,j)=>{
   if(distance07(i,j)>range)return Infinity;
   if(friendly(j))return 1;
   const owner=state.cities[j].owner;
   if(owner!=='neutral'&&relation(state.side,owner)!=='war')return Infinity;
   if(a.length>SIZES[CITIES[j][1]].cap)return Infinity;
   return 4;
  };
  const {dist,next}=paths(nodes,home,i=>neighbors(i),weight);
  for(const o of options){
   const remaining=dist.get(o.i)??Infinity,w=weight(f.city,o.i);
   if(!Number.isFinite(w+remaining)||remaining>=(dist.get(f.city)??Infinity))continue;
   let route=[o.i],j=o.i;while(next.has(j)&&route.length<=nodes.length){j=next.get(j);route.push(j)}
   if(route.at(-1)!==home)continue;
   const contested=route.filter(i=>!friendly(i)).length;
   out.push({...o,route,contested,weight:w+remaining,ready,cautious:!friendly(o.i)&&(a.length<2||ready<.65)});
  }
 }
 return out.sort((a,b)=>Number(a.cautious)-Number(b.cautious)||a.weight-b.weight||b.score-a.score||a.fleet-b.fleet||a.i-b.i);
}
window.sd46Choices=choices;
function rendezvous(f){
 if(!state||battle||ended()||!f)return [];
 const a=shipsIn(f),cap=Math.min(4,SIZES[CITIES[f.city][1]].cap);
 if(a.length>=cap||!a.length)return [];
 const spareAt=i=>state.ships.filter(s=>s.fleet==null&&s.city===i&&SHIPS[s.k]?.side===state.side&&total(s.hp)>0).length;
 const nodes=CITIES.map((_,i)=>i).filter(i=>portOn9(i)&&friendly(i));
 if(!nodes.includes(f.city))return [];
 const range=range07(f),weight=(i,j)=>distance07(i,j)<=range?1:Infinity;
 const legal=sd37Options().filter(o=>o.fleet===f.id&&friendly(o.i)),out=[];
 for(const i of ownedPorts06(state.side)){
  if(i===f.city)continue;
  const spare=spareAt(i),queued=state.queue.filter(q=>q.city===i).length;
  if(!spare&&!queued)continue;
  const {dist,next}=paths(nodes,i,j=>neighbors(j),weight);
  const steps=dist.get(f.city);
  if(!Number.isFinite(steps))continue;
  const first=legal.filter(o=>(dist.get(o.i)??Infinity)<steps).sort((a,b)=>dist.get(a.i)-dist.get(b.i)||b.score-a.score)[0];
  if(!first)continue;
  const route=[first.i];let j=first.i;while(next.has(j)&&route.length<=nodes.length){j=next.get(j);route.push(j)}
  if(route.at(-1)!==i)continue;
  out.push({fleet:f.id,i,first:first.i,route,steps:route.length,spare,queued});
 }
 return out.sort((a,b)=>Number(!a.spare)-Number(!b.spare)||a.steps-b.steps||b.spare-a.spare||a.i-b.i);
}
window.sd46Rendezvous=rendezvous;
function paintRendezvous(){
 if(!state||building9||home09||battle||section8!=='fleet')return;
 const host=$('fleetView');host.querySelector('#sd46Rendezvous')?.remove();
 const f=active();if(!f||ended())return;
 const options=rendezvous(f);if(!options.length)return;
 const box=document.createElement('section');box.id='sd46Rendezvous';box.className='sd34Box';
 const title=document.createElement('h3');title.textContent='예비 함정 합류 · 재편성';box.append(title);
 const note=document.createElement('p');note.className='muted';note.textContent='다른 자국 항구의 예비함·건조함을 합류 후보로 표시합니다. 이동과 완공 후 편성은 기존 명령으로 직접 수행합니다.';box.append(note);
 const grid=document.createElement('div');grid.className='sd34Grid';
 for(const o of options.slice(0,3)){
  const b=document.createElement('button');b.type='button';b.dataset.sd46Join=o.i;b.dataset.sd46First=o.first;
  const t=document.createElement('b');t.textContent=name(o.i)+' · 예비 '+o.spare+'척 / 건조 '+o.queued+'척';
  const d=document.createElement('small');d.textContent=o.route.map(i=>name(i)).join(' → ')+' · '+o.steps+'회 이동 후보';
  b.append(t,d);b.onclick=()=>{if(!rendezvous(active()).some(x=>x.i===o.i&&x.first===o.first))return toast8('합류 조건 변경');state.active=o.fleet;sectionSwitch8('map');choosePort(o.first,true)};grid.append(b);
 }
 box.append(grid);const anchor=$('sd43Rebuild')||$('sd31Ready');if(anchor)anchor.after(box);else host.prepend(box);
}

const panel=document.createElement('section');panel.id='sd46Recovery';panel.hidden=true;
$('sd38Recovery').after(panel);
const css=document.createElement('style');css.textContent='#sd46Recovery{border:1px solid #b29866;background:#213c45;padding:8px;margin:6px 0}#sd46Recovery[hidden]{display:none!important}#sd46Recovery h3{margin:0;color:var(--gold)}#sd46Recovery button{min-height:46px;white-space:normal;text-align:left}#sd46Recovery small{display:block}';document.head.append(css);
function paint(){
 panel.hidden=!state||building9||home09||!!battle||section8!=='map'||ended()||mine(HOMES[state.side]);if(panel.hidden)return;
 panel.replaceChildren();const title=document.createElement('h3');title.textContent='본토 회복 · 중간 거점 계획';panel.append(title);
 const note=document.createElement('p');note.className='muted';note.textContent='현재 게임 지도·함대 항속거리·외교 관계 기준의 가상 경로입니다. 적대 항구는 확보해야 하며 이후 이동이나 승리를 보장하지 않습니다.';panel.append(note);
 const options=choices(),grid=document.createElement('div');grid.className='sd34Grid';
 for(const o of options.slice(0,3)){const b=document.createElement('button');b.type='button';b.dataset.sd46Fleet=o.fleet;b.dataset.sd46Port=o.i;
  const t=document.createElement('b');t.textContent='제'+o.fleet+'함대 · '+name(o.i);
  const s=document.createElement('small');s.textContent=o.route.map(i=>name(i)).join(' → ')+' · 미확보 '+o.contested+'곳'+(o.cautious?' · 함대 재건 권장':'');
  b.append(t,s);b.onclick=()=>{if(!choices().some(x=>x.fleet===o.fleet&&x.i===o.i))return toast8('작전 조건 변경');state.active=o.fleet;choosePort(o.i,true)};grid.append(b)}
 if(!options.length){const p=document.createElement('p');p.textContent='현재 함대 조건으로 본토 방향의 연결 경로를 찾지 못했습니다. 함대 편성·항속거리·외교·보급을 확인하세요.';grid.append(p)}
 const f=document.createElement('button');f.type='button';f.textContent='함대 준비·편성 확인';f.onclick=()=>sectionSwitch8('fleet');grid.append(f);panel.append(grid);
}
const ren=render;render=function(){ren();paint()};const hq=renderHQ;renderHQ=function(){hq();paintRendezvous()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const r=ss(...a);paint();paintRendezvous();return r};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9046'};updateHome09();
})();
