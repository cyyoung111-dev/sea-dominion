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
const oldTrade=tradeTick06;tradeTick06=function(){if(!prefs01().tradeGuard11)return oldTrade();if(window.sd76Trade)return sd76Trade.settle(oldTrade);const d=eco06(),orig=d.routes,changed=[];let cash=Math.max(0,state.gold-prefs01().reserve),availableStock={...d.res},sellStock={...d.res};try{for(const r of orig){let q=r.qty;if(r.dir==='buy'){const capPrice=Math.ceil(({steel:3,food:2,oil:4,parts:4}[r.r])*1.5);q=Math.min(q,Math.floor(cash/capPrice),Math.max(0,Math.floor(100-availableStock[r.r])));cash-=q*capPrice;availableStock[r.r]+=q}else{q=Math.min(q,Math.max(0,sellStock[r.r]-40));sellStock[r.r]-=q}if(q<=0){r.last='비축 보호 · 거래 보류';continue}changed.push([r,r.qty]);r.qty=q}d.routes=changed.map(([r])=>r);oldTrade()}finally{for(const [r,q] of changed)r.qty=q;d.routes=orig}};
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
['턴 운영과 클라우드','반복 관리 대신 작전 계획과 국가 정책에 집중하세요.','map',['지도 체크리스트에서 보급·위협·예약 확인','안전 위임을 설정하고 필요한 함대만 직접 운용','턴 종료 → 결과 확인 → 클라우드 저장 상태 확인'],'같은 계정으로 클라우드 이어하기를 사용하고 동기화가 완료된 후 다른 기기로 전환하세요.'],
["국가별 목표와 엔딩","승리 조건은 시작할 때 확정됩니다. 국가별 목표와 세계 제패는 별개입니다.","map",["새 게임에서 국가별 목표·세계 제패·해상권·생존·동맹 승리 중 선택","시작 직후 승리 조건 화면의 정확한 수치 확인","국가별 목표에서는 본토·항구·해역·재정 등 해당 조건을 동시에 충족"],"소국·중립국은 국가 발전 과제도 확인하세요. 12턴부터 6턴마다 국가 운영 현안을 검토합니다. 기존 캠페인 목표는 업데이트로 변경되지 않습니다."],
["재정과 국가 정책","세금과 군 유지비, 교역, 건설 비용을 함께 고려하는 게임 경제입니다.","eco",["월간 보고에서 자금 변동과 유지비 확인","경제 탭에서 세율과 산업·교역·치안 정책 비교","예비 자금을 남겨 수리와 필수 보급 여력을 확보"],"표시되는 대규모 화폐·물자 단위는 게임 내 계산 점수를 환산한 가상 단위입니다."],
["민생과 국가 발전","항구 개발뿐 아니라 민심·치안·시설 피해도 내정 성과에 영향을 줍니다.","eco",["도시·내정에서 항구 선택 후 민생 지원·행정 정비·민간 재건 확인","소국·중립국은 국가 발전 계획의 5개 과제 중 필요한 수를 달성","중장기 발전 사업에서 유통센터·식량 저장시설·부품 공방·정유시설·제철 공방의 비용과 기간 비교"],"전국 동시 건설은 1건, 최대 4개 항구입니다. 완공 시설은 한 번 확장할 수 있으며 기존 효과를 유지하면서 2단계 완공을 기다립니다. 피해·치안 조건 및 예비 자금에 따라 사업이 제한됩니다."],
["자원 수급과 호송","자원마다 국내 생산·소비·계약량이 다릅니다.","eco",["자원 수급 분석에서 부족량과 잉여량 확인","추천 교역 계약과 수입·수출 방향, 예상 비용 비교","계약 일시정지·재개, 균형·장기 비축·재정 안정 정책 비교"],"교역은 자동 정산되며 실제 인도량은 손실·거래 상대의 재고와 자금에 따라 달라질 수 있습니다."],
["인사와 사관 육성","장교는 보직, 경험, 계급, 충성도에 따라 게임 내 효과가 달라집니다.","people",["인사 본부에서 능력과 특기, 공석별 추천 인재 비교","총독·함대 사령관·부관·정보 담당을 임명하고 인사 회의에서 보직 교환·전보 전후 능력 비교","참모과정·승진·공적 표창과 행정/정보 전문화 조건 확인"],"실효 정치력과 정보력은 내정·정보국에 반영됩니다. 통솔 실효값은 인사 참고용이며 기존 전투 규칙을 유지합니다."],
["외교와 동맹","동맹 관계는 항구 이용·교역·승리 조건에 영향을 줍니다.","dip",["외교 화면에서 관계·우호도·동맹 상황 확인","명령에 표시되는 비용·함대 철수·동맹 항구 변화를 비교","친선 사절과 교역 협정, 상대국 제안을 직접 검토"],"역사 모드에서는 진영 변경이 제한될 수 있습니다. 대체역사의 외교 명령은 가상 게임 규칙입니다. 외교 협상 본부에서는 휴전 만료 전에 휴전 갱신 또는 우호도 조건을 충족한 평화 협정을 선택할 수 있습니다."],
["정보국 심화","정보국은 제한된 게임 명령 횟수와 예산을 사용합니다.","intel",["정보 담당관의 실효 정보력과 정찰 보고 유효기간 확인","가상 정보 작전의 표시 확률·비용·실행 제한 비교","작전 결과를 정보 기록에서 확인"],"역사 모드에서 가상 진영 변경은 제한됩니다. 실패해도 게임 비용이 소모됩니다."],
["전장 지형과 함대 현황","격자 크기와 장애물, 방어 토큰은 해전의 가상 규칙입니다.","map",["배치 화면에서 전투 방침과 지형 표시 확인","전투 현황에서 내구도·탄약·남은 행동력 확인","함정별 역할과 명령 가능 여부를 확인"],"섬·암초는 이동·공격 제한 칸이며 기뢰는 추상적인 방어 토큰입니다. 전투 지원에서 군수물자와 행동력을 소비하여 긴급 선체 복구 또는 추가 탐지권 중 하나를 전투당 한 번 선택할 수 있습니다."],
["함대 재편과 항속거리","함대 이동 제한은 편성·정비·보급 등 여러 게임 조건에 의해 결정됩니다.","fleet",["함대 준비 화면의 보급·수리·편성 상태 확인","항속거리 개선 추천과 비용 확인 (기관 개량 연구 후 단계적 항속 개량 가능)","함대 재건과 예비함 배속, 합류 가능 항구 비교"],"함대 준비 태세에서 승조원 경험·사기·피로와 집단 교육·집중 휴식을 확인하세요. 두 명령은 해당 턴 함대 행동을 사용합니다. 추천은 자동 공격이 아닙니다. 실제 이동 가능 여부는 출정 조건에서 확인하세요."],
["난이도와 국가별 전략","AI는 난이도와 국가별 성향에 따라 게임 내 판단이 달라집니다. 예비자금을 보호하며 여유가 있을 때 안정된 항구의 경제 기반도 개발합니다.","map",["초급·중급·상급·전문가 난이도의 차이 확인","강대국·지역강국·소국·중립국의 시작 전력과 목표 비교, 기술 화면에서 국가 연구 특화 두 가지 중 하나 선택","월간 보고와 국가 연대기에서 영토·외교·자원 변화를 확인 (최근 12턴의 실제 정산 기록)"],"모든 국가가 세계 제패 목표를 선택할 수 있습니다. 국가별 목표는 국가의 규모와 출발 조건에 맞춰 달라집니다."]
];
lessons9.splice(0,lessons9.length,...chapters.map((c,i)=>[(i+1)+'. '+c[0],c[1],c[2]]));
const index=document.createElement('select');index.id='sd11AcademyIndex';index.setAttribute('aria-label','튜토리얼 과정');const groups=[['기초·캠페인',[0,1,2,3,12,21]],['군사·해전',[5,6,7,8,19,20]],['국가 운영·경제',[9,10,13,14,15]],['인물·외교·정보',[4,16,17,18]],['저장·턴 운영',[11]]];for(const [label,ids] of groups){const group=document.createElement('optgroup');group.label=label;for(const i of ids)group.append(new Option((i+1)+'. '+chapters[i][0],String(i)));index.append(group)}$('lessonTitle9').before(index);
const academy=$('tutorial9');academy.setAttribute('aria-label','해군사관학교');const overview=document.createElement('p');overview.id='sd63AcademyIntro';overview.className='muted';overview.textContent='전체 '+chapters.length+'개 과정 · 원하는 과정을 선택하거나 순서대로 학습하세요. 독립 해전 실습은 실제 캠페인·클라우드 저장을 변경하지 않습니다.';index.before(overview);index.style.cssText='width:100%;min-height:44px';const steps=document.createElement('div');steps.id='sd11LessonSteps';$('lessonText9').after(steps);
const drawBase=drawLesson9;drawLesson9=function(){drawBase();const c=chapters[lesson9];index.value=String(lesson9);steps.replaceChildren();const ol=document.createElement('ol');for(const step of c[3]){const li=document.createElement('li');li.textContent=step;ol.append(li)}const p=document.createElement('p');p.textContent=c[4];steps.append(ol,p);$('lessonGo9').classList.add('hidden');if(c[2]==='practice')$('lessonNext9').textContent=practice9.hp===0?'다음 →':'실습 건너뛰기 →'};
index.onchange=()=>{lesson9=Number(index.value);drawLesson9()};
const drawPracticeBase=drawPractice9;drawPractice9=function(){drawPracticeBase();if(chapters[lesson9]?.[2]==='practice')$('lessonNext9').textContent=practice9.hp===0?'다음 →':'실습 건너뛰기 →'};
// Single command checklist; no extra mandatory clicks.
const turn=document.createElement('div');turn.id='sd11Turn';turn.innerHTML='<strong>턴 운영 체크</strong><div id="sd11TurnText"></div><div class="row"><button id="sd11Advice">추천 작전</button><button id="sd11Delegate">안전 위임</button><button id="sd11Learn">해군사관학교</button></div>';
$('sd10Brief').after(turn);
$('sd11Learn').onclick=openTutorial9;
$('sd11Advice').onclick=()=>{$('coachAction9').click();if(matchMedia('(max-width:760px)').matches&&section8==='map'&&!battle)$('sd10Command').scrollIntoView({block:'nearest'})};
$('sd11Delegate').onclick=()=>{if(!state||battle)return;if(!confirm('도시 개발·수리·보급·인사·복구를 위임합니다. 함정 건조와 공격은 직접 결정합니다. 적용할까요?'))return;let p=prefs01();Object.assign(p,{development:true,repair:true,supply:true,personnel:true,build:false,tradeGuard11:true});eco06().auto=true;render();persist();toast8('안전 위임 적용')};
const hint=document.createElement('div');hint.id='sd11BattleHint';$('sd10BattleDock').after(hint);
function battleHint(){const b=battle;if(!b)return;hint.hidden=!!b.done||!!b.deploy01;const s=selectedShip(),k=SHIPS[s?.k]?.abbr;let msg=!available(mode)?'사용 가능한 함정 또는 무기로 변경하세요.':mode==='sonar'?'소나: 3×3 범위의 남은 함정 칸 수':mode==='heavy'?'중포격: 확인된 손상 칸에 집중':mode==='torpedo'?'어뢰: 세로 4칸 공격':mode==='air'?'항공: 3×3 광역 공격':mode==='salvo'?'연사: 가로 3칸 공격':'주포: 한 칸 공격 · 명중 주변을 탐색';hint.textContent=(k?k+' · ':'')+msg}
const prevBattle=renderBattle;renderBattle=function(){prevBattle();battleHint();$('battleView').classList.toggle('sd11-done',!!battle?.done);if(battle?.done&&battle.salvage11)$('resultText').textContent+=' · 군수 부품 +'+battle.salvage11};
const prevRender=render;render=function(){prevRender();if(!state||battle||home09)return;let f=state.fleets.filter(g=>g.used!==state.turn&&shipsIn(g).length).length;$('sd11TurnText').textContent='행동 가능 '+f+'함대 · 예상 세입 '+income()+'금 · 유지비 '+upkeep02()+'금 · 전쟁 피로 '+wear()+'/100 · 국가 성향 '+(doctrineNames[doctrine[state.side]]||'수상함대');};
const oldEco=drawEco06;drawEco06=function(){oldEco();if(ecoTab06!=='trade')return;const panel=$('ecoPane06'),label=document.createElement('label');label.id='sd11TradeGuard';label.innerHTML='<input type="checkbox"> 비축 보호 · 국가 비축 정책의 수입 목표·수출 하한·예산 하한 적용';const c=label.querySelector('input');c.checked=!!prefs01().tradeGuard11;c.onchange=()=>{prefs01().tradeGuard11=c.checked;persist()};panel.prepend(label)};
})();
