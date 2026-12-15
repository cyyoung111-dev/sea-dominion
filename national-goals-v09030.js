/* v0.9030: distinct, fixed national campaign objectives. Game-design goals, not actual historical national intentions. */
(()=>{
const profiles={
 us:['major','태평양의 해상 우위',0,5],jp:['major','태평양 해양권 확보',0,5],uk:['major','대서양 보급로 수호',1,4],
 de:['major','대서양 해상권 확대',1,4],it:['regional','지중해 해군 강국',2,3],fr:['regional','대서양 함대 재건',1,3],su:['regional','연안 방위 및 해군 재건',4,3],
 nl:['regional','동인도 교역권 수호',3,2],au:['regional','남태평양 방어선',0,2],ca:['regional','대서양 호송망 확보',1,2],cn:['regional','동아시아 연안 재건',0,2],br:['regional','남대서양 해상권 확보',1,2],
 pl:['small','폴란드 해군의 존속',4,0],no:['small','노르웨이 해상권 보전',1,0],gr:['small','그리스 연안 방어',2,0],nz:['small','뉴질랜드 해상 방위',0,0],fi:['small','핀란드 독립 수호',4,0],ro:['small','흑해 연안 방어',4,0],th:['small','태국 해군의 자립',3,0],
 se:['neutral','스웨덴 무장 중립',4,0]};
const className={major:'강대국형',regional:'지역강국형',small:'소국형',neutral:'중립국형'};
const activePorts=()=>CITIES.map((_,i)=>i).filter(portOn9);
// Calibrate fixed new-campaign targets to starting coalition strength, not a universal share.
const goalLevels={easy:{growth:-2,regional:0,share:.60,small:4,neutral:8,commerce:1},normal:{growth:0,regional:2,share:.65,small:6,neutral:12,commerce:1},hard:{growth:1,regional:4,share:.70,small:8,neutral:16,commerce:2},expert:{growth:2,regional:6,share:.75,small:10,neutral:20,commerce:2}};
function calibratedTargets({kind,growth,ports,initial,available,regional,initialFriendly,difficulty,gold,net,commerce,cap}){
 const d=goalLevels[difficulty]||goalLevels.normal,small=kind==='small'||kind==='neutral',neutral=kind==='neutral';
 const expansion=Math.min(available,Math.max(1,growth+d.growth),Math.max(1,Math.floor(ports*.16)));
 const own=small?Math.max(1,Math.ceil(initial*(neutral?1:.75))):initial+expansion;
 const desire=Math.max(Math.ceil(regional*(kind==='major'?d.share:d.share-.15)),initialFriendly+Math.min(1,regional-initialFriendly));
 const regionTarget=small?0:Math.min(regional,desire,initialFriendly+Math.max(1,growth+d.regional));
 const saving=small?Math.max(neutral?150:80,Math.ceil(Math.max(0,net)*(neutral?d.neutral:d.small))):0;
 return {own,regionTarget,gold:small?gold+saving:0,commerce:small?Math.min(cap,commerce+d.commerce):0};
}
window.sd48Targets=calibratedTargets;
function makeGoal(){
 const [kind,title,prefer,growth]=profiles[state.side],ports=activePorts(),initial=ports.filter(mine).length,home=HOMES[state.side],region=ports.some(i=>theaterOf(i)===prefer)?prefer:theaterOf(home),regional=ports.filter(i=>theaterOf(i)===region),initialFriendly=regional.filter(friendly).length,available=ports.filter(i=>!friendly(i)).length;
 const small=kind==='small'||kind==='neutral',span=ports.length<=24?12:ports.length<=70?18:24;
 const homeCity=state.cities[home],neutral=kind==='neutral'&&!state.alliance18&&(state.activeNations9||nations).every(k=>k===state.side||relation(state.side,k)!=='war');
 const t=calibratedTargets({kind,growth,ports:ports.length,initial,available,regional:regional.length,initialFriendly,difficulty:state.difficulty,gold:state.gold,net:small?income()-upkeep02():0,commerce:homeCity.commerce,cap:profiles05[home].cap.commerce});
 return {kind,title,region,home,...t,turns:small?span:Math.max(4,Math.floor(span/2)),neutral};
}
function evaluate(){
 const g=state.national30,ports=activePorts(),own=ports.filter(mine).length,regional=ports.filter(i=>theaterOf(i)===g.region&&friendly(i)).length,home=state.cities[g.home].owner===state.side,war=(state.activeNations9||nations).filter(k=>k!==state.side&&relation(state.side,k)==='war').length;
 const rows=[['본토 '+name(g.home),home?1:0,1],['자국 항구',own,g.own],['경과 턴',state.turn-1,g.turns]];
 if(g.regionTarget)rows.push([REGIONS[g.region]+' 자국·동맹 항구',regional,g.regionTarget]);
 if(g.gold)rows.push(['보유 자금',state.gold,g.gold]);
 if(g.commerce)rows.push(['본토 상업',state.cities[g.home].commerce,g.commerce]);
 if(g.neutral)rows.push(['비교전 상태',war===0?1:0,1]);
 const conditions=rows.map(([label,value,target])=>({label,value,target,ok:value>=target}));
 const win=conditions.every(x=>x.ok);
 return {title:g.title,kind:g.kind,text:g.title+' · '+conditions.filter(x=>x.ok).length+'/'+conditions.length+' 조건',win,conditions};
}
window.sd30Goal=evaluate;
const freshBase=fresh;fresh=function(...args){if($('goal').value!=='national')return freshBase(...args);const save=persist;persist=()=>true;try{freshBase(...args);state.national30=makeGoal()}finally{persist=save}render();persist()};
const v=validate02;validate02=function(d){const x=v(d),s=x.state,g=s.national30;if(g!==undefined){const p=profiles[s.side],ports=s.activePorts9||CITIES.map((_,i)=>i),ints=['home','region','own','regionTarget','turns','gold','commerce'];if(s.goal!=='national'||!g||g.kind!==p[0]||g.title!==p[1]||ints.some(k=>!Number.isInteger(g[k])||g[k]<0)||g.home!==HOMES[s.side]||!ports.includes(g.home)||g.region>=REGIONS.length||g.own<1||g.own>ports.length||g.regionTarget>ports.filter(i=>theaterOf(i)===g.region).length||g.turns<1||g.turns>24||g.commerce>5||typeof g.neutral!=='boolean'||g.neutral&&g.kind!=='neutral')throw Error('국가별 목표 저장 오류')}return x};
const preview=document.createElement('div');preview.id='sd30Preview';$('goal').after(preview);
function setup(){const p=profiles[$('startSide').value];if(!p)return;const k=$('goal').value,n=Number($('portCount9').value)||18,span=n<=24?12:n<=70?18:24;
 const descriptions={world:'참가한 모든 항구를 자국이 직접 지배하면 승리합니다. 동맹 보유 항구는 포함하지 않습니다.',coalition:'자국과 동맹의 해상권 목표 및 본토 유지',sea:'자국과 동맹의 해상권 55% 및 자국 항구 확장',survival:'24턴 생존 및 본토 유지'};
 preview.replaceChildren();const title=document.createElement('b');title.textContent=k==='national'?p[1]+' · '+className[p[0]]:$('goal').selectedOptions[0]?.textContent||'승리 목표';const note=document.createElement('small');note.textContent=k!=='national'?descriptions[k]||'':p[0]==='major'||p[0]==='regional'?'본토 유지 · 최소 '+Math.max(4,Math.floor(span/2))+'턴 · 자국 항구 확장 · '+REGIONS[p[2]]+' 중심 해상권':(p[0]==='neutral'?'중립 유지(비교전 시 시작) · ':'')+'본토 유지 · '+span+'턴 · 항구 보전 · 재정 및 상업 성장';preview.append(title,note);
 if(k==='national'){const n=document.createElement('small');n.textContent='정확한 목표 수치는 시작 연도·참가국·항구 규모·초기 동맹 전력·난이도·재정 여력에 맞춰 시작 때 확정됩니다. 기존 저장 목표는 유지됩니다.';preview.append(n)}
}
const oldSetup=updateSetup9;updateSetup9=function(){oldSetup();setup()};const oldPreview=setupPreview8;setupPreview8=function(){oldPreview();setup()};
for(const id of ['goal','sd16Mode','startSide','size9','portCount9','nationCount9','startYear'])$(id).addEventListener('change',setup);
const panel=document.createElement('section');panel.id='sd30Goals';panel.hidden=true;panel.innerHTML='<div class="row"><b id="sd30Title"></b><span id="sd30Result"></span></div><div id="sd30Conditions"></div><small id="sd30Note"></small>';$('sd29Report').after(panel);
const css=document.createElement('style');css.textContent=`
#sd30Preview{padding:6px;margin:3px 0;border:1px solid var(--line);background:#193442;line-height:1.45}#sd30Preview b,#sd30Preview small{display:block}#sd30Preview b{color:var(--gold);font-size:12px}#sd30Goals{border:1px solid #6f7f75;padding:8px;background:#172f39;margin:6px 0}#sd30Goals[hidden]{display:none!important}#sd30Goals .row{justify-content:space-between}#sd30Title{color:var(--gold)}#sd30Result{font-size:12px;font-weight:bold}#sd30Conditions{display:grid;gap:4px;margin:5px 0;grid-template-columns:repeat(auto-fit,minmax(145px,1fr))}.sd30Condition{background:#213d47;padding:5px;min-width:0;font-size:12px}.sd30Condition b{display:block;overflow-wrap:anywhere}.sd30Condition span{display:block;font-variant-numeric:tabular-nums}.sd30Track{height:5px;background:#3e5157;margin-top:4px}.sd30Track i{display:block;height:100%;background:#d4b77f}.sd30Condition[data-ok="true"] .sd30Track i{background:#6bd4a5}
`;document.head.append(css);
function paint(){panel.hidden=building9||!state||home09||!!battle||section8!=='map';if(panel.hidden)return;const result=goalStatus(),custom=state.goal==='national'&&state.national30;
 $('sd30Title').textContent=custom?result.title+' · '+className[result.kind]:'승리 목표 · '+($('goal').selectedOptions[0]?.textContent||state.goal);
 $('sd30Result').textContent=ownCount()===0?'패배 · 모든 항구 상실':result.win?'승리 · 엔딩 달성':'진행 중';$('sd30Result').style.color=result.win?'#6bd4a5':ownCount()===0?'#ff7770':'var(--muted)';
 const rows=custom?result.conditions:state.goal==='world'?[{label:'자국 직접 지배 항구',value:ownCount(),target:portCount9(),ok:result.win}]:null;
 const host=$('sd30Conditions');host.replaceChildren();if(!rows){const e=document.createElement('div');e.className='sd30Condition';e.textContent=result.text;host.append(e)}else for(const x of rows){const e=document.createElement('div');e.className='sd30Condition';e.dataset.ok=String(x.ok);e.innerHTML='<b>'+html8(x.label)+'</b><span>'+(x.ok?'완료 · ':'')+money(x.value)+' / '+money(x.target)+'</span><div class="sd30Track"><i style="width:'+Math.max(0,Math.min(100,x.value/Math.max(1,x.target)*100))+'%"></i></div>';host.append(e)}
 $('sd30Note').textContent=custom?'모든 조건을 동시에 충족하면 국가별 엔딩을 달성합니다. 목표 수치는 시작 시 확정됩니다.':state.goal==='world'?'동맹 항구는 세계 제패에 포함되지 않습니다.':'기존 캠페인 승리 조건을 유지합니다.';
}
const ren=render;render=function(){ren();paint()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const result=ss(...a);paint();return result};
setup();const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9030'};updateHome09();
})();
