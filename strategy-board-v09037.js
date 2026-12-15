/* v0.9037: campaign decisions without hidden intelligence or automatic combat. */
(()=>{
const reserve=()=>Math.max(0,prefs01().reserve);
function options(){
 if(!state||battle||ended())return [];
 const prev=state.active,out=[],ports=ownedPorts06(state.side),lostHome=!mine(HOMES[state.side]);
 const g=state.national30,regionNeed=state.goal==='national'&&Number.isInteger(g?.region)&&g.regionTarget&&
  goalStatus().conditions?.some(x=>x.label.includes('자국·동맹 항구')&&!x.ok);
 const frontier=i=>neighbors(i).filter(j=>state.cities[j].owner!=='neutral'&&relation(state.side,state.cities[j].owner)==='war').length;
 try{for(const f of state.fleets){const ships=shipsIn(f);if(!ships.length||f.used===state.turn)continue;state.active=f.id;
  for(const i of neighbors(f.city)){if(launchError(i))continue;const move=friendly(i),source=f.city,owner=state.cities[i].owner,sp=specialty06(i),fuel=fuelCost(i,f),gold=move?0:cost(i);
  const home=i===HOMES[state.side],defend=mine(i)&&frontier(i)>0&&!ownFleets(i).some(g=>g.id!==f.id&&shipsIn(g).length);
  const ready=ships.reduce((n,s)=>n+total(s.hp),0)/Math.max(1,ships.reduce((n,s)=>n+shipMax(s),0));
  if(!move&&state.gold-gold<reserve())continue;
  const kind=!move&&home&&lostHome?'recover':move?(defend?'defend':!connectedSupply(source)&&connectedSupply(i)?'supply':'move'):'attack';
  let score=kind==='recover'?30:kind==='defend'?12+(home?8:0):kind==='supply'?14:kind==='attack'?8+(owner==='neutral'?3:0)+CITIES[i][1]+(sp==='oil'?2:0):3+frontier(i)*2;
  if(kind==='attack'||kind==='recover'){if(kind==='attack'&&regionNeed&&theaterOf(i)===g.region&&ready>=.65)score+=5;score-=ready<.65?8:0;score-=ships.some(s=>s.ammo>0||s.special>0)?0:10;if(source===HOMES[state.side]&&frontier(source)>0)score-=4;}
  if(move&&frontier(i)===0&&frontier(source)>0&&kind!=='supply')score-=3;
  out.push({fleet:f.id,i,kind,score:score-fuel*.025,fuel,gold,owner});
 }
 }}finally{state.active=prev}
 return out.sort((a,b)=>b.score-a.score||a.fuel-b.fuel||a.fleet-b.fleet||a.i-b.i);
}
window.sd37Options=options;
const panel=document.createElement('section');panel.id='sd37Council';panel.hidden=true;panel.innerHTML='<h3>참모회의 · 작전 후보</h3><p class="muted" id="sd37Note"></p><div id="sd37Choices"></div>';$('sd29Report').after(panel);
const css=document.createElement('style');css.textContent='#sd37Council{background:#193441;border:1px solid #657d79;margin:6px 0;padding:8px}#sd37Council[hidden]{display:none!important}#sd37Council h3{color:var(--gold);margin:0}#sd37Choices{display:grid;grid-template-columns:repeat(auto-fit,minmax(135px,1fr));gap:5px}#sd37Choices button{min-height:46px;text-align:left;white-space:normal}#sd37Choices small{display:block;line-height:1.35}#sd37Choices .sd28Icon{width:24px;height:16px}';document.head.append(css);
const labels={recover:'본토 탈환',attack:'해상권 확대',defend:'전선 방어',supply:'보급선 복귀',move:'함대 재배치'};
function paint(){panel.hidden=building9||!state||home09||!!battle||section8!=='map'||ended();if(panel.hidden)return;const all=options(),host=$('sd37Choices');host.replaceChildren();$('sd37Note').textContent='공개 항구·외교 및 아군 전력 기준 · 최소 자금 '+reserve()+'금 · 선택만 하며 출정은 직접 결정';
 const shortlist=[];for(const kind of ['recover','defend','supply','attack','move']){const o=all.find(x=>x.kind===kind);if(o)shortlist.push(o)}
 for(const o of shortlist.sort((a,b)=>b.score-a.score)){const b=document.createElement('button');b.type='button';b.dataset.sd37=o.kind;b.dataset.sd37Fleet=String(o.fleet);b.dataset.sd37Port=String(o.i);b.setAttribute('aria-pressed',String(state.active===o.fleet&&selectedCity===o.i));b.innerHTML=window.sd28Icon(['attack','recover'].includes(o.kind)?'fleet':'map')+'<b>'+labels[o.kind]+' · '+html8(name(o.i))+'</b><small>제'+o.fleet+'함대 · '+html8(short03(o.owner))+' · 연료 '+o.fuel+(o.gold?' · '+o.gold+'금':'')+'</small>';b.onclick=e=>{const current=options().find(x=>x.fleet===o.fleet&&x.i===o.i&&x.kind===o.kind);if(!current)return toast8('작전 조건 변경 · 다시 선택');state.active=o.fleet;choosePort(o.i,true);window.sd81SyncCouncil?.();if(e.detail===0)document.getElementById('sd81Execute')?.focus({preventScroll:true})};host.append(b)}
 const quick=$('sd81Shortcuts')||host;if(quick!==host)quick.replaceChildren();for(const [title,desc,fn] of [['내정·무역','경제 기반과 비축 관리',()=>openEco06()],['인사·육성','총독 및 제독 관리',()=>sectionSwitch8('people')],['함대 준비','수리·보급·건조',()=>sectionSwitch8('fleet')]]){const b=document.createElement('button');b.type='button';b.innerHTML='<b>'+title+'</b><small>'+desc+'</small>';b.onclick=fn;quick.append(b)}
}
const ren=render;render=function(){ren();paint()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const x=ss(...a);paint();return x};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9037'};updateHome09();
})();
