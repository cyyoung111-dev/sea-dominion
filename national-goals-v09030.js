/* v0.9030: distinct, fixed national campaign objectives. Game-design goals, not actual historical national intentions. */
(()=>{
const profiles={
 us:['major','태평양의 해상 우위',0,5],jp:['major','태평양 해양권 확보',0,5],uk:['major','대서양 보급로 수호',1,4],
 de:['major','대서양 해상권 확대',1,4],it:['regional','지중해 해군 강국',2,3],fr:['regional','대서양 함대 재건',1,3],su:['regional','연안 방위 및 해군 재건',4,3],
 nl:['regional','동인도 교역권 수호',3,2],au:['regional','남태평양 방어선',0,2],ca:['regional','대서양 호송망 확보',1,2],cn:['regional','동아시아 연안 재건',0,2],br:['regional','남대서양 해상권 확보',1,2],
 pl:['small','폴란드 해군의 존속',4,0],no:['small','노르웨이 해상권 보전',1,0],gr:['small','그리스 연안 방어',2,0],nz:['small','뉴질랜드 해상 방위',0,0],fi:['small','핀란드 독립 수호',4,0],ro:['small','흑해 연안 방어',4,0],th:['small','태국 해군의 자립',3,0],
 se:['neutral','스웨덴 무장 중립',4,0]};
Object.assign(profiles,{"tr":["neutral","해협 통제권·연안 항구 보전 및 비전쟁 외교",4,0],"es":["neutral","본토 연안 유지·중립 교역·해군 재건",2,0],"pt":["neutral","대서양 항로·기존 항구 유지 및 교역",1,0],"ar":["neutral","남대서양 해상 교통과 라플라타강 하구 방어",1,0],"za":["small","희망봉 항구 보전·연합 호송과 교역",1,0],"dk":["small","본토 해협·해군 존속, 점령 시 망명 또는 생존",4,0],"cl":["neutral","남태평양 연안 유지·마젤란 해협 및 교역",0,0]});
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
// New small-country campaigns require a choice of lasting development achievements.
const programTitles={development:'산업·상업 기반 확충',defense:'군항 방어력 강화',civil:'민생·행정 투자',trade:'국제 교역 협정',staff:'인재 육성·승진'};
function programTarget(difficulty,portCount){return Math.min(portCount<=24?2:3,{easy:1,normal:2,hard:3,expert:3}[difficulty]||2)}
function newProgram(ports){return {target:programTarget(state.difficulty,portCount9()),ports:ports.filter(mine).map(i=>{const c=state.cities[i];return {i,commerce:c.commerce,industry:c.industry,port:c.port,fort:eco06().cities[i].fort}}),civil:[]}}
function programStatus(g=state?.national30){
 const p=g?.program61;if(!p)return null;
 const retained=p.ports.filter(x=>portOn9(x.i)&&mine(x.i)),d=eco06();
 const achieved={
  development:retained.some(x=>['commerce','industry','port'].some(k=>state.cities[x.i][k]>x[k])||!!window.sd62Infrastructure?.built(x.i)),
  defense:retained.some(x=>d.cities[x.i].fort>x.fort),
  civil:p.civil.some(i=>portOn9(i)&&mine(i)),
  trade:(state.ops07?.treaties||[]).some(x=>['ally','peace','truce'].includes(relation(state.side,x.k))&&!state.ops07?.embargo?.includes(x.k)&&ownedPorts06(x.k).length>0),
  staff:state.people.some(j=>allowedPerson(j)&&(state.personData[j].rank||0)>=1)
 };
 const rows=Object.entries(programTitles).map(([k,label])=>({k,label,ok:achieved[k]}));
 return {target:p.target,count:rows.filter(x=>x.ok).length,rows}
}
window.sd61Program=programStatus;
window.sd61RecordCivil=i=>{const p=state?.national30?.program61;if(p&&portOn9(i)&&mine(i)&&!p.civil.includes(i))p.civil.push(i)};
function campaignSpan(portCount){return portCount<=24?12:portCount<=70?18:24}
function makeGoal(){
 const [kind,title,prefer,growth]=profiles[state.side],ports=activePorts(),initial=ports.filter(mine).length,home=HOMES[state.side],region=ports.some(i=>theaterOf(i)===prefer)?prefer:theaterOf(home),regional=ports.filter(i=>theaterOf(i)===region),initialFriendly=regional.filter(alliedPort).length,available=ports.filter(i=>!alliedPort(i)).length;
 const small=kind==='small'||kind==='neutral',span=campaignSpan(ports.length);
 const homeCity=state.cities[home],neutral=kind==='neutral'&&!state.alliance18&&(state.activeNations9||nations).every(k=>k===state.side||relation(state.side,k)!=='war');
 const t=calibratedTargets({kind,growth,ports:ports.length,initial,available,regional:regional.length,initialFriendly,difficulty:state.difficulty,gold:state.gold,net:small?income()-upkeep02():0,commerce:homeCity.commerce,cap:profiles05[home].cap.commerce});
 const goal={kind,title,region,home,...t,turns:small?span:Math.max(4,Math.floor(span/2)),neutral,...(small?{program61:newProgram(ports)}:{})};const scope=window.sd92Regional?.goalScope(goal);if(scope)goal.scope92=scope;return goal;
}
function evaluate(){
 const g=state.national30,ports=activePorts(),own=ports.filter(mine).length,regional=ports.filter(i=>theaterOf(i)===g.region&&alliedPort(i)).length,home=state.cities[g.home].owner===state.side,war=(state.activeNations9||nations).filter(k=>k!==state.side&&relation(state.side,k)==='war').length;
 const rows=[['본토 '+name(g.home),home?1:0,1],['자국 항구',own,g.own],['경과 턴',state.turn-1,g.turns]];
 if(g.regionTarget)rows.push([REGIONS[g.region]+' 자국·동맹 항구',regional,g.regionTarget]);
 if(g.gold)rows.push(['보유 자금',state.gold,g.gold]);
 if(g.commerce)rows.push(['본토 상업',state.cities[g.home].commerce,g.commerce]);
 if(g.neutral)rows.push(['비교전 상태',war===0?1:0,1]);
 const program=programStatus(g);if(program)rows.push(['국가 발전 과제',program.count,program.target]);const scope=window.sd92Regional?.goalRow(g.scope92);if(scope)rows.push(scope);
 const conditions=rows.map(([label,value,target])=>({label,value,target,ok:value>=target}));
 const win=conditions.every(x=>x.ok);
 return {title:g.title,kind:g.kind,text:g.title+' · '+conditions.filter(x=>x.ok).length+'/'+conditions.length+' 조건',win,conditions};
}
window.sd30Goal=evaluate;
const freshBase=fresh;fresh=function(...args){if($('goal').value!=='national')return freshBase(...args);const save=persist;persist=()=>true;try{freshBase(...args);state.national30=makeGoal()}finally{persist=save}render();persist()};
const v=validate02;validate02=function(d){const x=v(d),s=x.state,g=s.national30;if(g!==undefined){const p=profiles[s.side],ports=s.activePorts9||CITIES.map((_,i)=>i),ints=['home','region','own','regionTarget','turns','gold','commerce'];if(s.goal!=='national'||!g||g.kind!==p[0]||g.title!==p[1]||ints.some(k=>!Number.isInteger(g[k])||g[k]<0)||g.home!==HOMES[s.side]||!ports.includes(g.home)||g.region>=REGIONS.length||g.own<1||g.own>ports.length||g.regionTarget>ports.filter(i=>theaterOf(i)===g.region).length||g.turns<1||g.turns>24||g.commerce>5||typeof g.neutral!=='boolean'||g.neutral&&g.kind!=='neutral')throw Error('국가별 목표 저장 오류');if(g.scope92!==undefined){if(!window.sd92Regional)throw Error('작전 해역 목표 모듈 누락');sd92Regional.validate(s,g.scope92)}const a=g.program61;if(a!==undefined){const validPort=i=>Number.isInteger(i)&&ports.includes(i);if(!['small','neutral'].includes(g.kind)||!a||!Number.isInteger(a.target)||a.target<1||a.target>3||!Array.isArray(a.ports)||!a.ports.length||a.ports.length>ports.length||new Set(a.ports.map(p=>p.i)).size!==a.ports.length||a.ports.some(p=>!p||!validPort(p.i)||!['commerce','industry','port'].every(k=>Number.isInteger(p[k])&&p[k]>=1&&p[k]<=5)||!Number.isInteger(p.fort)||p.fort<0||p.fort>3)||!Array.isArray(a.civil)||new Set(a.civil).size!==a.civil.length||a.civil.some(i=>!validPort(i)))throw Error('국가 발전 과제 저장 오류')}}return x};
// Display-only intake; actual win criteria are still made once on campaign start.
window.sd30SetupProfile=(side,portCount,difficulty)=>{
 const p=profiles[side];if(!p)return null;const [kind,title,region]=p,small=kind==='small'||kind==='neutral',span=campaignSpan(portCount);
 return {kind,title,preferredRegion:REGIONS[region],turns:small?span:Math.max(4,Math.floor(span/2)),program:small?programTarget(difficulty,portCount):0,programLabels:Object.values(programTitles)};
};
const preview=document.createElement('div');preview.id='sd30Preview';$('goal').after(preview);
function setup(){const p=profiles[$('startSide').value];if(!p)return;const k=$('goal').value,n=Number($('portCount9').value)||18,span=campaignSpan(n);
 const descriptions={world:'참가한 모든 항구를 자국이 직접 지배하면 승리합니다. 동맹 보유 항구는 포함하지 않습니다.',coalition:'자국과 동맹의 해상권 목표 및 본토 유지',sea:'자국과 동맹의 해상권 55% 및 자국 항구 확장',survival:'24턴 생존 및 본토 유지'};
 preview.replaceChildren();const title=document.createElement('b');title.textContent=k==='national'?p[1]+' · '+className[p[0]]:$('goal').selectedOptions[0]?.textContent||'승리 목표';const note=document.createElement('small');note.textContent=k!=='national'?descriptions[k]||'':p[0]==='major'||p[0]==='regional'?'본토 유지 · 최소 '+Math.max(4,Math.floor(span/2))+'턴 · 자국 항구 확장 · '+REGIONS[p[2]]+' 중심 해상권':(p[0]==='neutral'?'중립 유지(비교전 시 시작) · ':'')+'본토 유지 · '+span+'턴 · 항구 보전 · 재정 및 상업 성장 · 국가 발전 과제 선택 달성';preview.append(title,note);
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
// Dedicated campaign briefing: shown before the map after a successful new start.
const goalLabels={national:'국가별 목표',world:'세계 제패',sea:'해상권 장악',survival:'생존',coalition:'동맹 공동 승리'};
function briefing(){
 const result=goalStatus(),home=HOMES[state.side],own=ownCount(),count=portCount9(),mode=state.goal;
 const row=(label,value,target)=>({label,value,target,ok:value>=target});
 const base=()=>row('본토 '+name(home),mine(home)?1:0,1);
 let rows=result.conditions,title=result.title||goalLabels[mode]||'캠페인 목표';
 if(!rows){
  const legacy=mode==='national'?country()[5]:mode,allied=state.cities.filter((c,i)=>alliedPort(i)).length;
  if(mode==='coalition')rows=[base(),row('자국·동맹 항구',CITIES.map((_,i)=>i).filter(i=>portOn9(i)&&alliedPort(i)).length,state.coalitionGoal22||Math.ceil(count*.75))];
  else if(mode==='national'&&legacy==='national')rows=[base(),row('자국 항구',own,Math.min(count,state.initialPorts+8))];
  else if(legacy==='survival')rows=[base(),row('경과 턴',state.turn-1,24)];
  else if(legacy==='sea')rows=[base(),row('자국·동맹 항구',allied,Math.ceil(count*.55)),row('자국 항구',own,Math.min(count,state.initialPorts+5))];
  else rows=[row('자국 직접 지배 항구',own,count)];
 }
 return {title,mode,rows,win:result.win,defeat:own===0};
}
window.sd50Briefing=briefing;
const brief=document.createElement('section');brief.id='sd50Brief';brief.hidden=true;brief.setAttribute('aria-labelledby','sd50Title');brief.innerHTML='<div class="sd50Top"><div><div class="sd50Eyebrow">CAMPAIGN BRIEFING · 승리 조건</div><h2 id="sd50Title"></h2><p id="sd50Meta"></p></div><button type="button" id="sd50Toggle" aria-controls="sd50Body" aria-expanded="false">목표 상세</button></div><div id="sd50Body" hidden><p id="sd50Intro"></p><div id="sd50Rows" role="list"></div><p id="sd50Rule"></p><button id="sd50Start" type="button" class="primary">목표 확인 · 작전 시작</button></div>';
// Mobile layout relocates #stats into a collapsed details element. Keep the briefing independent.
$('campaign').before(brief);
let briefState=null,expanded=false,first=false;
const css50=document.createElement('style');css50.textContent=`
#sd50Brief{border:2px solid #bda36b;background:#162e3a;padding:12px 15px;margin:7px 0 10px;color:#eef0e3;box-shadow:inset 0 0 0 2px #354c51}#sd50Brief[hidden],#sd50Body[hidden]{display:none!important}#sd50Brief .sd50Top{display:flex;align-items:center;justify-content:space-between;gap:10px}#sd50Brief h2{font-size:21px;line-height:1.3;margin:3px 0;color:#f1dba6}#sd50Brief .sd50Eyebrow{font-size:11px;letter-spacing:.08em;color:#cfba8d}#sd50Meta{font-size:12px;color:#c4d3d4;margin:3px 0}#sd50Brief button{min-height:44px}#sd50Toggle{flex-shrink:0}#sd50Rows{display:grid;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:7px}#sd50Rows .sd50Row{padding:9px;border:1px solid #617975;background:#203e48;min-width:0}#sd50Rows b,#sd50Rows span,#sd50Rows small{display:block;overflow-wrap:anywhere}#sd50Rows b{font-size:13px;color:#e1d2a9}#sd50Rows .sd50Target{font-size:21px;font-weight:bold;line-height:1.45;color:#f5e4b9;font-variant-numeric:tabular-nums}#sd50Rows small{font-size:12px;color:#cedadb}#sd50Rows [data-ok="true"]{border-color:#76ad92}#sd50Rows [data-ok="true"] .sd50Target{color:#9be1b2}#sd50Rule,#sd50Intro{font-size:13px;line-height:1.6;margin:9px 0}#sd50Start{width:100%;min-height:48px;font-size:15px;font-weight:bold}#sd50Brief:not(.sd50Expanded){padding:7px 10px}#sd50Brief:not(.sd50Expanded) h2{font-size:15px}#sd50Brief:not(.sd50Expanded) .sd50Eyebrow{display:none}@media(max-width:760px){#sd50Brief{padding:9px}#sd50Brief h2{font-size:18px}#sd50Rows{grid-template-columns:repeat(2,minmax(0,1fr));gap:5px}#sd50Rows .sd50Row{padding:7px}#sd50Rows .sd50Target{font-size:18px}#sd50Toggle{font-size:12px;padding:5px}#sd50Brief:not(.sd50Expanded) h2{font-size:14px}}
`;document.head.append(css50);
function displayRow(x){
 const binary=x.target===1&&((x.label.startsWith('본토 ')&&x.label!=='본토 상업')||x.label==='비교전 상태');
 const units=x.label.includes('항구')?'개':x.label==='경과 턴'?'턴':x.label==='보유 자금'?'금':x.label==='본토 상업'?'단계':'';
 const el=document.createElement('div');el.className='sd50Row';el.dataset.ok=String(x.ok);el.setAttribute('role','listitem');
 const label=document.createElement('b');label.textContent=x.label;const target=document.createElement('span');target.className='sd50Target';target.textContent=binary?(x.label==='비교전 상태'?'비교전 유지':'자국 보유'):money(x.target)+(units?' '+units:'')+' 이상';
 const now=document.createElement('small');now.textContent='현재 '+(binary?(x.ok?'충족':'미충족'):money(x.value)+(units?' '+units:''))+' · '+(x.ok?'충족':'미충족');
 if(x.label==='보유 자금'&&window.sd54Units){target.textContent=sd54Units.shortGold(x.target)+' 이상';now.textContent='현재 '+sd54Units.shortGold(x.value)+' · '+(x.ok?'충족':'미충족')+' · 기준 '+money(x.target)+'금';}
 el.append(label,target,now);return el;
}
// Surface existing legal orders for the exact fixed campaign objective, not new orders.
const nextDesk=document.createElement('aside');nextDesk.id='sd99ObjectiveDesk';nextDesk.hidden=true;$('sd50Rows').after(nextDesk);
const nextStyle=document.createElement('style');nextStyle.textContent='#sd99ObjectiveDesk{margin-top:9px;padding:9px;border:1px solid #a99666;border-left:4px solid #e2c280;background:linear-gradient(135deg,#254a54,#192f40);overflow-wrap:anywhere}#sd99ObjectiveDesk[hidden]{display:none}#sd99ObjectiveDesk strong,#sd99ObjectiveDesk small{display:block}#sd99ObjectiveDesk strong{color:#f7df9e}#sd99ObjectiveDesk small{line-height:1.5;margin:4px 0;color:#d2e4e9}#sd99ObjectiveDesk button{margin:3px 4px 0 0;max-width:100%;white-space:normal;text-align:left}';document.head.append(nextStyle);
function objectiveDesk(g){
 const n=state.national30,rows=g.rows,homeMissing=!!n&&!rows[0]?.ok;
 const zone=n?.regionTarget?rows[3]:null;
 nextDesk.hidden=!(g.mode==='national'&&n&&!g.win&&!g.defeat&&(homeMissing||zone&&!zone.ok));
 nextDesk.replaceChildren();if(nextDesk.hidden)return;
 const title=document.createElement('strong'),note=document.createElement('small');
 title.textContent=homeMissing?'우선 목표 · '+name(n.home)+' 회복':'목표 해역 · '+REGIONS[n.region]+' '+zone.value+'/'+zone.target;
 const orders=homeMissing?(window.sd46Choices?.()||[]):(window.sd37Options?.()||[]).filter(o=>o.kind==='attack'&&theaterOf(o.i)===n.region&&!alliedPort(o.i));
 const distinct=[...new Map(orders.map(o=>[o.i,o])).keys()].slice(0,2).map(i=>orders.find(o=>o.i===i));
 note.textContent=distinct.length?'현재 가능한 첫 단계입니다. 확인만 하며 이동·공격은 실행하지 않습니다.':homeMissing?'지금 연결되는 본토 회복 경로가 없어요. 예비함 편성, 항속거리와 보급을 확인하세요.':'지금 목표 해역에 바로 진입할 후보가 없어요. 인접 항구와 외교 관계를 먼저 확인하세요.';
 const button=(label,action)=>{const b=document.createElement('button');b.type='button';b.textContent=label;b.onclick=action;return b};
 nextDesk.append(title,note);
 for(const o of distinct){const b=button(name(o.i)+' · 제'+o.fleet+'함대 지도 확인',()=>{
  if(!portOn9(o.i)||!state.fleets.some(f=>f.id===o.fleet))return;state.active=o.fleet;sectionSwitch8('map');choosePort(o.i,true);$('atlas').scrollIntoView({block:'start'});
 });b.dataset.sd99Port=o.i;nextDesk.append(b)}
 if(!distinct.length){
  if(homeMissing)nextDesk.append(button('함대 편성 열기',()=>sectionSwitch8('fleet')));
  else nextDesk.append(button('작전 지도 열기',()=>{sectionSwitch8('map');$('atlas').scrollIntoView({block:'start'})}));
 }
}
function paintBrief(){
 brief.hidden=!state||building9||home09||!!battle;if(brief.hidden)return;
 if(briefState!==state){briefState=state;expanded=false;first=false}
 const g=briefing(),done=g.rows.filter(x=>x.ok).length;
 brief.classList.toggle('sd50Expanded',expanded);$('sd50Body').hidden=!expanded;$('sd50Toggle').setAttribute('aria-expanded',String(expanded));$('sd50Toggle').textContent=expanded?'목표 접기':'목표 상세';
 $('sd50Title').textContent=g.title;
 $('sd50Meta').textContent=SIDES[state.side]+' · '+startLabel104(state.startYear,state.startMonth??1)+' 시작 · '+rules().label+' · '+done+'/'+g.rows.length+' 조건 충족'+(g.win?' · 승리':g.defeat?' · 패배':'');
 if(!expanded)return;
 $('sd50Intro').textContent=first?'이번 캠페인의 확정 승리 목표입니다. 목표 수치와 현재 시작 상태를 먼저 확인하십시오.':'현재 캠페인의 승리 목표와 달성 현황입니다.';
 $('sd50Rows').replaceChildren(...g.rows.map(displayRow));objectiveDesk(g);
 $('sd50Rule').textContent=(g.mode==='world'?'모든 참가 항구를 자국이 직접 지배해야 합니다. 동맹 항구는 포함되지 않습니다.':'표시된 모든 승리 조건을 동시에 충족해야 합니다. 자국 항구와 자국·동맹 항구는 별도로 계산합니다.')+' 모든 자국 항구를 잃으면 패배합니다.';
 $('sd50Start').textContent=first?'목표 확인 · 작전 시작':'목표 확인 · 게임 계속';
}
function foldBrief(){expanded=false;first=false;paintBrief()}
$('sd50Toggle').onclick=()=>{expanded=!expanded;paintBrief();if(expanded)brief.scrollIntoView({block:'start'})};
$('sd50Start').onclick=()=>{foldBrief();window.scrollTo({top:0,behavior:'auto'})};
const start50=$('reset').onclick;$('reset').onclick=function(...args){const before=state,res=start50.apply(this,args);if(state&&state!==before&&!home09&&!battle){briefState=state;expanded=true;first=true;paintBrief();brief.scrollIntoView({block:'start'});$('sd50Start').focus({preventScroll:true})}return res};
const render50=render;render=function(){render50();paintBrief()};
const section50=sectionSwitch8;sectionSwitch8=function(...args){const res=section50(...args);paintBrief();return res};
setup();const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9030'};updateHome09();
})();
