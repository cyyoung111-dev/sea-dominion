/* Country-centered regional campaigns. These are game-design sea lanes,
   not historical territorial-water boundaries or political intentions. */
(()=>{
const profiles={"us":["태평양 보급선·전진기지",["jp","au","nz","cn","uk","nl","ca"],["진주만","미드웨이","마닐라","웨이크섬","라바울"]],"jp":["서태평양·동남아 해상 교통",["us","cn","uk","nl","au","th","nz","su"],["요코스카","마닐라","사이판","싱가포르","바타비아"]],"uk":["북대서양 호송·지중해 통로",["de","ca","fr","no","it","nl","us","pl","au"],["스캐퍼플로","포츠머스","핼리팩스","지브롤터","몰타"]],"de":["북해·대서양 접근권",["uk","no","fr","nl","pl","ca","su","it"],["빌헬름스하펜","킬","브레스트","베르겐","트론헤임"]],"it":["중앙 지중해 항로",["uk","gr","fr","de","ro"],["타란토","몰타","알렉산드리아","트리폴리","비제르테"]],"fr":["대서양·서지중해 함대 재건",["de","uk","it","nl","ca","us"],["브레스트","로리앙","툴롱","카사블랑카","다카르"]],"su":["발트해·흑해 및 북방 보급",["de","fi","ro","pl","no","uk","se","jp"],["무르만스크","크론슈타트","세바스토폴","노보로시스크","오데사"]],"nl":["동인도 항로·본토 연결",["jp","au","uk","us","de","th","nz"],["덴헬더","바타비아","수라바야","암본","발릭파판"]],"au":["남태평양·호주 연안 방어",["jp","nz","us","uk","nl","th"],["시드니","다윈","포트모르즈비","라바울","프리맨틀"]],"ca":["북대서양 호송망",["de","uk","us","no","fr","nl"],["핼리팩스","세인트존","퀘벡","뉴욕","포츠머스"]],"pl":["발트해 본토 방어·망명 함대",["de","su","uk","no","se","fi"],["그디니아","헬","킬","크론슈타트"]],"no":["노르웨이 연안·북해 호송",["de","uk","se","su","nl","ca"],["오슬로","베르겐 외항","트롬쇠","스캐퍼플로"]],"gr":["에게해·동지중해 방어",["it","uk","de","fr","ro"],["피레아스","살라미스","수다만","알렉산드리아"]],"nz":["남태평양 해상 방위",["jp","au","us","uk","nl"],["오클랜드","웰링턴","리틀턴","누메아","라바울"]],"cn":["동아시아 연안 회복",["jp","us","uk","su","th","nl"],["상하이","칭다오","푸저우","샤먼","광저우"]],"fi":["핀란드만·발트해 방어",["su","de","se","no","pl","uk"],["헬싱키","투르쿠","한코","코트카"]],"ro":["흑해·다뉴브 하구 방어",["su","de","it","gr","uk"],["콘스탄차","술리나","툴체아","갈라치"]],"br":["남대서양 호송망",["de","us","uk","fr","ca"],["리우데자네이루","헤시피","살바도르","포르탈레자","다카르"]],"th":["타이만·말라카 항로",["jp","uk","nl","cn","au"],["사타힙","방콕","송클라","푸껫","싱가포르"]],"se":["발트해 무장 중립",["de","fi","no","su","pl","uk"],["카를스크로나","스톡홀름","예테보리","말뫼"]]};
Object.assign(profiles,{"tr":["보스포루스·다르다넬스와 흑해",["su","gr","ro","uk","it","de"],["이스탄불","괼쥐크","차나칼레","이즈미르","트라브존"]],"es":["지브롤터 접근로·서지중해·대서양",["pt","uk","fr","it","de","ar"],["카디스","카르타헤나","페롤","비고","팔마"]],"pt":["대서양·아조레스 항로",["es","uk","de","fr","za","br"],["리스본","포르투","폰타델가다","푼샬","루안다"]],"ar":["라플라타강 하구·남대서양",["br","cl","uk","us","de","es"],["부에노스아이레스","푸에르토벨그라노","마르델플라타","푸에르토마드린","우수아이아"]],"za":["희망봉·남대서양과 인도양 연결",["uk","de","pt","au","br","fr"],["사이먼스타운","케이프타운","더반","포트엘리자베스","이스트런던"]],"dk":["덴마크 해협·발트해",["de","no","se","uk","fi","pl"],["코펜하겐","오르후스","프레데릭스하운","에스비에르","올보르"]],"cl":["남태평양·마젤란 해협",["ar","us","uk","br","jp","de"],["발파라이소","탈카우아노","이키케","안토파가스타","푼타아레나스"]]});
const enabled=()=>!!$('sd92Regional')?.checked&&$('goal').value==='national'&&$('size9').value!=='world'&&!manualNations01;
function participants(side,n,available=nations){const p=profiles[side];if(!p)return null;return [...new Set([side,...p[1],...available.filter(k=>k!==side)])].filter(k=>available.includes(k)).slice(0,n)}
function anchorIds(side){return (profiles[side]?.[2]||[]).map(n=>CITIES.findIndex(c=>c[0]===n)).filter(i=>i>=0)}
function priority(side,allowed,picked,owners){if(!enabled()||!profiles[side])return [];return anchorIds(side).filter(i=>!picked.has(i)&&(owners[i]==='neutral'||allowed.includes(owners[i])))}
const previous=pickNations9;pickNations9=function(side,count){return enabled()&&profiles[side]?participants(side,count):previous(side,count)};
const wrap=document.createElement('section');wrap.id='sd92RegionalPanel';wrap.innerHTML='<label><input type="checkbox" id="sd92Regional" checked> 국가별 맞춤 해역·관련국 자동 구성</label><p id="sd92RegionalHint"></p><div id="sd92RegionalCountries"></div><p id="sd92RegionalPorts"></p><small>국가별 목표에 적용됩니다. 세계 규모·세계 제패·직접 국가 선택은 기존 방식을 유지합니다. 동맹 균형 모드에서는 참가국을 먼저 선정하고 양 진영을 배정합니다. 항구 기준 작전 해역이며 실제 영해 경계가 아닙니다.</small>';
$('scalePreview9').after(wrap);
function paint(){const side=$('startSide').value,p=profiles[side],on=enabled();$('sd92Regional').disabled=$('goal').value!=='national'||$('size9').value==='world'||!!manualNations01;if(!p)return;
 const count=Number($('nationCount9').value)||4,ks=pickNations9(side,count),label=k=>(SIDES[k]||k).replace(' 해군','');
 $('sd92RegionalHint').textContent=on?'주요 작전 해역: '+p[0]:'맞춤 구성 미적용 · 기존 캠페인 규모 및 참가국 방식';
 $('sd92RegionalCountries').textContent='참가 예정 국가: '+ks.map(label).join(' · ');
 $('sd92RegionalPorts').textContent='주요 작전 항구 후보: '+p[2].join(' · ')+' (참가 규모와 실제 통제권에 따라 선정)';
}
const up=updateSetup9;updateSetup9=function(...a){const r=up(...a);paint();return r};
$('sd92Regional').onchange=()=>updateSetup9();
for(const id of ['startSide','goal','size9','sd16Mode','historyMode','startYear','nationCount9','portCount9','nationSelectMode01'])$(id).addEventListener('change',()=>updateSetup9());
function goalScope(g){
 if(!enabled()||!profiles[state.side])return null;
 const ids=anchorIds(state.side).filter(portOn9),small=g.kind==='small'||g.kind==='neutral',mineAtStart=ids.filter(mine);
 if(small){if(!mineAtStart.length)return null;return {title:profiles[state.side][0],ports:mineAtStart,own:true,target:Math.min(mineAtStart.length,2)}}
 const eligible=ids.filter(i=>friendly(i)||state.cities[i].owner==='neutral'||relation(state.side,state.cities[i].owner)==='war');
 if(!eligible.length)return null;const initial=eligible.filter(friendly).length;
 return {title:profiles[state.side][0],ports:eligible,own:false,target:Math.min(eligible.length,Math.max(1,Math.min(2,initial+1)))};
}
function goalRow(scope){if(!scope)return null;return [scope.title+' · '+(scope.own?'자국 주요 항구 유지':'자국·동맹 주요 항구'),scope.ports.filter(i=>portOn9(i)&&(scope.own?mine(i):friendly(i))).length,scope.target]}
function validate(s,scope){if(!scope)return;const p=profiles[s.side],allowed=s.activePorts9||CITIES.map((_,i)=>i),ids=anchorIds(s.side);if(!p||scope.title!==p[0]||typeof scope.own!=='boolean'||scope.own!==['small','neutral'].includes(s.national30.kind)||!Array.isArray(scope.ports)||!scope.ports.length||new Set(scope.ports).size!==scope.ports.length||scope.ports.some(i=>!Number.isInteger(i)||!allowed.includes(i)||!ids.includes(i))||!Number.isInteger(scope.target)||scope.target<1||scope.target>Math.min(2,scope.ports.length))throw Error('국가별 작전 해역 목표 저장 오류')}
const css=document.createElement('style');css.textContent='#sd92RegionalPanel{margin:6px 0;padding:8px;border:1px solid #af9e7b;background:#203b48;color:#e9e1cf;min-width:0}#sd92RegionalPanel label{display:flex;gap:6px;align-items:center;min-height:44px;color:#eed6a1;font-weight:700;font-size:13px}#sd92RegionalPanel p,#sd92RegionalCountries,#sd92RegionalPanel small{font-size:12px;line-height:1.45;margin:4px 0;overflow-wrap:anywhere}';document.head.append(css);
window.sd92Regional={profiles,enabled,participants,anchorIds,priority,goalScope,goalRow,validate,paint};updateSetup9();updateHome09();
})();
