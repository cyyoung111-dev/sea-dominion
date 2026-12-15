/* Campaign briefing: historical January snapshots, not modern borders.
   Verified anchor corrections are shared by the preview and historical guided fresh().
   Other ports retain the game baseline; no forced changes during play. */
(()=>{
const scenarios={
1939:['전운이 감도는 바다','유럽 전쟁 발발 이전. 중일전쟁은 진행 중이며 주요국의 외교 선택 폭이 넓습니다.'],
1941:['폭풍 전야','유럽 전쟁이 확대된 시기. 미국과 일본은 1월 기준 아직 교전국이 아닙니다.'],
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
const verified=(i,y)=>{const r=byPort.get(i),j=years.indexOf(Number(y));return r&&j>=0?r.owners[j]:null};
const historicalMode=()=>$('historyMode').value==='guided'&&$('sd16Mode').value==='historic';
function applyStartingOwners(s,y){if(!historicalMode())return;const reserved=new Set(Object.values(HOMES));for(const [i] of byPort){const k=verified(i,y);if(k&&!reserved.has(i))s.cities[i].owner=k}}
const baseOwner=(i,y)=>{let k=CITIES[i][2];if(y===1939){if(i===45)k='uk';if(i===46||i===15)k='neutral'}if(y===1941){if(i===45)k='uk';if(i===15)k='neutral';if(i===4)k='jp'}if(y===1944){if([3,4,12,13,15].includes(i))k='us';if(i===40)k='uk'}return k};
const colors={own:'#f2ce83',ally:'#70b6a0',war:'#df866e',peace:'#aab9c7',neutral:'#7f898c'};
const html=(tag,cls,txt)=>{const e=document.createElement(tag);if(cls)e.className=cls;if(txt!==undefined)e.textContent=txt;return e};
const panel=html('section','sd91Brief');panel.id='sd91Brief';panel.setAttribute('aria-label','시나리오 세계 정세');
const title=html('h3','sd91Title'),intro=html('p','sd91Intro'),modeNote=html('p','sd91Intro'),legend=html('div','sd91Legend'),map=svgEl('svg',{viewBox:'0 4 360 166',role:'img','aria-label':'역사적 항구 통제 및 외교 세계지도'}),mapWrap=html('div','sd91Map'),select=html('select'),detail=html('div','sd91Detail'),groups=html('div','sd91Groups');
mapWrap.append(map);map.append(svgEl('rect',{x:0,y:0,width:360,height:180,fill:'#183848'}),svgEl('path',{d:LAND.join(' '),fill:'#a89d7c',stroke:'#d6c6a0','stroke-width':'.18'}));
const gr=svgEl('g',{'aria-hidden':'true'}),rings=svgEl('g',{'aria-hidden':'true'});map.append(gr,rings);
const marks=CITIES.map((c,i)=>{const [lon,lat]=GEO[i]||[];if(!Number.isFinite(lon)||!Number.isFinite(lat))return null;const m=svgEl('circle',{cx:lon+180,cy:90-lat,r:byPort.has(i)?1.4:0.9,stroke:'#142d3a','stroke-width':'.25','data-sd91-port':i});m.append(svgEl('title'));gr.append(m);return m});
for(const [k,name] of Object.entries({own:'자국 통제',ally:'동맹',war:'교전',peace:'평화·중립 관계',neutral:'미확보'})){const item=html('span','');const dot=html('i','');dot.style.background=colors[k];item.append(dot,document.createTextNode(name));legend.append(item)}
legend.append(html('small','','큰 점: 역사 기록 기반 항구 및 명시적 작전 이용 모형 · 작은 점: 게임 기본 배치'));const regionalLegend=html('small','','금색 테두리: 주요 작전 항구 후보 · 흐린 점: 참가 예정국 외 항구');regionalLegend.hidden=true;legend.append(regionalLegend);
select.setAttribute('aria-label','시나리오 역사 항구');for(const [i,r] of byPort)select.add(new Option(r.name,String(i)));
let selected=String([...byPort.keys()][0]);select.value=selected;select.onchange=()=>{selected=select.value;paint()};
const details=html('details','sd91Details');details.append(html('summary','','외교 관계 국가별 상세'),groups);details.open=false;
panel.append(title,intro,modeNote,mapWrap,legend,select,detail,details);$('countryPreview8').after(panel);
const label=k=>(SIDES[k]||k).replace(' 해군','');
const operationalLabel=(i,k)=>PORTS95.some(p=>p.name===CITIES[i]?.[0])?'작전 이용 모형: '+label(k):label(k);
function paint(){
 const side=$('startSide').value,y=+$('startYear').value,sc=scenarios[y];if(!sc||!SIDES[side])return;
 const matrix=sd33Matrix(y*100+1),rel=k=>k===side?'own':k==='neutral'?'neutral':matrix[pair(side,k)]||'peace';
 title.textContent=y+'년 1월 · '+sc[0];intro.textContent=sc[1];
 modeNote.textContent=historicalMode()?'역사 모드: 검증 항구의 초기 통제권과 역사 외교를 적용합니다. 바스라·사이공은 주권이 아닌 군사·보급 이용을 게임 통제로 추상화합니다. 나머지 항구는 게임상 추정 배치이며 국가별 플레이 가능성을 보존합니다.':'역사 정세 참고 지도입니다. 균형 경쟁·동맹 경쟁·자유 대체역사의 실제 시작 배치는 달라집니다.';
 const extra=typeof EXPANSION93!=='undefined'?EXPANSION93[side]:null;if(extra?.caveat)modeNote.textContent+=' '+extra.caveat;
 const regional=window.sd92Regional,show=!!regional?.enabled(),participants=show?new Set(pickNations9(side,+$('nationCount9').value)):null,anchors=show?new Set(regional.anchorIds(side)):new Set();regionalLegend.hidden=!show;rings.replaceChildren();
 for(let i=0;i<marks.length;i++){const m=marks[i];if(!m)continue;const k=verified(i,y)||baseOwner(i,y),r=rel(k);m.setAttribute('fill',colors[r]||colors.neutral);const included=!show||participants.has(k)||k==='neutral';m.setAttribute('opacity',included?(byPort.has(i)?'1':'.75'):'.16');m.dataset.sd91Participant=String(included);if(show&&included&&anchors.has(i)){const ring=svgEl('circle',{cx:m.getAttribute('cx'),cy:m.getAttribute('cy'),r:'2.35',fill:'none',stroke:'#f2ce83','stroke-width':'.48','data-sd91-anchor':i});rings.append(ring)}m.setAttribute('stroke-width',String(i)===selected?'.75':'.25');m.setAttribute('stroke',String(i)===selected?'#fff4cc':'#142d3a');m.querySelector('title').textContent=CITIES[i][0]+' · '+operationalLabel(i,k)+(byPort.has(i)?' · 역사 기록 기반':' · 게임 기본 배치');m.setAttribute('data-owner',k);m.setAttribute('data-relation',r)}
 const n=Object.fromEntries(['own','ally','war','peace'].map(k=>[k,nations.filter(x=>rel(x)===k)]));
 const own=raw.filter(r=>r[1][years.indexOf(y)]===side).length;
 const head=html('div','sd91Totals');for(const [k,t,v] of [['own','검증 항구 자국 통제',own],['ally','동맹국',n.ally.length],['war','적대국',n.war.length],['peace','평화국',n.peace.length]]){const b=html('div','');b.append(html('b','',String(v)),html('small','',t));b.style.borderColor=colors[k];head.append(b)}
 let old=panel.querySelector('.sd91Totals');if(old)old.replaceWith(head);else legend.after(head);
 groups.replaceChildren(...[['동맹',n.ally],['교전',n.war],['평화·중립',n.peace]].map(([t,ks])=>html('p','',t+' ('+ks.length+'): '+(ks.map(label).join(' · ')||'없음'))));
 const i=Number(selected),r=byPort.get(i);detail.replaceChildren();if(r){detail.append(html('b','',r.name+' · '+operationalLabel(i,verified(i,y))),html('p','',r.note));const a=html('a','','역사 기록 출처');a.href=r.source;a.target='_blank';a.rel='noopener noreferrer';detail.append(a)}
}
const old=setupPreview8;setupPreview8=function(...a){const r=old(...a);paint();return r};
for(const id of ['startYear','startSide','historyMode','sd16Mode'])$(id).addEventListener('change',paint);
for(const opt of $('startYear').options){const s=scenarios[+opt.value];if(s){const y=opt.value;opt.value=y;opt.textContent=y+' · '+s[0]}}
const style=html('style');style.textContent=`
.sd91Brief{margin:8px 0;padding:9px;border:1px solid #b5a078;background:#203c48;color:#f3e6cb;min-width:0}.sd91Title{font-size:16px;color:#f3d59a;margin:0 0 4px}.sd91Intro{font-size:12px;line-height:1.45;margin:4px 0;color:#e3dfcf}.sd91Map{border:1px solid #a69a7d;background:#183848;overflow:hidden}.sd91Map svg{display:block;width:100%;height:auto;max-height:310px}.sd91Legend{display:flex;gap:5px 10px;flex-wrap:wrap;align-items:center;margin:6px 0;font-size:11px}.sd91Legend span{display:flex;gap:4px;align-items:center}.sd91Legend i{width:11px;height:11px;border:1px solid #d6c9ad;border-radius:50%} .sd91Legend small{width:100%;font-size:11px}.sd91Legend small[hidden]{display:none!important}.sd91Totals{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:4px;margin:5px 0}.sd91Totals div{padding:5px;border:1px solid;display:grid;gap:2px;text-align:center;min-width:0}.sd91Totals b{font-size:17px;color:#f4d59b}.sd91Totals small{font-size:10px;line-height:1.3;color:#dedccd}.sd91Brief select{width:100%;min-height:44px;font-size:13px}.sd91Detail{padding:5px;border:1px solid #6e827c;margin-top:4px}.sd91Detail p,.sd91Groups p{font-size:12px;line-height:1.45;margin:3px 0}.sd91Detail a{font-size:11px;color:#efd69f}.sd91Details summary{min-height:44px;cursor:pointer;display:flex;align-items:center;color:#f2d69d}.sd91Groups p{overflow-wrap:anywhere}
@media(max-width:620px){.sd91Brief{padding:6px}.sd91Totals{grid-template-columns:repeat(2,minmax(0,1fr))}.sd91Map svg{min-height:110px}.sd91Title{font-size:14px}}
`;document.head.append(style);
window.sd91Scenario={verified,applyStartingOwners,records:()=>[...byPort].map(([i,r])=>({i,...r})),scenarios,paint};paint();
})();
