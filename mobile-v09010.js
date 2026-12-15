/* Sea Dominion v0.9010: mobile command deck. No save schema or combat rule changes. */
(()=>{
const css=document.createElement('style');css.textContent=`
.sd10-only{display:none}
@media(max-width:760px){
main{padding:8px 9px calc(82px + env(safe-area-inset-bottom))!important}
body.home09 main{padding-bottom:12px!important}
body:not(.home09) header{padding:5px 0!important;gap:5px}
body:not(.home09) header h1{font-size:19px!important}
body:not(.home09) header .muted{font-size:10px!important}
#stats{display:grid!important;grid-template-columns:repeat(3,minmax(0,1fr))!important;gap:3px!important;margin:5px 0!important;padding:5px!important}
#stats .stat{min-width:0;padding:4px!important;font-size:11px!important;min-height:0!important;overflow-wrap:anywhere}
#stats .stat:first-child{grid-column:span 2!important}
#nav8:not(.hidden){position:fixed!important;inset:auto 0 0!important;display:grid!important;grid-template-columns:repeat(6,minmax(0,1fr));gap:3px!important;padding:6px 5px calc(6px + env(safe-area-inset-bottom));background:#102633;border-top:1px solid #536979;z-index:35}
#nav8>button,#nav8>details{width:100%!important;min-width:0!important;margin:0!important}
#nav8>button,#nav8>details>summary{min-height:44px!important;padding:4px 2px!important;font-size:11px!important;white-space:normal!important;text-align:center}
#nav8 .more08[open]>.more-list08{position:absolute!important;bottom:calc(100% + 5px);top:auto;left:auto;right:0;min-width:185px;max-height:55vh;overflow:auto}
#nav8 .more08{position:relative}
#nav8 #endTurn{grid-column:auto!important;min-width:0!important}
#toast8{bottom:calc(76px + env(safe-area-inset-bottom))!important}
body.battle-mode8 #sd10Support{display:none}
#battleView.sd10-engage #aimGuide8{margin:0!important;box-sizing:border-box;max-width:100vw}
body:has(#battleView.sd10-engage:not(.hidden)) #toast8{bottom:120px!important}
.sd10-only{display:block}
#sd10Support{margin:6px 0;border:1px solid var(--line);border-radius:7px;padding:5px 8px}
#sd10Support>summary,#sd10Overview>summary,#sd10MapTools>summary{cursor:pointer;min-height:40px;display:flex;align-items:center;color:var(--gold);font-weight:650}
#sd10Support .coach9,#sd10Support .quick04{margin:4px 0}
#sd10MapTools{margin:4px 0}
.atlas-head{gap:4px!important}.atlas-head h2{font-size:15px!important}
.atlas-frame{height:clamp(230px,66vw,390px)!important}
#sd10Command{padding:8px;margin:6px 0;background:#122e3d;border:1px solid #4d7180;border-radius:7px}
#sd10Command .row{gap:5px;flex-wrap:wrap}
#sd10Command select{width:100%;min-height:44px}
#sd10Command button{flex:1;min-height:44px;padding:5px}
#sd10Target{font-weight:650;color:var(--gold);overflow-wrap:anywhere}
#sd10Status{color:var(--muted);font-size:12px}
#sd10Overview{border-top:1px solid var(--line);margin-top:6px}
#adjacent8{max-height:130px;overflow:auto}
#battleView{margin-top:5px!important;padding:7px!important}
#battleView .battle-layout8{display:flex;flex-direction:column;gap:5px}
#battleView .combat-console{order:0;padding:5px!important;min-width:0!important;width:100%;max-width:100%}
#battleView .battle-layout8,#battleView #shipOrders,#battleView #weapons,#battleView .boards,#battleView .board{min-width:0!important;max-width:100%!important}
#battleView .combat-console #shipOrders>.row:first-child{width:100%;min-width:0!important;max-width:100%!important}
#battleView .combat-console #shipOrders [data-order]{min-width:0!important;white-space:normal}
#battleView #weapons button{min-width:0!important;white-space:normal}
#battleView .battle-right8{width:100%;max-width:100%}
#battleView .battle-right8{order:1;min-width:0}
#battleView .combat-console h3{font-size:13px!important}
#battleView .combat-console #shipOrders>.row:first-child{display:flex!important;overflow-x:auto;flex-wrap:nowrap!important;gap:5px;padding-bottom:4px}
#battleView .combat-console #shipOrders [data-order]{flex:0 0 130px;min-height:48px!important;padding:5px!important}
#battleView #shipOrders [data-order] svg{display:none}
#battleView #weapons{display:flex;flex-wrap:wrap;gap:4px}
#battleView #weapons button{flex:1 1 29%;min-height:42px;padding:5px}
#battleView .combat-summary02{margin:5px 0;padding:6px;gap:4px}
#battleView .combat-summary02 span{font-size:12px!important;flex:1 1 auto}
#battleView .grid{width:100%;max-width:440px;margin:6px auto}
#battleView .grid .cell{padding:0!important;min-width:0!important;min-height:0!important}
#battleView.sd10-engage #aimGuide8{position:fixed!important;inset:auto 0 0!important;z-index:40;display:grid;grid-template-columns:1fr 1fr;gap:5px;padding:6px 8px calc(6px + env(safe-area-inset-bottom));background:#102b39;border-top:1px solid #557585}
#battleView.sd10-engage #aimText8{grid-column:span 2;font-size:12px}
#battleView.sd10-engage #aimGuide8 button{min-height:44px}
body:has(#battleView.sd10-engage:not(.hidden)) main{padding-bottom:118px!important}
#sd10NextShip{min-height:40px;margin:2px 0 5px}
#battleView .auto-battle01,#battleView .deploy01{padding:6px;margin:5px 0;gap:5px}
#battleView .auto-battle01 small{font-size:11px!important}
#battleView .battle-guide8:not(#aimGuide8){padding:4px;font-size:11px}
dialog{max-width:calc(100vw - 16px)!important;max-height:90dvh!important}
dialog .dialog-actions8{position:sticky;bottom:0;background:#142738;padding:5px;z-index:2}
}
@media(min-width:761px){#sd10Support,#sd10Overview,#sd10MapTools{display:contents}#sd10Support>summary,#sd10Overview>summary,#sd10MapTools>summary{display:none}}
`;document.head.append(css);
const mq=matchMedia('(max-width:760px)');
function fold(id,label,nodes,anchor){const d=document.createElement('details');d.id=id;const sum=document.createElement('summary');sum.textContent=label;d.append(sum);anchor.before(d);for(const n of nodes)if(n)d.append(n);d.open=!mq.matches;return d}
const support=fold('sd10Support','작전 보조 · 위임 · 다음 턴 정보',[$('turnPlan02'),$('automation01'),$('quick04'),$('coach9'),document.querySelector('.guide02')],$('campaign'));
const tools=fold('sd10MapTools','지도 검색 · 표시 설정',[document.querySelector('.atlas-filters')],document.querySelector('.atlas-frame'));
const overview=$('overview03')?fold('sd10Overview','해상권역 · 국가별 현황',[$('overview03')],$('overview03')):null;
const cmd=document.createElement('div');cmd.id='sd10Command';cmd.className='sd10-only';cmd.innerHTML='<div class="row"><select id="sd10Fleet" aria-label="작전 함대"></select><button id="sd10Next">다음 함대</button><button id="sd10HomePort">주둔항</button></div><div class="row"><select id="sd10Dest" aria-label="작전 가능 항구"></select></div><div id="sd10Target"></div><div id="sd10Status" role="status"></div><div class="row"><button id="sd10Recon">정찰</button><button id="sd10Launch" class="primary">이동 / 공격</button><button id="sd10Detail">항구 관리</button></div>';
document.querySelector('.atlas-frame').after(cmd);
$('sd10Fleet').onchange=e=>{$('fleetSelect8').value=e.target.value;$('fleetSelect8').dispatchEvent(new Event('change'))};
$('sd10Dest').onchange=e=>{if(e.target.value!=='')choosePort(+e.target.value,true)};
$('sd10Next').onclick=()=>{$('nextFleet04')?.click();$('regionalMap').click()};$('sd10HomePort').onclick=()=>{$('homeFleet04')?.click();$('regionalMap').click()};$('sd10Recon').onclick=()=>$('directRecon04')?.click();$('sd10Launch').onclick=()=>$('launch').click();
$('sd10Detail').onclick=()=>{if(!$('cityDetail').classList.contains('expanded02'))$('detail02').click();$('detail02').scrollIntoView({block:'start',behavior:'auto'})};
function mapRefresh(){if(building9||!state||battle||home09||!$('fleetSelect8'))return;const f=active(),i=selectedCity;
if(!Number.isInteger(i)||!CITIES[i]||!state.cities[i]||!portOn9(i)){ $('sd10Target').textContent='작전 항구 선택 필요';$('sd10Launch').disabled=true;$('sd10Recon').disabled=true;return;}
$('sd10Fleet').innerHTML=$('fleetSelect8').innerHTML;$('sd10Fleet').value=$('fleetSelect8').value;$('sd10Fleet').disabled=$('fleetSelect8').disabled;
const dest=$('sd10Dest');dest.replaceChildren(new Option('작전 가능 항구 선택',''));if(f){const valid=neighbors(f.city).filter(j=>!launchError(j));for(const j of valid)dest.add(new Option((friendly(j)?'이동 · ':'공격 · ')+name(j),String(j)));dest.disabled=!valid.length;dest.value=valid.includes(i)?String(i):''}else dest.disabled=true;
$('sd10Target').textContent=name(i)+' · '+(SIDES[state.cities[i].owner]||'미확보');$('sd10Status').textContent=$('missionStatus8').textContent;
$('sd10Launch').textContent=$('launch').textContent;$('sd10Launch').disabled=$('launch').disabled||!!launchError(i);$('sd10Recon').disabled=!$('directRecon04')||$('directRecon04').disabled;$('sd10HomePort').disabled=!f;$('sd10Next').disabled=!state.fleets.some(g=>g.used!==state.turn&&shipsIn(g).length)}
const prevRender=render;render=function(){prevRender();mapRefresh()};
const prevBattle=renderBattle;renderBattle=function(){prevBattle();const b=battle;if(!b)return;$('battleView').classList.toggle('sd10-engage',!b.done&&!b.deploy01);let old=$('sd10NextShip');if(old)old.remove();if(!b.done&&!b.deploy01){const btn=document.createElement('button');btn.id='sd10NextShip';btn.className='sd10-only';btn.textContent='다음 공격 가능 함정';const ready=b.own.ships.filter(s=>total(s.hp)>0&&(s.ammo>0||(s.special>0&&SHIPS[s.k].weapon!=='supply'&&!(b.weather04==='폭풍'&&SHIPS[s.k].weapon==='air'))));btn.disabled=!ready.length;btn.onclick=()=>{const next=ready[(ready.findIndex(s=>s.id===b.selected)+1)%ready.length];$('shipOrders').querySelector('[data-order="'+next.id+'"]')?.click()};$('shipOrders').before(btn)}};
mq.addEventListener('change',()=>{for(const d of [support,tools,overview])if(d)d.open=!mq.matches;mapRefresh()});
mapRefresh();
})();
