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
 // Textured illustrative relief, clipped to actual Natural Earth coastlines. Not elevation data.
 const ridges=[[105,39,9,35],[109,99,7,41],[192,47,14,6],[218,70,9,12],[258,60,27,11],[271,49,17,8],[321,65,5,15],[330,121,8,14],[199,109,10,17]];
 const bumps=Array.from({length:64},()=>[rand()*360,rand()*180,2+rand()*10,2+rand()*9,rand()*.3]);
 const noise=(x,y)=>Math.sin(x*.37+y*.17)*.25+Math.sin(x*.89-y*.53)*.14+Math.sin(x*1.8+y*.65)*.08;
 const elevation=(x,y)=>{
   let e=.18+noise(x,y);for(const [a,b,rx,ry] of ridges){const d=((x-a)/rx)**2+((y-b)/ry)**2;if(d<9)e+=Math.exp(-d*1.1)*(.8+.2*Math.sin(y*1.4+x*.45))}
   for(const [a,b,rx,ry,v] of bumps){const d=((x-a)/rx)**2+((y-b)/ry)**2;if(d<6)e+=Math.exp(-d)*v}return e
 };
 for(let y=0;y<c.height;y++)for(let x=0;x<c.width;x++){
   const a=x/2,b=y/2,h=elevation(a,b),shade=(h-elevation(a-1,b-1))*48,grain=(rand()-.5)*16,desert=Math.max(0,1-Math.abs(b-65)/22)*Math.max(0,1-Math.abs(a-200)/65);
   const high=Math.max(0,h-.45),snow=Math.max(0,h-.98)*38,off=(y*c.width+x)*4;
   im.data[off]=Math.max(0,Math.min(255,102+desert*47+high*80+shade+grain+snow));
   im.data[off+1]=Math.max(0,Math.min(255,113+desert*19+high*36+shade+grain+snow));
   im.data[off+2]=Math.max(0,Math.min(255,70+desert*10+high*49+shade+grain+snow));im.data[off+3]=255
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
 // Original map geometry, routes, labels and interaction remain intact.
 for(const land of a.querySelectorAll('path[fill="url(#sd79Land)"],path[fill="#777961"],path[fill="#40544e"]')){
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
portPanel?.prepend(head);
function command(){
 if(!enabled()||!state||home09||building9||battle||section8!=='map'){head.hidden=true;return}head.hidden=false;
 const f=active(),p=f?.commander!=null?PEOPLE[f.commander]:null,port=CITIES[selectedCity],owner=state.cities[selectedCity]?.owner;
 const key=[state.side,state.year,state.turn,f?.id,f?.commander,selectedCity,owner].join(':');if(head.dataset.key===key)return;head.dataset.key=key;
 head.replaceChildren();
 if(p){const portrait=document.createElement('div');portrait.className='sd80CommanderPortrait';portrait.innerHTML=portrait8(p);head.append(portrait)}
 const info=document.createElement('div');info.className='sd80CommandInfo';const n=document.createElement('strong');n.textContent=p?p.name:SIDES[state.side];const date=document.createElement('small');date.textContent=state.year+'년 '+(1+(state.turn-1)%12)+'월 · '+state.turn+'턴';const loc=document.createElement('b');loc.textContent=(port?.[0]||'')+' · '+(SIDES[owner]||'미확보');info.append(n,date,loc);head.append(info)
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
const oldRender=render;render=function(...a){const r=oldRender(...a);command();return r};
const oldSwitch=sectionSwitch8;sectionSwitch8=function(...a){const r=oldSwitch(...a);command();decorateRoster();return r};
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
body.sd26-retro #home09 .home-brand09{position:relative;display:block!important;padding:0!important;border:4px ridge #c7ae7a;background:#20364a!important}
body.sd26-retro #home09 .home-brand09 .sd79Title{width:100%;max-width:none;margin:0;border:0;display:block}
body.sd26-retro #home09 .home-brand09 h1{position:absolute;z-index:2;top:12%;left:5%;font-family:serif;font-size:clamp(36px,7vw,84px);color:#ffe8af;text-shadow:3px 3px #162635,-1px -1px #564931;letter-spacing:.14em}
body.sd26-retro #home09 .home-kicker09{position:absolute;z-index:2;left:5%;top:5%;color:#ffedc7;font-size:12px}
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
`;document.head.append(css);
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9072 · 클래식 화면'};updateHome09();
})();
