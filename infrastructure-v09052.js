/* v0.9052: optional multi-turn civilian infrastructure investments. Fictional economic game rules. */
(()=>{
const kinds={
 market:{label:'상업 유통센터',gold:55,steel:6,parts:4,turns:3,bonus:'항구 기준 세입 +3금',upgradeBonus:'항구 기준 세입 +6금'},
 food:{label:'지역 식량 저장시설',gold:45,steel:4,parts:2,turns:3,bonus:'식량 생산 +4점/턴',upgradeBonus:'식량 생산 +8점/턴'},
 workshop:{label:'민간 정비·부품 공방',gold:65,steel:10,parts:6,turns:4,bonus:'부품 생산 +3점/턴',upgradeBonus:'부품 생산 +6점/턴'},
 refinery:{label:'지역 정유시설',gold:70,steel:10,parts:6,turns:4,bonus:'석유 생산 +4점/턴',upgradeBonus:'석유 생산 +8점/턴'},
 steelworks:{label:'지역 제철 공방',gold:65,steel:8,parts:6,turns:4,bonus:'철강 생산 +4점/턴',upgradeBonus:'철강 생산 +8점/턴'}
};
const limit=4;
function upgradeSpec(q){return {...q,label:q.label+' 확장',gold:Math.ceil(q.gold*1.6),steel:q.steel*2,parts:q.parts*2,turns:q.turns+1,bonus:q.upgradeBonus}}
function eligibility(q,c){
 if(!q||!c.owned)return '자국 항구를 선택하세요';
 if(c.ended)return '현재 명령 불가';
 if(c.active)return '다른 사업 진행 중';
 if(c.upgrade&&(!c.built||c.level!==1||c.built!==c.kind))return '확장 가능한 기존 시설 없음';
 if(!c.upgrade&&c.built)return '이미 건설된 항구';
 if(!c.upgrade&&c.count>=4)return '전국 사업 한도 도달';
 if(c.damage>=40||c.order<60)return '피해 복구·치안 개선 필요';
 if(c.work)return '이번 턴 시설·민생 작업 완료';
 if(c.gold-q.gold<c.reserve)return '예비 자금 부족';
 if(c.steel<q.steel||c.parts<q.parts)return '건설 물자 부족';
 return ''
}
const data=()=>state?.infrastructure62;
function plan(i,k,upgrade=false){
 const base=kinds[k],q=base&&(upgrade?upgradeSpec(base):base);if(!q||!state||!Number.isInteger(i)||!portOn9(i)||!mine(i))return null;
 const d=eco06(),x=d.cities[i],a=data();
 const reason=eligibility(q,{owned:true,ended:!!battle||ended()||home09||building9,active:!!a?.active,built:built(i),kind:k,level:level(i),upgrade,count:Object.keys(a?.done||{}).length,damage:x.damage,order:x.order,work:x.work===state.turn,gold:state.gold,reserve:Math.max(0,prefs01().reserve),steel:d.res.steel,parts:d.res.parts});
 return {i,k,...q,upgrade,ok:!reason,reason,ready:state.turn+q.turns,goalWarning:!!state.national30?.gold&&state.gold-q.gold<state.national30.gold}
}
function start(i,k,upgrade=false){
 const p=plan(i,k,upgrade);if(!p?.ok)return false;
 const d=eco06(),a=state.infrastructure62??={active:null,done:{}};
 state.gold-=p.gold;d.res.steel-=p.steel;d.res.parts-=p.parts;d.cities[i].work=state.turn;
 a.active={i,k,started:state.turn,ready:p.ready,...(upgrade?{upgrade:true}:{})};log(state.logs,name(i)+' · '+p.label+' 착공 · '+p.turns+'턴');
 render();persist();drawEco06();return true
}
function built(i){return data()?.done?.[i]?.k||null}
function level(i){return built(i)?(data().done[i].level||1):0}
function effective(i){if(!state||!portOn9(i)||!mine(i))return null;const k=built(i);if(!k)return null;const x=eco06().cities[i];return x.damage<40&&x.order>=60?k:null}
window.sd62Infrastructure={plan,start,built,effective,level,limit,upgradeSpec,eligibility};
const prod=production06;production06=function(i){const r=prod(i),k=effective(i);const n=level(i);if(k==='food')r.food+=4*n;if(k==='workshop')r.parts+=3*n;if(k==='refinery')r.oil+=4*n;if(k==='steelworks')r.steel+=4*n;return r};
const yieldBase=baseYield05;baseYield05=function(i){return yieldBase(i)+(effective(i)==='market'?3*level(i):0)};
function finishProject(nextTurn){
 const a=data(),p=a?.active;if(!p)return;
 if(!mine(p.i)||!portOn9(p.i)){a.active=null;log(state.logs,'국가 기반시설 사업 중단 · 항구 상실');return}
 if(nextTurn<p.ready)return;
 const x=eco06().cities[p.i];
 if(x.damage>=40||x.order<60){a.active=null;log(state.logs,name(p.i)+' · 기반시설 사업 중단 · 피해·치안 조건 미충족');return}
 a.done[p.i]={k:p.k,turn:nextTurn,...(p.upgrade?{level:2}:{})};a.active=null;log(state.logs,name(p.i)+' · '+kinds[p.k].label+(p.upgrade?' 확장':'')+' 완공')
}
const tick=econTick06;econTick06=function(){tick();finishProject(state.turn+1)};
const cap=capture;capture=function(i,k){cap(i,k);const a=data();if(a?.active?.i===i&&!mine(i)){a.active=null;log(state.logs,name(i)+' · 진행 중인 기반시설 사업 중단')}};
const valid=validate02;validate02=function(d){
 const x=valid(d),s=x.state,a=s.infrastructure62;if(a===undefined)return x;
 const ports=s.activePorts9||CITIES.map((_,i)=>i),isPort=i=>Number.isInteger(i)&&ports.includes(i),isKind=k=>Object.hasOwn(kinds,k);
 if(!a||typeof a!=='object'||Array.isArray(a)||!a.done||typeof a.done!=='object'||Array.isArray(a.done)||Object.keys(a.done).length>limit)throw Error('기반시설 저장 오류');
 for(const [i,p] of Object.entries(a.done)){if(String(Number(i))!==i||!isPort(+i)||!p||!isKind(p.k)||!Number.isInteger(p.turn)||p.turn<1||p.turn>s.turn+1||(p.level!==undefined&&p.level!==2))throw Error('완공 기록 오류')}
 const p=a.active;if(p!==null&&(!p||!isPort(p.i)||s.cities[p.i].owner!==s.side||(p.upgrade===true?(!a.done[p.i]||a.done[p.i].k!==p.k||a.done[p.i].level===2):(p.upgrade!==undefined||!!a.done[p.i]||Object.keys(a.done).length>=limit))||!isKind(p.k)||!Number.isInteger(p.started)||p.started<1||p.started>s.turn||p.ready!==p.started+kinds[p.k].turns+(p.upgrade?1:0)||p.ready<=s.turn))throw Error('건설 사업 기록 오류');
 return x
};
const style=document.createElement('style');style.textContent='#sd62Infrastructure{margin:7px 0;padding:8px;border:1px solid #657d79;background:#193441}#sd62Infrastructure summary{min-height:40px;cursor:pointer;color:var(--gold);font-weight:bold}#sd62Infrastructure[hidden]{display:none!important}#sd62Infrastructure select{width:100%;min-height:42px}#sd62Infrastructure .sd62Grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(145px,1fr));gap:5px;margin:5px 0}#sd62Infrastructure button{min-height:52px;text-align:left;white-space:normal}#sd62Infrastructure b,#sd62Infrastructure small{display:block;overflow-wrap:anywhere}#sd62Infrastructure p{line-height:1.5;margin:5px 0;font-size:12px}#sd62Infrastructure:not([open])>:not(summary){display:none!important}';document.head.append(style);
let selected=null,session=null,expanded=false;
function draw(){
 if(!state||home09||building9||battle||ecoTab06!=='cities')return;
 const host=$('ecoPane06'),ports=ownedPorts06(state.side);if(!host||!ports.length)return;
 if(session!==state){session=state;selected=HOMES[state.side];expanded=false}
 if(!ports.includes(selected))selected=ports[0];
 const a=data(),count=Object.keys(a?.done||{}).length,box=document.createElement('details');box.id='sd62Infrastructure';box.open=expanded||!!a?.active;box.addEventListener('toggle',()=>{expanded=box.open});
 const title=document.createElement('summary');title.textContent='중장기 국가 발전 사업 · 완공 '+count+'/'+limit+(a?.active?' · 진행 중':'');box.append(title);
 const note=document.createElement('p');note.textContent='전국 동시 1건·항구당 1건·전국 최대 '+limit+'건. 비용 선납, 3~4턴 후 완공. 기존 시설은 한 번 확장 가능(4~5턴, 효과 2배). 확장 중 기존 시설 효과 유지. 피해 40% 이상 또는 치안 60 미만이면 효과 중단. 완공 전에 항구 상실·완공 조건 미충족 시 사업 취소(환급 없음).';box.append(note);
 if(a?.active){const p=a.active,b=document.createElement('p');b.id='sd62Progress';b.textContent=name(p.i)+' · '+kinds[p.k].label+(p.upgrade?' 확장':'')+' · '+Math.max(0,p.ready-state.turn)+'턴 남음';box.append(b)}
 const picker=document.createElement('select');picker.id='sd62Port';picker.setAttribute('aria-label','사업 항구');for(const i of ports)picker.add(new Option(name(i)+(built(i)?' · '+level(i)+'단계':''),i));picker.value=String(selected);picker.onchange=()=>{selected=+picker.value;expanded=true;drawEco06()};box.append(picker);
 const grid=document.createElement('div');grid.className='sd62Grid';
 for(const k of Object.keys(kinds)){const p=plan(selected,k);if(!p)continue;const b=document.createElement('button');b.type='button';b.dataset.sd62Project=k;b.disabled=!p.ok;const h=document.createElement('b'),n=document.createElement('small'),info=document.createElement('small');h.textContent=p.label;n.textContent=p.gold+'금 · 철강 '+p.steel+' · 부품 '+p.parts+' · '+p.turns+'턴';info.textContent=p.bonus+(p.reason?' · '+p.reason:'')+(p.goalWarning?' · 엔딩 자금 목표 미달 예상':'');b.append(h,n,info);b.onclick=()=>{if(confirm(p.label+' 착공? '+n.textContent))start(p.i,p.k)};grid.append(b)}if(built(selected)){const k=built(selected),p=plan(selected,k,true),b=document.createElement('button');b.type='button';b.id='sd77Upgrade';b.disabled=!p.ok;const h=document.createElement('b'),n=document.createElement('small');h.textContent=p.label+' · 2단계';n.textContent=p.gold+'금 · 철강 '+p.steel+' · 부품 '+p.parts+' · '+p.turns+'턴 · '+p.bonus+(p.reason?' · '+p.reason:'')+(p.goalWarning?' · 엔딩 자금 목표 미달 예상':'');b.append(h,n);b.onclick=()=>{if(confirm(h.textContent+' 착공? '+n.textContent))start(selected,k,true)};grid.prepend(b)}box.append(grid);
 for(const [i,p] of Object.entries(a?.done||{})){const n=document.createElement('p');n.dataset.sd62Completed=i;n.textContent=name(+i)+' · '+kinds[p.k].label+' · '+level(+i)+'단계 · '+(effective(+i)?(level(+i)===2?kinds[p.k].upgradeBonus:kinds[p.k].bonus):'현재 효과 없음');box.append(n)}
 host.prepend(box)
}
const drawBase=drawEco06;drawEco06=function(){drawBase();draw()};
function brief(){
 const host=$('sd29Advice');if(!host||!state||building9||home09||battle||section8!=='map'||ended())return;
 host.querySelector('#sd62Brief')?.remove();const p=data()?.active,g=state.national30;if(!p&&!['small','neutral'].includes(g?.kind))return;
 const b=document.createElement('button');b.type='button';b.id='sd62Brief';b.textContent=p?'국가 발전 사업 · '+name(p.i)+' · '+Math.max(0,p.ready-state.turn)+'턴 남음':'국가 발전 사업 · 중장기 경제 투자 검토';b.onclick=()=>{openEco06();ecoTab06='cities';expanded=true;drawEco06()};host.append(b)
}
const ren=render;render=function(){ren();brief()};
const ss=sectionSwitch8;sectionSwitch8=function(...a){const r=ss(...a);brief();return r};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9067'};updateHome09();
})();
