/* v0.9010 — command workflow and grid-first mobile battle, no new save schema. */
(()=>{
const css=document.createElement('style');css.textContent=`
#sd10Brief{margin:6px 0;padding:7px;border:1px solid var(--line);border-radius:7px;background:#102935;font-size:12px;line-height:1.5}
#sd10Brief strong{color:var(--gold)}
#sd10Brief .row{margin-top:5px;gap:5px}
#sd10Brief button{flex:1;min-height:42px}
#sd10BattleDock,#sd10BattleMore>summary{display:none}
#sd10BattleMore{display:contents}
#sd10BattleDock select{min-width:0;width:100%}
#sd10BattleDock button{min-height:40px}
#sd10WarBrief{font-size:12px;padding:5px 8px;background:#173744;color:#d3e3e9;border-radius:5px}
#sd10TradeAdvice{padding:8px;margin:6px 0;border:1px solid var(--line);border-radius:7px}
@media(max-width:760px){
body.battle-mode8:not(.home09) header{display:none!important}
body.battle-mode8:not(.home09) #stats{display:none!important}
#battleView.sd10-engage .eyebrow,#battleView.sd10-engage>.battle-guide8,#battleView.sd10-engage #battleStatus{display:none}
#battleView.sd10-engage h2{font-size:16px!important;margin:2px 0 4px}
#battleView.sd10-engage #combatSummary02{padding:4px!important;margin:3px 0!important}
#battleView.sd10-engage #combatSummary02 span{font-size:11px!important}
#battleView.sd10-engage .battle-right8{order:0}
#battleView.sd10-engage .combat-console{order:1}
#battleView.sd10-engage #sd10BattleMore{display:block;order:2}
#battleView.sd10-engage #sd10BattleMore>summary{display:block;cursor:pointer;padding:8px;color:var(--gold)}
#battleView.sd10-engage #sd10BattleDock{display:grid;grid-template-columns:minmax(0,1.3fr) minmax(0,1fr);gap:4px;margin:4px 0}
#sd10BattleDock select{min-height:40px!important;font-size:13px!important;padding:4px}
#sd10BattleDock .row{grid-column:1/-1;display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:4px}
#sd10BattleDock button{font-size:12px!important;padding:3px;min-width:0}
#battleView.sd10-engage #sd10NextShip{display:none}
#battleView.sd10-engage .board small{font-size:10px!important}
#battleView.sd10-engage .board .shiplist{font-size:11px!important}
#battleView.sd10-engage #battleLog{max-height:90px}
#battleView.sd10-engage .board .grid{max-width:min(100%,360px,calc(100dvh - 290px));margin:3px auto;gap:2px}
#battleView.sd10-engage .board .grid .cell{font-size:12px!important}
#battleView.sd10-engage #battleControls01{margin:3px 0}
#battleView.sd10-engage #battleControls01 .auto-battle01{display:none}
#battleView.sd10-engage #combatSummary02 #boardSwitch02{min-height:35px}
#battleView.sd10-engage #aimGuide8{padding-top:4px!important}
#battleView.sd10-engage #sd10WarBrief{margin:2px 0}
}
@media(prefers-reduced-motion:reduce){.fresh-impact{animation:none!important}}
body.sd10Fast .fresh-impact{animation:none!important}
`;document.head.append(css);
const mobile=matchMedia('(max-width:760px)');
const brief=document.createElement('div');brief.id='sd10Brief';brief.innerHTML='<div id="sd10Risk"></div><div id="sd10Warnings"></div><div class="row"><button id="sd10Reserve">작전 예약</button><button id="sd10Plans">전체 작전</button><button id="sd10Officer">지휘관 추천</button></div>';
$('sd10Command').after(brief);
function reportRisk(i,f){if(!Number.isInteger(i)||!state.cities[i]||!portOn9(i))return '작전 항구를 선택하세요';if(friendly(i))return '우호 항구 · 이동 작전';const k=state.cities[i].owner,x=intel03().ports[i];if(!validReport03(x,k)||state.turn-x.turn>x.life)return '적 전력 미확인 · 정찰 권장';const n=f?shipsIn(f).length:0;return '정찰 보고 '+portInfo03(i)+' · '+(x.hi===0?'관측 당시 적 없음':x.lo>n?'수량 열세 주의':x.hi>=n?'교전 주의':'수량 우세 추정')+' (함정 성능 미반영)'}
function updateBrief(){if(building9||!state||home09||battle||section8!=='map')return;const f=active(),i=selectedCity;let pending=Object.values(ops07().tasks).filter(t=>t.kind!=='manual').length;let exposed=ownedPorts06(state.side).filter(j=>neighbors(j).some(t=>state.cities[t].owner!=='neutral'&&relation(state.side,state.cities[t].owner)==='war')&&!ownFleets(j).some(g=>shipsIn(g).length)&&!cityShips(j).some(s=>SHIPS[s.k].side===state.side&&total(s.hp)>0));let low=state.fleets.filter(g=>g.supply<2||!connectedSupply(g.city)).length;
$('sd10Risk').textContent=reportRisk(i,f);$('sd10Warnings').textContent='예약 '+pending+'개 · 보급 주의 '+low+'함대 · 무방비 인접 항구 '+exposed.length+'개';
$('sd10Reserve').disabled=!f||!!launchError(i);$('sd10Reserve').textContent=f&&ops07().tasks[f.id]?.kind!=='manual'&&ops07().tasks[f.id]?'작전 예약 변경':'작전 예약';$('sd10Officer').disabled=!f||f.commander!=null||recommend01('commander',f)==null}
$('sd10Reserve').onclick=()=>{const f=active(),i=selectedCity;if(!f||launchError(i))return;const kind=friendly(i)?'defend':'attack';if(!confirm('제'+f.id+'함대 · '+name(i)+' '+(kind==='attack'?'공격':'이동')+'을 턴 종료 전에 실행하도록 예약할까요?'))return;ops07().tasks[f.id]={kind,target:i};persist();render();toast8('작전 예약 완료')};
$('sd10Plans').onclick=()=>{tab07='missions';open07()};
$('sd10Officer').onclick=()=>{const f=active();if(!f||f.commander!=null)return;const j=recommend01('commander',f);if(j!=null&&confirm(PEOPLE[j].name+'을 사령관으로 임명할까요?')&&assign01('commander',f.id)){render();persist();toast8('사령관 임명 완료')}};
const more=document.createElement('details');more.id='sd10BattleMore';more.open=true;const summary=document.createElement('summary');summary.textContent='상세 함정 명령 · 이동 · 보급';more.append(summary);
const consoleEl=document.querySelector('#battleView .combat-console');consoleEl.before(more);more.append(consoleEl);
const dock=document.createElement('div');dock.id='sd10BattleDock';dock.innerHTML='<select id="sd10Ship" aria-label="공격 함정"></select><select id="sd10Weapon" aria-label="공격 무기"></select><div class="row"><button id="sd10Auto">자동 전투</button><button id="sd10Pass">공격 종료</button><button id="sd10Retreat">퇴각</button></div>';
document.querySelector('#battleView .boards').before(dock);
const war=document.createElement('div');war.id='sd10WarBrief';war.className='sd10-only';$('combatSummary02').after(war);
let last=null,lastStage='';
function updateDock(){const b=battle;if(!b)return;const stage=b.done?'done':b.deploy01?'deploy':'engage';if(b!==last||stage!==lastStage){more.open=!(mobile.matches&&stage==='engage');last=b;lastStage=stage;if(mobile.matches)window.scrollTo(0,0)}
const ships=$('sd10Ship');ships.replaceChildren();for(const s of b.own.ships){const opt=new Option(SHIPS[s.k].name+' · '+total(s.hp)+'HP · 탄 '+(s.ammo??0),String(s.id));opt.disabled=total(s.hp)<=0;ships.add(opt)}ships.value=String(b.selected);ships.disabled=b.done||!!b.deploy01;
const w=$('sd10Weapon');w.replaceChildren();for(const [k,q] of Object.entries(WEAPONS)){if(k==='supply')continue;const o=new Option(q.name+' · '+q.ap+'AP',k);o.disabled=!available(k);w.add(o)}w.value=mode;w.disabled=b.done||!!b.deploy01;
const ss=selectedShip();war.textContent='전투 '+b.round+'턴 · 아군 '+Math.round(100*hp(b.own)/Math.max(1,b.own.max))+'% · 적군 '+Math.round(100*hp(b.enemy)/Math.max(1,b.enemy.max))+'% · '+(ss?SHIPS[ss.k].name:'함정 없음');
$('sd10Auto').textContent=autoBattle01?'자동 정지':'자동 전투';$('sd10Auto').disabled=b.done||!!b.deploy01;$('sd10Pass').disabled=b.done||!!b.deploy01;$('sd10Retreat').disabled=b.done||!!b.deploy01}
$('sd10Ship').onchange=e=>$('shipOrders').querySelector('[data-order="'+e.target.value+'"]')?.click();
$('sd10Weapon').onchange=e=>{if(!battle||battle.done||battle.deploy01||!available(e.target.value))return;mode=e.target.value;renderBattle();persist()};
$('sd10Auto').onclick=()=>$('autoBattle01')?.click();
function weaponAction(label){return [...$('weapons').querySelectorAll('button')].find(e=>e.textContent===label)}
$('sd10Pass').onclick=()=>weaponAction('공격 종료')?.click();$('sd10Retreat').onclick=()=>weaponAction('퇴각')?.click();
const prevBattle=renderBattle;renderBattle=function(){prevBattle();updateDock()};
const prevRender=render;render=function(){prevRender();updateBrief()};
mobile.addEventListener('change',()=>{more.open=!mobile.matches||!battle||!!battle.deploy01||!!battle.done});
const prevEco=drawEco06;drawEco06=function(){prevEco();if(ecoTab06!=='trade')return;const d=eco06(),panel=$('ecoPane06');if(!panel)return;const box=document.createElement('div');box.id='sd10TradeAdvice';const res=Object.keys(RES06).sort((a,b)=>d.res[a]-d.res[b]);box.innerHTML='<b>교역 도우미</b><p></p><button>부족 자원 수입 설정</button> <button>잉여 자원 수출 설정</button>';box.querySelector('p').textContent=res.map(k=>RES06[k]+' '+d.res[k]).join(' · ')+' (보유량 기준, 실제 소요량은 달라질 수 있음)';const buttons=box.querySelectorAll('button');for(let i=0;i<2;i++)buttons[i].onclick=()=>{selection06.r=i?res[res.length-1]:res[0];selection06.dir=i?'sell':'buy';selection06.qty=5;drawEco06()};panel.prepend(box)};
const fast=document.createElement('button');fast.id='sd10Fast';fast.textContent='전투 연출 끄기';fast.onclick=()=>{let on=document.body.classList.toggle('sd10Fast');fast.textContent=on?'전투 연출 켜기':'전투 연출 끄기'};summary.after(fast);
updateBrief();if(battle)updateDock();
})();
