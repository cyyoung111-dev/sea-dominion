/* v0.9027: game affinity and inline command workspaces; no automatic treaty changes. */
(()=>{
const clamp=n=>Math.min(100,Math.max(-100,Math.round(n)));
const base={ally:65,peace:10,truce:-20,war:-75};
function affinity(a,b){if(a===b)return 100;const r=relation(a,b),d=state?.ops07,extra=state?.affinity27?.[pair(a,b)]||0,k=a===state.side?b:b===state.side?a:null;return clamp((base[r]??0)+extra+(k&&d?.treaties?.some(x=>x.k===k)?12:0)-(k&&d?.embargo?.includes(k)?25:0))}
window.sd27Affinity=affinity;
window.sd27DiplomacyFactor=(r,k)=>!k||!state||!['ally','truce'].includes(r)?1:Math.max(.75,Math.min(1.25,1-affinity(state.side,k)/200));
function improve(k,delta){const d=state.affinity27??={};const key=pair(state.side,k);d[key]=clamp((d[key]||0)+delta)}
function envoy(k){if(!state||battle||ended()||k===state.side||!nationOn9(k)||!ownedPorts06(k).length||relation(state.side,k)==='war'||state.gold<20||(state.envoy27?.[k]||0)>state.turn||affinity(state.side,k)>=100)return false;state.gold-=20;(state.envoy27??={})[k]=state.turn+4;improve(k,8);log(state.logs,short03(k)+' 친선 사절 · 우호도 +8');render();persist();return true}
const treaty=treaty07;treaty07=function(k,kind,i){const ok=treaty(k,kind,i);if(ok&&kind==='return')improve(k,10);return ok};
const validate=validate02;validate02=function(d){const x=validate(d),s=x.state;for(const [key,limit] of [['affinity27',190],['envoy27',20]]){const v=s[key];if(v===undefined)continue;if(!v||typeof v!=='object'||Array.isArray(v)||Object.keys(v).length>limit)throw Error('외교 우호도 저장 오류');for(const [k,n] of Object.entries(v)){const valid=key==='affinity27'?k.split(':').length===2&&k.split(':').every(z=>nations.includes(z))&&k===pair(...k.split(':'))&&k.split(':')[0]!==k.split(':')[1]&&Number.isInteger(n)&&Math.abs(n)<=100:nations.includes(k)&&Number.isInteger(n)&&n>=0&&n<=s.turn+4;if(!valid)throw Error('외교 우호도 범위 오류')}}return x};
const shapes={map:'M2 4h5l5 2 5-2 5 2v15l-5-2-5 2-5-2-5 2z M7 4v15 M17 4v15',fleet:'M2 14h20l-4 6H6z M7 14V9h10v5 M11 9V4h2v5',yard:'M3 21V5h15 M7 5v16 M18 5v7h-4 M2 21h20',people:'M8 8a4 4 0 1 0 8 0a4 4 0 1 0-8 0 M4 21v-4l4-4h8l4 4v4z',tech:'M9 3h6 M10 3v8l-6 8 2 2h12l2-2-6-8V3 M7 16h10',dip:'M3 6l6-3 3 4 3-4 6 3v8l-9 7-9-7z M7 9l5 5 5-5',eco:'M4 5h16v15H4z M4 10h16 M9 5v15 M15 5v15',intel:'M2 12q10-14 20 0q-10 14-20 0z M9 12a3 3 0 1 0 6 0a3 3 0 1 0-6 0',ops:'M4 4h16v16H4z M8 8h8 M8 12h8 M8 16h5',turn:'M4 5l8 7-8 7 M13 5l8 7-8 7',more:'M4 12h2 M11 12h2 M18 12h2'};
function icon(k){return '<svg class="sd27Icon" viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="'+(shapes[k]||shapes.ops)+'" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="square" stroke-linejoin="miter"/></svg>'}
function decorate(el,k){if(!el||el.querySelector(':scope > .sd27Icon'))return;el.insertAdjacentHTML('afterbegin',icon(k))}
const navIcons={mapTab8:'map',fleetTab:'fleet',yardTab:'yard',peopleTab:'people',techTab:'tech',dipTab:'dip',navEco06:'eco',intelNav03:'intel',navDesign05:'yard',navOps07:'ops',endTurn:'turn'};
function icons(){for(const [id,k] of Object.entries(navIcons))decorate($(id),k);decorate($('nav8').querySelector('.more08>summary'),'more');for(const [sel,k] of [['[data-tab07]','ops'],['[data-eco-tab]','eco']])for(const el of document.querySelectorAll(sel))decorate(el,k)}
const css=document.createElement('style');css.textContent=`
.sd27Icon{width:19px;height:19px;flex:none;vertical-align:middle;margin-right:4px;color:var(--gold)}#nav8 button,#nav8 summary{align-items:center}#nav8 button.nav-current .sd27Icon{color:inherit}#sd27Workspace[hidden]{display:none!important}#sd27Workspace{min-width:0;max-width:100%;margin-top:8px}#sd27Workspace dialog.sd27Inline{position:static!important;inset:auto!important;transform:none!important;margin:0!important;width:100%!important;max-width:none!important;height:auto!important;max-height:none!important;overflow:visible!important;border:0!important;background:transparent!important;padding:0!important;box-shadow:none!important;color:inherit}#sd27Workspace dialog.sd27Inline:not([open]){display:none!important}#sd27Affinity{display:grid;grid-template-columns:repeat(auto-fit,minmax(155px,1fr));gap:5px;margin:8px 0}#sd27Affinity .card{min-width:0;margin:0;padding:7px}#sd27Affinity .row{justify-content:space-between;gap:4px}#sd27Affinity button{min-height:38px;font-size:12px;width:100%}.sd27Meter{height:7px;background:#35434b;position:relative;margin:5px 0}.sd27Meter:after{content:'';position:absolute;left:50%;height:100%;width:1px;background:#c3d1d4}.sd27Meter i{position:absolute;height:100%}.sd27Value{font-weight:700;font-variant-numeric:tabular-nums}
@media(max-width:760px){#nav8>button,#nav8>details>summary{display:flex!important;flex-direction:column;justify-content:center;gap:2px;min-width:0;white-space:nowrap}#nav8>button .sd27Icon,#nav8>details>summary .sd27Icon{margin:0;width:18px;height:18px}#nav8 .more-list08 button{display:flex;align-items:center}#sd27Workspace{padding:8px}#sd27Affinity{grid-template-columns:repeat(auto-fit,minmax(128px,1fr))}}
`;document.head.append(css);
const workspace=document.createElement('section');workspace.id='sd27Workspace';workspace.className='panel';workspace.hidden=true;$('hq8').after(workspace);
const panels={eco:['eco06','navEco06','closeEco06'],intel:['intelDialog03','intelNav03','closeIntel03'],design:['design05','navDesign05','closeDesign05'],ops:['ops07','navOps07','closeOps07']};
const keys=Object.keys(panels);let previous='map',changing=false,lastTurn=null;
function hidePanels(){for(const [id] of Object.values(panels))$(id).removeAttribute('open');workspace.hidden=true}
function setPanel(k){if(!state||home09||battle)return;if(!keys.includes(section8))previous=section8;section8=k;hidePanels();$(panels[k][0]).setAttribute('open','');workspace.hidden=false;applySection8();icons();lastTurn=state.turn;window.scrollTo(0,0)}
const apply=applySection8;applySection8=function(){apply();if(keys.includes(section8)&&!battle&&!home09){$('hq8').classList.add('hidden');workspace.hidden=false}else hidePanels()};
for(const [k,[id,nav,close]] of Object.entries(panels)){const dialog=$(id);dialog.classList.add('sd27Inline');workspace.append(dialog);$(nav).dataset.section8=k;dialog.showModal=()=>setPanel(k);dialog.show=()=>setPanel(k);dialog.close=()=>{dialog.removeAttribute('open');if(section8===k&&!changing){changing=true;try{sectionSwitch8(previous)}finally{changing=false}}};$(close).textContent='이전 탭';}
const switcher=sectionSwitch8;sectionSwitch8=function(s,...a){if(!keys.includes(s))hidePanels();return switcher(s,...a)};
const redraw={eco:()=>drawEco06(),intel:()=>drawIntel03(),design:()=>drawDesign05(),ops:()=>draw07()};
for(const [k,fn] of Object.entries(redraw)){/* Existing actions continue to call the original draw functions. */}
const d07=draw07;draw07=function(){d07();icons()};const d06=drawEco06;drawEco06=function(){d06();icons()};
function affinityView(){if(!state||home09||battle||section8!=='dip')return;const host=$('dipView');let box=host.querySelector('#sd27Affinity');if(box)box.remove();box=document.createElement('div');box.id='sd27Affinity';const title=document.createElement('p');title.id='sd27AffinityTitle';title.className='muted';title.textContent='우호도 −100~+100 (게임 지표) · 기존 동맹/교전은 자동 변경하지 않음 · 사절 20금 / 4턴 간격 · 동맹·휴전 협상 비용과 지원 순서에 반영';host.querySelector('#sd27AffinityTitle')?.remove();host.prepend(title,box);
for(const k of (state.activeNations9||nations).filter(k=>k!==state.side)){const n=affinity(state.side,k),c=document.createElement('div');c.className='card';c.dataset.affinityNation=k;c.innerHTML='<div class="row"><span>'+flagImg(k)+' '+html8(short03(k))+'</span><b class="sd27Value" style="color:'+(n>=0?'#6bd4a5':'#ff7770')+'">'+(n>0?'+':'')+n+'</b></div><div class="sd27Meter"><i style="left:'+(n<0?50+n/2:50)+'%;width:'+Math.abs(n)/2+'%;background:'+(n>=0?'#6bd4a5':'#ff7770')+'"></i></div>';const btn=document.createElement('button');btn.textContent='친선 사절 20금';btn.disabled=ended()||relation(state.side,k)==='war'||!ownedPorts06(k).length||state.gold<20||(state.envoy27?.[k]||0)>state.turn||n>=100;btn.onclick=()=>envoy(k);c.append(btn);box.append(c)}}

// Preview existing fictional game diplomatic commands without mutating the campaign.
function relationDelta(old,next,count){return ((next==='ally'?1:0)-(old==='ally'?1:0))*count}
function diplomaticPreview(k,next){
 if(!state||battle||!nationOn9(k)||k===state.side)return null;
 const old=relation(state.side,k),legal=old==='war'&&next==='truce'||old==='ally'&&next==='peace'||old==='peace'&&['war','ally'].includes(next);
 if(!legal)return null;
 const ports=ownedPorts06(k),g=state.national30,scope=g?.regionTarget?ports.filter(i=>theaterOf(i)===g.region):ports;
 const totalDelta=relationDelta(old,next,ports.length),regionalDelta=relationDelta(old,next,scope.length),price=diplomacyPrice(next,k);
 const goal=window.sd50Briefing?.(),row=goal?.rows.find(x=>x.label.includes('자국·동맹 항구'));
 const goalDelta=row?regionalDelta:0;
 const fleets=old==='ally'&&next!=='ally'?state.fleets.filter(f=>ports.includes(f.city)).length:0;
 const routes=next==='war'?eco06().routes.filter(r=>r.k===k&&!r.paused39&&routePath06(r.a,r.b,k)).length:0;
 const locked=!!state.history33&&state.goal!=='world';
 return {k,old,next,price,ports:ports.length,totalDelta,goalDelta,goalCurrent:row?.value??null,goalTarget:row?.target??null,fleets,routes,locked,affordable:state.gold>=price,reserveWarning:state.gold-price<Math.max(0,prefs01().reserve),neutralWarning:!!g?.neutral&&next==='war'}
}
window.sd57DiplomaticPreview=diplomaticPreview;
function paintDiplomaticPreview(){
 if(!state||home09||battle||section8!=='dip')return;
 const host=$('dipView');if(!host)return;
 const fmt=n=>window.sd54Units?sd54Units.shortGold(n)+' ('+money(n)+'금)':money(n)+'금';
 for(const btn of host.querySelectorAll('[data-dip]')){
  const [k,next]=btn.dataset.dip.split(':'),p=diplomaticPreview(k,next);if(!p)continue;
  let info=btn.nextElementSibling;if(!info?.classList.contains('sd57Impact')){info=document.createElement('small');info.className='sd57Impact';btn.after(info)}
  info.style.cssText='display:block;line-height:1.5;margin:3px 0 6px;color:var(--muted)';
  const pieces=[p.price?'비용 '+fmt(p.price):'비용 없음'];
  if(p.totalDelta)pieces.push('자국·동맹 항구 '+(p.totalDelta>0?'+':'')+p.totalDelta+'개');
  if(p.goalTarget!==null&&p.goalDelta)pieces.push('목표 해역·동맹 조건 '+p.goalCurrent+' → '+(p.goalCurrent+p.goalDelta)+' / '+p.goalTarget);
  if(p.fleets)pieces.push('주둔 함대 '+p.fleets+'개 철수');
  if(p.routes)pieces.push('직접 교역 '+p.routes+'건 중단');
  if(p.neutralWarning)pieces.push('중립 승리 조건 미충족');
  if(p.reserveWarning)pieces.push('예비자금 미달');
  if(p.locked)pieces.push('역사 모드 변경 제한');
  info.textContent=pieces.join(' · ');
  info.dataset.sd57Nation=k;info.dataset.sd57Next=next;
 }
}
const hq=renderHQ;renderHQ=function(){hq();affinityView();icons();paintDiplomaticPreview()};
const ren=render;render=function(){ren();if(!state||building9||home09||battle)return;if(keys.includes(section8)&&lastTurn!==state.turn){lastTurn=state.turn;redraw[section8]?.()}icons()};
icons();const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9027'};updateHome09();
})();
