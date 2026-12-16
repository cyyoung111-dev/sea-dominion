/* Read-only dossier. Selection/relations read from scenario data, victory numbers are not initialized here. */
(()=>{
const byYear={
 asia:{1939:'연안 분쟁이 이어지고 있으며 일본제국·중화민국·시암의 이해관계가 다릅니다. 해외 항구를 잇는 교역로가 이 권역의 핵심입니다.',1941:'아직 1월입니다. 미국과 일본제국의 개전 이후의 항구 배치를 적용하지 않습니다. 서태평양과 동남아 거점의 외교 관계를 비교해 보세요.',1943:'일본제국 측의 확대된 통제권을 시작 지도에서 확인할 수 있습니다. 중국 연안과 동남아 보급 거점은 국가별로 처지가 다릅니다.',1944:'길버트 제도 등 연합군이 확보한 거점이 늘어난 상태입니다. 사이판과 콰잘레인은 이 시점에 여전히 일본제국 통제입니다.'},
 pacific:{1939:'호주와 뉴질랜드의 본토 항구 및 남태평양 연락망을 중심으로 시작합니다. 유럽 국가의 전쟁 상태와 같은 것으로 가정하지 않습니다.',1941:'호주·뉴질랜드의 남태평양 연결망이 중요합니다. 1월의 출발점과 연말 이후 태평양 개전 상태를 구분합니다.',1943:'라바울은 일본제국 통제이고 과달카날에는 미군 주요 거점이 있습니다. 본토와 전진 거점 사이의 보급 유지가 중요한 구도입니다.',1944:'남태평양과 중부 태평양에서 연합국의 발판이 넓어졌습니다. 호주와 뉴질랜드는 각자의 본토와 연결 항구를 확인해야 합니다.'},
 america:{1939:'북대서양과 미주 연안을 잇는 항구가 중심입니다. 미국·캐나다와 남미 국가의 외교·경제 여건은 서로 다릅니다.',1941:'북대서양 항로와 태평양 전진기지, 남미 교역이 함께 연결됩니다. 1월 기준 미국은 일본제국과 아직 전쟁 중이 아닙니다.',1943:'북미는 대서양과 태평양 양쪽 항로에 걸쳐 있습니다. 남미는 자신의 항구와 지역 통제권이 먼저인지 국가별 브리핑으로 확인하세요.',1944:'미국의 태평양 거점과 캐나다의 대서양 연결망은 역할이 다릅니다. 남미의 본토·교역 목표를 북미의 목표와 구분합니다.'},
 atlantic:{1939:'전쟁 확대 이전의 북대서양과 북해입니다. 유럽 연안 항구와 대서양 교역을 둘러싼 여러 국가가 맞닿아 있습니다.',1941:'유럽 전쟁이 확대된 시점입니다. 트론헤임 등 동시기 통제권과 항구 접근 조건이 1939년과 달라집니다.',1943:'대서양 보급로와 대륙 연안이 맞물립니다. 선택 국가에 따라 호송망 유지, 자국 연안 방위 또는 항구 회복에 초점이 달라집니다.',1944:'장기전 말기의 대서양입니다. 영국·프랑스 등 국가별 출발 거점과 대륙에서 연결되는 항구 관계를 따로 확인하세요.'},
 baltic:{1939:'발트해 연안과 흑해의 이해관계가 갈립니다. 소련·폴란드·북유럽 및 루마니아의 목표와 출발 항구는 같지 않습니다.',1941:'동유럽 정세가 변화한 1월입니다. 발트해와 흑해 항구는 서로 다른 해역으로, 국가별 시작 지도와 관계표를 기준으로 봅니다.',1943:'발트해의 좁은 항로와 흑해 연안을 둘러싼 이해관계가 다릅니다. 본토 항구를 지키면서 유지할 수 있는 연결망을 확인하세요.',1944:'전쟁 후반의 발트해와 흑해입니다. 중립 교역, 소국의 항구 보전, 지역강국의 해상권 목표를 구분해서 봅니다.'},
 med:{1939:'서지중해·중앙 지중해·흑해 연결과 희망봉을 다루는 넓은 권역입니다. 해협 국가와 아프리카 항구의 여건은 크게 다릅니다.',1941:'유럽 전쟁의 영향이 지중해와 북아프리카로 이어지는 시점입니다. 해협과 보급 거점 사이의 연결이 중요해집니다.',1943:'북아프리카 전역이 이어지는 1월입니다. 게임은 트리폴리를 이 시점의 이탈리아 통제로 표시하고 1944년에는 영국 통제를 반영합니다.',1944:'북아프리카의 주요 항구 통제권이 이전 시기와 다릅니다. 지중해 및 희망봉을 선택 국가의 출발 거점과 함께 비교하세요.'}
};
const julyRegion={
 asia:{1940:'중일전쟁이 이어지는 가운데 서유럽의 전황이 동남아 식민 행정에도 영향을 주는 시점입니다. 마닐라와 싱가포르는 아직 일본제국 통제가 아닙니다.',1942:'동남아의 주요 항로는 말라카 해협과 필리핀을 지납니다. 동인도에도 일본제국이 통제하는 항구가 있어 남쪽 항로와 연결됩니다.'},
 pacific:{1940:'라바울은 아직 호주 위임통치 아래 있습니다. 이후의 태평양 개전 상태와 구분되는 시기입니다.',1942:'라바울과 과달카날은 일본제국 통제입니다. 과달카날의 미군 상륙과 파푸아 북안의 7월 하순 전개는 아직 반영하지 않습니다.'},
 america:{1940:'서유럽 전쟁의 변화는 북대서양과 연결되지만, 미국은 아직 참전 전입니다. 남미와 북미 국가의 출발 관계가 다릅니다.',1942:'미국은 참전했고 미드웨이 해전은 끝났습니다. 브라질의 8월 참전은 아직 반영하지 않는 시점입니다.'},
 atlantic:{1940:'프랑스 정전 협정 이후, 브레스트는 독일 통제입니다. 영국 본토 항공전이 시작되기 전 7월 초를 기준으로 합니다.',1942:'대서양 보급로의 중요도가 높습니다. 서유럽 연안의 점령 항구와 각 국가가 운용하는 시작 거점을 구분해 봅니다.'},
 baltic:{1940:'겨울전쟁이 끝난 뒤이며 독일·소련 개전 전입니다. 핀란드 및 주변국의 관계는 1941년 이후와 다릅니다.',1942:'독일·소련이 교전하는 중입니다. 발트해와 흑해는 같은 권역 화면에 있어도 서로 다른 해상 접근 조건을 갖습니다.'},
 med:{1940:'이탈리아가 6월에 참전한 이후입니다. 그리스와 이탈리아의 본격적인 개전은 이 7월 시작점보다 뒤입니다.',1942:'북아프리카 전역이 계속되며 지중해와 아프리카 항구의 연결이 중요합니다. 플레이 국가의 활동 해역과 통제 항구를 구분해 봅니다.'}
};
const focus={
 us:'태평양과 대서양에 각각 항만망이 있습니다. 대서양 연결을 유지하면서 태평양의 전진기지와 함대를 지원해야 합니다.',
 jp:'요코스카를 중심으로 서태평양의 전진기지와 동남아 항로에 보급을 댑니다. 남쪽 항로가 끊기면 보유 항구가 많아도 먼 거점에 함대를 계속 보내기 어렵습니다.',
 cn:'동아시아 연안이 출발점입니다. 흩어진 항구를 잇고 방어와 재건에 쓸 거점을 확보해야 합니다.',
 th:'동남아 강대국 사이에서 제한된 항만으로 출발합니다. 교역로와 보급이 끊기면 장기 운영이 어렵습니다.',
 au:'호주 본토와 남태평양의 전진 거점이 떨어져 있습니다. 본토에 보급품이 있어도 전진 거점을 잃으면 남태평양에서 함대를 유지하기 어렵습니다.',
 nz:'본토 항구와 남태평양 연락망이 해군의 기반입니다. 멀리 진출할수록 적은 거점으로 보급을 이어야 합니다.',
 ca:'본토와 북대서양 호송 항구가 연결돼 있습니다. 동맹이 어느 항구를 지키는지에 따라 대서양 접근 여건이 달라집니다.',
 br:'남대서양 연안에서 출발합니다. 자국 항만을 늘리는 일과 더 넓은 남대서양의 통제권을 얻는 일은 별개입니다.',
 ar:'라플라타강 하구와 남대서양 교역이 핵심입니다. 항구를 오래 지키고 개전 여부를 신중하게 판단해야 합니다.',
 cl:'남태평양을 따라 늘어선 연안 항구와 마젤란 해협 연결이 중요합니다. 지켜야 할 해안에 비해 초기 거점은 많지 않습니다.',
 uk:'대서양 호송망과 지중해 통로를 함께 관리해야 합니다. 본토 항구를 지키는 것만으로 호송망 전체가 안전해지지는 않습니다.',
 de:'북해 항구가 대서양 접근의 출발점입니다. 북해의 항만을 지켜도 주변국이 통제하는 항구를 지나 대서양까지 나갈 수 있는지는 별개입니다.',
 fr:'대서양과 서지중해를 잇는 항만이 재건의 기반입니다. 본토 항구와 바깥 연결 거점의 역할은 서로 다릅니다.',
 nl:'유럽 본토와 동인도 거점이 멀리 떨어져 있습니다. 동인도 거점에 접근하지 못하면 유럽 본토를 지켜도 아시아에서 쓸 보급망이 약해집니다.',
 no:'북해에 접한 본토 항구에 의존합니다. 오슬로와 북부 항구가 연결돼야 북해 접근과 연안 보급을 이어갈 수 있습니다.',
 dk:'좁은 본토와 해협을 소규모 해군으로 지킵니다. 거점을 잃으면 해군을 유지할 공간이 줄어듭니다.',
 su:'발트해와 흑해에 서로 떨어진 연안을 갖고 있습니다. 함대를 한쪽 해역에 모으면 다른 연안의 지원이 약해집니다.',
 pl:'가용한 본토 항구가 많지 않습니다. 항구를 잃어 보급과 재정이 동시에 흔들리지 않도록 지키는 일이 먼저입니다.',
 fi:'발트해 북부의 소수 거점에서 독립적으로 움직입니다. 큰 해역을 통제하기보다 연안과 항만을 유지하는 것이 중요합니다.',
 se:'발트해 항구로 중립 교역을 이어갑니다. 시작 시 비교전 상태라면 그 상태를 지키는 것도 과제가 됩니다.',
 ro:'흑해 연안과 하구의 항구가 주요 기반입니다. 항만을 지켜 상업과 재정이 함께 버틸 수 있게 해야 합니다.',
 it:'중앙 지중해와 북아프리카를 잇는 항구에 의존합니다. 본토를 지키는 일과 남쪽 항로를 유지하는 일은 다릅니다.',
 gr:'에게해 연안 거점이 좁은 해역에 모여 있습니다. 가까운 항구라도 통제권을 잃으면 주변 항로가 약해집니다.',
 tr:'해협을 통해 지중해와 흑해를 잇습니다. 연안 항구와 해협을 안정적으로 관리할 수 있는지가 중요합니다.',
 es:'서지중해와 대서양이 만나는 곳에 있습니다. 두 해역을 모두 살피되 본토의 항구와 상업부터 유지해야 합니다.',
 pt:'본토 항구와 아조레스 거점이 대서양에서 서로 다른 역할을 합니다. 기존 항구와 교역망을 안정적으로 지키는 것이 우선입니다.',
 za:'희망봉을 사이에 두고 남대서양과 인도양을 잇습니다. 먼 바다로 이어지는 항로도 결국 본토 항구의 지원에 달려 있습니다.'
};
// 시나리오의 엔딩 목표를 설명하는 게임용 문구입니다.
const strategy={
 us:'두 대양에 함대를 나누면 태평양의 작전 기반이 약해질 수 있습니다. 본토를 유지하면서 전진 항구를 늘리고, 동맹과 함께 태평양의 해상권을 확보하는 것이 목표입니다.',
 jp:'본토를 지켜도 마닐라·싱가포르 같은 바깥 거점으로 보급이 끊기면 태평양에서 활동하기 어렵습니다. 엔딩은 본토 방위에 더해 항구 확장과 해상권 확보도 요구합니다.',
 cn:'연안이 끊기면 함대가 남아 있어도 보급과 재건에 쓸 거점이 부족합니다. 연안 거점을 회복하고 활동 해역에서 항구 통제권을 넓혀야 합니다.',
 th:'초기의 적은 항구로 대규모 전선을 감당하기는 어렵습니다. 해상권 확대보다 본토·항구·상업·재정을 지키고 발전 과제를 끝내는 데 초점을 둡니다.',
 au:'본토와 남태평양 전진기지가 끊기면 바다 건너 작전할 발판이 줄어듭니다. 본토와 함께 남태평양의 항구 통제권을 동맹과 확보해야 합니다.',
 nz:'원해 진출보다 남태평양에서 보급을 지속하는 일이 먼저입니다. 항구와 재정·상업을 유지하고 발전 과제를 달성해야 합니다.',
 ca:'본토를 지켜도 북대서양 연결 항구를 잃으면 호송로가 취약합니다. 국내 항만을 보전하면서 동맹과 대서양의 거점을 지켜야 합니다.',
 br:'브라질 연안의 항구를 늘려도 남대서양 전체를 통제하는 것은 아닙니다. 본토 유지, 자국 거점 확대, 남대서양 해상권을 각각 달성해야 합니다.',
 ar:'라플라타강 하구의 교역이 끊기면 함대를 늘려도 운영을 지속하기 어렵습니다. 항구와 상업·재정을 보전하고 비교전으로 시작했다면 그 상태도 유지해야 합니다.',
 cl:'긴 해안을 적은 거점으로 관리해야 합니다. 확장보다 본토와 항구·교역 기반을 보전하고, 비교전으로 시작했다면 중립 상태도 지키는 데 초점을 둡니다.',
 uk:'본토가 안전해도 대서양의 연결 항구를 잃으면 호송망은 끊깁니다. 본토 유지와 동맹을 포함한 대서양 해상권이 모두 필요한 이유입니다.',
 de:'북해의 항구만으로는 대서양에서 작전을 지속하기 어렵습니다. 본토를 지키면서 거점을 넓혀 대서양에 쓸 항구 통제권을 확보해야 합니다.',
 fr:'본토가 버텨도 연결 항구가 없으면 함대 활동을 재개하기 어렵습니다. 엔딩은 본토 보전과 활동 해역의 거점 회복을 함께 봅니다.',
 nl:'유럽과 동인도가 멀어 한쪽을 잃어도 다른 쪽에서 바로 보급할 수 없습니다. 본토를 지키고 원거리 교역 거점을 포함한 해역의 통제력을 넓혀야 합니다.',
 no:'해안 거점을 잃으면 북해를 오갈 발판이 줄어듭니다. 많은 바다를 차지하는 것보다 본토와 항구를 지키고 상업·재정의 지속력을 증명해야 합니다.',
 dk:'해협을 유지하려면 소수의 본토 항구를 오래 지켜야 합니다. 해상권 규모보다 항구 보전과 상업·재정, 발전 과제가 중요합니다.',
 su:'발트해와 흑해의 거점은 서로의 보급을 대신하기 어렵습니다. 본토를 보전하고 실제 시작 편성에서 열리는 활동 해역의 통제권을 넓혀야 합니다.',
 pl:'초기에 본토 항구를 잃으면 대체할 곳이 많지 않습니다. 항구를 지키고 재정과 상업을 회복하며 발전 과제를 완료하는 것이 목표입니다.',
 fi:'북부의 소수 항구가 지속적인 해군 활동을 뒷받침합니다. 본토와 항구를 보전하면서 경제와 발전 과제를 챙겨야 합니다.',
 se:'중립 교역을 이어가려면 발트해 항구를 지키는 것만으로는 부족합니다. 본토와 상업을 유지하고 비교전으로 출발했다면 전쟁에 휘말리지 않아야 합니다.',
 ro:'흑해의 제한된 항구에 운영 기반이 모여 있습니다. 본토와 항만을 보전하고 상업·재정 및 발전 과제로 장기 운영이 가능한지를 봅니다.',
 it:'본토와 북아프리카를 잇는 중간 거점이 끊기면 지중해 작전이 약해집니다. 본토 방위와 동맹을 포함한 지중해 해상권을 함께 달성해야 합니다.',
 gr:'에게해의 연안 거점은 좁은 항로로 연결돼 있습니다. 본토 항구를 지키고 경제와 발전 과제를 달성하는 일이 바깥으로 확장하는 것보다 앞섭니다.',
 tr:'해협은 넓은 영토보다 항구를 안정적으로 통제할 때 가치가 큽니다. 본토와 상업을 지키며 비교전으로 시작했다면 그 상태를 유지해야 합니다.',
 es:'두 바다에 동시에 전선을 넓히면 본토 연안이 취약해집니다. 항구와 상업을 보전하고 비교전으로 출발했다면 전쟁에 끌려들지 않는 것이 목표입니다.',
 pt:'본토와 아조레스가 연결돼야 대서양 교역이 유지됩니다. 기존 항구의 경제 기반을 지키고 비교전으로 출발했다면 이를 유지해야 합니다.',
 za:'희망봉 연결망이 있어도 본토 항구가 버티지 못하면 호송을 지원할 수 없습니다. 항구를 유지하고 상업·재정과 발전 과제로 운영 기반을 확보해야 합니다.'
};
const optionalGoalWhy={
 world:'이 모드는 위 국가별 과제 대신 직접 지배 범위를 봅니다. 동맹이 넓어져도 자국 통제 항구 수에는 합쳐지지 않습니다.',
 survival:'이 모드는 해상권 확대보다 본토를 끝까지 지킬 수 있는지를 봅니다. 멀리 나아가기 전에 본토와 보급을 지키는 것이 우선입니다.',
 sea:'이 모드는 국가별 목표 대신 동맹을 포함한 해상권과 자국의 항구 확장을 함께 봅니다. 동맹의 성장만으로는 자국 확장 조건을 대체할 수 없습니다.',
 coalition:'이 모드는 국가별 목표보다 동맹 전체의 항구 통제력을 봅니다. 자신의 본토를 지키면서 동맹과 함께 작전 거점을 확보해야 합니다.'
};
const h=(tag,text,cls)=>{const x=document.createElement(tag);if(text)x.textContent=text;if(cls)x.className=cls;return x};
const titleFor=k=>sdPeriodNationName(k);
const stage=$('sd98SectorStage'),overview=$('sd98Overview'),region=h('div','','sd103Panel'),country=h('section','','sd103Panel');
region.id='sd103Region';region.setAttribute('aria-live','polite');stage.append(region);
country.id='sd103Country';country.setAttribute('aria-labelledby','sd103CountryTitle');overview.querySelector('h3').after(country);
const countryInfo=$('countryPreview8');
if(countryInfo){const d=h('details','','sd103Roster');d.append(h('summary','대표 함정·인물 자세히'));countryInfo.before(d);d.append(countryInfo)}
const list=xs=>{const u=h('ul');u.append(...xs.map(x=>h('li',x)));return u};
const block=(label,cls,...body)=>{const sec=h('section','','sd103Block '+cls);const content=h('div','','sd103BlockBody');content.append(...body);sec.append(h('h5',label),content);return sec};
const more=(label,rows)=>{const d=h('details','','sd103More');d.append(h('summary',label),...rows.filter(Boolean).map(r=>h('p',r,'sd103Note')));return d};
const line=(label,text)=>{const item=h('div','','sd103Fact');item.append(h('dt',label),h('dd',text));return item};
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
// Read only the selected month's historical scenario records. Reference is not a prediction of an alternate setup.
const turningPoints={
 jp:{
  1939:'중화민국과 교전 중입니다. 본토와 중국 연안에 전력을 쓰고 있지만, 미국·영국과의 태평양 전쟁은 아직 시작되지 않았습니다.',
  1940:'중화민국과의 전쟁이 이어지고 있습니다. 마닐라와 싱가포르는 아직 일본제국이 통제하지 않아 남쪽 보급로를 일본제국 항구만으로 이을 수 없습니다.',
  1941:'중화민국과 교전하고 있으나 1월에는 미국과 아직 교전 상태가 아닙니다. 연말 개전 뒤 차지하는 항구를 처음부터 보유하지 않습니다.',
  1942:'미드웨이 해전에서 항공모함 전력을 잃었지만, 마닐라·싱가포르·사이판은 아직 통제하고 있습니다. 미국·영국과 전쟁을 이어가려면 본토에서 이 전진기지까지 이어지는 보급로를 지켜야 합니다.',
  1943:'라바울은 일본제국 통제지만 과달카날은 미국 거점입니다. 남태평양에서 전진기지가 갈려 있어, 바깥 항구를 오가는 보급과 방어를 함께 챙겨야 합니다.',
  1944:'사이판과 콰잘레인은 아직 일본제국 통제지만 연합군은 길버트 제도에 거점을 확보했습니다. 중부 태평양에서는 본토와 전진기지 사이의 연결을 유지하는 것이 중요합니다.'
 },
 us:{1941:'1월에는 일본제국과 아직 교전하지 않습니다. 태평양에서 기존 기지를 활용하되, 연말 개전 이후의 항구 배치를 앞당겨 적용하지 않습니다.',
  1942:'미드웨이 해전 이후입니다. 마닐라와 싱가포르는 일본제국 통제이므로, 이미 확보한 전진기지를 유지하며 동맹과 태평양 보급망을 넓혀야 합니다.'},
 nl:{1942:'동인도의 주요 항구가 일본제국 통제에 놓여 있습니다. 유럽 본토와 아시아 항만에서 같은 출발 전력을 기대할 수 없으므로, 먼 교역망을 다시 잇는 일이 과제입니다.'},
 no:{1941:'독일은 트론헤임을 통제합니다. 노르웨이 해군이 활동할 수 있는 항구와 역사상 독일이 점령한 항구를 구분해서 북해 연결망을 살펴야 합니다.'},
 it:{1943:'트리폴리는 아직 이탈리아 통제입니다. 본토와 북아프리카의 항구를 오가는 보급이 중요하지만, 지중해 해상권을 본토 항구만으로 확보할 수는 없습니다.'}
};
const recordOrder=(k,rows)=>{const order=sd92Regional.profiles[k]?.[1]??[];return [...rows].sort((a,b)=>(order.includes(a)?order.indexOf(a):99)-(order.includes(b)?order.indexOf(b):99)||titleFor(a).localeCompare(titleFor(b),'ko'))};
function openingFacts(k,y){
 const anchors=new Set(sd92Regional.anchorIds(k)),peers=nations.filter(n=>n!==k);
 const matrix=sd33Matrix(y*100+scenarioMonth(y));
 const pairAt=(a,b)=>matrix[pair(a,b)]||'peace';
 const get=type=>recordOrder(k,peers.filter(n=>sdBriefFactionKind(k,n,nations,pairAt)===type));
 const ports=sd91Scenario.records().filter(r=>anchors.has(r.i)&&sd91Scenario.verified(r.i,y)).map(r=>{
  const owner=sd91Scenario.verified(r.i,y);
  return {i:r.i,name:r.name,owner,role:CITIES[r.i]?.[3]||'항구',status:owner===k?'own':owner==='neutral'?'unclaimed':pairAt(k,owner)};
 });
 return {war:get('war'),ally:get('ally'),neutral:get('neutral'),other:get('other'),ports};
}
const relationList=xs=>xs.length?xs.slice(0,3).map(titleFor).join(' · ')+(xs.length>3?' 외 '+(xs.length-3)+'개국':''):'없음';
function portGroups(ports,k,regional,difficulty,count){
 const nation=sd30SetupProfile(k,count,difficulty),planned=new Set(pickNations9(k,+$('nationCount9').value));
 const expanding=regional&&['major','regional'].includes(nation?.kind);
 const isCandidate=p=>expanding&&(p.status==='unclaimed'||(['ally','war'].includes(p.status)&&planned.has(p.owner)));
 const own=ports.filter(p=>p.status==='own'),others=ports.filter(p=>p.status!=='own').sort((a,b)=>Number(isCandidate(b))-Number(isCandidate(a)));
 if(!ports.length)return null;
 const section=h('section','','sd103Ports');section.append(h('h6','주요 항구 · 역사 기준','sd103Stamp'));
 for(const [heading,entries] of [['자국 거점',own],['그 외 거점',others]]){
  if(!entries.length)continue;
  const list=h('dl','','sd103Facts sd103PortFacts');
  for(const p of entries){
   const owner=p.status==='unclaimed'?'미확보':p.status==='own'?'':titleFor(p.owner);
   const entry=line(p.name,[p.role,owner].filter(Boolean).join(' · '));entry.dataset.port=p.name;entry.dataset.status=p.status;
   if(isCandidate(p)){const badge=h('small','목표 후보','sd103PortBadge');entry.lastElementChild.append(badge)}
   list.append(entry);
  }
  section.append(h('p',heading,'sd103PortGroup'),list);
 }
 if(others.some(isCandidate))section.append(h('p','목표 후보의 실제 포함 여부와 필요 수는 시작 편성에서 확정됩니다.','sd103Note'));
 return section;
}
let last='',lastRegion='';
function paint(key){
 const k=$('startSide').value,y=+$('startYear').value,mode=$('sd16Mode').value,hist=$('historyMode').value,difficulty=$('difficulty').value,goal=$('goal').value,count=+$('portCount9').value||18,regional=!!window.sd92Regional?.enabled();
 const sector=sd98Campaign.sectors().find(x=>x.key===key)??sd98Campaign.sectors().find(x=>x.keys.includes(k));
 if(!sector||!SIDES[k])return;
 const vk=y+'|'+sector.key;
 if(vk!==lastRegion){lastRegion=vk;region.replaceChildren(h('h4',startLabel104(y)+' · '+sector.title),more('권역 상황 보기',[(byYear[sector.key]?.[y]??julyRegion[sector.key]?.[y])??'출발 항구는 국가별 지도에서 확인하세요.']))}
 const id=[vk,k,goal,mode,hist,difficulty,count,regional,$('nationCount9').value,pickNations9(k,+$('nationCount9').value).join(',')].join('|');if(id===last)return;last=id;country.dataset.country=k;country.dataset.year=String(y);
 const head=h('h4',titleFor(k)+' · '+startLabel104(y));head.id='sd103CountryTitle';head.tabIndex=-1;
 const emblem=h('img','','sd103TitleFlag');const flag=sdEraEnsign(k,y,scenarioMonth(y));emblem.src=flag.src;emblem.dataset.ensign=flag.kind;emblem.alt='';emblem.setAttribute('aria-hidden','true');head.prepend(emblem);
 country.replaceChildren(head);
 const record=sd92Regional.profiles[k],facts=h('dl','','sd103Facts');if(Number.isInteger(HOMES[k]))facts.append(line('본토 거점',CITIES[HOMES[k]][0]));
 if(record)facts.append(line('주요 해역',record[0]));country.append(facts);
 const nationSector=sd98Campaign.sectors().find(x=>x.keys.includes(k))||sector;
 if(!sector.keys.includes(k))country.append(h('small','아래는 탐색 권역이 아니라 플레이 국가 기준입니다.','sd103Note'));
 const historical=mode==='historic'&&hist==='guided';
 const context=focus[k]??'본토 항구와 주변국의 관계를 확인하세요.';
 const current=[];
 if(historical){
   const o=openingFacts(k,y);current.push(h('p',turningPoints[k]?.[y]??context));
   const summary=h('dl','','sd103Facts sd103NowState');summary.append(line('교전',relationList(o.war)),line('동맹',relationList(o.ally)),line('중립',relationList(o.neutral)),line('그 외',relationList(o.other)));current.push(summary);
   const ports=portGroups(o.ports,k,regional,difficulty,count);if(ports)current.push(ports);
 }else{
   current.push(h('p',context));
   current.push(h('p','이 모드의 실제 진영과 항구 통제국은 참가국과 규모에 맞춰 시작 때 정해집니다.','sd103Note sd103NowState'));
 }
 country.append(block('현재 상황','sd103Context',...current));
 const timeContext=byYear[nationSector.key]?.[y]??julyRegion[nationSector.key]?.[y];
 if(timeContext){
   const date=h('p',nationSector.title,'sd103Stamp');
   country.append(block('권역 정세','sd103History',date,h('p',timeContext),...(historical?[]:[h('p','이 권역 설명은 역사 참고입니다.','sd103Note')])));
 }

 const g=goalText(goal,k,count,difficulty);
 country.append(block('목표의 배경','sd103Why',h('p',optionalGoalWhy[goal]??strategy[k])));
 const ending=block('엔딩 조건','sd103Ending',h('h6',g.title),list(g.rows));
 if(g.note)ending.querySelector('.sd103BlockBody').append(h('p',g.note,'sd103Note'));
 country.append(ending);const ensignPanel=sdEraEnsignPanel(k,y);if(ensignPanel)country.append(ensignPanel);
 const legacy=$('sd30Preview');if(legacy)legacy.hidden=true;

}
function reveal(){requestAnimationFrame(()=>{const h=$('sd103CountryTitle');if(!$('setup8').open||!h)return;h.focus({preventScroll:true});if(matchMedia('(max-width:760px)').matches)h.scrollIntoView({block:'start',behavior:'instant'})})}
const css=h('style');css.textContent=`
#setup8 .sd103Panel{background:linear-gradient(145deg,#23424c,#162e3b);border:1px solid #a59975;padding:9px;min-width:0;color:#edf3ec}
#setup8 #sd103Region{margin-top:7px;border-left:3px solid #dfbe7f}
#setup8 .sd103Panel h4{margin:0 0 5px!important;color:#f5d99e;font-size:15px!important;line-height:1.35}
#setup8 .sd103Panel p,#setup8 .sd103Panel li{font-size:13px;line-height:1.55;margin:3px 0;overflow-wrap:anywhere}
#setup8 .sd103Facts{display:grid;gap:3px;margin:6px 0}
#setup8 .sd103Fact{display:grid;grid-template-columns:minmax(68px,auto) 1fr;gap:8px;align-items:baseline;min-width:0;font-size:12px}
#setup8 .sd103Fact dt{color:#f5dba7;font-weight:700}
#setup8 .sd103Fact dd{margin:0;color:#f1f5ef;overflow-wrap:anywhere}
#setup8 .sd103Block{margin-top:8px;min-width:0;border:1px solid #4b6d75;background:#122b38}
#setup8 .sd103Block h5{color:#fff1ca;font-size:14px;line-height:1.4;margin:0;padding:5px 8px;background:#2c4851;border-bottom:1px solid #65878a;font-weight:800}
#setup8 .sd103BlockBody{padding:5px 8px 7px;color:#f1f5ef}
#setup8 .sd103BlockBody>p+p{margin-top:6px}
#setup8 .sd103Why h5,#setup8 .sd103Ending h5{background:#51462f;border-bottom-color:#9b8250}
#setup8 .sd103BlockBody .sd103Stamp,#setup8 .sd103Ending h6{font-weight:700;color:#f4dfb4;margin:2px 0 5px;font-size:13px}
#setup8 .sd103Ports,#setup8 .sd103NowState{border-top:1px solid #566d71;padding-top:5px}
#setup8 .sd103Ports .sd103PortGroup{margin:6px 0 1px;font-size:12px;font-weight:700;color:#cfebdf}
#setup8 .sd103PortFacts{margin:2px 0 5px}
#setup8 .sd103PortBadge{display:inline-block;margin-inline-start:5px;color:#f7d593;font-size:10px;border:1px solid #81704d;border-radius:3px;padding:0 3px;white-space:nowrap}
#setup8 .sd103Panel ul{padding-inline-start:1.3em;margin:0}
#setup8 .sd103Panel .sd103Note{color:#cbdcd9;font-size:12px}
#setup8 .sd103More>summary{min-height:44px;cursor:pointer;align-content:center;color:#f2d7a4}
#setup8 .sd103Roster #countryPreview8{grid-template-columns:48px minmax(0,1fr);gap:8px;align-items:start}#setup8 .sd103Roster #countryPreview8>img{width:48px}#setup8 .sd103Roster #countryPreview8>.ship-art,#setup8 .sd103Roster #countryPreview8>#sd84Preview{grid-column:1/-1}#setup8 .sd103Roster #countryPreview8 p{word-break:keep-all;overflow-wrap:anywhere}#setup8 .sd103Roster>summary{min-height:44px;cursor:pointer;color:#f2d7a4;align-content:center}
#setup8 #sd103CountryTitle{scroll-margin-block-start:10px}
#setup8 .sd103TitleFlag{display:inline-block;width:28px;height:18px;object-fit:contain;vertical-align:-2px;margin-inline-end:6px;border:1px solid #aeb3a1}
`;document.head.append(css);
window.sd103Brief={paint,reveal,goalText};sd98Campaign.sync();
for(const id of ['difficulty','portCount9','sd92Regional'])$(id)?.addEventListener('change',()=>sd98Campaign.sync());
const u=updateSetup9;updateSetup9=function(...args){const r=u(...args);const picked=$('sd98Sectors').querySelector('[aria-pressed=true]');if(picked)paint(picked.dataset.sector);return r};
})();
