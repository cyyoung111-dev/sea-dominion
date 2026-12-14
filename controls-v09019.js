/* v0.9019: compact fleet management and quick combat selection. */
(()=>{
const css=document.createElement('style');css.textContent=`
#sd19FleetBar{display:none}#sd19Officers{display:contents}#sd19Officers>summary,#sd19NextShip{display:none}
body.sd17-mobile #sd19FleetBar{display:block;background:#183646;border:1px solid #426579;border-radius:7px;padding:7px;margin:4px 0 8px;font-size:13px}
body.sd17-mobile #sd19FleetBar .row{display:grid;grid-template-columns:minmax(0,1fr) auto;gap:4px;margin:4px 0}
body.sd17-mobile #sd19FleetBar select{min-width:0;width:100%;min-height:44px;font-size:14px}
body.sd17-mobile #sd19FleetBar button{min-height:44px;font-size:12px;padding:5px 8px}
body.sd17-mobile #sd19FleetInfo{font-size:13px;line-height:1.5;color:#d5e4eb}
body.sd17-mobile #sd19Officers{display:block;border:1px solid var(--line);border-radius:7px;margin:5px 0;padding:3px 6px}
body.sd17-mobile #sd19Officers>summary{display:block;cursor:pointer;min-height:40px;line-height:40px;color:var(--gold);font-size:13px}
body.sd17-mobile #hq8:has(#fleetView:not(.hidden)) .hq-context8{display:none}
body.sd17-mobile #hq8{padding:8px!important}body.sd17-mobile #hq8 .eyebrow{display:none}
body.sd17-mobile #fleetTools9{padding:7px!important;margin:5px 0!important}
body.sd17-mobile #fleetTools9 .row{display:grid;grid-template-columns:1fr 1fr;gap:4px}
body.sd17-mobile #fleetTools9 button{min-height:44px!important;font-size:13px!important}
body.sd17-mobile #sd19NextShip{display:block;min-height:40px!important}
body.sd17-mobile #sd10BattleDock .row{grid-template-columns:repeat(4,minmax(0,1fr))!important}
body.sd17-mobile #sd10BattleDock .row button{min-width:0;padding:3px!important;font-size:11px!important;white-space:normal}
body.sd17-mobile #sd10Command #sd17FleetFold summary{font-size:13px!important}
body.sd17-mobile #sd10Command button:disabled{opacity:.65}
body.sd17-mobile #sd19FleetBar[hidden]{display:none!important}
@media(max-width:760px){#hq8 .card select{max-width:100%;min-height:44px}#hq8 .card button{min-height:40px}#hq8 .card{overflow-wrap:anywhere}}
`;document.head.append(css);
const commander=$('commander'),off=document.createElement('details');off.id='sd19Officers';off.open=false;const summary=document.createElement('summary');off.append(summary);commander.before(off);off.append(commander);
const bar=document.createElement('section');bar.id='sd19FleetBar';bar.hidden=true;bar.innerHTML='<div class="row"><select id="sd19FleetSelect" aria-label="관리할 함대"></select><button id="sd19FleetMap">주둔항 지도</button></div><div id="sd19FleetInfo"></div>';$('hqTitle8').after(bar);
const select=$('sd19FleetSelect');select.onchange=()=>{const f=state?.fleets.find(g=>g.id===Number(select.value));if(!f||battle)return;state.active=f.id;choosePort(f.city,true)};
$('sd19FleetMap').onclick=()=>{const f=active();if(!f||battle)return;choosePort(f.city,true);sectionSwitch8('map')};
function fleetPanel(){if(!state||home09||battle)return;bar.hidden=section8!=='fleet';if(bar.hidden)return;const f=active();if(!f){select.replaceChildren();summary.textContent='지휘관 관리';$('sd19FleetInfo').textContent='함대가 없습니다.';return}const ships=shipsIn(f),health=ships.reduce((n,s)=>n+total(s.hp),0),max=ships.reduce((n,s)=>n+shipMax(s),0),damaged=ships.filter(s=>repairCost(s)>0).length;const rows=state.fleets.map(g=>['제'+g.id+'함대 · '+name(g.city)+' · '+shipsIn(g).length+'척',String(g.id)]),key=JSON.stringify(rows);if(select.dataset.rows20!==key||select.options.length!==rows.length){select.replaceChildren(...rows.map(([label,id])=>new Option(label,id)));select.dataset.rows20=key}select.value=String(f.id);$('sd19FleetInfo').textContent='내구 '+health+'/'+max+' · 손상 '+damaged+'척 · 보급 '+f.supply+'/3 · '+(f.used===state.turn?'행동 완료':'행동 가능');summary.textContent='지휘관 · '+(officer(f)?.name||'미배치')+' / 부관 '+(f.deputy==null?'미배치':PEOPLE[f.deputy].name)}
const baseHQ=renderHQ;renderHQ=function(){baseHQ();fleetPanel()};
const next=document.createElement('button');next.id='sd19NextShip';next.textContent='다음 함정';$('sd10Pass').before(next);
function eligible(){const b=battle;if(!b||b.done||b.deploy01)return [];const old=b.selected;try{return b.own.ships.filter(s=>{b.selected=s.id;return Object.keys(WEAPONS).some(k=>k!=='supply'&&available(k))})}finally{b.selected=old}}
next.onclick=()=>{const b=battle,a=eligible();if(!b||!a.length)return;const j=a.findIndex(s=>s.id===b.selected),s=a[(j+1)%a.length];$('sd10Ship').value=String(s.id);$('sd10Ship').dispatchEvent(new Event('change'))};
const baseBattle=renderBattle;renderBattle=function(){baseBattle();const a=eligible();next.disabled=!a.some(s=>s.id!==battle?.selected)};
const baseHome=updateHome09;updateHome09=function(){baseHome();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9019'};updateHome09();
})();
