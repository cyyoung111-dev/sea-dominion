/* Campaign briefing: historical January snapshots, not modern borders.
   Verified anchor corrections are shared by the preview and historical guided fresh().
   Other ports retain the game baseline; no forced changes during play. */
(()=>{
const scenarios={
1939:['전운이 감도는 바다','유럽 전쟁 발발 이전. 중일전쟁은 진행 중이며 주요국의 외교 선택 폭이 넓습니다.'],
1940:['서유럽의 분기점','프랑스 정전 협정 이후의 7월입니다. 브레스트 등 대서양 거점의 통제권이 바뀌었습니다.'],
1941:['폭풍 전야','유럽 전쟁이 확대된 시기. 미국과 일본은 1월 기준 아직 교전국이 아닙니다.'],
1942:['미드웨이 이후','미드웨이 해전 직후의 7월입니다. 일본이 싱가포르·라바울을 통제하며, 미군은 아직 과달카날에 상륙하지 않았습니다.'],
1943:['반격의 물결','일본의 확장과 연합국의 반격, 북아프리카 전역이 이어지는 시기입니다.'],
1944:['제해권의 전환','길버트 제도 탈환 이후 연합국 공세가 확대됩니다. 사이판과 콰잘레인은 1월 1일 아직 일본 통제입니다.']
};
const refs={
pacific:'https://www.nationalww2museum.org/war/articles/pacific-strategy-1941-1944',
nz:'https://nzhistory.govt.nz/war/second-world-war/war-in-the-pacific/timeline',
wake:'https://www.history.navy.mil/browse-by-topic/wars-conflicts-and-operations/world-war-ii/1941/philippines/defenders-of-wake.html',
saipan:'https://www.history.navy.mil/browse-by-topic/wars-conflicts-and-operations/world-war-ii/1944/saipan.html',
kwaj:'https://www.history.navy.mil/content/history/museums/nmusn/explore/photography/wwii/wwii-pacific/marshall-islands/invasion-kwajalein-atolls.html',
gilbert:'https://www.history.navy.mil/content/history/museums/nmusn/explore/photography/wwii/wwii-pacific/gilbert-marshall-islands-campaign/invasion-gilbert-islands.html',
borneo:'https://www.awm.gov.au/articles/journal/j37/borneo',
papua:'https://www.awm.gov.au/papua-campaign/timeline',
africa:'https://encyclopedia.ushmm.org/content/en/article/western-desert-campaign-egypt-and-libya?series=2',
midway:'https://www.history.navy.mil/content/history/nhhc/browse-by-topic/wars-conflicts-and-operations/world-war-ii/1942/midway.html',
gudal:'https://www.history.navy.mil/browse-by-topic/wars-conflicts-and-operations/world-war-ii/1942/guadalcanal/guadalcanal-and-tulagi-landings.html',
brest:'https://www.cheminsdememoire.gouv.fr/fr/juin-1940-les-combats-de-la-loire',
norway:'https://www.wwiinorge.com/our-stories/trondheim-trondelag-naval-matters/',
};
const raw=[
 ['웨이크섬',['us','us','jp','jp'],'1941년 12월 일본 점령. 1945년 9월까지 일본 통제.',refs.wake],
 ['사이판',['jp','jp','jp','jp'],'1944년 여름에 미국이 점령하므로 1944년 1월은 일본 통제.',refs.saipan],
 ['콰잘레인',['jp','jp','jp','jp'],'1944년 1월 말부터 연합군 공세, 2월 점령.',refs.kwaj],
 ['마닐라',['us','us','jp','jp'],'필리핀 자치정부·미국의 통치 아래 있다가 1942년 1월 일본 점령.',refs.nz],
 ['싱가포르',['uk','uk','jp','jp'],'1942년 2월 일본 점령.',refs.nz],
 ['바타비아',['nl','nl','jp','jp'],'네덜란드령 동인도. 1942년 일본 점령.',refs.papua],
 ['수라바야',['nl','nl','jp','jp'],'네덜란드령 동인도. 1942년 일본 점령.',refs.papua],
 ['암본',['nl','nl','jp','jp'],'네덜란드령 동인도. 1942년 일본 점령.',refs.papua],
 ['발릭파판',['nl','nl','jp','jp'],'네덜란드령 동인도 유전. 1942년 1월 일본 통제.',refs.borneo],
 ['라바울',['au','au','jp','jp'],'호주 위임통치령. 1942년 1월 일본 점령 후 고립.',refs.pacific],
 ['마킨',['uk','uk','jp','us'],'영국령 길버트 제도. 일본 점령 후 1943년 11월 미군 통제.',refs.gilbert],
 ['타라와',['uk','uk','jp','us'],'영국령 길버트 제도. 1943년 11월 미군 통제.',refs.gilbert],
 ['과달카날',['uk','uk','us','us'],'영국령 솔로몬 제도. 1943년 1월 미군 주요 거점 확보, 섬 전체 전투는 2월까지 계속.',refs.pacific],
 ['트리폴리',['it','it','it','uk'],'1943년 1월 23일 추축군 철수. 1944년 1월 영국군 통제.',refs.africa],
 ['트론헤임',['no','de','de','de'],'1940년 4월 독일 점령.',refs.norway]
];
raw.push(...[...PORTS94,...PORTS95].map(p=>[p.name,p.owners,p.note,p.source]));
const years=[1939,1941,1943,1944],byPort=new Map(raw.map(([name,owners,note,source])=>[CITIES.findIndex(c=>c[0]===name),{name,owners,note,source}]));
if(byPort.has(-1)||byPort.size!==raw.length)throw Error('scenario historical port mismatch');
// Extra observations are independent from January history tables. Unlisted transitions are not inferred.
const july={
 1940:{'브레스트':['de',refs.brest],'트론헤임':['de',refs.norway],'베르겐':['de','https://history.state.gov/historicaldocuments/frus1940v01/d63'],'웨이크섬':['us',refs.wake],'마닐라':['us',refs.nz],'싱가포르':['uk',refs.nz],'라바울':['au',refs.pacific],'사이판':['jp',refs.saipan],'콰잘레인':['jp',refs.kwaj]},
 1942:{'브레스트':['de',refs.brest],'트론헤임':['de',refs.norway],'웨이크섬':['jp',refs.wake],'마닐라':['jp',refs.midway],'싱가포르':['jp',refs.midway],'라바울':['jp',refs.papua],'과달카날':['jp',refs.gudal],'바타비아':['jp',refs.midway],'수라바야':['jp',refs.midway],'암본':['jp',refs.papua],'발릭파판':['jp',refs.borneo],'사이판':['jp',refs.saipan],'콰잘레인':['jp',refs.kwaj]}
};
const onlyJuly=new Set(['브레스트','베르겐']);
for(const n of onlyJuly){const i=CITIES.findIndex(v=>v[0]===n);if(i>=0&&!byPort.has(i))byPort.set(i,{name:n,owners:[],note:n==='브레스트'?'1940년 6월 독일 점령.':'1940년 4월 독일군이 노르웨이 주요 항구에 진입.',source:n==='브레스트'?refs.brest:refs.norway})}
const observed=(i,y)=>{const r=byPort.get(i),j=years.indexOf(Number(y));if(!r)return null;const a=j>=0?[r.owners[j],r.source]:july[y]?.[r.name];return a?.[0]?{owner:a[0],source:a[1],record:r}:null};
const verified=(i,y)=>observed(i,y)?.owner??null;
const historicalMode=()=>$('historyMode').value==='guided'&&$('sd16Mode').value==='historic';
function applyStartingOwners(s,y){if(!historicalMode())return;const reserved=new Set(Object.values(HOMES));for(const [i] of byPort){const k=verified(i,y);if(k&&!reserved.has(i))s.cities[i].owner=k}}
const baseOwner=(i,y)=>{let k=CITIES[i][2];if(y===1939){if(i===45)k='uk';if(i===46||i===15)k='neutral'}if(y===1941){if(i===45)k='uk';if(i===15)k='neutral';if(i===4)k='jp'}if(y===1944){if([3,4,12,13,15].includes(i))k='us';if(i===40)k='uk'}return k};
const colors={own:'#f2ce83',ally:'#70b6a0',war:'#df866e',other:'#aab9c7',neutral:'#e0c068',unclaimed:'#697a83'};
const html=(tag,cls,txt)=>{const e=document.createElement(tag);if(cls)e.className=cls;if(txt!==undefined)e.textContent=txt;return e};
const panel=html('section','sd91Brief');panel.id='sd91Brief';panel.setAttribute('aria-label','시나리오 세계 정세');
const title=html('h3','sd91Title'),intro=html('p','sd91Intro'),modeNote=html('p','sd91Intro'),legend=html('div','sd91Legend'),map=svgEl('svg',{viewBox:'0 4 360 166',role:'img','aria-label':'역사적 항구 통제 및 외교 세계지도'}),mapWrap=html('div','sd91Map'),select=html('select'),detail=html('div','sd91Detail'),groups=html('div','sd91Groups');
mapWrap.append(map);map.append(svgEl('rect',{x:0,y:0,width:360,height:180,fill:'#183848'}),svgEl('path',{d:LAND.join(' '),fill:'#a89d7c',stroke:'#d6c6a0','stroke-width':'.18'}));
const gr=svgEl('g',{'aria-hidden':'true'}),rings=svgEl('g',{'aria-hidden':'true'});map.append(gr,rings);
const marks=CITIES.map((c,i)=>{const [lon,lat]=GEO[i]||[];if(!Number.isFinite(lon)||!Number.isFinite(lat))return null;const m=svgEl('circle',{cx:lon+180,cy:90-lat,r:byPort.has(i)?1.4:0.9,stroke:'#142d3a','stroke-width':'.25','data-sd91-port':i});m.append(svgEl('title'));gr.append(m);return m});
for(const [k,name] of Object.entries({own:'자국 통제',ally:'동맹',war:'교전',neutral:'중립',other:'그 외',unclaimed:'미확보'})){const item=html('span','');const dot=html('i','');dot.style.background=colors[k];item.append(dot,document.createTextNode(name));legend.append(item)}
legend.append(html('small','','큰 점: 역사 기록 기반 항구 및 명시적 작전 이용 모형 · 작은 점: 게임 기본 배치'));const regionalLegend=html('small','','금색 테두리: 주요 작전 항구 후보 · 흐린 점: 참가 예정국 외 항구');regionalLegend.hidden=true;legend.append(regionalLegend);
select.setAttribute('aria-label','시나리오 역사 항구');for(const [i,r] of byPort)select.add(new Option(r.name,String(i)));
let selected=String([...byPort.keys()][0]);select.value=selected;select.onchange=()=>{selected=select.value;background.open=true;paint()};
const faction=html('section','sd106Faction');faction.id='sd106Faction';faction.setAttribute('aria-label','세력 관계 미리보기');
const factionTitle=html('h4','sd106FactionTitle'),scopeLabel=html('label','sd106Scope'),scope=html('input');scope.type='checkbox';scope.checked=false;scope.id='sd106Scope';
scopeLabel.append(scope,document.createTextNode('참가 예정국만'));const groupBtns=html('div','sd106GroupBtns');groupBtns.setAttribute('role','group');groupBtns.setAttribute('aria-label','지도에서 강조할 세력');
const names={all:'전체',war:'교전',ally:'동맹',neutral:'중립',other:'그 외',own:'자국'};
let filter='all',previewKey='';
const buttons106=new Map();
for(const key of Object.keys(names)){
 const b=html('button','',names[key]);b.type='button';b.dataset.faction=key;
 b.addEventListener('click',()=>{filter=key;paint();if(key!=='all')window.sd98Map?.world()});
 buttons106.set(key,b);groupBtns.append(b);
}
scope.onchange=()=>paint();
const manualBar=html('div','sdParticipantsBar');
const manualButton=html('button','','참가국 직접 선택');manualButton.type='button';
const manualCount=html('small','','');manualCount.setAttribute('aria-live','polite');
const manualHelp=html('small','','지도 보기와 참가 여부는 별도입니다. 자국 포함 최소 2개국.');
manualBar.append(manualButton,manualCount,manualHelp);
function useParticipantSelection(next){
 manualNations01=next; if(next){scope.checked=false;$('size9').value='custom'}
 updateSetup9();setupPreview8();paint();
}
manualButton.onclick=()=>{
 const side=$('startSide').value;useParticipantSelection(manualNations01?null:[...pickNations9(side,+$('nationCount9').value)]);
 manualButton.focus();
};
groups.setAttribute('aria-live','polite');
faction.append(factionTitle,manualBar,scopeLabel,groupBtns,groups);faction.append(html('small','sd106FactionHelp','참가 예정국 → 주요 관련국 → 본토 인근 거점 순. 중립은 동맹·교전이 없는 게임 내 중립국형입니다.'));
const jumpGoals=html('button','sd106Jump','엔딩 조건 보기');jumpGoals.type='button';jumpGoals.onclick=()=>window.sd106Jump?.($('sd103CountryTitle')||$('sd98Overview'));
const background=html('details','sd106Background');background.append(html('summary','','역사 자료·지도 기준'),intro,modeNote,select,detail);panel.append(title,faction,mapWrap,legend,jumpGoals,background);$('countryPreview8').after(panel);
// Era labels are presentation only; IDs, sovereignty records and save values remain untouched.
window.sdPeriodNationName=(k,y=+$('startYear').value,month=scenarioMonth(y))=>{
 const era=Number(y)*100+month;
 if(k==='jp'&&era>=188902&&era<194705)return '일본제국';
 if(k==='th'&&era<193907)return '시암';
 if(k==='it'&&era>=186103&&era<194606)return '이탈리아 왕국';
 if(k==='cn'&&era>=191201&&era<194910)return '중화민국';
 if(k==='su'&&era>=192212&&era<199112)return '소련';
 if(k==='za'&&era>=191005&&era<196105)return '남아프리카 연방';
 return (SIDES[k]||k).replace(/ 해군$/,'');
};
const label=k=>sdPeriodNationName(k);
// The in-game ES seat does not model both civil-war factions. Use a neutral
// identification badge while two documented naval flags coexist.
const eraSVG=(body)=>'data:image/svg+xml,'+encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 60">'+body+'</svg>');
const esOverlap=eraSVG('<rect width="100" height="60" rx="4" fill="#233943"/><path d="M2 58L98 2" fill="none" stroke="#9a956f" stroke-width="2"/><text x="50" y="39" fill="#f8e0a4" font-size="22" font-family="sans-serif" font-weight="bold" text-anchor="middle">ES</text>');
// Original miniature silhouettes. The full historical drawings are linked,
// and the reduced heraldic details are not presented as official replicas.
const esRepublic=eraSVG(stripes(['#ad2138','#edc24b','#754376'])+'<path d="M43 23h14v11q0 5 -7 10q-7 -5 -7 -10z" fill="#a72032" stroke="#fff4da" stroke-width="1.2"/><path d="M46 22v-4h2v2h2v-2h2v2h2v-2h2v4m-9 5h8m-4 -4v9" fill="none" stroke="#fff4da" stroke-width="1.4"/>');
const esWar=eraSVG(stripes(['#a91c2e','#e9bd49','#e9bd49','#a91c2e'])+'<path fill="#222725" d="M48 21q-8 -6 -14 -7l3 7 -6 1 7 7 -5 3 9 5 8 6 8 -6 9 -5 -5 -3 7 -7 -6 -1 3 -7q-6 1 -14 7l-2 -4z"/><path d="M43 24h14v8q0 6 -7 10q-7 -4 -7 -10z" fill="#f0c66b" stroke="#b72b38" stroke-width="2"/><path d="M44 29h12m-6 -4v11" fill="none" stroke="#b72b38" stroke-width="2"/>');
const esRepublicSrc='https://www.boe.es/gazeta/dias/1931/04/28/pdfs/GMD-1931-118.pdf#page=3';
const esMilitarySrc='https://www.boe.es/gazeta/dias/1938/07/28/pdfs/BOE-1938-28.pdf';
window.sdEraEnsign=(k,y=+$('startYear').value,month=scenarioMonth(y))=>{
 const date=Number(y)*100+month,baseline={src:flagData[k]||flagData.neutral,kind:'baseline'};
 if(k==='es'){
  if(date<193904)return {src:esOverlap,kind:'civil-overlap',note:'내전기에는 공화파와 국민파가 다른 군함기를 썼습니다. 게임은 두 세력을 따로 두지 않아 지도에 어느 한쪽 기를 대표로 쓰지 않습니다.',variants:[['공화파 군함기',esRepublic,esRepublicSrc],['국민파 군함기',esWar,esMilitarySrc]]};
  return {src:esWar,kind:'naval-1938',note:'내전 이후에는 당시 군함기 문장을 넣은 적·황·적 도안을 표시합니다. 문장은 작은 화면에 맞춰 단순화했습니다.',variants:[['당시 군함기',esWar,esMilitarySrc]]};
 }
 if(k==='th')return {...baseline,note:(date<193906?'선택 시점의 국명은 시암입니다.':'선택 시점의 국명은 태국입니다.')+' 흰 코끼리 군함기는 국명 변경 전후에 같은 유형입니다.'};
 if(k==='it')return {...baseline,note:'이탈리아 왕국 해군의 도안입니다. 휴전과 진영 변화는 전후 공화국 해군기 채택과 구분합니다.'};
 if(k==='fr'&&date>=194007)return {...baseline,note:'자유프랑스 해군은 1940년 7월 창설 뒤 로렌 십자 선수기를 별도로 썼습니다. 게임은 자유프랑스와 비시를 별개 플레이 세력으로 나누지 않아 기본 선미기를 바꾸지 않습니다.'};
 return baseline;
};
window.sdEraEnsignPanel=(k,y)=>{
 const info=sdEraEnsign(k,y);if(!info.note)return null;
 const details=html('details','sdEraEnsignInfo');details.append(html('summary','','이 시기의 해군기'));
 details.append(html('p','',info.note));
 const art=html('div','sdEraEnsignVariants');
 for(const [label,src,url] of info.variants||[]){
   const item=html('figure','');const img=html('img','');img.src=src;img.alt=label+' 단순화 도안';
   const cap=html('figcaption',''),link=html('a','',label+' 원문');link.href=url;link.rel='noopener noreferrer';link.target='_blank';cap.append(link);item.append(img,cap);art.append(item);
 }
 if(art.childElementCount)details.append(art);
 return details;
};
window.sdBriefFactionKind=(side,k,pool,get)=>{
 const direct=get(side,k);if(direct==='ally'||direct==='war')return direct;
 const neutral=sd30SetupProfile(k,18,'normal')?.kind==='neutral'&&!pool.some(other=>other!==k&&['ally','war'].includes(get(k,other)));
 return neutral?'neutral':'other';
};
const operationalLabel=(i,k)=>PORTS95.some(p=>p.name===CITIES[i]?.[0])?'작전 이용 모형: '+label(k):label(k);
function paint(){
 const side=$('startSide').value,y=+$('startYear').value,sc=scenarios[y];if(!sc||!SIDES[side])return;
 const matrix=sd33Matrix(y*100+scenarioMonth(y));
 const rel=k=>k===side?'own':k==='neutral'?'unclaimed':sdBriefFactionKind(side,k,nations,(a,b)=>matrix[pair(a,b)]||'peace');
 title.textContent=startLabel104(y)+' · '+sc[0];intro.textContent=sc[1];
 modeNote.textContent=historicalMode()?'역사 모드: 검증 항구의 초기 통제권과 역사 외교를 적용합니다. 바스라·사이공은 주권이 아닌 군사·보급 이용을 게임 통제로 추상화합니다. 나머지 항구는 게임상 추정 배치이며 국가별 플레이 가능성을 보존합니다.':'역사 정세 참고 지도입니다. 균형 경쟁·동맹 경쟁·자유 대체역사의 실제 시작 배치는 달라집니다.';
 const extra=typeof EXPANSION93!=='undefined'?EXPANSION93[side]:null;if(extra?.caveat)modeNote.textContent+=' '+extra.caveat;
 const regional=window.sd92Regional,show=!!regional?.enabled(),participating=new Set(pickNations9(side,+$('nationCount9').value)),anchors=show?new Set(regional.anchorIds(side)):new Set();regionalLegend.hidden=!show;rings.replaceChildren();
 if(previewKey!==side+'|'+y){previewKey=side+'|'+y;filter='all'}
 const allowed=new Set(scope.checked?participating:nations);
 const owners=CITIES.map((_,i)=>verified(i,y)||baseOwner(i,y));
 const priority=new Map((regional?.profiles[side]?.[1]??[]).map((k,i)=>[k,i]));
 const home=HOMES[side],zone=Number.isInteger(home)?theaterOf(home):-1;
 const nearby=new Set(Number.isInteger(home)?EDGES.filter(e=>e.includes(home)).map(e=>e[0]===home?e[1]:e[0]):[]);
 const local=new Map(nations.map(k=>[k,[0,0,0]]));
 owners.forEach((k,i)=>{const v=local.get(k);if(!v)return;if(nearby.has(i))v[0]++;if(theaterOf(i)===zone)v[1]++;v[2]++});
 const ordered=nations.filter(k=>allowed.has(k)).sort((a,b)=>{
  const [aa,az,at]=local.get(a),[ba,bz,bt]=local.get(b);
  return Number(participating.has(b))-Number(participating.has(a))||(priority.get(a)??99)-(priority.get(b)??99)||ba-aa||bz-az||bt-at||label(a).localeCompare(label(b),'ko')||a.localeCompare(b);
 });
 const n=Object.fromEntries(['own','ally','war','neutral','other'].map(k=>[k,ordered.filter(x=>rel(x)===k)]));
 const counts={all:allowed.size,own:n.own.length,ally:n.ally.length,war:n.war.length,neutral:n.neutral.length,other:n.other.length};
 faction.dataset.mode=historicalMode()?'historical':'reference';
 factionTitle.textContent=label(side)+' 기준 · '+(historicalMode()?'시작 외교 예고':'역사 참고 (실제 진영 미확정)');
 for(const [k,b] of buttons106){b.textContent=names[k]+' '+counts[k];b.setAttribute('aria-pressed',String(filter===k));b.style.setProperty('--faction-color',colors[k]||'#d5c899')}
 const editable=Array.isArray(manualNations01);
 manualButton.textContent=editable?'자동 선정으로 돌아가기':'참가국 직접 선택';
 manualButton.setAttribute('aria-pressed',String(editable));
 manualCount.textContent=participating.size+'개국 '+(editable?'선택됨':'자동 선정');
 // All relation groups remain selectable in manual mode even if the map was filtered earlier.
 scopeLabel.hidden=editable;
 groups.replaceChildren();
 let displayed=filter==='all'?['war','ally','neutral','other']:[filter];
 for(const k of displayed){
  const line=html('div','sd106FactionLine');line.dataset.factionList=k;
  const header=html('b','',names[k]+' '+n[k].length+'국');header.style.color=colors[k];line.append(header);
  const members=html('div','sd106Members');members.dataset.editable=String(editable);
  if(!n[k].length)members.append(html('span','','없음'));
  for(const v of n[k]){
   const b=html('button','sdFactionNationLabel');b.type='button';b.dataset.factionNation=v;
   const flag=html('img','sdFactionEnsign');flag.alt='';flag.width=28;flag.height=18;
   const eraFlag=sdEraEnsign(v,y,scenarioMonth(y));flag.src=eraFlag.src;flag.dataset.ensign=eraFlag.kind;
   b.append(flag,html('span','',label(v)));b.setAttribute('aria-label',label(v)+' 항구 지도에서 보기');b.onclick=()=>window.sd98Map?.focusCountry(v);
   if(!editable){members.append(b);continue;}
   const row=html('div','sdParticipantRow'),pick=html('button','sdParticipantToggle',v===side?'자국':participating.has(v)?'✓ 참가 중':'참가하기');row.dataset.included=String(participating.has(v));
   pick.type='button';pick.dataset.participantToggle=v;pick.setAttribute('aria-pressed',String(participating.has(v)));
   pick.setAttribute('aria-label',label(v)+(participating.has(v)?' 참가 제외':' 참가 추가'));
   pick.disabled=v===side||(participating.size<=2&&participating.has(v));
   pick.onclick=()=>{
    const next=[...participating];useParticipantSelection(participating.has(v)?next.filter(x=>x!==v):[...next,v]);
    groups.querySelector('[data-participant-toggle="'+v+'"]')?.focus();
   };
   row.append(b,pick);members.append(row);
  }
  line.append(members);groups.append(line);
 }
 for(let i=0;i<marks.length;i++){
  const m=marks[i];if(!m)continue;
  const proof=observed(i,y),k=owners[i],r=rel(k);
  const included=allowed.has(k)||k==='neutral',highlight=filter==='all'||filter===r;
  m.setAttribute('r',proof?'1.4':'.9');m.setAttribute('fill',colors[r]||colors.neutral);
  m.setAttribute('opacity',included&&highlight?(proof?'1':'.78'):'.14');
  m.dataset.sd91Participant=String(included);m.dataset.factionMatched=String(highlight&&included);
  if(show&&included&&highlight&&anchors.has(i)){const ring=svgEl('circle',{cx:m.getAttribute('cx'),cy:m.getAttribute('cy'),r:'2.35',fill:'none',stroke:'#f2ce83','stroke-width':'.48','data-sd91-anchor':i});rings.append(ring)}
  m.setAttribute('stroke-width',String(i)===selected?'.75':'.25');m.setAttribute('stroke',String(i)===selected?'#fff4cc':'#142d3a');m.querySelector('title').textContent=CITIES[i][0]+' · '+operationalLabel(i,k)+' · '+(names[r]||'미확보')+(proof?' · 역사 기록 기반':' · 게임 기본 배치');m.setAttribute('data-owner',k);m.setAttribute('data-relation',r)
 }
 const i=Number(selected),r=byPort.get(i),obs=observed(i,y);detail.replaceChildren();if(r){detail.append(html('b','',r.name+' · '+(obs?operationalLabel(i,obs.owner):'이 시작점 미검증')),html('p','',obs?(y===1942&&r.name==='과달카날'?'7월 1일 일본군이 통제 중인 것으로 표시합니다. 미군 상륙은 8월입니다.':r.note):'검증되지 않은 항구는 지도에서 게임 기본 배치로 구분합니다.'));const a=html('a','','역사 기록 출처');a.href=obs?.source??r.source;a.target='_blank';a.rel='noopener noreferrer';detail.append(a)}
}
const old=setupPreview8;setupPreview8=function(...a){const r=old(...a);paint();return r};
const setupScale106=updateSetup9;updateSetup9=function(...a){const result=setupScale106(...a);paint();return result};
for(const id of ['startYear','startSide','historyMode','sd16Mode','nationCount9','portCount9','size9','nationSelectMode01','sd92Regional'])$(id)?.addEventListener('change',paint);
for(const opt of $('startYear').options){const s=scenarios[+opt.value];if(s){const y=opt.value;opt.value=y;opt.textContent=startLabel104(y)+' · '+s[0]}}
const style=html('style');style.textContent=`
.sdFactionNationLabel{display:inline-flex!important;align-items:center;gap:6px;min-width:0}.sdFactionEnsign{object-fit:contain;flex:none;max-width:23px}.sdFactionNationLabel span{word-break:keep-all}.sdParticipantsBar,.sdParticipantRow{display:flex;gap:6px;flex-wrap:wrap;align-items:center}.sdParticipantsBar{margin:6px 0}.sdParticipantsBar small:last-child{flex:0 0 100%}.sdParticipantRow button,.sdParticipantsBar button{min-height:44px}.sdParticipantToggle[aria-pressed=true]{border-color:#e1be7d}.sd106Scope[hidden]{display:none!important}.sd106Background>summary{min-height:44px;cursor:pointer;align-content:center;color:#f3d59a}.sd106FactionHelp{font-size:11px;color:#cfdfdb}
.sd91Brief{margin:8px 0;padding:9px;border:1px solid #b5a078;background:#203c48;color:#f3e6cb;min-width:0}.sd91Title{font-size:16px;color:#f3d59a;margin:0 0 4px}.sd91Intro{font-size:12px;line-height:1.45;margin:4px 0;color:#e3dfcf}.sd91Map{border:1px solid #a69a7d;background:#183848;overflow:hidden}.sd91Map svg{display:block;width:100%;height:auto;max-height:310px}.sd91Legend{display:flex;gap:5px 10px;flex-wrap:wrap;align-items:center;margin:6px 0;font-size:11px}.sd91Legend span{display:flex;gap:4px;align-items:center}.sd91Legend i{width:11px;height:11px;border:1px solid #d6c9ad;border-radius:50%} .sd91Legend small{width:100%;font-size:11px}.sd91Legend small[hidden]{display:none!important}.sd91Brief select{width:100%;min-height:44px;font-size:13px}.sd91Detail{padding:5px;border:1px solid #6e827c;margin-top:4px}.sd91Detail p,.sd91Groups p{font-size:12px;line-height:1.45;margin:3px 0}.sd91Detail a{font-size:11px;color:#efd69f}.sd91Groups p{overflow-wrap:anywhere}
@media(max-width:620px){.sd91Brief{padding:6px}.sd91Map svg{min-height:110px}.sd91Title{font-size:14px}}
`;document.head.append(style);
window.sd91Scenario={verified,observed,applyStartingOwners,records:()=>[...byPort].map(([i,r])=>({i,...r})),scenarios,paint};paint();
/* Campaign selection: geographic sectors are display filters, not gameplay restrictions.
   Preserve all original option values, button handlers and save rules. */
(()=>{
const dialog=$('setup8'),grid=$('countryGrid8'),side=$('startSide'),year=$('startYear'),goal=$('goal'),fields=$('fields8');
const el=(tag,id,text)=>{const e=document.createElement(tag);if(id)e.id=id;if(text)e.textContent=text;return e};
const sectors=[
 ['asia','동아시아·동남아시아',['jp','cn','th']],
 ['pacific','오세아니아',['au','nz']],
 ['america','북·남아메리카',['us','ca','br','ar','cl']],
 ['atlantic','서유럽·북대서양',['uk','de','fr','nl','no','dk']],
 ['baltic','발트해·동유럽',['su','pl','fi','se','ro']],
 ['med','지중해·아프리카',['it','gr','tr','es','pt','za']]
];
const assigned=new Set(sectors.flatMap(a=>a[2]));
const others=nations.filter(k=>!assigned.has(k));if(others.length)sectors.push(['other','기타 권역',others]);
const sectorOf=k=>sectors.find(s=>s[2].includes(k))?.[0]||sectors[0][0];
let current=sectorOf(side.value),lastSide=side.value,view='regional';
const wizard=el('section','sd98Choice');wizard.setAttribute('aria-label','캠페인 기본 선택');
const stage=(id,title)=>{const block=el('section',id);block.append(el('h3','',title));wizard.append(block);return block};
const first=stage('sd98YearStage','01 · 캠페인 시작 시점'),yearsBar=el('div','sd98Years');const backing=year.closest('label')||year;backing.classList.add('sd104Backing');backing.setAttribute('aria-hidden','true');year.tabIndex=-1;first.append(backing,yearsBar);yearsBar.setAttribute('role','group');yearsBar.setAttribute('aria-label','시작 연·월 선택');
year.setAttribute('aria-label','시작 연도');
const yearButtons=[...year.options].map(o=>{const b=el('button','');b.type='button';b.dataset.year=o.value;const n=el('b','',startLabel104(o.value)),caption=el('small','',(window.sd91Scenario.scenarios[+o.value]||[])[0]||o.textContent);b.append(n,caption);b.addEventListener('click',()=>{if(year.value!==o.value){year.value=o.value;year.dispatchEvent(new Event('change',{bubbles:true}))}sync()});yearsBar.append(b);return b});
const second=stage('sd98SectorStage','02 · 권역 선택'),sectorBar=el('div','sd98Sectors');sectorBar.setAttribute('role','group');sectorBar.setAttribute('aria-label','국가의 주 활동 권역');second.append(sectorBar);
const third=stage('sd98NationStage','03 · 플레이 국가'),summary=el('p','sd98Selection');summary.setAttribute('aria-live','polite');
const countryLabel=side.closest('label');if(countryLabel){countryLabel.firstChild.textContent='전체 국가 목록 (직접 선택)';third.append(countryLabel)}else third.append(side);
third.append(summary,grid);
const buttons=sectors.map(([key,title,keys])=>{const b=el('button','',title+' ('+keys.filter(k=>nations.includes(k)).length+')');b.type='button';b.dataset.sector=key;b.addEventListener('click',()=>{current=key;sync(false)});sectorBar.append(b);return b});
const anchor=dialog.querySelector('p.muted');if(anchor){anchor.textContent='시작 연·월 카드와 주 활동 권역을 선택한 뒤 국가·목표·정세를 확인하십시오. 권역은 국가 선택을 돕는 분류입니다.';anchor.after(wizard)}else dialog.prepend(wizard);
const overview=el('section','sd98Overview');overview.append(el('h3','','04 · 플레이 국가 및 엔딩 목표'),$('countryPreview8'));
const goalLabel=goal.closest('label');if(goalLabel)overview.append(goalLabel);else overview.append(goal);
const goalPreview=$('sd30Preview');if(goalPreview&&!overview.contains(goalPreview))overview.append(goalPreview);
wizard.after(overview);
// The authoritative scenario map is directly below the ending goals, before advanced settings.
const brief=$('sd91Brief'),mapWrap=brief?.querySelector('.sd91Map'),map=mapWrap?.querySelector('svg');
if(brief){
 const deck=el('div','sd106BriefDeck');overview.before(deck);deck.append(overview,brief);
 const jump=el('button','sd106MapJump','세력·지도 바로 보기');jump.type='button';jump.addEventListener('click',()=>window.sd106Jump?.($('sd106Faction')));overview.querySelector('h3')?.after(jump);
 window.sd106Jump=target=>{if(!target)return;target.tabIndex=-1;target.focus({preventScroll:true});target.scrollIntoView({block:'start',behavior:'instant'})};
}
if(map){
 const controls=el('div','sd98MapControls');controls.setAttribute('role','group');controls.setAttribute('aria-label','지도 범위');
 const regional=el('button','sd98LocalMap','플레이 국가 주변'),world=el('button','sd98WorldMap','세계 전체'),zoomIn=el('button','sd98MapIn','＋ 확대'),zoomOut=el('button','sd98MapOut','− 축소');
 for(const b of [regional,world,zoomIn,zoomOut]){b.type='button';controls.append(b)}
 mapWrap.after(controls);
 const help=el('p','sd98MapHint','플레이 국가 주변을 확대합니다. 지도에서 역사 항구를 누르면 아래 기록을 확인할 수 있습니다.');controls.after(help);
 const historyPort=brief.querySelector('select[aria-label="시나리오 역사 항구"]');
 const seaRect=map.querySelector('rect'),coast=map.querySelector('path');
 const mapDefs=svgEl('defs'),seaTone=svgEl('linearGradient',{id:'sd98PreviewOcean',x1:0,y1:0,x2:0,y2:1});
 seaTone.append(svgEl('stop',{offset:'0%','stop-color':'#386576'}),svgEl('stop',{offset:'100%','stop-color':'#142f46'}));mapDefs.append(seaTone);map.prepend(mapDefs);
 seaRect?.setAttribute('fill','url(#sd98PreviewOcean)');
 let reliefReady=false;
 const installRelief=()=>{if(reliefReady||!coast||!window.sd80Art?.terrainTexture)return;const pattern=svgEl('pattern',{id:'sd98PreviewRelief',width:360,height:180,patternUnits:'userSpaceOnUse'});pattern.append(svgEl('image',{href:sd80Art.terrainTexture(),width:360,height:180}));mapDefs.append(pattern);coast.setAttribute('fill','url(#sd98PreviewRelief)');reliefReady=true};
 // Inspect a recorded historical port by tapping the nearest visible dot.
 // This only changes the preview selection, never the campaign/save.
 map.addEventListener('click',e=>{if(!historyPort)return;const ctm=map.getScreenCTM();if(!ctm)return;const allowed=new Set([...historyPort.options].map(o=>o.value));let best=null,distance=14;for(const dot of map.querySelectorAll('[data-sd91-port]')){const id=dot.dataset.sd91Port;if(!allowed.has(id)||+dot.getAttribute('opacity')<.5)continue;const pt=map.createSVGPoint();pt.x=+dot.getAttribute('cx');pt.y=+dot.getAttribute('cy');const q=pt.matrixTransform(ctm),d=Math.hypot(e.clientX-q.x,e.clientY-q.y);if(d<distance){best=id;distance=d}}if(best!==null){historyPort.value=best;historyPort.dispatchEvent(new Event('change',{bubbles:true}))}});
 historyPort?.addEventListener('change',()=>mapPaint());
 const svgNS='http://www.w3.org/2000/svg';const labelLayer=document.createElementNS(svgNS,'g');labelLayer.id='sd98MapLabels';labelLayer.setAttribute('pointer-events','none');map.append(labelLayer);
 let factor=1,customCenter=null;
 let focusSide=null;
 const base=()=>{if(view==='world')return [0,4,360,166];const i=HOMES[focusSide||side.value],q=GEO[i];if(!q||!q.every(Number.isFinite))return [0,4,360,166];const width=86,height=67;return [Math.max(0,Math.min(360-width,q[0]+180-width/2)),Math.max(0,Math.min(180-height,90-q[1]-height/2)),width,height]};
 const bounds=()=>{const [x,y,w,h]=base(),ww=Math.min(360,w*factor),hh=Math.min(180,h*factor),center=customCenter||[x+w/2,y+h/2];return [Math.max(0,Math.min(360-ww,center[0]-ww/2)),Math.max(0,Math.min(180-hh,center[1]-hh/2)),ww,hh]};
 function mapPaint(){
  help.textContent=focusSide?sdPeriodNationName(focusSide,year.value)+' 항구를 보는 중. 플레이 국가는 바뀌지 않습니다.':'지도 점을 누르면 확인된 역사 항구 기록을 볼 수 있습니다.';
  const [x,y,w,h]=bounds();map.setAttribute('viewBox',[x,y,w,h].join(' '));
  regional.setAttribute('aria-pressed',String(view==='regional'&&!focusSide));world.setAttribute('aria-pressed',String(view==='world'));zoomIn.disabled=factor<=.45;zoomOut.disabled=factor>=2;
  // Marker size tracks the viewport rather than geographical units.
  const box=map.getBoundingClientRect(),unit=Math.max(w/Math.max(260,box.width||320),h/Math.max(220,box.height||260));if(box.width>0&&box.height>0)installRelief();coast?.setAttribute('stroke-width',String(unit*.7));
  for(const m of map.querySelectorAll('[data-sd91-port]')){const own=m.dataset.relation==='own',chosen=m.dataset.sd91Port===historyPort?.value;m.setAttribute('r',String((chosen?5.3:own?4.1:view==='world'?1.9:2.8)*unit));m.setAttribute('stroke-width',String((chosen?1.3:own ? .8 : .45)*unit));m.setAttribute('stroke',chosen?'#fff4cc':own?'#fff1bb':'#142d3a')}
  for(const ring of map.querySelectorAll('[data-sd91-anchor]')){ring.setAttribute('r',String(5.1*unit));ring.setAttribute('stroke-width',String(.65*unit))}
  labelLayer.replaceChildren();
  if(view==='regional'||factor<1){
   const active=focusSide||side.value,home=HOMES[active],candidates=[home,...(window.sd92Regional?.anchorIds(active)||[])].filter(Number.isInteger),used=[];
   for(const i of [...new Set(candidates)]){const m=map.querySelector('[data-sd91-port="'+i+'"]');if(!m)continue;const a=+m.getAttribute('cx'),b=+m.getAttribute('cy');if(a<x+2*unit||a>x+w-10*unit||b<y+5*unit||b>y+h-2*unit||used.some(([u,v])=>Math.abs(u-a)<48*unit&&Math.abs(v-b)<13*unit))continue;used.push([a,b]);const t=document.createElementNS(svgNS,'text');t.setAttribute('x',a+5*unit);t.setAttribute('y',b-4*unit);t.setAttribute('font-size',String(12*unit));t.setAttribute('fill','#fff1ce');t.setAttribute('stroke','#142d3a');t.setAttribute('stroke-width',String(2.2*unit));t.setAttribute('paint-order','stroke');t.textContent=CITIES[i][0];labelLayer.append(t)}
  }
 }
 const resetView=(v,k=null)=>{view=v;factor=1;customCenter=null;focusSide=k;mapPaint()};
 regional.onclick=()=>resetView('regional');world.onclick=()=>resetView('world');
 zoomIn.onclick=()=>{factor=Math.max(.45,factor*.72);mapPaint()};zoomOut.onclick=()=>{factor=Math.min(2,factor/ .72);mapPaint()};
 // Explicit arrow controls also work on narrow touch screens without blocking page scroll.
 const pan=el('div','sd98MapPan');pan.setAttribute('role','group');pan.setAttribute('aria-label','지도 이동');
 for(const [label,dx,dy] of [['←',-1,0],['↑',0,-1],['↓',0,1],['→',1,0]]){const b=el('button','',label);b.type='button';b.setAttribute('aria-label','지도 '+({'←':'왼쪽','↑':'위','↓':'아래','→':'오른쪽'}[label])+' 이동');b.onclick=()=>{const [x,y,w,h]=bounds();customCenter=[x+w/2+dx*w*.23,y+h/2+dy*h*.23];mapPaint()};pan.append(b)}controls.append(pan);
 const scenario=window.sd91Scenario,oldPaint=scenario.paint;scenario.paint=function(...args){const result=oldPaint(...args);mapPaint();return result};
 // Existing scenario change listeners captured the original paint; repaint after them.
 for(const id of ['startYear','startSide','historyMode','sd16Mode','nationCount9','goal','size9'])$(id)?.addEventListener('change',mapPaint);
 if(typeof ResizeObserver==='function')new ResizeObserver(()=>mapPaint()).observe(map);
 window.sd98Map={paint:mapPaint,reset:()=>resetView('regional'),world:()=>resetView('world'),focusCountry:k=>resetView('regional',k),bounds};
}
function sync(follow=true){
 if(follow&&lastSide!==side.value){current=sectorOf(side.value);lastSide=side.value;window.sd98Map?.reset()}
 const keys=new Set(sectors.find(s=>s[0]===current)?.[2]||[]);
 for(const b of grid.querySelectorAll('[data-country8]')){
  b.hidden=!keys.has(b.dataset.country8);
  const label=sdPeriodNationName(b.dataset.country8,year.value);
  let name=b.querySelector('[data-era-nation]');
  if(!name){const raw=[...b.childNodes].find(n=>n.nodeType===3&&n.textContent.trim());name=el('span','','');name.dataset.eraNation='';if(raw)raw.replaceWith(name);else b.append(name)}
  if(name.textContent!==label)name.textContent=label;
  const img=b.querySelector('img'),ensign=sdEraEnsign(b.dataset.country8,year.value);
  if(img&&img.getAttribute('src')!==ensign.src){img.src=ensign.src;img.alt='';}
  b.dataset.ensign=ensign.kind;

 }
 for(const b of buttons){const active=b.dataset.sector===current;b.setAttribute('aria-pressed',String(active));b.classList.toggle('selected',active)}
 for(const b of yearButtons){const active=b.dataset.year===year.value;b.setAttribute('aria-pressed',String(active));b.classList.toggle('selected',active)}
 summary.textContent='현재 선택: '+sdPeriodNationName(side.value,year.value)+' · '+startLabel104(year.value)+' / 이 권역 '+keys.size+'개국';
 window.sd98Map?.paint();window.sd103Brief?.paint(current)
}
const oldPreview=setupPreview8;setupPreview8=function(...a){const r=oldPreview(...a);sync();return r};
for(const id of ['startSide','startYear','goal','historyMode','sd16Mode','nationCount9','size9'])$(id)?.addEventListener('change',()=>sync());
grid.addEventListener('click',e=>{sync();if(e.target.closest('[data-country8]'))window.sd103Brief?.reveal()});
const css=el('style','sd98CampaignStyle');css.textContent=`
#setup8 #sd106BriefDeck{display:grid;align-items:start;min-width:0;gap:8px}
#setup8 #sd106BriefDeck #sd91Brief{margin:0}
#setup8 #sd106Faction{border:1px solid #9a986d;background:#142f3d;padding:7px;margin:8px 0;scroll-margin-top:12px;min-width:0}
#setup8 .sd106FactionTitle{margin:0 0 4px!important;color:#f2deb2;font-size:14px!important}
#setup8 .sd106Scope{display:flex;align-items:center;min-height:44px;gap:5px;font-size:12px}
#setup8 .sdEraEnsignInfo{margin-top:8px;padding:0 6px 5px;border:1px solid #617a78;background:#172e39}
#setup8 .sdEraEnsignInfo summary{min-height:44px;align-content:center;color:#f2d59f;cursor:pointer;font-size:13px}
#setup8 .sdEraEnsignVariants{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:8px;margin-top:5px}
#setup8 .sdEraEnsignVariants figure{margin:0;min-width:0}
#setup8 .sdEraEnsignVariants img{display:block;width:min(100%,100px);height:auto}
#setup8 .sdEraEnsignVariants a{display:inline-block;font-size:12px;line-height:1.35;min-height:44px;align-content:center;color:#f4dda8}
#setup8 .sd106Scope input{width:17px;height:17px;margin:0}
#setup8 .sd106GroupBtns{display:grid;grid-template-columns:repeat(6,minmax(0,1fr));gap:4px}
#setup8 .sd106GroupBtns button{min-height:44px;padding:4px 2px;font-size:12px;white-space:normal;border-bottom:3px solid var(--faction-color);background:#203c48;color:#eaf0df}
#setup8 .sd106GroupBtns button[aria-pressed=true]{background:#614d31!important;border-color:#e0c589!important;color:#fff2ce!important}
#setup8 .sd106FactionLine{display:flex;align-items:flex-start;gap:5px;padding:5px 0 0}
#setup8 .sd106FactionLine>b{min-width:63px;padding-top:11px;font-size:12px}
#setup8 .sd106Members{display:flex;flex:1;min-width:0;flex-wrap:wrap;gap:4px}
#setup8 .sd106Members button{min-height:44px;padding:5px 7px;font-size:12px;overflow-wrap:anywhere;color:#eef1e3;background:#274550}
#setup8 .sd106Members span{font-size:12px;padding:11px}
#setup8 .sd106SwipeNote{display:none;color:#e0e6db;margin:3px 0;font-size:11px}
@media(max-width:760px){#setup8 .sd106SwipeNote{display:block}}
#setup8 .sd106Jump,#setup8 #sd106MapJump{min-height:44px;background:#665236;color:#fff0c9;border:1px solid #b2a277;font-size:13px}
#setup8 #sd91Brief #sdHistoricalBriefing{margin-top:8px;padding:6px}
@media(min-width:1000px){#setup8 #sd106BriefDeck{grid-template-columns:minmax(210px,.8fr) minmax(340px,1.2fr)}}
@media(max-width:760px){#setup8 .sd106FactionLine>b{min-width:57px}#setup8 .sd106Members button{padding:5px 6px}}


#setup8 #sd98Choice,#setup8 #sd98Overview{display:grid;gap:8px;min-width:0}
#setup8 #sd98Choice>section,#setup8 #sd98Overview{border:1px solid #9b9c86;background:#203b48;padding:9px}
#setup8 #sd98Choice h3,#setup8 #sd98Overview h3{color:#f4d8a2;font-size:15px;margin:0 0 6px}
#setup8 #sd98YearStage .sd104Backing{position:absolute!important;width:1px;height:1px;overflow:hidden;clip-path:inset(50%);pointer-events:none;margin:0;padding:0}
#setup8 #sd98Years,#setup8 #sd98Sectors{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:5px}
#setup8 #sd98Years,#setup8 #sd98Sectors{grid-template-columns:repeat(3,minmax(0,1fr))}
#setup8 #sd98Choice button{min-height:44px;white-space:normal;overflow-wrap:anywhere}
#setup8 #sd98Years button{display:grid;gap:3px;text-align:left;padding:8px}
#setup8 #sd98Years small{font-size:11px;line-height:1.3;color:inherit}
#setup8 #sd98Years button[aria-pressed=true],#setup8 #sd98Sectors button[aria-pressed=true],#sd98MapControls button[aria-pressed=true]{background:#80663c!important;border-color:#f2d5a0!important;color:#fff4d9!important;outline:1px solid #f2d5a0}
#setup8 #sd98Choice label,#setup8 #sd98Overview label{display:grid;gap:4px;font-size:12px;color:#e2e0d3}
#setup8 #sd98Choice select,#setup8 #sd98Overview select{width:100%;max-width:100%;min-height:44px}
#setup8 #sd98Selection{margin:6px 0;font-size:12px;color:#f1d7a3}
#setup8 #countryGrid8{grid-template-columns:repeat(4,minmax(0,1fr));margin:4px 0}
#setup8 #countryGrid8 button[hidden]{display:none!important}
#setup8 #sd30Preview{margin:0;padding:8px}
#setup8 #sd30Preview b{font-size:15px}
#setup8 #sd30Preview small{font-size:12px;line-height:1.5}
#setup8 #sd98MapControls{display:flex;flex-wrap:wrap;gap:5px;margin:7px 0}
#setup8 #sd98MapControls button{min-height:44px;padding:5px 9px;font-size:12px}
#setup8 #sd98MapPan{display:flex;gap:4px;flex-wrap:wrap}
#setup8 #sd98MapPan button{min-width:44px}
#setup8 #sd98MapHint{font-size:12px;color:#e6e2ce;margin:3px 0 6px}
#setup8 .sd91Map svg{width:100%;height:clamp(250px,42vw,390px);max-height:none;display:block;background:#183848}
#setup8 .sd91Map{overflow:hidden}
#setup8 #setupActions8{position:sticky;bottom:0;background:#182f3df5;padding:7px 0;z-index:4;border-top:1px solid #9b9c86}
#setup8 #setupActions8 button{min-height:44px}
/* Keep the start action from covering historical port touch targets on small screens. */
@media(max-width:620px),(max-height:540px){#setup8 #setupActions8{position:static}}
@media(max-width:620px){#setup8{width:calc(100% - 10px)!important;max-width:calc(100% - 10px)!important;padding:8px!important;max-height:94dvh!important}
#setup8 #sd98Years,#setup8 #sd98Sectors{grid-template-columns:repeat(2,minmax(0,1fr))}
#setup8 #countryGrid8{grid-template-columns:repeat(3,minmax(0,1fr))}
#setup8 .sd91Map svg{height:clamp(240px,76vw,350px)}
#setup8 #sd98MapControls>button{flex:1 1 42%}
#setup8 #sd98MapPan{width:100%;justify-content:space-between}
#setup8 #sd98MapPan button{flex:1}
#setup8 #sd98Choice>section,#setup8 #sd98Overview{padding:6px}
#setup8 #setupActions8 button{flex:1}}
`;document.head.append(css);
window.sd98Campaign={sectors:()=>sectors.map(([key,title,keys])=>({key,title,keys:[...keys]})),sync};sync();
})();

})();

