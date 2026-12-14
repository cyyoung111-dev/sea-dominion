/* v0.9014: map-first mobile layout and screen-scaled map labels. */
(()=>{
const mobile=matchMedia('(max-width:760px)'), svg=$('atlas'), frame=document.querySelector('.atlas-frame'), panel=frame.closest('.atlas-panel');
const css=document.createElement('style');css.textContent=`
#sd14MapTools{display:flex;gap:5px;flex-wrap:wrap;margin:5px 0}
#sd14MapTools button{flex:1;min-height:44px;font-size:12px;padding:5px 7px}
#sd14Details>summary,#sd14Extras>summary{cursor:pointer;color:var(--gold);font-size:13px;padding:8px}
#sd14Details,#sd14Extras{border:1px solid var(--line);border-radius:7px;margin:5px 0}
#sd14Details[open]>summary,#sd14Extras[open]>summary{border-bottom:1px solid var(--line)}
.sd14-map-note{font-size:11px;color:#aec3ce;margin:4px 0}
@media(min-width:761px){#sd14Full{display:none}#sd14Details,#sd14Extras{display:contents}#sd14Details>summary,#sd14Extras>summary{display:none}}
@media(max-width:760px){
body:not(.home09) main{padding-left:5px!important;padding-right:5px!important}
#mapWork8 .atlas-panel{padding:5px!important;min-width:0}
#mapWork8 .atlas-head{margin:0!important;gap:4px!important}
#mapWork8 .atlas-head .eyebrow{display:none}
#mapWork8 .atlas-head h2{font-size:16px!important;margin:3px 0!important}
#mapWork8 .atlas-tools{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));width:100%;gap:3px!important}
#mapWork8 .atlas-tools button{min-width:0;min-height:37px;padding:3px!important;font-size:12px!important}
#sd14Settings{display:flex;gap:4px;flex-wrap:wrap}#sd14Settings button{min-height:40px;font-size:12px}
#mapWork8 #sd10MapTools{margin:3px 0!important}
#mapWork8 #sd10MapTools>summary{min-height:32px!important;padding:2px}
#mapWork8 .atlas-frame{height:clamp(330px,52dvh,520px)!important;max-height:none!important}
#mapWork8 #atlas{height:100%!important;max-height:none!important;touch-action:none}
#mapWork8 .atlas-hint{display:none}
#mapWork8 #sd13PortDock,#mapWork8 #sd13Hdr,#mapWork8 #sd13MapLegend,#mapWork8 #sd12PinchNote{display:none!important}
#mapWork8 .atlas-foot{font-size:11px!important;gap:2px;margin:3px 0}
#mapWork8 #sd10Overview{display:block!important}
#mapWork8 #sd10Overview>summary{font-size:13px}
#mapWork8 #sd10Command{padding:6px!important;margin:4px 0!important}
#mapWork8 #sd10Command .row{display:flex;gap:4px}
#mapWork8 #sd10Command select{font-size:14px!important;min-width:0;min-height:42px}
#mapWork8 #sd10Command .row:has(#sd10Fleet) select{flex:2;min-width:0;width:0}
#mapWork8 #sd10Command button{font-size:13px!important;min-height:44px}
#mapWork8 #sd10Target{font-size:14px!important}
#mapWork8 #sd10Status{font-size:12px!important;line-height:1.4}
#mapWork8 #sd14Details .port-panel8{position:static;margin:0;min-width:0}
#mapWork8 #sd14Details .port-panel8>.mission8,#mapWork8 #sd14Details .port-panel8>#launch,#mapWork8 #sd14Details .port-panel8>.status8{display:none}
#mapWork8 #sd14Details .port-panel8>.eyebrow,#mapWork8 #sd14Details .port-panel8>h2{display:none}
#mapWork8 #sd14Extras #sd10Brief,#mapWork8 #sd14Extras #sd11Turn,#mapWork8 #sd14Extras #sd12Fleet,#mapWork8 #sd14Extras #sd12Policy{box-shadow:none}
body.sd14-map-expanded{overflow:hidden}
body.sd14-map-expanded #mapWork8 .atlas-panel{position:fixed!important;inset:0!important;z-index:90;display:flex;flex-direction:column;border:0;border-radius:0;overflow:auto;background:#0c1d2a;padding:7px 6px calc(6px + env(safe-area-inset-bottom))!important}
body.sd14-map-expanded #mapWork8 .atlas-frame{flex:1 1 0;height:auto!important;min-height:180px;max-height:none!important}
body.sd14-map-expanded #mapWork8 .atlas-panel>#sd10MapTools,body.sd14-map-expanded #mapWork8 .atlas-panel>#sd14Extras,body.sd14-map-expanded #mapWork8 .atlas-panel>#sd10Overview,body.sd14-map-expanded #mapWork8 .atlas-panel>#flagBook,body.sd14-map-expanded #mapWork8 .atlas-panel>.atlas-foot,body.sd14-map-expanded #mapWork8 .atlas-panel>.sd14-map-note{display:none!important}
body.sd14-map-expanded #mapWork8 .atlas-panel>#sd10Command{flex:0 0 auto}
}
`;document.head.append(css);
const tools=document.createElement('div');tools.id='sd14MapTools';tools.innerHTML='<button id="sd14Local" class="primary">작전 해역</button><button id="sd14Center">선택 항구</button><button id="sd14Full">지도 전체화면</button>';frame.before(tools);const settings=document.createElement('div');settings.id='sd14Settings';$('sd10MapTools').append(settings);for(const id of ['flagToggle','routeToggle','mapReset'])settings.append($(id));
const note=document.createElement('div');note.className='sd14-map-note';note.textContent='드래그 이동 · 두 손가락 확대/축소 · 항구 선택';$('sd10Command').after(note);
const details=document.createElement('details');details.id='sd14Details';details.innerHTML='<summary>항구 상세 관리 · 전체 항구 목록 · 기록</summary>';const pp=document.querySelector('.port-panel8');pp.before(details);details.append(pp);details.open=!mobile.matches;
const extras=document.createElement('details');extras.id='sd14Extras';extras.innerHTML='<summary>작전 예약 · 운영 위임 · 함대 추천</summary>';const brief=$('sd10Brief');brief.before(extras);for(const id of ['sd10Brief','sd11Turn','sd12Fleet','sd12Policy'])extras.append($(id));extras.open=!mobile.matches;
const oldDetail=$('sd10Detail').onclick;$('sd10Detail').onclick=()=>{closeFull();details.open=true;oldDetail?.call($('sd10Detail'))};
const oldRecommend=$('sd13Recommend');if(oldRecommend)oldRecommend.onclick=()=>{extras.open=true;$('sd12Fleet').open=true;$('sd12Mission').scrollIntoView({block:'nearest'})};
function aspect(){const w=frame.clientWidth,h=frame.clientHeight;return w>0&&h>0?w/h:.85}
function fit(v){const [x,y,w,h]=v,a=aspect(),nw=Math.max(w,h*a),nh=nw/a;return [x+(w-nw)/2,y+(h-nh)/2,nw,nh]}
function localView(){if(!state||home09||battle)return;const f=active(),i=f?.city??selectedCity,[x,y]=px(i);const points=[[x,y]];if(f){const near=neighbors(i).map(j=>{const [a,b]=px(j);let X=a;while(X-x>180)X-=360;while(x-X>180)X+=360;return [X,b,Math.hypot(X-x,b-y)]}).sort((a,b)=>a[2]-b[2]).filter(p=>p[2]<=55).slice(0,4);points.push(...near)}
const xs=points.map(p=>p[0]),ys=points.map(p=>p[1]),minX=Math.min(...xs),maxX=Math.max(...xs),minY=Math.min(...ys),maxY=Math.max(...ys),w=Math.max(22,(maxX-minX)*1.35+8),h=Math.max(18,(maxY-minY)*1.35+8);atlasMode='focus';mapView(mobile.matches?fit([(minX+maxX-w)/2,(minY+maxY-h)/2,w,h]):[(minX+maxX-w)/2,(minY+maxY-h)/2,w,h]);}
function centerPort(){if(!state||home09||battle)return;const [x,y]=px(selectedCity);atlasMode='focus';mapView(mobile.matches?fit([x-11,y-9,22,18]):[x-15,y-10,30,20])}
$('sd14Local').onclick=localView;$('sd14Center').onclick=centerPort;
let scrollY14=0;
function closeFull(){if(!document.body.classList.contains('sd14-map-expanded'))return;document.body.classList.remove('sd14-map-expanded');$('sd14Full').textContent='지도 전체화면';if(state&&!home09&&!battle){requestAnimationFrame(()=>{drawAtlas();window.scrollTo(0,scrollY14)})}}
$('sd14Full').onclick=()=>{if(!mobile.matches){frame.scrollIntoView({block:'center'});return}if(document.body.classList.contains('sd14-map-expanded'))return closeFull();scrollY14=window.scrollY;document.body.classList.add('sd14-map-expanded');$('sd14Full').textContent='전체화면 닫기';requestAnimationFrame(()=>drawAtlas())};
document.addEventListener('keydown',e=>{if(e.key==='Escape'&&document.body.classList.contains('sd14-map-expanded'))closeFull()});
const ns='http://www.w3.org/2000/svg';const node=(tag,attr)=>{let e=document.createElementNS(ns,tag);for(const [k,v] of Object.entries(attr))e.setAttribute(k,v);return e};
function enhance(){if(!state||home09||battle||!mobile.matches||frame.clientWidth<1||frame.clientHeight<1)return;const [x,y,w,h]=atlasView;const u=Math.max(w/Math.max(1,frame.clientWidth),h/Math.max(1,frame.clientHeight));if(!Number.isFinite(u)||u<=0)return;
const overlay=svg.querySelector('#sd13Enhance');if(overlay){overlay.querySelectorAll('rect,ellipse').forEach(e=>e.setAttribute('opacity','.2'));overlay.querySelector('.sd13-zone')?.remove();overlay.querySelectorAll('.sd13-lane').forEach(e=>{e.style.strokeWidth=.7*u;e.style.strokeDasharray=3*u+' '+3*u;e.style.strokeOpacity=atlasMode==='world'?'.25':'.10'});overlay.querySelectorAll('circle').forEach(e=>e.remove())}
svg.querySelector('#sd14Labels')?.remove();const groups=[...svg.querySelectorAll('[data-port]')];const f=active(),adj=f?neighbors(f.city):[],p=groups.map(g=>({g,i:+g.dataset.port,xy:px(+g.dataset.port)}));const labels=node('g',{id:'sd14Labels','pointer-events':'none','clip-path':'url(#viewClip)'});let boxes=[];
for(const q of p){q.g.querySelectorAll('text').forEach(e=>e.remove());const cs=q.g.querySelectorAll('circle');if(!cs.length)continue;let d=Math.min(...p.filter(z=>z.i!==q.i).map(z=>Math.hypot(z.xy[0]-q.xy[0],z.xy[1]-q.xy[1])));const radius=Math.min(14*u,Math.max(7*u,d*.42));cs[0].setAttribute('r',radius);const last=cs[cs.length-1],r=(q.i===selectedCity?5.5:q.i===f?.city?4.7:CITIES[q.i][1]===3?4.1:3.4)*u;last.setAttribute('r',r);last.setAttribute('stroke-width',1.1*u);if(cs.length>2){cs[1].setAttribute('r',r+3*u);cs[1].setAttribute('stroke-width',1.2*u);if(q.i===selectedCity)cs[1].setAttribute('stroke','#ffda87')}if(q.i!==selectedCity&&q.i!==f?.city)q.g.querySelector('image')?.remove()}
const ordered=p.sort((a,b)=>((b.i===selectedCity?100:b.i===f?.city?90:adj.includes(b.i)?60:0)+CITIES[b.i][1])-((a.i===selectedCity?100:a.i===f?.city?90:adj.includes(a.i)?60:0)+CITIES[a.i][1]));
for(const q of ordered){let selected=q.i===selectedCity,home=q.i===f?.city,near=adj.includes(q.i);if(!selected&&!home&&!near&&atlasMode==='world')continue;if(!selected&&!home&&!near&&boxes.length>=9)continue;const [cx,cy]=q.xy,sz=(selected?13:home?12:11)*u,txt=name(q.i),tw=[...txt].reduce((n,c)=>n+(/[\u0000-\u007f]/.test(c)?.58:1),0)*sz;let lx=cx+8*u,ly=cy+14*u;if(lx+tw>x+w-3*u)lx=cx-tw-8*u;lx=Math.max(x+3*u,Math.min(x+w-tw-3*u,lx));ly=Math.min(y+h-4*u,Math.max(y+sz+3*u,ly));const box=[lx-2*u,ly-sz-2*u,lx+tw+2*u,ly+4*u];if(!selected&&!home&&boxes.some(b=>box[0]<b[2]&&box[2]>b[0]&&box[1]<b[3]&&box[3]>b[1]))continue;boxes.push(box);labels.append(node('rect',{x:box[0],y:box[1],width:box[2]-box[0],height:box[3]-box[1],rx:3*u,fill:selected?'#314656':'#0a2535',opacity:'.94'}));const t=node('text',{x:lx,y:ly,'font-size':sz,'font-weight':selected?'700':'600',fill:selected?'#ffe2a0':'#e3eef2'});t.textContent=txt;labels.append(t)}
svg.append(labels);
}
const prevAtlas=drawAtlas;drawAtlas=function(){if(mobile.matches&&state&&!home09&&!battle&&atlasMode!=='world'&&frame.clientWidth>0&&frame.clientHeight>0){const a=aspect(),v=atlasView;if(Math.abs(v[2]/v[3]-a)>.03)atlasView=fit(v)}prevAtlas();enhance()};
const prevRender=render;render=function(){prevRender();if(home09||battle||section8!=='map')closeFull();else enhance()};
const prevStart=startNew09;startNew09=function(){const wasHome=home09;prevStart();if(wasHome&&!home09&&!battle&&mobile.matches)localView()};$('reset').onclick=startNew09;
const prevRestore=restore09;restore09=function(d){prevRestore(d);if(mobile.matches&&!battle)localView()};
const prevRemote=applyRemote08;applyRemote08=function(row){prevRemote(row);if(mobile.matches&&!home09&&!battle)localView()};const prevHome=returnHome09;returnHome09=async function(){closeFull();return prevHome()};$('newGame8').onclick=returnHome09;
const prevSection=sectionSwitch8;sectionSwitch8=function(...args){if(args[0]!=='map')closeFull();prevSection(...args)};
mobile.addEventListener('change',()=>{details.open=!mobile.matches;extras.open=!mobile.matches;closeFull();if(mobile.matches&&!home09&&!battle&&section8==='map')localView();else if(state&&!home09&&!battle)drawAtlas()});
let resizeTimer;window.addEventListener('resize',()=>{clearTimeout(resizeTimer);resizeTimer=setTimeout(()=>{if(mobile.matches&&!home09&&!battle&&section8==='map')drawAtlas()},100)});
})();
