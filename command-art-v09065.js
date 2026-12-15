/* v0.9065: chart-room redesign, prominent tactical grids, illustrated command screens. */
(()=>{
const theme=document.createElement('style');theme.id='sd75Theme';theme.textContent=`
body.sd26-retro{--bg:#0b1820;--panel:#192c32;--line:#746f59;--gold:#e1c38a;--muted:#c1ccca;background:repeating-linear-gradient(0deg,#09171d 0px,#09171d 2px,#0d1c23 3px,#0d1c23 5px)}
body.sd26-retro main{max-width:1540px}
body.sd26-retro .panel{background:linear-gradient(135deg,#263b40,#152b34 75%);border:1px solid #83795b;box-shadow:inset 0 0 0 2px #142830,0 5px 12px #0005}
body.sd26-retro button:not(.cell),body.sd26-retro select{background:linear-gradient(#3a4f51,#233c43);border-color:#818477;box-shadow:inset 1px 1px #ffffff14,inset -1px -1px #08191f;color:#e9e7d8}
body.sd26-retro button.primary,body.sd26-retro .nav8 button.nav-current{background:linear-gradient(#e7cd93,#b89a62);border-color:#ead9ae;color:#192b32;box-shadow:inset 1px 1px #fff7d0,inset -1px -1px #77643e}
body.sd26-retro button:disabled{opacity:.48}
body.sd26-retro .eyebrow{color:#b9b8a1;letter-spacing:.14em}
body.sd26-retro h2,body.sd26-retro h3{color:#e2c797}
body.sd26-retro #nav8{background:#102329;border-bottom:2px solid #a9946c}
body.sd26-retro #nav8 #endTurn:not(:disabled){background:linear-gradient(#52664e,#304b3b);border-color:#9ab18b;color:#f0f2da}
body.sd26-retro .atlas-frame{border:3px double #bca97d;background:#102e3a;box-shadow:0 3px 9px #0006}
body.sd26-retro #atlas{shape-rendering:auto}
body.sd26-retro #atlas .sd28PortMarker{stroke:#142c36;stroke-width:.25}
body.sd26-retro #atlas text{font-weight:600}
body.sd26-retro #sd29Report,body.sd26-retro #sd37Council{background:#203b41;border-color:#93886b}
body.sd26-retro .sd29Stat{background:#142d35;border-top:1px solid #9a8d6d}
body.sd26-retro .person-card{background:linear-gradient(145deg,#233e43,#162d35);border-color:#827c64}
body.sd26-retro .ability-track{height:7px;background:#0c222c}
body.sd26-retro .ability-track i{background:linear-gradient(90deg,#526f6c,#b7bd8d)}
body.sd26-retro .board{background:#102e3d;border:3px double #a59472;padding:7px;box-shadow:inset 0 0 18px #071b2b}
body.sd26-retro #battleView .grid{gap:2px;background:#102c3a;border:1px solid #6d827c;padding:3px}
body.sd26-retro #battleView .grid .cell:not(.coord){border:1px solid #52757b;background-color:#234653;background-image:repeating-linear-gradient(0deg,transparent 0px,transparent 5px,#8ba4a512 6px,transparent 7px);box-shadow:inset 0 0 0 1px #102e3b;color:#e7dfbe}
body.sd26-retro #battleView .grid .cell.ship{background-color:#526b6a;color:#e8ddc0;border-color:#b0ad90}
body.sd26-retro #battleView .grid .cell.hit{background-color:#87483b;color:#fff2d2;border-color:#e2a46b}
body.sd26-retro #battleView .grid .cell.sunk{background-color:#492d33;color:#f5c5a9;border-color:#b17a6b}
body.sd26-retro #battleView .grid .cell.miss{background-color:#112c3b;color:#a4b8ba}
body.sd26-retro #battleView .grid .cell.scan{background-color:#2b5556;border:2px solid #e6c886;color:#ffe3a6}
body.sd26-retro #battleView .grid .cell.terrain16,body.sd26-retro #battleView .grid .cell.terrain{background-color:#6b6955!important;color:#f0d8a8!important}
body.sd26-retro .sd75BoardLabel{font-size:11px;letter-spacing:.1em;color:#dccaa0;margin:4px 0}
#sd75BattleJump{width:100%;min-height:40px;margin:4px 0;text-align:left}
body.sd26-retro #home09 .home-brand09{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1.65fr);grid-template-rows:auto auto 1fr;gap:8px 20px;align-items:start;padding:18px;background:linear-gradient(145deg,#142a34,#354644);border:3px double #bba77b;box-shadow:0 8px 20px #0005}
body.sd26-retro #home09 .home-brand09 .home-kicker09{grid-column:1;grid-row:1;color:#d0bd8c}
body.sd26-retro #home09 .home-brand09 h1{grid-column:1;grid-row:2;font-size:clamp(32px,5vw,60px);line-height:1.2;letter-spacing:.08em}
body.sd26-retro #home09 .home-brand09 .home-intro09{grid-column:1;grid-row:3;color:#d2d7ca;line-height:1.8}
body.sd26-retro #home09 .home-brand09 .sd67Title{grid-column:2;grid-row:1/4;margin:0;align-self:center;max-width:none;width:100%;height:auto}
body.sd26-retro #home09 .home-menu09{gap:8px}
body.sd26-retro #home09 .home-tile09{min-height:96px;padding:12px 15px;background:linear-gradient(125deg,#3b5151,#1b343d);border:1px solid #93856b}
body.sd26-retro #home09 .home-tile09.primary{background:linear-gradient(125deg,#716647,#344a4b)}
body.sd26-retro #home09 .home-tile09 strong{color:#f1dfb8}
@media(min-width:950px){
body.sd26-retro #home09{padding-top:30px!important;gap:14px!important}
body.sd26-retro #home09 .home-brand09{min-height:0}
body.sd26-retro #battleView .battle-layout8{align-items:start}
body.sd26-retro #battleView .boards{gap:8px}
body.sd26-retro #battleView .board .grid{max-width:440px}
body.sd26-retro #battleView #battleStatus{margin:3px 0}
body.sd26-retro #battleView .battle-guide8{margin:3px 0;padding:5px}
body.sd26-retro #battleView .board small{font-size:11px}
}
@media(max-width:760px){
body.sd26-retro #home09 .home-brand09{display:flex;flex-direction:column;gap:5px;padding:10px}
body.sd26-retro #home09 .home-brand09 .sd67Title{margin:4px 0}
body.sd26-retro #home09 .home-brand09 h1{font-size:34px}
body.sd26-retro #home09 .home-tile09{min-height:70px;padding:8px 12px}
body.sd26-retro #home09 .home-tile09 .sd28Icon{height:16px}
body.sd26-retro #battleView .board{padding:3px}
}
`;document.head.append(theme);
const draw=drawAtlas;drawAtlas=function(...args){
 const result=draw(...args);if(!window.sd26PixelArt||!state||home09||battle||building9||section8!=='map')return result;
 const atlas=$('atlas'),grad=atlas.querySelector('#seaShade');if(grad){const stops=grad.querySelectorAll('stop');stops[0]?.setAttribute('stop-color','#2c5361');stops[1]?.setAttribute('stop-color','#102c40')}
 const geo=Array.from(atlas.children).find(e=>e.tagName.toLowerCase()==='g'&&e.querySelector('path[fill="#40544e"]'));
 if(geo){for(const land of geo.querySelectorAll('path[fill="#40544e"]')){land.setAttribute('fill','#777961');land.setAttribute('stroke','#b3af8d')}for(const line of geo.querySelectorAll('path[stroke="#c8d5c3"]'))line.setAttribute('stroke-opacity','.17')}
 return result
};
const view=$('battleView'),layout=view.querySelector('.battle-layout8'),jump=document.createElement('button');jump.id='sd75BattleJump';jump.type='button';jump.textContent='전술 해역 바로 보기 ↓';jump.onclick=()=>view.querySelector('.boards')?.scrollIntoView({block:'start',behavior:'auto'});(view.querySelector('.battle-guide8')||layout||view.firstElementChild)?.before(jump);
let adjusted=false;
function battleLayout(){
 if(!battle||!window.sd26PixelArt)return;
 if(!adjusted){
  // Preserve controls and IDs; place optional reports after the playable tactical area.
  const details=['battleControls01','sd60BattleReport','sd66Support'];for(const id of details){const el=$(id);if(el&&layout&&el.parentNode===view)layout.after(el)}
  adjusted=true
 }
 jump.hidden=!!battle.done;
 for(const [id,label] of [['enemyGrid','적 해역 · 확인된 정보만 표시'],['ownGrid','아군 해역 · 함정 상태']]){
  const board=$(id).closest('.board');let text=board.querySelector('.sd75BoardLabel');if(!text){text=document.createElement('div');text.className='sd75BoardLabel';text.textContent=label;board.insertBefore(text,board.firstChild)}
 }
}
const renderCombat=renderBattle;renderBattle=function(...a){const x=renderCombat(...a);battleLayout();return x};
window.sd75Theme={battleLayout,theme};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9065'};updateHome09()
})();
