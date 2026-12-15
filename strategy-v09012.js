/* v0.9012: strategic depth and independent practical campaign. */
(()=>{
const css=document.createElement('style');css.textContent=`
#sd12Fleet,#sd12Policy{padding:8px;background:#102b39;border:1px solid #486575;border-radius:7px;margin:6px 0;font-size:12px}
#sd12Fleet .row{gap:5px}#sd12Fleet button{min-height:42px}#sd12Fleet select{flex:1;min-width:0}
#sd12Academy{width:min(490px,calc(100vw - 16px));max-height:92dvh}
#sd12TrainingGrid{display:grid;grid-template-columns:repeat(6,1fr);gap:3px;max-width:300px;margin:8px auto}
#sd12TrainingGrid button{aspect-ratio:1;min-height:0;padding:0;font-size:14px!important}
#sd12TrainingGrid button.hit{background:#8f4c49}#sd12TrainingGrid button.miss{background:#304451}
#sd12TrainingGrid button.scan{background:#486d75}
#sd12TrainingActions{display:flex;flex-wrap:wrap;gap:5px}#sd12TrainingActions button{flex:1 1 42%;min-height:44px}
#sd12TrainingStatus{padding:7px;background:#173546;border-radius:5px}
#sd12Role{font-size:11px;color:#c9dfdf;padding:3px}
#sd12PinchNote{font-size:11px;color:var(--muted)}
@media(max-width:760px){#sd12Fleet .row>*{min-height:44px}#sd12Academy{padding:10px!important}#sd12Academy h2{font-size:17px!important}#sd12TrainingGrid{max-width:270px}#sd12TrainingActions button{font-size:13px!important}#atlas{touch-action:none}}
`;document.head.append(css);
// Symmetric arcade combat interactions. No hidden-target information is shown.
window.sd12Damage=(f,i,w,base)=>{const cell=f.cells[i],s=cell&&f.ships[cell[0]],kind=s&&SHIPS[s.k].abbr;if(!kind)return base;return base+(w==='torpedo'&&['BB','CV','CA'].includes(kind)?1:0)+(w==='air'&&['AO','CV'].includes(kind)?1:0)};
const role={BB:'전함 · 중포격으로 장갑 구획 집중',CV:'항공모함 · 광역 공격, 항공모함·지원함 추가 피해',SS:'잠수함 · 어뢰로 대형함 추가 피해',DD:'구축함 · 탐색과 어뢰/연사 지원',CL:'경순양함 · 탐색 및 호위',CA:'중순양함 · 수상 공격',AO:'지원함 · 아군 탄약 보급'};
WEAPONS.torpedo.desc+=' 대형함(BB/CV/CA)에 추가 피해 1.';
WEAPONS.air.desc+=' 항공모함·지원함에 추가 피해 1.';
const roleText=document.createElement('div');roleText.id='sd12Role';$('sd11BattleHint').after(roleText);
const oldBattle=renderBattle;renderBattle=function(){oldBattle();let s=selectedShip();roleText.textContent=!battle||battle.done||battle.deploy01?'':role[SHIPS[s?.k]?.abbr]||''};
// Recommend only real, co-located reserves, leaving existing fleet members untouched.
const profiles={attack:['BB','CV','CA','DD','SS','CL','AO'],recon:['DD','SS','CL','CV','CA','AO','BB'],escort:['DD','CL','CA','AO','SS','CV','BB'],range:['AO','CV','SS','BB','CA','CL','DD']};
function candidates(f,kind,i){if(!f||!mine(f.city)||f.used===state.turn)return [];let cap=Number.isInteger(i)&&state.cities[i]&&portOn9(i)&&i!==f.city&&neighbors(f.city).includes(i)&&!friendly(i)?SIZES[CITIES[i][1]].cap:7;let space=Math.max(0,cap-shipsIn(f).length),rank=profiles[kind]||profiles.attack;return cityShips(f.city).filter(s=>SHIPS[s.k].side===state.side&&total(s.hp)>0).sort((a,b)=>rank.indexOf(SHIPS[a.k].abbr)-rank.indexOf(SHIPS[b.k].abbr)||total(b.hp)-total(a.hp)).slice(0,space)}
const fleet=document.createElement('details');fleet.id='sd12Fleet';fleet.innerHTML='<summary>목적별 함대 편성</summary><div class="row"><select id="sd12Mission" aria-label="편성 목적"><option value="attack">공격</option><option value="recon">정찰</option><option value="escort">호송</option><option value="range">장거리</option></select><button id="sd12Fill">추천 배속</button></div><div id="sd12FleetList"></div>';
$('sd11Turn').after(fleet);
function refreshFleet(){if(!state||home09||battle)return;let f=active(),a=candidates(f,$('sd12Mission').value,selectedCity);$('sd12FleetList').textContent=a.length?a.map(s=>SHIPS[s.k].name+' ('+SHIPS[s.k].abbr+')').join(' · '):'배속 가능한 예비함 없음 또는 출전 한도 도달';$('sd12Fill').disabled=!a.length}
$('sd12Mission').onchange=refreshFleet;$('sd12Fill').onclick=()=>{let f=active(),a=candidates(f,$('sd12Mission').value,selectedCity);if(!a.length||!confirm('추천 예비함 '+a.length+'척을 현재 함대에 배속할까요?'))return;for(let s of a){s.fleet=f.id;delete s.city}log(state.logs,'제'+f.id+'함대 · 추천 예비함 '+a.length+'척 배속');render();persist()};
// Salvage one design from a confirmed enemy loss; research and industry are still required.
const oldFinish=finish;finish=function(win,retreat=false,enemyRetreat=false){let b=battle;if(!b||b.done)return;let key=win&&b.kind==='attack'&&b.enemy.ships.find(s=>total(s.hp)===0&&originalSet05.has(s.k)&&SHIPS[s.k].side!==state.side&&!naval05().plans.includes(s.k))?.k;oldFinish(win,retreat,enemyRetreat);if(key&&mine(b.target)){naval05().plans.push(key);b.design12=key;log(state.logs,'노획 설계 자료 · '+SHIPS[key].name+' · 개량 연구 필요');event07('설계 확보',SHIPS[key].name);render();persist()}};
const battle12=renderBattle;renderBattle=function(){battle12();if(battle?.done&&battle.design12&&SHIPS[battle.design12])$('resultText').textContent+=' · 설계 자료 '+SHIPS[battle.design12].name+' 확보'};
// AI-to-AI commerce uses only their own stock and cash, never player's assets or hidden fleet data.
function aiTrade(){const d=eco06(),ks=nations.filter(k=>k!==state.side&&nationOn9(k)&&ownedPorts06(k).length);let count=0;for(const k of ks){let stock=d.foreign[k],r=Object.keys(RES06).sort((a,b)=>stock[a]-stock[b])[0];if(stock[r]>=40)continue;let peer=ks.filter(j=>j!==k&&['ally','peace','truce'].includes(relation(k,j))&&d.foreign[j][r]>80).sort((a,b)=>d.foreign[b][r]-d.foreign[a][r])[0];if(!peer)continue;let price=price06(r,peer),q=Math.min(5,40-stock[r],d.foreign[peer][r]-80,Math.floor(Math.max(0,(state.aiTreasury[k]||0)-40)/price));if(q<=0)continue;stock[r]+=q;d.foreign[peer][r]-=q;state.aiTreasury[k]-=q*price;state.aiTreasury[peer]=(state.aiTreasury[peer]||0)+q*price;count++}return count}
window.sd12AITrade=aiTrade;
// In free-history mode, two cash-strained AI countries may agree to a brief truce.
function aiPeace(){if(state.history!=='free'||state.turn%6!==0)return false;const ks=nations.filter(k=>k!==state.side&&nationOn9(k)&&ownedPorts06(k).length&&(state.aiTreasury[k]||0)<100);for(let i=0;i<ks.length;i++)for(let j=i+1;j<ks.length;j++){let a=ks[i],b=ks[j];if(relation(a,b)!=='war'||!ownedPorts06(a).some(x=>neighbors(x).some(y=>state.cities[y].owner===b)))continue;let key=pair(a,b);state.diplomacy[key]='truce';state.truce[key]=state.turn+3;log(state.logs,short03(a)+' · '+short03(b)+' 3턴 휴전');return true}return false}
window.sd12AIPeace=aiPeace;
const oldTurn=endTurn;endTurn=function(){if(battle||ended())return;let t=state.turn;oldTurn();if(state.turn===t)return;let n=aiTrade();if(n)log(state.logs,'외국 간 교역 활동 '+n+'건 · 세부 재고 비공개');aiPeace();render();persist()};
const policy=document.createElement('div');policy.id='sd12Policy';$('sd12Fleet').after(policy);
const oldRender=render;render=function(){oldRender();if(building9||!state||home09||battle)return;refreshFleet();const d=eco06(),w=state.ops07?.wear11||0;const rec=w>=50?'security':d.res.parts<30?'industry':state.events?.includes('1944')?'industry':state.events?.includes('1943')?'trade':state.events?.includes('1942')?'industry':null;policy.replaceChildren();let title=document.createElement('b');title.textContent=short03(state.side)+' · '+leaderText04(state.side);let line=document.createElement('div');line.textContent='국가 정책 '+POL06[d.policy]+' · '+(w>=50?'장기전 피로: 낮은 세율과 치안 검토':d.res.parts<30?'군수 부품 부족: 산업 정책 검토':state.events?.includes('1944')?'1944 생산 확대: 산업 정책 검토':state.events?.includes('1943')?'호송체계 발전: 교역 정책 검토':state.events?.includes('1942')?'전시 산업 동원: 산업 정책 검토':'경제 기반과 보급망 확보 권장');policy.append(title,line);if(rec&&rec!==d.policy){let button=document.createElement('button');button.textContent=POL06[rec]+' 정책 적용';button.onclick=()=>{if(!battle&&!ended()&&confirm(POL06[rec]+' 정책으로 변경할까요?')){eco06().policy=rec;render();persist()}};policy.append(button)}};
// Touch pinch: two fingers zoom; ordinary tap and drag retain existing map semantics.
let pinch=null;const atlas=$('atlas');
atlas.addEventListener('touchstart',e=>{if(e.touches.length===2){const [a,b]=e.touches;pinch={dist:Math.hypot(a.clientX-b.clientX,a.clientY-b.clientY),view:[...atlasView]};drag=null;e.preventDefault()}},{passive:false});
atlas.addEventListener('touchmove',e=>{if(!pinch||e.touches.length!==2)return;const [a,b]=e.touches,d=Math.hypot(a.clientX-b.clientX,a.clientY-b.clientY);if(d<8)return;drag=null;e.preventDefault();const [x,y,w,h]=pinch.view,nw=Math.max(5,Math.min(360,w*pinch.dist/d)),ratio=nw/w;atlasView=[x+(w-nw)/2,y+(h-h*ratio)/2,nw,h*ratio];queueAtlas02()},{passive:false});
for(const type of ['touchend','touchcancel'])atlas.addEventListener(type,()=>{if(pinch){pinch=null;drag=null;skipClick=true;setTimeout(()=>skipClick=false,150)}});
const note=document.createElement('small');note.id='sd12PinchNote';note.textContent='터치: 항구 선택 · 드래그 이동 · 두 손가락 확대/축소';document.querySelector('.atlas-frame').after(note);
// Fully isolated short training campaign with actual decisions and practice grid.
const dialog=document.createElement('dialog');dialog.id='sd12Academy';dialog.className='setup8';dialog.innerHTML='<h2>초보자 작전 실습</h2><p class="muted">가상 훈련 캠페인 · 실제 게임 및 클라우드 저장과 분리</p><div id="sd12TrainingStatus"></div><h3 id="sd12TrainingTitle"></h3><p id="sd12TrainingHint"></p><div id="sd12TrainingGrid" hidden></div><div id="sd12TrainingActions"></div><div class="row"><button id="sd12Restart">처음부터</button><button id="sd12Close">나가기</button></div>';document.querySelector('main').append(dialog);
let tr;
function training(){tr={step:0,gold:100,industry:1,ships:1,turn:1,ap:3,hp:3,mode:'sonar',scan:new Map(),shots:new Set(),enemy:new Set([8,9,15]),ports:1};drawTraining()}
function drawTraining(){let p=tr,a=$('sd12TrainingActions'),g=$('sd12TrainingGrid');a.replaceChildren();g.replaceChildren();g.hidden=p.step!==4;g.style.display=p.step===4?'grid':'none';$('sd12TrainingStatus').textContent='자금 '+p.gold+' · 공업 '+p.industry+'/2 · 함정 '+p.ships+' · 항구 '+p.ports+' · 턴 '+p.turn;$('sd12TrainingTitle').textContent=['1. 항구 개발','2. 함정 편성','3. 적 항구 정찰','4. 출정','5. 해전','6. 첫 영토 확보'][p.step];$('sd12TrainingHint').textContent=['공업을 개발하여 조선 기반을 확보하세요.','예비 구축함을 함대에 배속하세요.','적 함정 수는 정찰 전에는 미확인입니다.','정찰 결과: 적 함정 1척, 3구획. 출정하세요.','소나로 3×3 해역을 탐지하고 주포로 3구획을 격침하세요. AP '+p.ap+'/3 · 적 내구 '+p.hp+'/3','승리했습니다. 적 항구를 확보했습니다. 실제 캠페인에서는 전투 후 보급과 방어를 확인하세요.'][p.step];let btn=(t,fn)=>{let x=document.createElement('button');x.textContent=t;x.onclick=fn;a.append(x)};
if(p.step<4){let costs=[20,0,12,10];btn(['공업 개발 20금','예비 구축함 배속','정찰 12금','출정 10금'][p.step],()=>{p.gold-=costs[p.step];if(p.step===0)p.industry++;if(p.step===1)p.ships++;p.step++;drawTraining()})}
else if(p.step===4){btn('소나'+(p.mode==='sonar'?' ✓':''),()=>{p.mode='sonar';drawTraining()});btn('주포'+(p.mode==='shell'?' ✓':''),()=>{p.mode='shell';drawTraining()});btn('다음 전투 턴',()=>{p.turn++;p.ap=3;drawTraining()});for(let i=0;i<36;i++){let x=document.createElement('button');let hit=p.shots.has(i)&&p.enemy.has(i);x.textContent=p.shots.has(i)?hit?'■':'×':p.scan.has(i)?p.scan.get(i):'?';x.className=p.shots.has(i)?hit?'hit':'miss':p.scan.has(i)?'scan':'';x.disabled=!p.ap||(p.mode==='sonar'?p.scan.has(i):p.shots.has(i));x.setAttribute('aria-label',coord(6,i)+' '+x.textContent);x.onclick=()=>{p.ap--;if(p.mode==='sonar'){p.scan.set(i,[...p.enemy].filter(j=>!p.shots.has(j)&&Math.abs(j%6-i%6)<=1&&Math.abs(Math.floor(j/6)-Math.floor(i/6))<=1).length)}else{p.shots.add(i);if(p.enemy.has(i))p.hp--}if(!p.hp){p.step=5;p.ports=2;p.gold+=30}drawTraining()};g.append(x)}}else btn('훈련 완료',()=>dialog.close())}
function openTraining(){training();dialog.showModal()}
$('sd12Restart').onclick=training;$('sd12Close').onclick=()=>dialog.close();
const start=document.createElement('button');start.id='sd12Training';start.textContent='초보자 실습 캠페인';start.className='home-tile09';start.onclick=openTraining;$('homeTutorial09').after(start);
const inGame=document.createElement('button');inGame.textContent='실습 캠페인';inGame.onclick=openTraining;$('sd11Learn').after(inGame);
})();
