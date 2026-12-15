/* v0.9017: touch playability, compact commands, optional larger grid. */
(()=>{
const portrait=matchMedia('(max-width:760px)'),land=matchMedia('(max-width:1000px) and (max-height:500px) and (orientation:landscape)'),mobile=()=>portrait.matches||land.matches;
const css=document.createElement('style');css.textContent=`
#sd17FleetFold{display:contents}#sd17FleetFold>summary,#sd17GridTools{display:none}
.sd17GridScroll{min-width:0}
body.sd17-mobile #sd17FleetFold{display:block;margin:0 0 4px;border-bottom:1px solid var(--line)}
body.sd17-mobile #sd17FleetFold>summary{display:block;cursor:pointer;padding:6px 2px;min-height:34px;color:#cce2ed;font-size:13px}
body.sd17-mobile #sd17FleetFold .row{margin:3px 0}
body.sd17-mobile #sd10Command{margin:4px 0!important;padding:6px!important}
body.sd17-mobile #sd10Target{font-size:13px!important;line-height:1.4}
body.sd17-mobile #sd10Status{font-size:12px!important;line-height:1.35;margin:2px 0 4px}
body.sd17-mobile #sd10Command button{min-height:44px!important;font-size:12px!important}
body.sd17-mobile #sd10Command select{min-height:44px!important;font-size:14px!important}
body.sd17-mobile #sd10Command>.row:last-child{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:4px}
body.sd17-mobile #toast8{top:5px!important;bottom:auto!important;right:5px;left:auto;transform:none;font-size:11px;padding:5px 8px;max-width:65vw;opacity:.92;pointer-events:none}
body.sd17-mobile #battleView.sd10-engage #sd10WarBrief,body.sd17-mobile #battleView.sd10-engage #sd16Tactics,body.sd17-mobile #battleView.sd10-engage #sd11BattleHint,body.sd17-mobile #battleView.sd10-engage #sd12Role{display:none!important}
body.sd17-mobile #battleView.sd10-engage #combatSummary02{display:flex!important;flex-wrap:nowrap;justify-content:space-between;align-items:center;min-height:36px;margin:3px 0!important;padding:4px!important;gap:4px}
body.sd17-mobile #battleView.sd10-engage #combatSummary02 span{font-size:11px!important;flex:1 1 auto;min-width:0}
body.sd17-mobile #boardSwitch02{min-height:36px!important;font-size:11px!important;padding:4px;flex:0 0 auto}
body.sd17-mobile #battleView.sd10-engage #sd10BattleDock{gap:3px;margin:3px 0}
body.sd17-mobile #battleView.sd10-engage #sd10BattleDock select,body.sd17-mobile #battleView.sd10-engage #sd10BattleDock button{min-height:36px!important;font-size:12px!important}
body.sd17-mobile #sd17GridTools{display:flex;gap:4px;align-items:center;flex-wrap:wrap;margin:3px 0}
body.sd17-mobile #sd17GridTools button,body.sd17-mobile #sd17GridTools select{min-height:44px;font-size:12px;padding:4px 6px}
body.sd17-mobile #sd17GridTools select{flex:1;min-width:0}
body.sd17-mobile #sd17GridTools [hidden],#sd17GridTools[hidden]{display:none!important}
body.sd17-mobile .sd17GridScroll{overflow:auto;max-width:100%;overscroll-behavior:contain;touch-action:pan-x pan-y;scrollbar-width:thin}
body.sd17-mobile #battleView.sd17-large .grid{width:var(--sd17-grid-width)!important;min-width:var(--sd17-grid-width)!important;max-width:none!important;margin:3px 0!important}
body.sd17-mobile #battleView.sd17-large .grid .cell{font-size:13px!important}
body.sd17-mobile #battleView.sd17-large .sd17GridScroll{max-height:var(--sd17-grid-height,340px)}
body.sd17-mobile #battleView .board{padding:5px!important;min-width:0}
body.sd17-mobile #battleView .board small{line-height:1.3}
body.sd17-mobile #battleView .board .shiplist{font-size:10px!important}
body.sd17-mobile #battleView #sd17GridTools .sd17-coordinate{display:flex;flex:1;gap:3px;min-width:0}
body.sd17-mobile #battleView.sd10-engage #aimGuide8{gap:3px!important}
body.sd17-mobile #battleView.sd10-engage #aimGuide8 button{min-height:44px!important}
body.sd17-mobile #battleView.sd17-large .grid .cell{min-height:0!important}
@media(max-width:760px){
 body:not(.sd14-map-expanded) #mapWork8 .atlas-frame{height:var(--sd17-map-height,300px)!important;min-height:180px!important}
 #mapWork8 .atlas-tools button,#mapWork8 #sd14MapTools button{min-height:36px!important}
 #mapWork8 #sd14MapTools{margin:3px 0!important}
 #battleView.sd10-engage .board .grid{margin:2px auto!important}
 #battleView.sd10-engage:not(.sd17-large) .board .grid{max-width:min(100%,var(--sd17-grid-height,340px))!important}
 #battleView.sd10-engage #sd17GridTools{padding:0 4px}
}
body.sd17-land:not(.home09) main{padding:4px 6px 58px!important}
body.sd17-land:not(.home09) header{padding:2px 0!important;gap:4px}
body.sd17-land:not(.home09) header h1{font-size:16px!important}
body.sd17-land:not(.home09) header .muted{font-size:10px!important}
body.sd17-land:not(.home09) header button,body.sd17-land:not(.home09) header summary{font-size:11px!important;min-height:32px!important;padding:3px 6px!important}
body.sd17-land #sd15Stats{display:block!important}body.sd17-land #sd15Stats>summary{display:block}body.sd17-land #sd15Stats #stats{display:grid!important}
body.sd17-land #sd15Compact{display:flex;gap:5px;font-size:12px;margin:3px 0;flex-wrap:wrap}
body.sd17-land #sd15Compact span{background:#1b3545;border-radius:4px;padding:4px 8px}
body.sd17-land #sd10Support{display:block!important;margin:3px 0!important}
body.sd17-land #sd10Support>summary{display:block!important;cursor:pointer;font-size:12px;padding:4px}
body.sd17-land #sd14Extras,body.sd17-land #sd14Details{display:block!important;grid-column:1/-1}
body.sd17-land #sd14Extras>summary,body.sd17-land #sd14Details>summary{display:block!important}
body.sd17-land #nav8:not(.hidden){position:fixed!important;inset:auto 0 0;z-index:35;display:flex!important;gap:4px;justify-content:center;padding:4px;background:#102633}
body.sd17-land #nav8>button,body.sd17-land #nav8>details>summary{min-height:40px!important;font-size:12px!important;padding:4px 12px!important}
body.sd17-land #nav8 .more08[open]>.more-list08{bottom:100%;top:auto}
body.sd17-land #mapWork8{display:block!important}
body.sd17-land #mapWork8.hidden{display:none!important}
body.sd17-land #mapWork8 .atlas-panel{display:grid;grid-template-columns:minmax(0,1fr) 245px;gap:4px;padding:5px!important;margin:3px 0!important}
body.sd17-land #mapWork8 .atlas-panel>*{grid-column:1/-1;min-width:0}
body.sd17-land #mapWork8 .atlas-head{grid-column:1;grid-row:1;margin:0!important}
body.sd17-land #mapWork8 .atlas-head>div:first-child{display:none}
body.sd17-land #mapWork8 #sd14MapTools{grid-column:1;grid-row:2;margin:0!important}
body.sd17-land #mapWork8 #sd14Full{display:none!important}
body.sd17-land #mapWork8 .atlas-frame{grid-column:1;grid-row:3;height:clamp(150px,43dvh,220px)!important;min-height:0!important}
body.sd17-land #mapWork8 #sd10Command{display:block!important;grid-column:2;grid-row:1/4;align-self:start;min-width:0}
body.sd17-land #mapWork8 #sd10Command .row{flex-wrap:wrap}
/* A short landscape viewport needs the compact command even if the browser
   reports a fine pointer (hybrid input or mobile emulation). */
@media (max-width:1000px) and (max-height:500px) and (orientation:landscape){
 body:not(.home09) #mapWork8:not(.hidden) .atlas-panel>#sd10Command{display:block!important;visibility:visible;grid-column:2;grid-row:1/4;min-width:0}
 body:not(.home09) #mapWork8:not(.hidden) #sd10Launch{display:inline-flex!important;align-items:center;justify-content:center;min-height:44px;visibility:visible}
}
body.sd17-land #mapWork8 #sd10Command select{width:100%}
body.sd17-land #mapWork8 #sd10MapTools,body.sd17-land #mapWork8 #sd10Overview{display:block!important}
body.sd17-land #mapWork8 #sd10MapTools>summary,body.sd17-land #mapWork8 #sd10Overview>summary{display:block!important}
body.sd17-land #mapWork8 #sd13MapLegend,body.sd17-land #mapWork8 #sd13Hdr,body.sd17-land #mapWork8 #sd12PinchNote,body.sd17-land #mapWork8 .atlas-hint{display:none!important}
body.sd17-land.battle-mode8 header,body.sd17-land.battle-mode8 #sd15Compact,body.sd17-land.battle-mode8 #sd10Support{display:none!important}
body.sd17-land #battleView{padding:5px!important;margin:0!important}
body.sd17-land #battleView.sd10-engage>.eyebrow,body.sd17-land #battleView.sd10-engage>.battle-guide8,body.sd17-land #battleView.sd10-engage #battleStatus{display:none!important}
body.sd17-land #battleView.sd10-engage #sd10BattleDock{display:grid!important;grid-template-columns:1fr 1fr;gap:3px}
body.sd17-land #battleView.sd10-engage #sd10BattleDock .row{grid-column:1/-1}
body.sd17-land #battleView.sd10-engage .battle-layout8{display:flex!important;flex-direction:column;gap:4px}
body.sd17-land #battleView.sd10-engage .battle-right8{order:0;width:100%;min-width:0}
body.sd17-land #battleView.sd10-engage #sd10BattleMore{display:block;order:1}
body.sd17-land #battleView.sd10-engage #sd10BattleMore>summary{display:block}
body.sd17-land #battleView.sd10-engage #sd10BattleMore .combat-console{width:100%}
body.sd17-land #battleView.sd10-engage .boards{display:block}
body.sd17-land #battleView.sd10-engage:not(.own-focus02) .boards .board:nth-child(2),body.sd17-land #battleView.sd10-engage.own-focus02 .boards .board:nth-child(1){display:none}
body.sd17-land #battleView.sd10-engage .board .grid{max-width:min(100%,280px)!important}
body.sd17-land #battleView.sd17-large.sd10-engage .board .grid{max-width:none!important}
body.sd17-land #battleView.sd10-engage #battleControls01{display:none!important}
body.sd17-land #boardSwitch02{display:block!important}
body.sd17-land #battleView.sd11-done .battle-layout8,body.sd17-land #battleView.sd11-done #battleControls01{display:none!important}
body.sd17-land #battleView.sd10-engage .battle-right8{display:grid;grid-template-columns:minmax(0,1fr) minmax(230px,40%);gap:4px;align-items:start}
body.sd17-land #battleView.sd10-engage .boards{grid-column:1;grid-row:1/5}
body.sd17-land #battleView.sd10-engage #sd10BattleDock{grid-column:2;grid-row:1}
body.sd17-land #battleView.sd10-engage #sd17GridTools{grid-column:2;grid-row:2}
body.sd17-land #battleView.sd10-engage #aimGuide8{position:static!important;inset:auto!important;height:auto!important;grid-column:2;grid-row:3;display:grid!important;grid-template-columns:1fr 1fr;align-items:center;background:#102b39;padding:4px}
body.sd17-land #battleView.sd10-engage #aimText8{grid-column:1/-1}
body.sd17-land #battleView.sd10-engage #aimGuide8 button{width:100%;min-width:0;padding:4px;font-size:12px}
body.sd17-land #battleView.sd10-engage .board .grid{max-width:min(100%,var(--sd17-grid-height,230px))!important}
body.sd17-land #battleView.sd10-engage #sd17GridTools .sd17-coordinate{flex:1 1 100%}
body.sd17-land #battleView.sd10-engage #sd10BattleDock select{width:100%}
body.sd17-land #battleView.sd10-engage #sd10BattleDock .row{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:3px}
body.sd17-land #battleView.sd10-engage #sd10BattleDock .row button{min-width:0;padding:3px}
body.sd17-land #battleView.sd10-engage .board .shiplist,body.sd17-land #battleView.sd10-engage .board small{display:none}
body.sd17-land #battleView.sd10-engage #sd10BattleMore>summary{padding:5px}
body.sd17-land #battleView.sd10-engage #battleLog{max-height:100px;overflow:auto}

body.sd17-land #battleView.sd10-engage #aimText8{flex:1;font-size:12px}
body.sd17-land:has(#battleView.sd10-engage:not(.hidden)) main{padding-bottom:70px!important}
`;document.head.append(css);
const cmd=$('sd10Command'),rows=[...cmd.children].filter(e=>e.classList.contains('row')),fold=document.createElement('details');fold.id='sd17FleetFold';const summary=document.createElement('summary');fold.append(summary);rows[0].before(fold);fold.append(rows[0],rows[1]);
const gt=document.createElement('div');gt.id='sd17GridTools';gt.innerHTML='<button id="sd17Zoom" type="button" aria-pressed="false">격자 확대</button><div class="sd17-coordinate"><select id="sd17Col" aria-label="공격 열"></select><select id="sd17Row" aria-label="공격 행"></select><button id="sd17Target" type="button">좌표 선택</button></div>';$('sd10BattleDock').after(gt);
const grids=['enemyGrid','ownGrid'].map(id=>{const grid=$(id),wrap=document.createElement('div');wrap.className='sd17GridScroll';grid.before(wrap);wrap.append(grid);return {grid,wrap}});
const moved=[[$('stats'),$('sd15Stats')],[$('sd10Support'),$('sd14Extras')]].map(([e,to])=>({e,to,a:null}));
let zoom=false,lastBattle=null,lastN=0,lastStage='',framePending=false;
function layout(){document.body.classList.toggle('sd17-mobile',mobile());document.body.classList.toggle('sd17-land',land.matches);for(const m of moved){const {e,to,a}=m;if(land.matches&&e.parentNode!==to){a?.remove();m.a=document.createComment('sd17 land origin');e.before(m.a);to.append(e)}else if(!land.matches&&!portrait.matches&&a){if(e.parentNode===to)a.after(e);a.remove();m.a=null}}if(land.matches){$('sd10Support').open=false;$('sd14Extras').open=false;$('sd14Details').open=false;$('sd10Overview').open=false;$('sd10MapTools').open=false;if(state&&!home09&&!battle&&section8==='map')$('sd14Local').click()}else if(!portrait.matches){fold.open=false}refresh()}
function sizeMap(){if(!portrait.matches||home09||battle||section8!=='map'||document.body.classList.contains('sd14-map-expanded'))return;const frame=document.querySelector('.atlas-frame'),nav=$('nav8');if(!frame.clientWidth)return;const top=frame.getBoundingClientRect().top+window.scrollY,available=Math.floor(innerHeight-top-cmd.offsetHeight-nav.offsetHeight-16),h=Math.max(180,Math.min(520,available));if(frame.style.getPropertyValue('--sd17-map-height')!==h+'px'){frame.style.setProperty('--sd17-map-height',h+'px');if(!framePending){framePending=true;requestAnimationFrame(()=>{framePending=false;if(!home09&&!battle&&section8==='map')drawAtlas()})}}}
function refresh(){if(state&&!home09&&!battle&&section8==='map'){const f=active();summary.textContent=f?'함대·목적지 선택 · 제'+f.id+'함대 / '+name(f.city):'함대·목적지 선택';sizeMap()}const b=battle;if(!b)return;if(lastBattle!==b){lastBattle=b;zoom=false;lastN=0;lastStage=''}const el=$('battleView');el.classList.toggle('sd17-large',zoom&&mobile()&&!b.done);el.style.setProperty('--sd17-grid-width',(b.n+1)*41+'px');let maxH=Math.max(155,Math.min(430,innerHeight-240));if(portrait.matches&&!b.deploy01&&!b.done){const g=el.classList.contains('own-focus02')?$('ownGrid'):$('enemyGrid');const t=g.getBoundingClientRect().top+scrollY,a=$('aimGuide8').getBoundingClientRect();if(t>0&&a.top>0)maxH=Math.max(155,Math.min(430,Math.floor(a.top-t-9)))}else if(land.matches)maxH=Math.max(165,Math.min(285,innerHeight-170));el.style.setProperty('--sd17-grid-height',maxH+'px');gt.hidden=!!b.done;$('sd17Zoom').textContent=zoom?'격자 맞춤':'격자 확대';$('sd17Zoom').setAttribute('aria-pressed',String(zoom));const own=el.classList.contains('own-focus02'),coords=gt.querySelector('.sd17-coordinate');coords.hidden=!!b.deploy01||own||b.done;if(lastN!==b.n){lastN=b.n;const col=$('sd17Col'),row=$('sd17Row');col.replaceChildren();row.replaceChildren();for(let i=0;i<b.n;i++){col.add(new Option(String.fromCharCode(65+i),'c'+i));row.add(new Option(String(i+1),'r'+i))}}const s=$('boardSwitch02');if(s&&!s.dataset.sd17){const old=s.onclick;s.onclick=()=>{old?.();refresh()};s.dataset.sd17='1'}const stage=b.done?'done':b.deploy01?'deploy':'engage';if(lastStage!==stage){lastStage=stage;if(land.matches)$('sd10BattleMore').open=stage!=='engage'}}
$('sd17Zoom').onclick=()=>{zoom=!zoom;refresh()};$('sd17Target').onclick=()=>{if(!battle||battle.done||battle.deploy01||$('battleView').classList.contains('own-focus02'))return;const i=Number($('sd17Row').value.slice(1))*battle.n+Number($('sd17Col').value.slice(1)),cell=$('enemyGrid').querySelectorAll('button.cell')[i];if(cell&&!cell.disabled){cell.click();if(zoom){const wrap=cell.closest('.sd17GridScroll'),r=cell.getBoundingClientRect(),w=wrap.getBoundingClientRect();if(r.left<w.left||r.right>w.right)wrap.scrollLeft+=r.left-w.left-(wrap.clientWidth-r.width)/2;if(r.top<w.top||r.bottom>w.bottom)wrap.scrollTop+=r.top-w.top-(wrap.clientHeight-r.height)/2}}else toast8('선택할 수 없는 구획입니다')};
$('enemyGrid').addEventListener('click',e=>{if(!battle)return;const cell=e.target.closest('button.cell');if(!cell)return;const i=[...$('enemyGrid').querySelectorAll('button.cell')].indexOf(cell);if(i>=0){$('sd17Col').value='c'+i%battle.n;$('sd17Row').value='r'+Math.floor(i/battle.n)}},true);
fold.addEventListener('toggle',()=>{if(mobile())sizeMap()});$('sd10Dest').addEventListener('change',()=>{if(mobile()){fold.open=false;sizeMap()}});
const priorRender=render;render=function(){if(document.body.classList.contains('sd17-land')!==land.matches||document.body.classList.contains('sd17-mobile')!==mobile())layout();priorRender();refresh()};const priorBattle=renderBattle;renderBattle=function(){const pos=grids.map(({wrap})=>[wrap.scrollLeft,wrap.scrollTop]);priorBattle();refresh();grids.forEach(({wrap},i)=>{wrap.scrollLeft=pos[i][0];wrap.scrollTop=pos[i][1]})};
portrait.addEventListener('change',layout);land.addEventListener('change',layout);window.addEventListener('resize',()=>{if(mobile())refresh()});layout();
const priorHome=updateHome09;updateHome09=function(){priorHome();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9017'};updateHome09();
})();
