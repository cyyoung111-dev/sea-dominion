/* Read-only historical briefing; does not change campaign setup, rules or saves. */
(()=>{
const years={"1939":["전운이 감도는 바다","1월에는 유럽의 전면전이 아직 시작되지 않았으며, 중국과 일본 사이의 전쟁은 진행 중이었다.","9월 유럽에서 전쟁이 시작된다."],"1940":["유럽 전쟁의 확대","1월에는 이미 유럽 전쟁이 진행 중이었다.","봄 서유럽 전쟁이 확대되고 가을에는 영국 본토 항공전이 이어진다."],"1941":["세계전쟁으로의 전환","1월에는 유럽 전쟁이 진행 중이었고 미국은 아직 참전하지 않았다.","6월 독일과 소련의 전쟁, 12월 미국 참전으로 전쟁의 범위가 확대된다."],"1942":["전환점의 해","1월에는 미국이 참전한 상태로 전쟁이 태평양까지 확대되어 있었다.","6월 미드웨이 해전, 이후 솔로몬 제도 전역이 이어진다."],"1943":["전쟁의 흐름 변화","1월에는 유럽과 태평양의 전쟁이 계속되고 있었다.","9월 이탈리아의 휴전으로 유럽의 정치·군사 구도가 바뀐다."],"1944":["종전을 향한 전환","1월에는 유럽과 태평양 모두 전쟁 중이었다.","6월 노르망디 상륙으로 유럽 서부 전선이 확대된다."]};
const sources=[
['제2차 세계대전 연표 · USHMM','https://encyclopedia.ushmm.org/content/en/article/world-war-ii-key-dates'],
['전쟁사 · National Army Museum','https://www.nam.ac.uk/explore/second-world-war'],
['함정 역사 · Naval Encyclopedia','https://naval-encyclopedia.com/'],
['함정 기록 · NHHC DANFS','https://www.history.navy.mil/research/histories/danfs.html'],
['사진 자료 · NHHC','https://www.history.navy.mil/our-collections/photography.html'],
['역사 국경 자료 · University of Minnesota','https://experts.umn.edu/en/datasets/historical-national-boundaries/']
];

// Historical control of selected ports, not sovereign borders or scenario ownership.
const portSources={"wake":"https://www.history.navy.mil/browse-by-topic/wars-conflicts-and-operations/world-war-ii/1941/philippines/defenders-of-wake.html","early":"https://www.history.navy.mil/content/history/nhhc/research/library/online-reading-room/title-list-alphabetically/e/early-raids-pacific-ocean.html","rabaul":"https://www.awm.gov.au/articles/blog/fallofrabaul","gilbert":"https://www.history.navy.mil/research/library/online-reading-room/title-list-alphabetically/b/building-the-navys-bases/buidling-navys-bases-vol-2-chapter-26.html","saipan":"https://www.history.navy.mil/browse-by-topic/wars-conflicts-and-operations/world-war-ii/1944/saipan.html","kwaj":"https://www.history.navy.mil/research/library/online-reading-room/title-list-alphabetically/a/the-assault-on-kwajalein-and-majuro-part-one.html","europe":"https://history.state.gov/historicaldocuments/frus1940v01/d104","papua":"https://www.awm.gov.au/papua-campaign/timeline","solomons":"https://www.history.navy.mil/content/history/nhhc/browse-by-topic/wars-conflicts-and-operations/world-war-ii/1942/guadalcanal/naval-battle-of-guadalcanal/guadalcanal-historical-summary.html"};
const portRecords=[["사이판",["jp","jp","jp","jp"],"일본 위임통치령; 1944년 7월 미군 확보.",["saipan"]],["웨이크섬",["us","us","jp","jp"],"미국 관할; 1941년 12월 일본 점령.",["wake"]],["마닐라",["us","us","jp","jp"],"미국령 필리핀 자치정부; 1942년 1월 일본 점령.",["early"]],["콰잘레인",["jp","jp","jp","jp"],"일본 위임통치령; 1944년 2월 미군 확보.",["kwaj"]],["마킨",["uk","uk","jp","us"],"영국 관할 길버트 제도; 1943년 11월 미군 확보.",["gilbert"]],["타라와",["uk","uk","jp","us"],"영국 관할 길버트 제도; 1943년 11월 미군 확보.",["gilbert"]],["라바울",["au","au","jp","jp"],"호주 위임통치령; 1942년 1월 일본 점령.",["rabaul"]],["발릭파판",["nl","nl","jp","jp"],"네덜란드령 동인도; 1942년 1월 일본 점령.",["early","papua"]],["싱가포르",["uk","uk","jp","jp"],"영국 관할; 1942년 2월 일본 점령.",["rabaul"]],["바타비아",["nl","nl","jp","jp"],"네덜란드령 동인도; 1942년 일본 점령.",["papua"]],["수라바야",["nl","nl","jp","jp"],"네덜란드령 동인도; 1942년 일본 점령.",["papua"]],["암본",["nl","nl","jp","jp"],"네덜란드령 동인도; 1942년 2월 일본 점령.",["rabaul"]],["베르겐",["no","de","de","de"],"노르웨이; 1940년 독일 점령.",["europe"]],["트론헤임",["no","de","de","de"],"노르웨이; 1940년 독일 점령.",["europe"]],["로테르담",["nl","de","de","de"],"네덜란드; 1940년 독일 점령.",["europe"]],["덴헬더",["nl","de","de","de"],"네덜란드; 1940년 독일 점령.",["europe"]]];
const historicalYears=[1939,1941,1943,1944];
const portByIndex=new Map(portRecords.map(row=>[CITIES.findIndex(c=>c[0]===row[0]),row]).filter(([i])=>i>=0));
function controlAt(i,year){const row=portByIndex.get(i),col=historicalYears.indexOf(year);return row&&col>=0?row[1][col]:null}
window.sdHistoricalControl=(name,year)=>controlAt(CITIES.findIndex(c=>c[0]===name),year);
// Synchronize the existing in-campaign reference layer without touching state.cities.
const previousHistoryOwner=historicalOwner02;
historicalOwner02=function(i,year=state.startYear){return controlAt(i,year)||previousHistoryOwner(i,year)};
for(const [i,row] of portByIndex)historyPorts02[i]=[row[1][0],row[1][2],row[2],row[1][3]];
const historyCheckbox=$('historyRef02');
if(historyCheckbox?.parentElement)for(const n of historyCheckbox.parentElement.childNodes)if(n.nodeType===3)n.textContent=' 역사 항구 참고 ('+portByIndex.size+'곳)';
const previousAtlas=drawAtlas;
drawAtlas=function(...args){const result=previousAtlas(...args);if(state&&historyCheckbox?.checked)$('atlasCount').textContent='역사 항구 참고 · '+portByIndex.size+'곳 자료 (시작연도 1월)';return result};
let mapRegion='world',portListOpen=false;
function renderPortMap(year,side){
 const wrap=document.createElement('section');wrap.id='sdHistoricalPortMap';
 const title=document.createElement('h4');title.textContent='세계 역사 항구도 · '+year+'년 1월';wrap.append(title);
 const desc=document.createElement('p');desc.textContent='선택 항구의 당시 관할 또는 실효 지배를 표시합니다. 국경 및 영유권 지도나 실제 게임 시작 배치는 아닙니다.';wrap.append(desc);
 const label=document.createElement('label');label.textContent='지도 범위 ';const select=document.createElement('select');select.id='sdHistoricalRegion';
 const ranges={world:[0,4,360,166],europe:[165,22,47,38],pacific:[275,42,85,75]};
 for(const [key,caption] of [['world','세계'],['europe','유럽'],['pacific','아시아·태평양']]){const o=document.createElement('option');o.value=key;o.textContent=caption;select.append(o)}select.value=mapRegion;label.append(select);wrap.append(label);
 const map=svgEl('svg',{viewBox:ranges[mapRegion].join(' '),role:'img','aria-label':year+'년 역사 항구 참고 지도',width:'100%',preserveAspectRatio:'xMidYMid meet'});
 map.style.cssText='display:block;max-height:280px;background:#152f40;border:1px solid #687d86;border-radius:3px;margin:6px 0';
 for(const d of LAND)map.append(svgEl('path',{d,fill:'#65756a',stroke:'#a6b2a0','stroke-width':'.15'}));
 const matrix=sd33Matrix(year*100+1),colors={own:'#f3d27f',ally:'#8ecbb4',war:'#ff8d83',peace:'#d7e0e5'};
 const labels={own:'선택국',ally:'동맹',war:'교전',peace:'비교전'};
 const legend=document.createElement('p');legend.textContent='● 선택국 / ● 동맹 / ● 교전 / ● 비교전 (게임 역사 연표 기준)';legend.replaceChildren();
 for(const k of Object.keys(colors)){const span=document.createElement('span');span.textContent='● '+labels[k]+'  ';span.style.color=colors[k];legend.append(span)}wrap.append(map,legend);
 const list=document.createElement('div');list.className='sdHistoricalPorts';list.style.cssText='display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,210px),1fr));gap:6px';
 const [vx,vy,vw,vh]=ranges[mapRegion];
 for(const [i,row] of portByIndex){const owner=controlAt(i,year);if(!owner||!GEO[i])continue;
 const x=GEO[i][0]+180,y=90-GEO[i][1];if(x<vx||x>vx+vw||y<vy||y>vy+vh)continue;
 const rel=owner===side?'own':matrix[pair(side,owner)]||'peace',color=colors[rel]||colors.peace;
 const marker=svgEl('circle',{cx:x,cy:y,r:vw/180,fill:color,stroke:'#13232e','stroke-width':vw/900,'data-history-port':row[0],'data-owner':owner});marker.append(svgEl('title',{},row[0]+' · '+SIDES[owner]));map.append(marker);
 const item=document.createElement('div');item.dataset.historyName=row[0];item.dataset.owner=owner;item.style.cssText='padding:7px;border:1px solid var(--line);min-width:0';
 const name=document.createElement('strong');name.textContent=row[0]+' · '+SIDES[owner].replace(' 해군','');name.style.color=color;
 const note=document.createElement('p');note.textContent=row[2];
 const a=document.createElement('a');a.textContent='출처';a.href=portSources[row[3][0]];a.target='_blank';a.rel='noopener noreferrer';item.append(name,note,a);list.append(item);
 }const listDetails=document.createElement('details');listDetails.open=portListOpen;const listSummary=document.createElement('summary');listSummary.textContent='항구별 역사 자료 ('+list.childElementCount+'곳)';listDetails.append(listSummary,list);listDetails.addEventListener('toggle',()=>{portListOpen=listDetails.open});wrap.append(listDetails);select.onchange=()=>{mapRegion=select.value;wrap.replaceWith(renderPortMap(year,side));$('sdHistoricalRegion').focus()};return wrap;
}

const box=document.createElement('details');box.id='sdHistoricalBriefing';box.open=true;
const summary=document.createElement('summary');summary.textContent='시나리오 역사 브리핑';box.append(summary);
const body=document.createElement('div');box.append(body);
const style=document.createElement('style');style.textContent='#sdHistoricalBriefing{padding:10px;border:1px solid var(--line);margin:8px 0;min-width:0;overflow-wrap:anywhere}#sdHistoricalBriefing summary{cursor:pointer;min-height:44px;display:flex;align-items:center;color:var(--gold)}#sdHistoricalBriefing p{margin:5px 0;font-size:12px;line-height:1.55}#sdHistoricalBriefing h4{margin:7px 0}#sdHistoricalBriefing a{display:inline-block;padding:8px 0;text-decoration:underline;color:inherit}';document.head.append(style);
$('scalePreview9').after(box);
function paint(){
 const year=+$('startYear').value,side=$('startSide').value,record=years[year];
 body.replaceChildren();if(!record)return;
 const add=(tag,value)=>{const e=document.createElement(tag);e.textContent=value;body.append(e);return e};
 add('h4',year+'년 · '+record[0]);add('p','시작 시점 (1월): '+record[1]);add('p','그해 실제 역사: '+record[2]);
 if($('sd16Mode').value==='historic'&&$('historyMode').value!=='free'){
 const matrix=sd33Matrix(year*100+1),selected=pickNations9(side,+$('nationCount9').value).filter(k=>k!==side);
 const groups={ally:[],war:[],peace:[]};
 for(const k of selected){const rel=matrix[pair(side,k)];(groups[rel]||groups.peace).push(SIDES[k]);}
 add('h4','선택 국가의 1월 외교 관계 (게임 연표)');
 for(const [key,label] of [['ally','동맹'],['war','교전'],['peace','비교전']])add('p',label+' · '+(groups[key].join(', ')||'없음'));
 add('p','현재 참가 예정국만 표시합니다. 비교전은 공식 중립국을 뜻하지 않습니다. 역사 연표를 단순화한 게임 관계입니다.');
 }else add('p','대체역사 또는 경쟁 모드: 실제 역사와 게임 시작 관계는 다를 수 있습니다.');
 body.append(renderPortMap(year,side));
 const refs=document.createElement('details'),rs=document.createElement('summary');rs.textContent='참고 자료 및 고증 범위';refs.append(rs);
 for(const [label,url] of sources){const p=document.createElement('p'),a=document.createElement('a');a.textContent=label;a.href=url;a.target='_blank';a.rel='noopener noreferrer';p.append(a);refs.append(p);}
 const note=document.createElement('p');note.textContent='역사 자료는 참고용입니다. 실제 국경 폴리곤 및 사진은 별도 검증·라이선스 확인 이후 적용합니다.';refs.append(note);body.append(refs);
}
for(const o of $('startYear').options){const item=years[+o.value];if(item)o.textContent=o.value+'년 — '+item[0];}
const oldSetup=updateSetup9;updateSetup9=function(...args){const result=oldSetup(...args);paint();return result};
const oldPreview=setupPreview8;setupPreview8=function(...args){const result=oldPreview(...args);paint();return result};
for(const id of ['startYear','startSide','historyMode','sd16Mode','nationCount9','size9','nationSelectMode01'])$(id)?.addEventListener('change',paint);
paint();
})();
