/* v0.9072 classic command interface: an independent presentation layer, no campaign mutations. */
(()=>{
const NS='http://www.w3.org/2000/svg',svg=(tag,attrs={},text)=>{const n=document.createElementNS(NS,tag);for(const [k,v] of Object.entries(attrs))n.setAttribute(k,String(v));if(text!==undefined)n.textContent=text;return n};
const path=(d,fill,attrs={})=>svg('path',{d,fill,...attrs}),rect=(x,y,width,height,fill,attrs={})=>svg('rect',{x,y,width,height,fill,...attrs});
const rng=seed=>()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296};
const enabled=()=>window.sd26PixelArt&&document.body.classList.contains('sd26-retro');
let terrainData=null;
function terrainTexture(){
 if(terrainData)return terrainData;
 const c=document.createElement('canvas');c.width=720;c.height=360;const g=c.getContext('2d'),im=g.createImageData(c.width,c.height),rand=rng(71314);
 // Original illustrative cartography; this is not elevation or navigation data.
 const wrap=(x,n)=>(x%n+n)%n,smooth=t=>t*t*(3-2*t),mix=(a,b,t)=>a+(b-a)*t;
 const grids=[12,36,120].map(w=>({w,h:w/2,field:Float32Array.from({length:w*(w/2+1)},()=>rand())}));
 function sample({w,h,field},x,y){
   const px=wrap(x,360)/360*w,py=Math.max(0,Math.min(h-.001,y/180*h)),i=Math.floor(px),j=Math.floor(py),u=smooth(px-i),v=smooth(py-j),next=(i+1)%w;
   return mix(mix(field[j*w+i],field[j*w+next],u),mix(field[(j+1)*w+i],field[(j+1)*w+next],u),v);
 }
 const ridges=[[103,43,9,25],[110,111,5,27],[175,44,12,5],[245,62,22,7],[249,54,12,8],[321,63,5,13],[332,115,7,13],[200,120,9,15]];
 const e=new Float32Array(c.width*c.height);
 for(let y=0;y<c.height;y++)for(let x=0;x<c.width;x++){
   const a=x/2,b=y/2,n0=sample(grids[0],a,b),n1=sample(grids[1],a,b),n2=sample(grids[2],a,b);
   let height=.14+.23*n0+.13*n1+.055*n2;
   for(const [cx,cy,rx,ry] of ridges){const d=(Math.min(Math.abs(a-cx),360-Math.abs(a-cx))/rx)**2+((b-cy)/ry)**2;if(d<5)height+=Math.exp(-d)*(0.46+.19*n1+.12*n2)}
   e[y*c.width+x]=height;
 }
 const forest=[80,118,95],plain=[177,164,115],stone=[133,124,111],ice=[222,225,210];
 for(let y=0;y<c.height;y++)for(let x=0;x<c.width;x++){
   const i=y*c.width+x,b=y/2,a=x/2,h=e[i],weather=sample(grids[0],a+27,b+8);
   const desert=Math.max(0,Math.min(1,.82-Math.abs(b-59)/24+(weather-.5)*.8)),polar=Math.max(0,(Math.abs(b-90)-55)/26);
   const rock=Math.max(0,Math.min(1,(h-.48)*2.1)),frost=Math.min(1,polar*.88+Math.max(0,h-.75)*1.65);
   const upstream=e[Math.max(0,y-2)*c.width+(x+c.width-2)%c.width],shade=Math.max(-34,Math.min(37,(h-upstream)*375)),grain=(rand()-.5)*5;
   for(let channel=0;channel<3;channel++)im.data[i*4+channel]=mix(mix(mix(forest[channel],plain[channel],desert),stone[channel],rock),ice[channel],frost)+shade+grain;
   im.data[i*4+3]=255;
 }
 g.putImageData(im,0,0);terrainData=c.toDataURL('image/png');return terrainData
}
function portSprite(size,color){
 const g=svg('g',{class:'sd80PortSprite','pointer-events':'none'});
 g.append(path('M-8 3 L0 -1 8 3 0 8Z','#182b2d',{opacity:.8}),path('M-8 0 L0 -4 8 0 0 5Z','#b8ad86',{stroke:'#3d483b','stroke-width':.6}),
 path('M-6 0 L-2 -2 3 0 -1 2Z','#e6d6aa'),path('M-1 2 L3 0 3 3 -1 5Z','#8c8162'),path('M-6 0 L-1 2 -1 5 -6 3Z','#655e4c'));
 g.append(path('M-5 -1 L-2 -4 3 -2 0 1Z','#785346'),path('M-2 -4 L0 -5 5 -3 3 -2Z','#c48e62'));
 if(size>=2)g.append(path('M2 -1 L6 -3 8 -1 4 1Z','#dbcfac'),path('M4 1 L8 -1 8 2 4 4Z','#77775e'),path('M2 -1 L4 -4 8 -2 6 0Z','#9b6348'));
 if(size>=3)g.append(rect(-8,-3,2,4,'#d7c6a0'),rect(-8,-4,2,1,'#554a3d'),path('M5 4 L8 2 8 5 5 7Z','#e0d0a4'));
 g.append(path('M0 -4V-11','none',{stroke:'#efe2b7','stroke-width':.8}),path('M0 -11L7 -10 7 -6 0 -7Z',color,{stroke:'#182a32','stroke-width':.55}));
 return g
}
function fleetSprite(){
 const g=svg('g',{class:'sd80FleetSprite','pointer-events':'none'});
 g.append(path('M-12 2L-7 -4 9 -4 14 -1 8 5 -7 5Z','#182b36'),path('M-10 0L-6 -5 9 -5 13 -2 8 2 -7 3Z','#adb9ad',{stroke:'#d9d6bc','stroke-width':.5}),
 path('M-2 -5V-8H4L6 -4Z','#52696f'),rect(0,-10,1,4,'#ead8ab'),rect(-7,-4,3,2,'#647b79'),rect(7,-4,3,2,'#647b79'),
 path('M-11 6H9M-7 8H3','none',{stroke:'#bad2c7','stroke-width':.7,opacity:.8}));
 return g
}
window.sd80Art={terrainTexture,portSprite,fleetSprite};
const oldDraw=drawAtlas;
drawAtlas=function(...args){
 const result=oldDraw(...args);if(!enabled()||!state||home09||battle||building9||section8!=='map')return result;
 const a=$('atlas'),defs=a.querySelector('defs');if(!defs)return result;const [vx,vy,vw,vh]=atlasView,u=Math.max(.022,vw/360);
 const pattern=svg('pattern',{id:'sd80Relief',width:360,height:180,patternUnits:'userSpaceOnUse'});
 pattern.append(svg('image',{href:terrainTexture(),width:360,height:180,'image-rendering':'pixelated'}));defs.append(pattern);
 const sea=defs.querySelector('#seaShade');if(sea){const stops=sea.querySelectorAll('stop');stops[0]?.setAttribute('stop-color','#426e83');stops[1]?.setAttribute('stop-color','#244f69')}
 // The shore halo is derived from the displayed coast path, never from depth data.
 const groups=new Map();
 for(const land of a.querySelectorAll('path[data-atlas-land]')){const p=land.parentNode;if(!groups.has(p))groups.set(p,[]);groups.get(p).push(land.getAttribute('d'))}
 for(const [group,coasts] of groups){
  const d=coasts.join(' '),size=Math.max(.075,Math.min(.48,vw/360*.48));
  const shelf=svg('g',{'data-sd100-shelf':'','aria-hidden':'true','pointer-events':'none'});
  for(const [width,ink,alpha] of [[size*5,'#74aeb0',.12],[size*2.5,'#8ab6a8',.19],[size*1.1,'#a0c4a6',.28]])shelf.append(path(d,'none',{stroke:ink,'stroke-width':width,'stroke-opacity':alpha,'stroke-linejoin':'round'}));
  group.prepend(shelf);
  for(const line of group.querySelectorAll('path[stroke="#c8d5c3"]'))line.setAttribute('stroke-opacity',vw>160?'.12':'.05');
 }
 // Original map geometry, routes, labels and interaction remain intact.
 for(const land of a.querySelectorAll('path[data-atlas-land]')){
  land.setAttribute('fill','url(#sd80Relief)');land.setAttribute('stroke','#b8b793');land.setAttribute('stroke-width',.28*u)
 }
 for(const g of a.querySelectorAll('.atlas-port[data-port]')){
  const i=+g.dataset.port,m=g.querySelector('.sd28PortMarker');if(!m)continue;
  const x=+m.getAttribute('x')+(+m.getAttribute('width'))/2,y=+m.getAttribute('y')+(+m.getAttribute('height'))/2;
  const color=m.getAttribute('fill'),size=CITIES[i][1];if(!Number.isFinite(x+y))continue;
  // Compact world-map icons, more detailed in a regional view.
  const sprite=portSprite(size,color);sprite.setAttribute('transform','translate('+x+' '+y+') scale('+(.24*u*(vw<105?1.45:1))+')');
  m.after(sprite);m.setAttribute('opacity','0');
  for(const l of g.querySelectorAll('text')){l.setAttribute('fill','#fff2cf');l.setAttribute('stroke','#1c282a');l.setAttribute('stroke-width',.72*u)}
  const local=state.fleets.filter(f=>f.city===i&&shipsIn(f).length);
  if(local.length){const ship=fleetSprite();ship.setAttribute('transform','translate('+(x+4.6*u)+' '+(y+1.5*u)+') scale('+(.23*u)+')');sprite.after(ship)}
 }
 return result
};
const portPanel=document.querySelector('.port-panel8'),head=document.createElement('div');head.id='sd80Command';head.setAttribute('aria-label','작전 지휘관');
// Command workbench: one canonical council and one explicit action, above the map.
const council=$('sd37Council'),work=$('mapWork8');
const banner=document.createElement('div');banner.id='sd81CouncilHeader';banner.append(council.querySelector('h3'),head);
council.prepend(banner);work.before(council);
const choices=$('sd37Choices'),quick=document.createElement('div');quick.id='sd81Shortcuts';quick.setAttribute('aria-label','내정·인사·함대 빠른 메뉴');
const status=document.createElement('div');status.id='sd81Selected';
status.innerHTML='<div class="sd81Selection"><b id="sd81Target">작전 대상 선택</b><small id="sd81Reason" role="status" aria-live="polite"></small></div><button type="button" id="sd81Locate">지도 확인</button><button type="button" id="sd81Execute" class="primary" disabled>이동 / 공격</button>';
choices.after(status,quick);
const hint=document.createElement('small');hint.id='sd81ScrollHint';hint.textContent='작전 후보는 좌우로 밀거나 방향키로 탐색합니다.';choices.before(hint);
choices.setAttribute('role','group');
choices.setAttribute('aria-label','참모회의 작전 후보');
choices.setAttribute('aria-describedby',hint.id);
$('sd81Locate').setAttribute('aria-controls','atlas');
choices.addEventListener('keydown',e=>{
 if(e.defaultPrevented||e.altKey||e.ctrlKey||e.metaKey||e.shiftKey)return;
 if(!['ArrowLeft','ArrowRight','Home','End'].includes(e.key))return;
 const items=[...choices.querySelectorAll('button[data-sd37]:enabled')],i=items.indexOf(e.target);
 if(i<0)return;
 const j=e.key==='Home'?0:e.key==='End'?items.length-1:
  Math.max(0,Math.min(items.length-1,i+(e.key==='ArrowRight'?1:-1)));
 e.preventDefault();items[j].focus({preventScroll:true});
 items[j].scrollIntoView({block:'nearest',inline:'nearest'});
});
const empty=document.createElement('p');empty.id='sd81NoCandidates';empty.textContent='현재 실행 가능한 추천 작전이 없습니다. 함대 준비 또는 외교 상태를 확인하세요.';choices.after(empty);
$('sd81Execute').onclick=()=>{
 if(!state||home09||building9||battle||section8!=='map'||ended())return;
 // Revalidate the actual current order, not an earlier render's disabled flag.
 if(!syncCouncil())return;
 const canonical=$('launch');
 if(!canonical||canonical.disabled)return;
 canonical.click();
};
$('sd81Locate').onclick=()=>{
 if(!state||home09||battle||section8!=='map')return;
 document.querySelector('.atlas-frame')?.scrollIntoView({block:'start',behavior:'auto'});
};
let lastSelection=null;
function syncCouncil(){
 const ready=!!state&&!home09&&!building9&&!battle&&section8==='map'&&!ended();
 council.hidden=!ready;status.hidden=!ready;quick.hidden=!ready;hint.hidden=!ready;
 if(!ready)return;
 // Use the map's canonical order snapshot rather than caching a separate
 // copy of its global selection in this presentation renderer.
 const {i,f,err}=targetStatus8(),valid=Number.isInteger(i)&&!!CITIES[i]&&!!state.cities[i]&&portOn9(i),canonical=$('launch');
 const reason=!f?'작전 함대 선택 필요':!valid?'작전 항구 선택 필요':err||'';
 const can=valid&&!!f&&!!canonical&&!reason;
 // Both launch controls are projections of the same live legality rule.
 // The map renderer can have evaluated its button before a later wrapper
 // completed fleet/port selection; reconcile only in an active map view.
 if(canonical)canonical.disabled=!can;
 const mobile=$('sd10Launch');if(mobile)mobile.disabled=!can;
 const label=valid?'제'+(f?.id??'–')+'함대 · '+name(i):'작전 항구 선택 필요';
 const displayReason=reason||(can?'명령 가능 · 직접 실행':'현재 명령 불가');
 const key=[label,displayReason,can,canonical?.textContent].join('|');
 if(lastSelection!==key){lastSelection=key;$('sd81Target').textContent=label;$('sd81Reason').textContent=displayReason;$('sd81Execute').textContent=can?canonical.textContent:'이동 / 공격'}
 $('sd81Execute').disabled=!can;$('sd81Locate').disabled=!valid;
 const buttons=[...choices.querySelectorAll('[data-sd37]')];
 empty.hidden=buttons.length>0;
 for(const b of buttons)b.setAttribute('aria-pressed',String(+b.dataset.sd37Fleet===f?.id&&+b.dataset.sd37Port===i));
 return can;
}

window.sd81SyncCouncil=syncCouncil;
function command(){
 if(!enabled()||!state||home09||building9||battle||section8!=='map'){head.hidden=true;return}head.hidden=false;
 const f=active(),p=f?.commander!=null?PEOPLE[f.commander]:null,port=CITIES[selectedCity],owner=state.cities[selectedCity]?.owner;
 const key=[state.side,state.year,state.turn,f?.id,f?.commander,selectedCity,owner].join(':');if(head.dataset.key===key)return;head.dataset.key=key;
 head.replaceChildren();
 if(p){const portrait=document.createElement('div');portrait.className='sd80CommanderPortrait';portrait.innerHTML=portrait8(p);head.append(portrait)}
 const info=document.createElement('div');info.className='sd80CommandInfo';const n=document.createElement('strong');n.textContent=p?p.name:SIDES[state.side];const date=document.createElement('small');date.textContent=startLabel104(Math.floor(date04()/100),date04()%100)+' · '+state.turn+'턴';const loc=document.createElement('b');loc.textContent=(port?.[0]||'')+' · '+(SIDES[owner]||'미확보');info.append(n,date,loc);head.append(info)
}
const oldHQ=renderHQ;
renderHQ=function(...a){const r=oldHQ(...a);decorateRoster();return r};
const oldPeople=renderPersonnel;
renderPersonnel=function(...a){const r=oldPeople(...a);decorateRoster();return r};
let gallery=true;
function decorateRoster(){
 if(!enabled()||!state||section8!=='people'||home09||building9||battle)return;
 const host=$('peopleView'),list=host.querySelector('.person-list');if(!list)return;
 let toggle=host.querySelector('#sd80RosterMode');
 if(!toggle){toggle=document.createElement('button');toggle.id='sd80RosterMode';toggle.type='button';host.querySelector('.filters')?.after(toggle);
 toggle.onclick=()=>{gallery=!gallery;decorateRoster()}}
 toggle.textContent=gallery?'상세 능력치 명부 보기':'초상화 중심 명부 보기';list.classList.toggle('sd80Gallery',gallery);
 for(const card of list.querySelectorAll('.person-card')){
  const name=card.querySelector('.person-top b')?.textContent,p=PEOPLE.find(x=>x.name===name);if(!p)continue;
  const monogram=card.querySelector('.monogram');if(monogram&&!monogram.querySelector('svg,img'))monogram.innerHTML=portrait8(p);
 }
}
const oldGrid=drawGrid;
drawGrid=function(f,id,enemy){
 const r=oldGrid(f,id,enemy);if(!enabled()||enemy)return r;
 const g=$(id);for(const cell of g.querySelectorAll('.cell.ship')){
  const type=cell.textContent.trim();cell.dataset.sd80Class=type;
  const wrap=document.createElementNS(NS,'svg');wrap.setAttribute('viewBox','-15 -12 30 23');wrap.setAttribute('aria-hidden','true');wrap.setAttribute('class','sd80TacticalSprite');
  const shape=fleetSprite();if(type==='CV')shape.append(rect(-7,-6,16,2,'#e1d8ae'));if(type==='SS')shape.setAttribute('transform','scale(.8 .65)');
  wrap.append(shape);cell.prepend(wrap);
 }return r
};
const oldRender=render;render=function(...a){const r=oldRender(...a);command();syncCouncil();return r};
const oldSwitch=sectionSwitch8;sectionSwitch8=function(...a){const r=oldSwitch(...a);command();syncCouncil();decorateRoster();return r};
// Inline workspace transitions (economy, intelligence, design, operations) call applySection8 directly.
const oldApply=applySection8;applySection8=function(...a){const r=oldApply(...a);syncCouncil();return r};
const css=document.createElement('style');css.id='sd80Classic';css.textContent=`
body.sd26-retro{--bg:#162a37;--panel:#24364b;--line:#9b8a68;--gold:#f2d6a0;--muted:#d0d3cd;background:#142737;color:#f3edda;font-family:'Malgun Gothic','Apple SD Gothic Neo',sans-serif}
body.sd26-retro main{max-width:1700px;padding:8px 12px 20px}
body.sd26-retro .panel,body.sd26-retro .card{background:#263d50;border:1px solid #a1906e;box-shadow:inset 1px 1px #d6c29944,inset -1px -1px #102333}
body.sd26-retro h2,body.sd26-retro h3{font-family:'Malgun Gothic',sans-serif;color:#f0d4a0}
body.sd26-retro .eyebrow{color:#c3bb9c;letter-spacing:.04em}
body.sd26-retro button:not(.cell),body.sd26-retro select{background:#315044;border:1px solid #b9a77a;color:#f0e6c9;box-shadow:inset 1px 1px #a3ad9070,inset -1px -1px #182b27}
body.sd26-retro button.primary,body.sd26-retro #nav8 .nav-current{background:#a67a45;color:#fff5d4;border-color:#e0c599;box-shadow:inset 1px 1px #efcf90,inset -1px -1px #5a422f}
body.sd26-retro button:disabled{opacity:.45}
body.sd26-retro #nav8{background:#20374a;border:2px ridge #b7a37e;padding:4px;gap:3px}
body.sd26-retro #nav8 button{min-width:70px;padding:6px 8px;font-size:13px}
body.sd26-retro #stats{gap:3px;margin:3px 0;padding:3px;background:#122a3c;border:1px solid #9d8a68}
body.sd26-retro #stats .stat{background:#1f3749;border:1px solid #6e786f;min-height:35px;padding:4px 8px;font-size:12px;color:#f4e5c7}
body.sd26-retro .atlas-panel{padding:5px;background:#20394b;border:3px ridge #b8a580}
body.sd26-retro .atlas-head{padding:3px 5px}
body.sd26-retro .atlas-head h2{font-size:17px;margin:2px 0}
body.sd26-retro .atlas-filters{margin:3px;gap:4px}
body.sd26-retro .atlas-tools{gap:3px}
body.sd26-retro .atlas-tools button{min-height:32px;padding:4px 6px;font-size:11px}
body.sd26-retro .atlas-frame{border:2px inset #bba67c;background:#315d78}
body.sd26-retro .atlas-hint{background:#182c3ee8;color:#f8eaca;border:1px solid #b9a67c}
body.sd26-retro .atlas-foot{font-size:10px;margin:4px}
body.sd26-retro .port-panel8{background:#213b49;border:3px ridge #b8a580;padding:7px}
#sd80Command{display:flex;gap:7px;align-items:center;background:#0d2435;border:2px ridge #c0a875;padding:5px;margin-bottom:5px;color:#fae9bf}
#sd80Command[hidden]{display:none!important}
.sd80CommanderPortrait{width:62px;height:74px;flex:none;overflow:hidden}
.sd80CommanderPortrait svg{width:100%;height:100%}
.sd80CommandInfo{display:grid;gap:5px;min-width:0}
.sd80CommandInfo strong{font-size:17px;color:#f6daa3}
.sd80CommandInfo small{color:#c4d2d4}
body.sd26-retro .mission8{background:#182e3e;border:1px solid #847e65;padding:6px}
body.sd26-retro .nav-targets8{gap:3px}
body.sd26-retro .nav-targets8 button{font-size:12px;padding:4px;min-height:34px}
body.sd26-retro #cityDetail{background:#122b3d;padding:6px}
body.sd26-retro .person-list.sd80Gallery{display:grid;grid-template-columns:repeat(auto-fill,minmax(150px,1fr));max-height:none;overflow:visible;gap:4px}
body.sd26-retro .sd80Gallery .person-card{padding:5px;background:#234157;border:1px solid #9a9275;min-width:0}
body.sd26-retro .sd80Gallery .person-top{display:flex;flex-direction:column;text-align:center;gap:4px}
body.sd26-retro .sd80Gallery .person-top .monogram{width:92px;height:110px}
body.sd26-retro .sd80Gallery .ability-grid{display:grid;grid-template-columns:1fr 1fr;gap:2px}
body.sd26-retro .sd80Gallery .ability{font-size:10px;display:flex;justify-content:space-between;gap:1px}
body.sd26-retro .sd80Gallery .ability-track{display:none}
body.sd26-retro .sd80Gallery .person-foot{display:flex;flex-wrap:wrap;justify-content:center}
body.sd26-retro .sd80Gallery .person-card small{font-size:10px}
body.sd26-retro #battleView .board{background:#24465b;border:3px ridge #b5a17a}
body.sd26-retro #battleView .grid{background:#1b4059;gap:1px;padding:2px}
body.sd26-retro #battleView .grid .cell:not(.coord){background-color:#345f78;border-color:#78969b;box-shadow:none}
body.sd26-retro #battleView .grid .cell.ship{background-color:#355869;display:flex;flex-direction:column;align-items:center;justify-content:center;font-size:9px;line-height:1;gap:0}
body.sd26-retro #battleView .grid .cell.hit{background-color:#934a34}
body.sd26-retro #battleView .grid .cell.sunk{background-color:#53333b}
body.sd26-retro #battleView .grid .cell.scan{background-color:#496f60}
.sd80TacticalSprite{width:95%;height:55%;pointer-events:none;flex-shrink:0}
/* The deployment panel must be above the board's transformed cells. */
#battleView #battleControls01:has(.deploy01){position:relative;z-index:2;min-width:0}
#battleView #deployDone01{position:relative;min-height:44px}
html:has(body.sd17-mobile.battle-mode8),body.sd17-mobile.battle-mode8{max-width:100%;overflow-x:clip}
body.sd17-mobile #battleView #battleControls01 select{min-width:0;max-width:100%}
body.sd17-mobile #battleView .deploy01 .row{flex-wrap:wrap}


body.sd26-retro #home09 .home-brand09{position:relative;display:block!important;padding:0!important;border:4px ridge #c7ae7a;background:#20364a!important}
body.sd26-retro #home09 .home-brand09 .sd79Title{width:100%;max-width:none;margin:0;border:0;display:block}
body.home09 #nav8:not(.hidden){display:none!important}
body.sd26-retro #home09 .home-brand09 h1{position:absolute;z-index:2;top:calc(5% + 18px);left:5%;margin:0;font-family:serif;font-size:clamp(36px,7vw,84px);color:#ffe8af;text-shadow:3px 3px #162635,-1px -1px #564931;letter-spacing:.14em}
body.sd26-retro #home09 .home-kicker09{position:absolute;z-index:2;left:5%;right:5%;top:5%;color:#ffedc7;font-size:clamp(9px,2.55vw,12px);letter-spacing:.14em;line-height:1.2;white-space:nowrap}
body.sd26-retro #home09 .home-intro09{position:absolute;z-index:2;left:5%;bottom:4%;max-width:90%;font-size:12px;padding:4px 7px;background:#112638db;color:#f7e7be}
body.sd26-retro #home09 .home-menu09{gap:3px}
body.sd26-retro #home09 .home-tile09{border:2px ridge #bea77c;background:#284b45!important;min-height:75px;text-align:center}
body.sd26-retro #home09 .home-tile09.primary{background:#865f3c!important}
@media(min-width:1000px){
 body.sd26-retro #mapWork8{display:grid;grid-template-columns:minmax(0,1fr) minmax(290px,340px);gap:5px;align-items:start}
 body.sd26-retro #mapWork8>.atlas-panel,body.sd26-retro #mapWork8>.port-panel8{margin-top:3px}
 body.sd26-retro #atlas,body.sd26-retro .atlas-frame{height:clamp(410px,62vh,760px)}
 body.sd26-retro #mapWork8>.port-panel8{max-height:calc(72vh + 95px);overflow:auto}
 body.sd26-retro #stats{grid-template-columns:repeat(6,minmax(0,1fr))}
 body.sd26-retro #stats .stat{grid-column:auto!important}
 body.sd26-retro #home09{max-width:1000px;margin:auto}
 body.sd26-retro #home09 .home-menu09{grid-template-columns:repeat(4,minmax(0,1fr))}
}
@media(max-width:999px){
 body.sd26-retro #mapWork8:not(.hidden){grid-template-columns:minmax(0,1fr)}
 body.sd26-retro #atlas,body.sd26-retro .atlas-frame{height:clamp(320px,52vh,520px)}
 body.sd26-retro #home09 .home-intro09{font-size:10px}
 body.sd26-retro #home09 .home-brand09 h1{font-size:clamp(28px,8vw,54px)}
 body.sd26-retro .person-list.sd80Gallery{grid-template-columns:repeat(2,minmax(0,1fr))}
 body.sd26-retro .sd80Gallery .person-top .monogram{width:75px;height:90px}
}
@media(max-width:420px){body.sd26-retro main{padding:4px}body.sd26-retro #nav8 button{min-width:0;font-size:11px;padding:4px}body.sd26-retro #stats .stat{font-size:11px}body.sd26-retro #home09 .home-intro09{display:none}body.sd26-retro .sd80Gallery .ability-grid{grid-template-columns:1fr 1fr}}

/* Map-first command hierarchy. No extra sticky overlay over the map. */
#sd37Council{margin:3px 0 5px!important;padding:7px!important;border:2px ridge #b8a580!important;min-width:0}
#sd81CouncilHeader{display:flex;align-items:center;justify-content:space-between;gap:8px;min-width:0}
#sd81CouncilHeader h3{font-size:16px!important;line-height:1.35}
#sd81CouncilHeader #sd80Command{margin:0;padding:3px 5px;border:0;flex:0 1 auto;max-width:58%;background:transparent}
#sd81CouncilHeader .sd80CommanderPortrait{width:32px;height:39px}
#sd81CouncilHeader .sd80CommandInfo{gap:1px}
#sd81CouncilHeader .sd80CommandInfo strong{font-size:12px;overflow-wrap:anywhere}
#sd81CouncilHeader .sd80CommandInfo small,#sd81CouncilHeader .sd80CommandInfo b{font-size:11px;line-height:1.25}
#sd37Note{font-size:11px!important;line-height:1.4;margin:4px 0!important}
#sd37Choices{display:grid!important;grid-template-columns:repeat(5,minmax(0,1fr));gap:4px!important;min-width:0}
#sd37Choices button[data-sd37]{min-height:55px!important;padding:5px 6px!important;line-height:1.3;min-width:0;overflow-wrap:anywhere;display:flex;flex-wrap:wrap;align-content:center;gap:3px;scroll-snap-align:start}
#sd37Choices button[data-sd37] b{font-size:13px;color:inherit;flex:1}
#sd37Choices button[data-sd37] small{font-size:11px;line-height:1.35;width:100%;color:inherit;opacity:.9}
#sd37Choices button[data-sd37][aria-pressed="true"]{border-color:#ffe2a0!important;background:#7d603d!important;outline:2px solid #ead5a1;outline-offset:-2px}
#sd37Choices button[data-sd37="recover"]{border-left:3px solid #f1ac83}
#sd37Choices button[data-sd37="supply"]{border-left:3px solid #a8d0a7}
#sd81Selected{display:flex;align-items:center;gap:4px;padding:5px;background:#112d3e;border:1px solid #8f8e73;margin:5px 0;min-width:0}
.sd81Selection{flex:1;min-width:0;display:grid;gap:2px}
#sd81Target{font-size:14px;color:#f7dfaa;overflow-wrap:anywhere}
#sd81Reason{font-size:12px;color:#d4dfd8;line-height:1.35;overflow-wrap:anywhere}
#sd81Selected button{min-height:44px!important;padding:6px 9px!important;font-size:12px;flex:none}
#sd81Execute{min-width:100px}
#sd81Shortcuts{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:4px}
#sd81Shortcuts button{min-height:44px!important;padding:4px 5px!important;line-height:1.25;text-align:left;min-width:0}
#sd81Shortcuts button b{display:block;font-size:12px}
#sd81Shortcuts button small{display:block;font-size:11px;color:inherit;opacity:.9}
#sd81ScrollHint{color:var(--muted);font-size:11px;margin:3px 0}
#sd37Council :is(button,summary):focus-visible,.atlas-port:focus-visible,#battleView button.cell:focus-visible{outline:2px solid #fff1b5;outline-offset:2px}
#sd37Choices button[data-sd37]:focus-visible{outline-offset:-3px}
.atlas-port:focus-visible{outline:none}.atlas-port:focus-visible .sd80PortSprite{filter:drop-shadow(0 0 3px #fff1b5)}
#sd81NoCandidates{font-size:12px;margin:5px 0}
#sd81Selected[hidden],#sd81Shortcuts[hidden],#sd81ScrollHint[hidden],#sd81NoCandidates[hidden]{display:none!important}
.atlas-frame{scroll-margin-top:90px}
@media(max-width:999px){
 #sd37Choices{grid-template-columns:none;grid-auto-flow:column;grid-auto-columns:minmax(145px,46%);overflow-x:auto;overscroll-behavior-inline:contain;scroll-snap-type:x proximity;padding:2px 2px 5px;scrollbar-width:thin}
 #sd81ScrollHint{display:block;font-size:10px;margin:2px 0}
 #sd81Shortcuts button{text-align:center}
 #sd81Shortcuts button small{display:none}
 #sd81Selected button{min-width:0;padding:5px!important}
 #sd81CouncilHeader h3{font-size:14px!important}
}
@media(max-width:400px){
 #sd81Target{font-size:12px}
 #sd81Reason{font-size:11px}
 #sd81Selected{flex-wrap:wrap}
 .sd81Selection{flex:1 1 100%}
 #sd81Selected button{flex:1}
}
@media(max-height:500px) and (orientation:landscape){
 body.sd26-retro.home09 #home09{min-height:0;gap:8px;padding:8px 12px}
 body.sd26-retro #home09 .home-brand09 .sd79Title{max-height:44svh}
 body.sd26-retro #home09 .home-intro09{display:none}
 body.sd26-retro #home09 .home-tile09{min-height:52px;padding:5px 8px;gap:2px}
 #sd81CouncilHeader #sd80Command{display:none}
 #sd37Note{margin:2px 0!important}
 #sd37Choices{grid-auto-columns:minmax(132px,23%);grid-template-columns:none;grid-auto-flow:column;overflow-x:auto}
 #sd81Shortcuts{display:none}
 #sd81Selected{margin:3px 0}
}
`;document.head.append(css);
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9074 · 클래식 화면'};updateHome09();
})();
