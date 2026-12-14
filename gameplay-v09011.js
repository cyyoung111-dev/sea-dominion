/* v0.9011: gameplay and mobile academy. Existing campaign fields stay compatible. */
(()=>{
const css=document.createElement('style');css.textContent=`
#sd11Turn{padding:8px;background:#102b39;border:1px solid #486575;border-radius:7px;margin:5px 0;font-size:12px}
#sd11Turn .row{gap:5px;margin-top:5px}#sd11Turn button{flex:1;min-height:42px;padding:5px}
#sd11Turn strong{color:var(--gold)}
#sd11AcademyIndex{width:100%;margin:5px 0 9px;min-height:44px}
#sd11LessonSteps{padding:9px 12px;background:#102a39;border:1px solid var(--line);border-radius:7px;font-size:13px;line-height:1.6}
#sd11LessonSteps ol{padding-left:20px;margin:5px 0}#sd11LessonSteps li{margin:5px 0}
#sd11LessonSteps p{font-size:12px;color:#bcd3da}
#sd11BattleHint{font-size:12px;padding:5px;color:#d6dfc5;line-height:1.4}
#sd11TradeGuard{display:block;padding:8px;border:1px solid var(--line);border-radius:6px;margin:5px 0;font-size:12px}
#sd11TradeGuard input{width:18px;height:18px;vertical-align:middle;accent-color:#e8c27b}
@media(max-width:760px){
#tutorial9{width:calc(100vw - 16px);max-height:92dvh;padding:10px!important}
#tutorial9 #lessonText9{font-size:13px!important;line-height:1.5}
#tutorial9 #practiceGrid9{max-width:min(100%,270px)}
#tutorial9 .dialog-actions8{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:4px}
#tutorial9 .dialog-actions8 button{min-height:44px}
#sd11Turn .row{display:grid;grid-template-columns:repeat(3,minmax(0,1fr))}
#sd11Turn button{font-size:12px!important;white-space:normal}
#sd11BattleHint{font-size:11px;padding:3px}
#sd10Brief .row button{min-width:0;padding:4px;white-space:normal}
#battleView.sd11-done .battle-layout8,#battleView.sd11-done #battleControls01,#battleView.sd11-done>.battle-guide8{display:none!important}
#battleView.sd11-done #battleLog{max-height:120px;overflow:auto}
#battleView.sd11-done #result{position:relative;z-index:8;margin-top:8px}
#battleView.sd11-done #returnMap{width:100%;min-height:48px}
}
`;document.head.append(css);
// Country doctrine changes the AI's risk tolerance without reading hidden fleets.
const doctrine={us:'carrier',jp:'carrier',uk:'escort',de:'sub',it:'surface',fr:'surface',su:'coastal',nl:'escort',au:'escort',ca:'escort',pl:'coastal',no:'escort',gr:'coastal',nz:'escort',cn:'coastal',fi:'coastal',ro:'coastal',br:'escort',th:'coastal',se:'coastal'};
const doctrineNames={carrier:'항공·기동',escort:'호송·항로',sub:'잠수·통상',surface:'수상함대',coastal:'연안 방어'};
function wear(){return Math.max(0,Math.min(100,Number(state?.ops07?.wear11)||0))}
function setWear(n){ops07().wear11=Math.max(0,Math.min(100,Math.round(n)))}
window.sd11DoctrineScore=(k,i,ships)=>{const type=doctrine[k]||'surface',size=CITIES[i][1],sp=specialty06(i);return type==='carrier'?(ships.some(s=>SHIPS[s.k].abbr==='CV')?3:0)+size:type==='sub'?(sp==='oil'?4:0)+(ships.some(s=>SHIPS[s.k].abbr==='SS')?3:0):type==='escort'?(sp==='trade'?4:0):type==='coastal'?(size<=2?3:-2):size*1.4};
window.sd11DoctrineRank=(k,ship)=>{const q=SHIPS[ship].abbr,type=doctrine[k]||'surface',fav={carrier:['CV','DD'],sub:['SS','DD'],escort:['DD','CL','AO'],surface:['BB','CA'],coastal:['DD','SS','CL']}[type];return fav.includes(q)?1:0};
const baseEstimate=estimate04;estimate04=function(k,i){let raw=baseEstimate(k,i),type=doctrine[k]||'surface',size=CITIES[i][1];return Math.max(0,raw*({carrier:.90,sub:size>=3?1.13:.92,surface:1,escort:1.10,coastal:size>=3?1.30:1.03}[type]||1))};
const baseUpkeep=upkeep02;upkeep02=function(){let fee=baseUpkeep();return state.turn<=12&&state.initialPorts<=3&&ownCount()<=3&&state.ships.filter(s=>SHIPS[s.k].side===state.side).length<=8?Math.ceil(fee*.8):fee};
const baseIncome=income;income=function(){return Math.floor(baseIncome()*(1-Math.min(.15,Math.max(0,wear()-30)*.003)))};
const oldFinish=finish;finish=function(win,retreat=false,enemyRetreat=false){const b=battle;if(!b||b.done)return;const ownLoss=b.own.ships.filter(s=>total(s.hp)===0).length,enemyLoss=b.enemy.ships.filter(s=>total(s.hp)===0).length;
setWear(wear()+2+ownLoss*5+(win?0:3));oldFinish(win,retreat,enemyRetreat);if(win&&enemyLoss>0){const d=eco06(),parts=Math.min(8,enemyLoss*2);d.res.parts=Math.min(9999,d.res.parts+parts);log(state.logs,'승전 수습 · 군수 부품 +'+parts);event07('전리품','군수 부품 +'+parts);b.salvage11=parts;$('resultText').textContent+=' · 군수 부품 +'+parts}persist()};
const oldTurn=endTurn;endTurn=function(){if(battle||ended())return;const before=state.turn,w=wear();oldTurn();if(state.turn>before){setWear(wear()-(eco06().tax==='low'?4:2));if(w>=50&&wear()>=50)log(state.logs,'장기전 피로 · 세입 감소 적용');render();persist()}};
// Optional stock and budget guard for already authorized trade contracts.
const oldTrade=tradeTick06;tradeTick06=function(){if(!prefs01().tradeGuard11)return oldTrade();const d=eco06(),orig=d.routes,changed=[];let cash=Math.max(0,state.gold-prefs01().reserve),availableStock={...d.res},sellStock={...d.res};try{for(const r of orig){let q=r.qty;if(r.dir==='buy'){const capPrice=Math.ceil(({steel:3,food:2,oil:4,parts:4}[r.r])*1.5);q=Math.min(q,Math.floor(cash/capPrice),Math.max(0,Math.floor(100-availableStock[r.r])));cash-=q*capPrice;availableStock[r.r]+=q}else{q=Math.min(q,Math.max(0,sellStock[r.r]-40));sellStock[r.r]-=q}if(q<=0){r.last='비축 보호 · 거래 보류';continue}changed.push([r,r.qty]);r.qty=q}d.routes=changed.map(([r])=>r);oldTrade()}finally{for(const [r,q] of changed)r.qty=q;d.routes=orig}};
// Academy uses the existing isolated practice board, not real campaign state.
const chapters=[
['캠페인 시작','처음에는 소형 캠페인과 초급 난이도가 적합합니다.','map',['메인 메뉴 → 새 게임 → 국가 선택','소형(4개국·18항구), 초급, 국가별 목표 선택','역사 모드는 일부 연대 제한, 자유 모드는 대체역사입니다.'],'기존 게임이 있다면 이어하기를 사용하세요. 새 게임은 백업되며 클라우드 저장을 자동 교체하지 않습니다.'],
['지도와 해상권역','지도는 전체 영토와 항구의 공개 정보를 보여줍니다.','map',['지도에서 항구를 누르거나 목적지 선택 목록 사용','＋/−로 확대·축소하고 주둔항 버튼으로 돌아가기','해상권역·국가별 현황을 펼쳐 항구 점유율과 외교 확인'],'적국의 정확한 전력은 정찰 전에는 알 수 없습니다.'],
['함대와 지휘관','함대마다 주둔지, 행동 여부, 보급이 다릅니다.','fleet',['함대 메뉴에서 예비함을 배속','사령관과 부관을 임명하거나 지도에서 추천','대형 함정은 강력하지만 전장 출전 한도·유지비 확인'],'구축함·순양함·잠수함·항공모함·지원함을 임무에 맞게 조합하세요.'],
['첫 출정과 작전 예약','지도에서 대부분의 작전 명령을 처리합니다.','map',['다음 함대 또는 함대 선택 목록에서 행동 가능한 함대 선택','목적지 선택 → 정찰 → 이동/공격 조건 확인','즉시 이동/공격 또는 작전 예약 → 턴 종료'],'예약 공격으로 실제 해전이 열리면 전투를 끝낸 뒤 다시 턴을 종료합니다.'],
['정찰과 정보전','정찰 보고는 관측 시점의 정보이며 실제 전력과 다를 수 있습니다.','map',['지도 정찰 버튼으로 항구 주둔 함정 수 확인','정보 메뉴에서 정보원·암호 해독·정보 장교 설정','정찰 시점과 범위, 기상, 적국 방첩 여부를 고려'],'미확인 또는 만료 보고라면 공격 위험도가 확정된 것이 아닙니다.'],
['해전 배치','전투 전 함정 위치를 정합니다.','map',['분산·밀집·횡렬 진형 중 선택','아군 격자에서 위치와 방향을 직접 조정할 수 있음','배치 완료 버튼으로 교전 시작'],'분산하면 광역 공격의 동시 피해를 줄일 수 있습니다.'],
['해전 실습','아래 연습장은 실제 게임과 분리되어 있습니다. 적 3칸을 찾아보세요.','practice',['소나 선택 후 중앙 해역을 탐지','숫자가 있는 주변 3×3 범위를 주포로 조사','명중 주변을 공격하고 AP가 없으면 연습 턴 종료'],'소나 숫자는 정확한 좌표가 아니라 남은 함정 칸 수입니다.'],
['실전 무기와 행동력','무기마다 공격 범위와 필요한 행동력이 다릅니다.','map',['주포 1 AP, 연사·어뢰·중포격 2 AP, 항공 3 AP','함정 및 무기 선택 → 적 격자 지정 → 공격 실행','상세 명령에서 함정 이동·해상 보급, 또는 자동 전투 사용'],'중포격은 장갑이 두꺼운 명중 칸, 광역 무기는 탐색 범위에 유리합니다. 폭풍에서는 항공 공격 불가.'],
['보급과 방어','전쟁은 항구와 보급망을 유지해야 지속됩니다.','map',['보급 주의 함대 수와 연결 상태 확인','보급 가능한 주둔항에서 수리·보급 또는 위임','무방비 인접 항구에는 방어 함대 배치'],'장거리 항해 후에는 정비가 필요할 수 있습니다.'],
['도시와 조선소','항구마다 개발 한계와 산업 특성이 다릅니다.','yard',['아군 항구 관리에서 인구·상업·공업·군항 상한 확인','총독 임명 및 개발·복구','조선소에서 기술·시설·자원·기간을 확인해 함정 생산'],'전초기지는 대형 조선소로 무한 발전할 수 없습니다.'],
['교역과 연구','자원 재고를 확인하고 부족한 품목을 수입합니다.','map',['국가·교역 메뉴 → 교역·호송','교역국·항구·품목·수량 선택 후 계약 체결','비축 보호를 켜면 기존 계약의 수량을 자금과 재고 기준으로 제한'],'외국 함정은 설계 확보 및 연구를 거쳐 생산하며 교역 손실은 기상과 호위에 영향을 받습니다.'],
['턴 운영과 클라우드','반복 관리 대신 작전 계획과 국가 정책에 집중하세요.','map',['지도 체크리스트에서 보급·위협·예약 확인','안전 위임을 설정하고 필요한 함대만 직접 운용','턴 종료 → 결과 확인 → 클라우드 저장 상태 확인'],'같은 계정으로 클라우드 이어하기를 사용하고 동기화가 완료된 후 다른 기기로 전환하세요.']
];
lessons9.splice(0,lessons9.length,...chapters.map((c,i)=>[(i+1)+'. '+c[0],c[1],c[2]]));
const index=document.createElement('select');index.id='sd11AcademyIndex';index.setAttribute('aria-label','튜토리얼 과정');chapters.forEach((c,i)=>index.add(new Option((i+1)+'. '+c[0],String(i))));$('lessonTitle9').before(index);
const steps=document.createElement('div');steps.id='sd11LessonSteps';$('lessonText9').after(steps);
const drawBase=drawLesson9;drawLesson9=function(){drawBase();const c=chapters[lesson9];index.value=String(lesson9);steps.replaceChildren();const ol=document.createElement('ol');for(const step of c[3]){const li=document.createElement('li');li.textContent=step;ol.append(li)}const p=document.createElement('p');p.textContent=c[4];steps.append(ol,p);if(c[2]==='practice')$('lessonNext9').textContent=practice9.hp===0?'다음 →':'실습 건너뛰기 →'};
index.onchange=()=>{lesson9=Number(index.value);drawLesson9()};
const drawPracticeBase=drawPractice9;drawPractice9=function(){drawPracticeBase();if(chapters[lesson9]?.[2]==='practice')$('lessonNext9').textContent=practice9.hp===0?'다음 →':'실습 건너뛰기 →'};
// Single command checklist; no extra mandatory clicks.
const turn=document.createElement('div');turn.id='sd11Turn';turn.innerHTML='<strong>턴 운영 체크</strong><div id="sd11TurnText"></div><div class="row"><button id="sd11Advice">추천 작전</button><button id="sd11Delegate">안전 위임</button><button id="sd11Learn">튜토리얼</button></div>';
$('sd10Brief').after(turn);
$('sd11Learn').onclick=openTutorial9;
$('sd11Advice').onclick=()=>{$('coachAction9').click();if(matchMedia('(max-width:760px)').matches&&section8==='map'&&!battle)$('sd10Command').scrollIntoView({block:'nearest'})};
$('sd11Delegate').onclick=()=>{if(!state||battle)return;if(!confirm('도시 개발·수리·보급·인사·복구를 위임합니다. 함정 건조와 공격은 직접 결정합니다. 적용할까요?'))return;let p=prefs01();Object.assign(p,{development:true,repair:true,supply:true,personnel:true,build:false,tradeGuard11:true});eco06().auto=true;render();persist();toast8('안전 위임 적용')};
const hint=document.createElement('div');hint.id='sd11BattleHint';$('sd10BattleDock').after(hint);
function battleHint(){const b=battle;if(!b)return;hint.hidden=!!b.done||!!b.deploy01;const s=selectedShip(),k=SHIPS[s?.k]?.abbr;let msg=!available(mode)?'사용 가능한 함정 또는 무기로 변경하세요.':mode==='sonar'?'소나: 3×3 범위의 남은 함정 칸 수':mode==='heavy'?'중포격: 확인된 손상 칸에 집중':mode==='torpedo'?'어뢰: 세로 4칸 공격':mode==='air'?'항공: 3×3 광역 공격':mode==='salvo'?'연사: 가로 3칸 공격':'주포: 한 칸 공격 · 명중 주변을 탐색';hint.textContent=(k?k+' · ':'')+msg}
const prevBattle=renderBattle;renderBattle=function(){prevBattle();battleHint();$('battleView').classList.toggle('sd11-done',!!battle?.done);if(battle?.done&&battle.salvage11)$('resultText').textContent+=' · 군수 부품 +'+battle.salvage11};
const prevRender=render;render=function(){prevRender();if(!state||battle||home09)return;let f=state.fleets.filter(g=>g.used!==state.turn&&shipsIn(g).length).length;$('sd11TurnText').textContent='행동 가능 '+f+'함대 · 예상 세입 '+income()+'금 · 유지비 '+upkeep02()+'금 · 전쟁 피로 '+wear()+'/100 · 국가 성향 '+(doctrineNames[doctrine[state.side]]||'수상함대');};
const oldEco=drawEco06;drawEco06=function(){oldEco();if(ecoTab06!=='trade')return;const panel=$('ecoPane06'),label=document.createElement('label');label.id='sd11TradeGuard';label.innerHTML='<input type="checkbox"> 비축 보호 · 수입 목표 100, 수출 최소 40, 예산 하한 유지';const c=label.querySelector('input');c.checked=!!prefs01().tradeGuard11;c.onchange=()=>{prefs01().tradeGuard11=c.checked;persist()};panel.prepend(label)};
})();
