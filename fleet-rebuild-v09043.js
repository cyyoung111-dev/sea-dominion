/* v0.9043: explicit fleet regeneration using existing licensed designs and legal production. */
(()=>{
const owned=()=>ownedPorts06(state.side),reserve=()=>Math.max(0,prefs01().reserve);
function plans(i){
 if(!state||battle||ended()||!mine(i)||!portOn9(i))return [];
 const d=eco06(),c=state.cities[i];if(state.queue.some(q=>q.city===i)||d.cities[i].damage>=40)return [];
 const seen=new Set([...state.ships.map(s=>s.k),...state.lost,...state.queue.map(q=>q.k)]);
 return Object.keys(SHIPS).filter(k=>{const q=SHIPS[k],m=mat06(q);return q.side===state.side&&!q.serial06&&!q.foreign05&&seen.has(k)&&allowedShip(k)&&!facility05(k,i)&&c.industry>=q.req&&c.port>=q.req&&d.family[family06(q)]>=Math.max(1,req05(q).level-1)&&Object.keys(m).every(r=>d.res[r]>=m[r])&&state.gold-Math.ceil(q.cost*.85)>=reserve()&&d.serial.length<250&&d.nextSerial<=1000}).sort((a,b)=>SHIPS[a].cost-SHIPS[b].cost||a.localeCompare(b))
}
window.sd43Plans=plans;
function order(i,k){if(!plans(i).includes(k))return false;return mass06(k,i)}
window.sd43Order=order;
function recoveryOptions(f){
 const ports=owned(),out=[];if(!f||battle||ended())return out;
 for(const i of ports){const spare=state.ships.filter(s=>s.fleet==null&&s.city===i&&SHIPS[s.k]?.side===state.side&&total(s.hp)>0).length,queued=state.queue.filter(q=>q.city===i).length,model=plans(i)[0],local=i===f.city;
 if(spare||queued||model)out.push({i,spare,queued,model,local,score:(local?100:0)+spare*10+queued*4+(model?2:0)})}
 return out.sort((a,b)=>b.score-a.score||a.i-b.i)
}
const css=document.createElement('style');css.textContent='#sd43Rebuild{background:#193441;border:1px solid #657d79;padding:8px;margin:6px 0}#sd43Rebuild h3{margin:0 0 5px;color:var(--gold)}#sd43Rebuild button{min-height:42px;white-space:normal;text-align:left}#sd43Rebuild .sd34Grid{margin-top:5px}';document.head.append(css);
function paint(){if(!state||building9||home09||battle||section8!=='fleet')return;const host=$('fleetView');host.querySelector('#sd43Rebuild')?.remove();const f=active();if(!f||ended()||shipsIn(f).length>=4)return;
 const box=document.createElement('section');box.id='sd43Rebuild';box.innerHTML='<h3>함대 재건 · 증산 및 예비 전력</h3><p class="muted">기존 설계·시설·물자·예산 조건 적용. 증산 함정은 완공 후 직접 편성합니다.</p>';
 const grid=document.createElement('div');grid.className='sd34Grid';
 for(const o of recoveryOptions(f).slice(0,4)){const btn=document.createElement('button');btn.type='button';btn.dataset.sd43Port=o.i;const q=o.model&&SHIPS[o.model];btn.innerHTML='<b>'+html8(name(o.i))+'</b><small>예비 '+o.spare+'척 · 건조 '+o.queued+'척'+(q?' · '+html8(q.name)+'급 증산 '+Math.ceil(q.cost*.85)+'금 / '+buildTime05(q)+'턴':'')+'</small>';
 if(q&&!o.spare&&!o.queued){btn.dataset.sd43Build=o.model;btn.onclick=()=>{if(confirm('증산 건조를 시작합니까?')){order(o.i,o.model);render();persist()}}}else{btn.onclick=()=>{sectionSwitch8('map');choosePort(o.i,true)}}grid.append(btn)}
 if(!grid.children.length){const p=document.createElement('p');p.textContent='현재 증산 가능 설계·시설·물자가 없습니다. 조선소 또는 내정에서 확인하세요.';grid.append(p)}
 const go=document.createElement('button');go.textContent='조선소 · 설계 및 시설 확인';go.onclick=()=>sectionSwitch8('yard');grid.append(go);box.append(grid);$('sd31Ready')?.after(box);if(!box.isConnected)host.prepend(box)
}
const hq=renderHQ;renderHQ=function(){hq();paint()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const x=ss(...a);paint();return x};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9043'};updateHome09();
})();