(()=>{
const style=document.createElement('style');
style.textContent=`
#setup8 .sd106Members .sdFactionNationLabel{font-size:14px;color:#f3f0df;font-weight:700}
#setup8 .sd106Members .sdFactionNationLabel span{padding:0;font-size:inherit;line-height:1.25;word-break:keep-all;overflow-wrap:anywhere}
#setup8 .sdFactionEnsign{width:28px;height:18px;max-width:28px;object-fit:contain;flex:none}
#setup8 .sd106Members[data-editable=true]{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,210px),1fr));gap:6px}
#setup8 .sdParticipantRow{display:grid;grid-template-columns:minmax(0,1fr) 80px;gap:6px;min-width:0;padding:3px;border:1px solid #59757b;border-radius:4px;background:#1c3541}
#setup8 .sdParticipantRow[data-included=true]{border-color:#7ba592;background:#244439}
#setup8 .sdParticipantRow .sdFactionNationLabel{justify-content:flex-start;text-align:left;min-height:44px;background:transparent;border-color:transparent}
#setup8 .sdParticipantToggle{width:100%;white-space:nowrap;font-size:12px}
#setup8 .sdParticipantToggle[aria-pressed=true]{background:#3b5c4c;border-color:#a2cbb2;color:#f5fff4}
#setup8 .sd106Faction button:focus-visible{outline:2px solid #f3d185;outline-offset:1px}
@media(max-width:560px){#setup8 .sd106GroupBtns{grid-template-columns:repeat(3,minmax(0,1fr))}#setup8 .sd106FactionLine{flex-direction:column;align-items:stretch}#setup8 .sd106Members[data-editable=true]{grid-template-columns:1fr}}
@media (pointer:fine) and (min-width:721px){
 #setup8 .sd106GroupBtns button,#setup8 .sdParticipantsBar button,#setup8 .sd106Members button,#setup8 .sdParticipantRow .sdFactionNationLabel{min-height:34px;padding-block:3px}
 #setup8 .sdParticipantsBar{margin-block:4px;gap:4px 8px}
 #setup8 .sd106Members[data-editable=true]{gap:4px}
 #setup8 .sdParticipantRow{padding:2px;gap:4px}
}
@media (pointer:coarse), (max-width:720px){
 #setup8 .sdParticipantRow{padding:0 3px;gap:4px}
 #setup8 .sd106Members[data-editable=true]{gap:4px}
}
`;document.head.append(style);
})();
