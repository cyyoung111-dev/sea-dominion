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
