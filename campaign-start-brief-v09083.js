/* Read-only dossier. Selection/relations read from scenario data, victory numbers are not initialized here. */
(()=>{
const byYear={
 asia:{1939:'연안 분쟁이 이어지고 있으며 일본·중국·태국의 이해관계가 다릅니다. 해외 항구를 잇는 교역로가 이 권역의 핵심입니다.',1941:'아직 1월입니다. 미·일 간 개전 이후의 항구 배치를 적용하지 않습니다. 서태평양과 동남아 거점의 외교 관계를 비교해 보세요.',1943:'일본 측의 확대된 통제권을 시작 지도에서 확인할 수 있습니다. 중국 연안과 동남아 보급 거점은 국가별로 처지가 다릅니다.',1944:'길버트 제도 등 연합군이 확보한 거점이 늘어난 상태입니다. 사이판과 콰잘레인은 이 시점에 여전히 일본 통제입니다.'},
 pacific:{1939:'호주와 뉴질랜드의 본토 항구 및 남태평양 연락망을 중심으로 시작합니다. 유럽 국가의 전쟁 상태와 같은 것으로 가정하지 않습니다.',1941:'호주·뉴질랜드의 남태평양 연결망이 중요합니다. 1월의 출발점과 연말 이후 태평양 개전 상태를 구분합니다.',1943:'라바울은 일본 통제이고 과달카날에는 미군 주요 거점이 있습니다. 본토와 전진 거점 사이의 보급 유지가 중요한 구도입니다.',1944:'남태평양과 중부 태평양에서 연합국의 발판이 넓어졌습니다. 호주와 뉴질랜드는 각자의 본토와 연결 항구를 확인해야 합니다.'},
 america:{1939:'북대서양과 미주 연안을 잇는 항구가 중심입니다. 미국·캐나다와 남미 국가의 외교·경제 여건은 서로 다릅니다.',1941:'북대서양 항로와 태평양 전진기지, 남미 교역이 함께 연결됩니다. 1월 기준 미국은 일본과 아직 전쟁 중이 아닙니다.',1943:'북미는 대서양과 태평양 양쪽 항로에 걸쳐 있습니다. 남미는 자신의 항구와 지역 통제권이 먼저인지 국가별 브리핑으로 확인하세요.',1944:'미국의 태평양 거점과 캐나다의 대서양 연결망은 역할이 다릅니다. 남미의 본토·교역 목표를 북미의 목표와 구분합니다.'},
 atlantic:{1939:'전쟁 확대 이전의 북대서양과 북해입니다. 유럽 연안 항구와 대서양 교역을 둘러싼 여러 국가가 맞닿아 있습니다.',1941:'유럽 전쟁이 확대된 시점입니다. 트론헤임 등 동시기 통제권과 항구 접근 조건이 1939년과 달라집니다.',1943:'대서양 보급로와 대륙 연안이 맞물립니다. 선택 국가에 따라 호송망 유지, 자국 연안 방위 또는 항구 회복에 초점이 달라집니다.',1944:'장기전 말기의 대서양입니다. 영국·프랑스 등 국가별 출발 거점과 대륙에서 연결되는 항구 관계를 따로 확인하세요.'},
 baltic:{1939:'발트해 연안과 흑해의 이해관계가 갈립니다. 소련·폴란드·북유럽 및 루마니아의 목표와 출발 항구는 같지 않습니다.',1941:'동유럽 정세가 변화한 1월입니다. 발트해와 흑해 항구는 서로 다른 해역으로, 국가별 시작 지도와 관계표를 기준으로 봅니다.',1943:'발트해의 좁은 항로와 흑해 연안을 둘러싼 이해관계가 다릅니다. 본토 항구를 지키면서 유지할 수 있는 연결망을 확인하세요.',1944:'전쟁 후반의 발트해와 흑해입니다. 중립 교역, 소국의 항구 보전, 지역강국의 해상권 목표를 구분해서 봅니다.'},
 med:{1939:'서지중해·중앙 지중해·흑해 연결과 희망봉을 다루는 넓은 권역입니다. 해협 국가와 아프리카 항구의 여건은 크게 다릅니다.',1941:'유럽 전쟁의 영향이 지중해와 북아프리카로 이어지는 시점입니다. 해협과 보급 거점 사이의 연결이 중요해집니다.',1943:'북아프리카 전역이 이어지는 1월입니다. 게임은 트리폴리를 이 시점의 이탈리아 통제로 표시하고 1944년에는 영국 통제를 반영합니다.',1944:'북아프리카의 주요 항구 통제권이 이전 시기와 다릅니다. 지중해 및 희망봉을 선택 국가의 출발 거점과 함께 비교하세요.'}
};
const julyRegion={
 asia:{1940:'중일전쟁이 이어지는 가운데 서유럽의 전황이 동남아 식민 행정에도 영향을 주는 시점입니다. 마닐라와 싱가포르는 아직 일본 통제가 아닙니다.',1942:'일본이 싱가포르·마닐라·동인도의 주요 항구를 통제합니다. 미드웨이 이후의 시작점이지만 여러 항구의 지배는 그대로입니다.'},
 pacific:{1940:'라바울은 아직 호주 위임통치 아래 있습니다. 이후의 태평양 개전 상태와 구분되는 시기입니다.',1942:'라바울과 과달카날은 일본 통제입니다. 과달카날의 미군 상륙과 파푸아 북안의 7월 하순 전개는 아직 반영하지 않습니다.'},
 america:{1940:'서유럽 전쟁의 변화는 북대서양과 연결되지만, 미국은 아직 참전 전입니다. 남미와 북미 국가의 출발 관계가 다릅니다.',1942:'미국은 참전했고 미드웨이 해전은 끝났습니다. 브라질의 8월 참전은 아직 반영하지 않는 시점입니다.'},
 atlantic:{1940:'프랑스 정전 협정 이후, 브레스트는 독일 통제입니다. 영국 본토 항공전이 시작되기 전 7월 초를 기준으로 합니다.',1942:'대서양 보급로의 중요도가 높습니다. 서유럽 연안의 점령 항구와 각 국가가 운용하는 시작 거점을 구분해 봅니다.'},
 baltic:{1940:'겨울전쟁이 끝난 뒤이며 독일·소련 개전 전입니다. 핀란드 및 주변국의 관계는 1941년 이후와 다릅니다.',1942:'독일·소련이 교전하는 중입니다. 발트해와 흑해는 같은 권역 화면에 있어도 서로 다른 해상 접근 조건을 갖습니다.'},
 med:{1940:'이탈리아가 6월에 참전한 이후입니다. 그리스와 이탈리아의 본격적인 개전은 이 7월 시작점보다 뒤입니다.',1942:'북아프리카 전역이 계속되며 지중해와 아프리카 항구의 연결이 중요합니다. 선택국의 활동 해역과 통제 항구를 구분해 봅니다.'}
};
const focus={
 us:'두 대양의 항만망을 가진 국가입니다. 태평양 중심 국가별 목표와 대서양 연결은 구분해서 보세요.',
 jp:'본토와 서태평양·동남아 항구 사이의 연결을 유지해야 하는 국가입니다. 연도에 따라 주변 항구의 통제가 크게 바뀝니다.',
 cn:'동아시아 본토 연안을 기반으로 항구 방어와 연안 재건에 무게가 있습니다.',
 th:'동남아 주변 강대국 사이에 있습니다. 제한된 초기 항만을 유지하면서 자금과 상업을 키우는 소국형입니다.',
 au:'호주 본토와 남태평양 전진 거점의 연결이 핵심입니다. 가까운 항구도 연도에 따라 통제 주체가 달라집니다.',
 nz:'남태평양 소국형입니다. 본토 항구와 장기 보급을 유지하고 국가 발전 과제를 달성해야 합니다.',
 ca:'북대서양 연결망이 핵심인 지역강국형입니다. 대서양 항구와 동맹의 해상권을 함께 봅니다.',
 br:'남대서양에 집중하는 지역강국형입니다. 자국 항구의 확장과 남대서양 거점 확보가 별개 조건입니다.',
 ar:'라플라타강 하구와 남대서양 교역을 중심으로 항구를 보전하는 중립국형입니다.',
 cl:'남태평양의 길게 뻗은 해안과 마젤란 해협 연결을 가진 중립국형입니다.',
 uk:'대서양 호송망과 지중해 연결이 함께 걸려 있습니다. 국가별 엔딩에서는 대서양의 해상권이 핵심입니다.',
 de:'북해와 대서양에 접근하는 국가입니다. 연도에 따라 주변 항구의 통제 주체와 외교 관계가 달라집니다.',
 fr:'대서양에 연결된 함대 재건형입니다. 본토 항구 보전과 연결 항구의 확보를 함께 봅니다.',
 nl:'유럽 본토와 동인도가 멀리 떨어져 있습니다. 동인도의 통제권 변화가 국가별 상황을 크게 바꿉니다.',
 no:'북해에 면한 본토 항구가 중요한 소국형입니다. 트론헤임의 역사 통제는 선택 연도에 따라 달라집니다.',
 dk:'본토 해협과 소규모 해군 유지가 핵심인 소국형입니다.',
 su:'발트해와 흑해의 서로 다른 연안을 가집니다. 실제 승리 계산에 쓰이는 해역은 시작 편성에 따라 정해집니다.',
 pl:'본토 항구의 생존과 국가 발전이 중심인 소국형입니다. 해상권 규모 자체가 주요 목표는 아닙니다.',
 fi:'발트해 북부 항구와 독립적인 국가 기반을 유지하는 소국형입니다.',
 se:'발트해 중립 교역과 항구 보전을 중심으로 하는 중립국형입니다. 비전쟁 조건은 시작 시 비교전인 경우에 붙습니다.',
 ro:'흑해 연안 본토·상업·재정을 유지하는 소국형입니다.',
 it:'중앙 지중해의 항로와 북아프리카 연결이 중심입니다. 국가별 엔딩에는 본토 유지와 지중해 해상권이 함께 걸립니다.',
 gr:'에게해 연안 항구의 보전이 핵심인 소국형입니다.',
 tr:'보스포루스·다르다넬스와 흑해 연결을 가진 중립국형입니다.',
 es:'서지중해와 대서양의 교차점에 있습니다. 본토·상업·중립 상태의 관리가 목적입니다.',
 pt:'아조레스와 대서양 연결을 가진 중립국형입니다. 항구와 교역 기반을 유지하는 형태입니다.',
 za:'희망봉이 남대서양과 인도양을 잇습니다. 본토 항구를 유지하고 국가 발전을 함께 달성하는 소국형입니다.'
};
const h=(tag,text,cls)=>{const x=document.createElement(tag);if(text)x.textContent=text;if(cls)x.className=cls;return x};
const titleFor=k=>(SIDES[k]||k).replace(/ 해군$/,'');
const stage=$('sd98SectorStage'),overview=$('sd98Overview'),region=h('div','','sd103Panel'),country=h('section','','sd103Panel');
region.id='sd103Region';region.setAttribute('aria-live','polite');stage.append(region);
country.id='sd103Country';country.setAttribute('aria-labelledby','sd103CountryTitle');overview.querySelector('h3').after(country);
const countryInfo=$('countryPreview8');
if(countryInfo){const d=h('details','','sd103Roster');d.append(h('summary','대표 함정·인물 자세히'));countryInfo.before(d);d.append(countryInfo)}
const list=xs=>{const u=h('ul');u.append(...xs.map(x=>h('li',x)));return u};
const line=(label,text)=>{const p=h('p');p.append(h('b',label+' '),document.createTextNode(text));return p};
function goalText(key,k,count,difficulty){
 if(key==='world')return {title:'세계 제패',rows:['참가 항구 전부를 자국이 직접 지배해야 합니다. 동맹 항구는 포함하지 않습니다.']};
 if(key==='survival')return {title:'생존',rows:['본토를 유지하고 24턴을 완료합니다.']};
 if(key==='sea')return {title:'해상권 장악',rows:['본토 유지','자국과 동맹이 참가 항구의 55% 이상을 통제','자국 항구는 시작보다 5개 이상 늘리되 전체 항구 수가 상한']};
 if(key==='coalition')return {title:'동맹 공동 승리',rows:['본토 유지','자국·동맹 항구가 공동 해상권 목표에 도달'],note:'필요 항구 수는 실제 시작 편성의 동맹 전력을 반영해 확정됩니다.'};
 const p=sd30SetupProfile(k,count,difficulty);
 if(!p)return {title:'국가별 목표',rows:['국가를 선택하면 조건을 확인할 수 있습니다.']};
 const rows=['본토 항구 유지','최소 '+p.turns+'턴 경과'];
 if(p.program){
  rows.push('자국 항구 보전과 자금·본토 상업 목표 달성');
  if(p.kind==='neutral')rows.push('비교전 상태로 시작한 중립 캠페인은 비교전 상태 유지');
  rows.push('국가 발전 과제 '+p.program+'개 달성: '+p.programLabels.join(' · '));
 }else{
  rows.push('자국 항구 확장, 자국·동맹의 해상권 확보');
  rows.push('기본 목표 해역: '+p.preferredRegion+' (해당 해역이 없는 편성은 본토 해역)');
 }
 if(window.sd92Regional?.enabled())rows.push('맞춤 작전 해역 사용 시 주요 항구 조건이 추가될 수 있습니다.');
 return {title:p.title,rows,note:'정확한 항구·자금·상업 목표 수치는 실제 시작 편성과 난이도를 반영해 확정됩니다.'};
}
let last='',lastRegion='';
function paint(key){
 const k=$('startSide').value,y=+$('startYear').value,mode=$('sd16Mode').value,hist=$('historyMode').value,difficulty=$('difficulty').value,goal=$('goal').value,count=+$('portCount9').value||18,regional=!!window.sd92Regional?.enabled();
 const sector=sd98Campaign.sectors().find(x=>x.key===key)??sd98Campaign.sectors().find(x=>x.keys.includes(k));
 if(!sector||!SIDES[k])return;
 const vk=y+'|'+sector.key;
 if(vk!==lastRegion){lastRegion=vk;region.replaceChildren(h('h4',startLabel104(y)+' · '+sector.title),h('p',(byYear[sector.key]?.[y]??julyRegion[sector.key]?.[y])??'이 권역의 출발 항구는 아래 국가별 브리핑과 지도에서 확인할 수 있습니다.'))}
 const id=[vk,k,goal,mode,hist,difficulty,count,regional].join('|');if(id===last)return;last=id;country.dataset.country=k;country.dataset.year=String(y);
 const head=h('h4',titleFor(k)+' · '+startLabel104(y)+' 국가 상황');head.id='sd103CountryTitle';head.tabIndex=-1;
 country.replaceChildren(head,h('p',focus[k]??'본토 거점과 주변 국가의 관계를 확인하세요.'));
 const record=sd92Regional.profiles[k];if(Number.isInteger(HOMES[k]))country.append(line('본토 거점',CITIES[HOMES[k]][0]));
 if(record)country.append(line('주 활동 해역',record[0]));
 if(mode==='historic'&&hist==='guided'){
  const matrix=sd33Matrix(y*100+scenarioMonth(y)),types=t=>nations.filter(n=>n!==k&&matrix[pair(k,n)]===t).map(titleFor),ally=types('ally'),war=types('war');
  country.append(line('역사 시나리오 관계','동맹 '+(ally.join(' · ')||'없음')+' / 교전 '+(war.join(' · ')||'없음')));
  const anchors=new Set(sd92Regional.anchorIds(k)),ports=sd91Scenario.records().filter(r=>anchors.has(r.i)&&sd91Scenario.verified(r.i,y)).slice(0,3);
  if(ports.length)country.append(line('역사 기록 주요 항구',ports.map(p=>p.name+' '+titleFor(sd91Scenario.verified(p.i,y))).join(' · ')));
 }else country.append(h('p','선택 모드의 실제 통제권과 외교는 시작 편성에서 정해집니다. 아래 역사 지도와 다를 수 있습니다.','sd103Note'));
 if(!sector.keys.includes(k))country.append(h('p','현재 탐색 권역과 선택 국가는 다릅니다. 이 브리핑은 시작할 국가 '+titleFor(k)+' 기준입니다.','sd103Note'));
 const g=goalText(goal,k,count,difficulty),gh=h('h4','엔딩 조건 · '+g.title);country.append(gh,list(g.rows));if(g.note)country.append(h('p',g.note,'sd103Note'));
 country.append(h('p','캠페인 시작 후 확정 조건을 승리 조건 화면에서 다시 확인할 수 있습니다.','sd103Note'));
}
function reveal(){requestAnimationFrame(()=>{const h=$('sd103CountryTitle');if(!$('setup8').open||!h)return;h.focus({preventScroll:true});if(matchMedia('(max-width:760px)').matches)h.scrollIntoView({block:'start',behavior:'instant'})})}
const css=h('style');css.textContent=`
#setup8 .sd103Panel{background:linear-gradient(145deg,#23424c,#162e3b);border:1px solid #a59975;padding:9px;min-width:0;color:#edf3ec}
#setup8 #sd103Region{margin-top:7px;border-left:3px solid #dfbe7f}
#setup8 .sd103Panel h4{margin:0 0 5px!important;color:#f5d99e;font-size:15px!important;line-height:1.35}
#setup8 #sd103Country h4:not(:first-child){margin-top:10px!important;padding-top:7px;border-top:1px solid #9b9b78}
#setup8 .sd103Panel p,#setup8 .sd103Panel li{font-size:13px;line-height:1.55;margin:3px 0;overflow-wrap:anywhere}
#setup8 .sd103Panel b{color:#f2d7a4}
#setup8 .sd103Panel ul{padding-inline-start:1.3em;margin:0}
#setup8 .sd103Panel .sd103Note{color:#cbdcd9;font-size:12px}
#setup8 .sd103Roster>summary{min-height:44px;cursor:pointer;color:#f2d7a4;align-content:center}
#setup8 #sd103CountryTitle{scroll-margin-block-start:10px}
`;document.head.append(css);
window.sd103Brief={paint,reveal,goalText};sd98Campaign.sync();
for(const id of ['difficulty','portCount9','sd92Regional'])$(id)?.addEventListener('change',()=>sd98Campaign.sync());
const u=updateSetup9;updateSetup9=function(...args){const r=u(...args);const picked=$('sd98Sectors').querySelector('[aria-pressed=true]');if(picked)paint(picked.dataset.sector);return r};
})();
