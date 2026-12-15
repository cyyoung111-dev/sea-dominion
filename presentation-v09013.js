/* v0.9013: mobile typography, map realism, integrated port actions. No save-schema changes. */
(()=>{
  const ns='http://www.w3.org/2000/svg';
  const S=(tag,attrs={})=>{const el=document.createElementNS(ns,tag);for(const [k,v] of Object.entries(attrs))el.setAttribute(k,v);return el};
  const root=document.documentElement;
  const style=document.createElement('style');
  style.textContent=`
  :root{
    --ui-font: Inter, Pretendard, "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", system-ui, sans-serif;
    --size-xs: clamp(11px,2.8vw,12px);
    --size-sm: clamp(12px,3vw,13px);
    --size-md: clamp(13px,3.35vw,14px);
    --size-lg: clamp(15px,3.9vw,18px);
    --size-xl: clamp(18px,5vw,22px);
    --panel-hi:#18384c;
    --sea1:#072033;
    --sea2:#113752;
    --sea3:#214f66;
  }
  body{font-family:var(--ui-font)!important;letter-spacing:-.01em;text-rendering:optimizeLegibility}
  button,select,input,textarea{font-family:var(--ui-font)!important}
  .muted,small,.card small,.guide02,.battle-guide8{font-size:var(--size-xs)!important;line-height:1.45}
  body:not(.home09) header h1{font-size:var(--size-xl)!important;letter-spacing:-.03em}
  body:not(.home09) header .muted{font-size:var(--size-sm)!important}
  #stats .stat{font-size:var(--size-sm)!important;line-height:1.35}
  #sd10Command,#sd11Turn,#sd12Fleet,#sd12Policy,#sd10Brief{box-shadow:0 10px 28px rgba(0,0,0,.18), inset 0 1px 0 rgba(255,255,255,.04)}
  #sd13PortDock{display:none}
  #sd13MapLegend{margin:4px 0 0;padding:6px 9px;border:1px solid var(--line);border-radius:7px;background:linear-gradient(180deg,#112d3c,#102736);font-size:var(--size-xs);color:#c4d6df}
  #sd13MapLegend b{color:var(--gold)}
  #sd13MapLegend .chips{display:flex;flex-wrap:wrap;gap:5px;margin-top:5px}
  #sd13MapLegend .chip{display:inline-flex;align-items:center;gap:5px;padding:2px 6px;border-radius:999px;background:#163748;border:1px solid rgba(255,255,255,.08)}
  #sd13MapLegend .dot{width:8px;height:8px;border-radius:50%}
  .sd13-zone text{paint-order:stroke;stroke:#081a29;stroke-width:.7;letter-spacing:.08em;font-weight:700}
  .sd13-lane{stroke:#8fd0ef;stroke-opacity:.18;stroke-width:.7;fill:none;stroke-dasharray:3.5 3.5}
  .sd13-selected{filter:drop-shadow(0 0 6px rgba(255,214,120,.55))}
  @media (max-width:760px){
    main{padding:10px 9px calc(86px + env(safe-area-inset-bottom))!important}
    body:not(.home09) header{padding:8px 0 4px!important}
    body:not(.home09) header h1{font-size:18px!important}
    #stats .stat{padding:5px 6px!important;font-size:12px!important}
    #sd10Brief,#sd11Turn,#sd12Fleet,#sd12Policy,#sd10Command{margin:5px 0!important;padding:8px!important}
    #sd10Command .row button,#sd11Turn .row button,#sd12Fleet .row button{font-size:var(--size-sm)!important}
    #sd10Overview{display:none!important}
    #sd10Support[open]>summary,#sd10MapTools[open]>summary{margin-bottom:5px}
    #sd12PinchNote{font-size:11px!important;margin-top:4px}
    #sd13PortDock{display:block;position:sticky;bottom:calc(70px + env(safe-area-inset-bottom));z-index:33;margin-top:6px;padding:8px;border:1px solid #557082;border-radius:10px;background:linear-gradient(180deg,#143449 0%,#10293a 100%);box-shadow:0 10px 30px rgba(0,0,0,.3)}
    #sd13PortDock h3{margin:0 0 3px;font-size:14px;line-height:1.25;color:var(--gold)}
    #sd13PortMeta{font-size:11px;color:#c6d8df;line-height:1.4;margin-bottom:6px}
    #sd13PortDock .row{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:5px}
    #sd13PortDock button{min-height:42px;font-size:12px;padding:5px 6px;white-space:normal}
    #sd13MapLegend{font-size:11px;padding:6px 8px}
    #nav8>button,#nav8>details>summary{font-size:10.5px!important}
    #home09 .home-tiles09 button,.home-tile09{font-size:14px!important;min-height:48px!important}
    #tutorial9,#sd12Academy{font-size:var(--size-md)!important}
  }
  `;
  document.head.append(style);

  function ownerName(side){ return SIDES[side]||side||'' }
  function portRole(i){ try{return CITIES[i]?.[3]||''}catch{return ''} }
  function portSize(i){ try{return CITIES[i]?.[1]||1}catch{return 1} }
  function makeLegend(){
    if(document.getElementById('sd13MapLegend')) return;
    const wrap=document.createElement('div'); wrap.id='sd13MapLegend';
    wrap.innerHTML=`<div><b>현실감 보강 지도</b> · 항로(점선), 해상권역명, 선택 항구 강조, 두 손가락 확대/축소</div>
      <div class="chips">
        <span class="chip"><span class="dot" style="background:#5ac1ff"></span>주요 항로</span>
        <span class="chip"><span class="dot" style="background:#f6d27d"></span>선택 항구</span>
        <span class="chip"><span class="dot" style="background:#67d59e"></span>우호 항구</span>
        <span class="chip"><span class="dot" style="background:#ee8c87"></span>적대 항구</span>
      </div>`;
    document.querySelector('.atlas-frame')?.after(wrap);
  }
  function makePortDock(){
    if(document.getElementById('sd13PortDock')) return;
    const dock=document.createElement('section'); dock.id='sd13PortDock';
    dock.innerHTML=`<h3 id="sd13PortTitle">항구 선택</h3><div id="sd13PortMeta">항구를 눌러 빠른 작전을 시작하세요.</div>
      <div class="row">
        <button id="sd13Recon">정찰</button>
        <button id="sd13Attack" class="primary">이동 / 출정</button>
        <button id="sd13Manage">항구 관리</button>
        <button id="sd13Recommend">함대 추천</button>
      </div>`;
    const anchor=document.getElementById('sd10Command')||document.querySelector('.atlas-frame');
    anchor?.after(dock);
    document.getElementById('sd13Recon').onclick=()=>document.getElementById('sd10Recon')?.click();
    document.getElementById('sd13Attack').onclick=()=>(document.getElementById('sd10Launch')||document.getElementById('launch'))?.click();
    document.getElementById('sd13Manage').onclick=()=>document.getElementById('sd10Detail')?.click();
    document.getElementById('sd13Recommend').onclick=()=>document.getElementById('sd12Fill')?.click();
  }
  function updatePortDock(){
    const dock=document.getElementById('sd13PortDock'); if(!dock||!state||battle||home09) return;
    const i=selectedCity??0, c=state.cities?.[i]; if(!c) return;
    const own=c.owner===state.side, rel=own?'아군':(window.relation?relation(state.side,c.owner):'중립');
    const title=document.getElementById('sd13PortTitle');
    const meta=document.getElementById('sd13PortMeta');
    title.textContent=`${name(i)} · ${ownerName(c.owner)}`;
    const role=portRole(i), size=portSize(i), intel=window.validReport03&&window.intel03?(()=>{try{const r=intel03().ports[i], k=c.owner; return validReport03(r,k)&&state.turn-r.turn<=r.life?`정찰 보고 ${r.lo===r.hi?r.hi+'척':r.lo+'~'+r.hi+'척'}`:'정찰 미확인'}catch{return '정찰 미확인'}})():'정찰 미확인';
    meta.textContent=`${rel} · 항구 규모 ${size} · ${role||'일반 항구'} · ${intel}`;
    const recon=document.getElementById('sd13Recon'), atk=document.getElementById('sd13Attack'), manage=document.getElementById('sd13Manage'), rec=document.getElementById('sd13Recommend');
    const btnRecon=document.getElementById('sd10Recon'); const btnAtk=document.getElementById('sd10Launch')||document.getElementById('launch');
    recon.disabled=!!btnRecon?.disabled; atk.disabled=!!btnAtk?.disabled; manage.disabled=false; rec.disabled=!!document.getElementById('sd12Fill')?.disabled;
    atk.textContent=own?'이동 / 재배치':'공격 / 출정';
  }
  function lonLatToXY(lon,lat){ return [lon+180,90-lat] }
  function enhanceAtlas(){
    const svg=document.getElementById('atlas'); if(!svg||!state) return;
    svg.querySelector('#sd13Enhance')?.remove();
    const g=S('g',{id:'sd13Enhance','pointer-events':'none','clip-path':'url(#viewClip)'});
    const defs=S('defs');
    const rg=S('radialGradient',{id:'sd13Glow',cx:'50%',cy:'35%',r:'75%'});
    rg.append(S('stop',{offset:'0%','stop-color':'#2a6080','stop-opacity':'0.28'}),S('stop',{offset:'100%','stop-color':'#0a2030','stop-opacity':'0'}));
    const lg=S('linearGradient',{id:'sd13Sea',x1:'0',x2:'0',y1:'0',y2:'1'});
    lg.append(S('stop',{offset:'0%','stop-color':'#173e54','stop-opacity':'0.35'}),S('stop',{offset:'100%','stop-color':'#051724','stop-opacity':'0.0'}));
    defs.append(rg,lg); g.append(defs);
    const [vx,vy,vw,vh]=atlasView;
    g.append(S('rect',{x:vx,y:vy,width:vw,height:vh,fill:'url(#sd13Sea)'}));
    const glow=S('ellipse',{cx:vx+vw*.5,cy:vy+vh*.36,rx:vw*.42,ry:vh*.3,fill:'url(#sd13Glow)'}); g.append(glow);
    const lanes=S('g');
    const mkPath=(pts)=>pts.map((p,i)=>`${i?'L':'M'}${p[0]} ${p[1]}`).join(' ');
    const route=(coords)=>{
      const points=[];
      for(const [lon,lat] of coords){
        let [x,y]=lonLatToXY(lon,lat);
        if(points.length){const last=points[points.length-1][0];while(x-last>180)x-=360;while(last-x>180)x+=360;}
        points.push([x,y]);
      }
      for(const shift of [-360,0,360,720]) lanes.append(S('path',{d:mkPath(points.map(([x,y])=>[x+shift,y])),class:'sd13-lane'}));
    };
    route([[-74,40],[-50,43],[-20,45],[2,51]]); // NY-London
    route([[-5,36],[10,37],[29,32],[45,20],[72,19],[103,1],[121,14],[140,35]]); // Med-Indian-Pacific
    route([[-122,37],[-158,21],[139,35]]); // SF-Hawaii-Japan
    route([[151,-33],[115,-32],[80,-20],[55,-20],[18,-34]]); // Australia-Cape
    route([[103,1],[121,14],[144,13],[151,-33]]); // SE Asia - Australia
    g.append(lanes);
    const zone=S('g',{class:'sd13-zone'});
    const labels=[['북대서양',-35,30],['지중해',18,35],['인도양',78,-15],['서태평양',145,22],['동태평양',-140,18],['남대서양',-20,-28]];
    labels.forEach(([name,lon,lat])=>{let [x,y]=lonLatToXY(lon,lat);const mid=vx+vw/2;while(x-mid>180)x-=360;while(mid-x>180)x+=360;const t=S('text',{x,y,fill:'#b9d8ea','font-size':'4.2'});t.textContent=name;zone.append(t)});
    g.append(zone);
    // selected port ring
    const {i:focusPort}=targetStatus8();
    if(Number.isInteger(focusPort) && GEO[focusPort]){
      const [x,y]=px(focusPort);
      // Keep the selection halo legible without obscuring the coast at high zoom.
      const {width,height}=svg.getBoundingClientRect(),scale=Math.min(width/vw,height/vh)||1;
      const ring=S('circle',{cx:x,cy:y,r:12/scale,fill:'none',stroke:'#f5d27d','stroke-width':'2','vector-effect':'non-scaling-stroke',class:'sd13-selected'});
      const ring2=S('circle',{cx:x,cy:y,r:17/scale,fill:'none',stroke:'#f5d27d','stroke-width':'1','vector-effect':'non-scaling-stroke','stroke-opacity':'0.6'});
      g.append(ring,ring2);
    }
    svg.append(g);
    svg.querySelectorAll('path[fill="#40544e"]').forEach(p=>{p.setAttribute('fill','#54655d');p.setAttribute('stroke','#879b8c');p.setAttribute('stroke-width','.22')});
  }

  // compact command header
  function refineCommand(){
    const cmd=document.getElementById('sd10Command');
    if(!cmd||document.getElementById('sd13Hdr')) return;
    const hdr=document.createElement('div'); hdr.id='sd13Hdr';
    hdr.style.cssText='font-size:var(--size-sm);color:#c8dae2;margin:0 0 6px';
    hdr.innerHTML='<b style="color:var(--gold)">항구 작전 패널</b> · 선택 항구에서 정찰·공격·관리·추천 배속을 바로 실행';
    cmd.prepend(hdr);
  }

  const oldDrawAtlas=window.drawAtlas;
  if(typeof oldDrawAtlas==='function'){
    window.drawAtlas=function(){ oldDrawAtlas(); makeLegend(); enhanceAtlas(); };
  }
  const oldRender=window.render;
  if(typeof oldRender==='function'){
    window.render=function(){ oldRender(); refineCommand(); makeLegend(); makePortDock(); updatePortDock(); try{ enhanceAtlas(); }catch{} };
  }
  const oldInit08=window.init08;
  if(typeof oldInit08==='function'){
    window.init08=function(){ oldInit08(); document.title='해양패권 v0.9013 | Sea Dominion'; const m=document.querySelector('header .muted'); if(m) m.textContent='SEA DOMINION · v0.9013'; };
  }
  // ensure home label
  const oldUpdateHome=window.updateHome09;
  if(typeof oldUpdateHome==='function'){
    window.updateHome09=function(){ oldUpdateHome(); const b=document.querySelector('.home-status09 b'); if(b) b.textContent='개발 버전 v0.9013'; };
  }
  // kick after existing init
  setTimeout(()=>{ refineCommand(); makeLegend(); makePortDock(); try{ updatePortDock(); enhanceAtlas(); }catch{} },80);
})();
