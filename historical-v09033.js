/* v0.9033: selected month-level historical diplomacy, abstract game factions, not a treaty database. */
(()=>{
const core=['uk','au','ca','nz'],west=['uk','au','ca','nz','fr','pl','no','nl','gr'],axis=['de','it','jp','ro'];
const events=[
 [193909,'유럽 전쟁 발발',(s,g,c)=>{g([...core,'fr','pl'],'ally');c(['de'],[...core,'fr','pl'],'war');s('su','pl','war')}],
 [193909,'남아프리카 연방 참전',(s,g,c)=>{g([...core,'za'],'ally');s('za','de','war')}],
 [193911,'겨울전쟁',(s)=>s('su','fi','war')],
 [194003,'겨울전쟁 종결',(s)=>s('su','fi','peace')],
 [194004,'노르웨이 전역',(s,g,c)=>{g([...core,'fr','pl','no'],'ally');s('de','no','war')}],
 [194004,'덴마크 점령 (게임 내 생존 전력)',(s)=>s('de','dk','war')],
 [194005,'네덜란드 참전',(s,g)=>{g([...core,'fr','pl','no','nl'],'ally');s('de','nl','war')}],
 [194006,'이탈리아 참전',(s,g,c)=>c(['it'],[...west.filter(k=>k!=='gr'),'za'],'war')],
 [194009,'삼국동맹',(s,g)=>g(['de','it','jp'],'ally')],
 [194010,'이탈리아·그리스 전쟁',(s)=>s('it','gr','war')],
 [194011,'루마니아 추축 진영 참가',(s,g)=>g(axis,'ally')],
 [194104,'그리스 전역',(s,g)=>{g(west,'ally');s('de','gr','war')}],
 [194106,'독일·소련 전쟁 및 핀란드 공동 교전',(s,g,c)=>{g([...west,'su'],'ally');c(['de','it','ro'],['su'],'war');s('de','fi','ally');s('su','fi','war');s('su','jp','peace')}],
 [194112,'미국 참전 및 태평양 전쟁 확대',(s,g,c)=>{g([...west,'su','us','cn','za'],'ally');c(['de','it','ro'],['us','za'],'war');c(['jp'],[...west,'us','cn','za'],'war');s('jp','th','ally');s('uk','fi','war')}],
 [194201,'태국·영국 교전',(s)=>s('th','uk','war')],
 [194208,'브라질 참전',(s,g,c)=>{g([...west,'us','cn','su','br','za'],'ally');c(['br'],['de','it'],'war')}],
 [194309,'이탈리아 휴전',(s,g,c)=>{c(['it'],[...west,'us','su','cn','br','jp','ro'],'peace');s('it','de','war')}],
 [194310,'이탈리아 대독 공동 교전',(s)=>{s('it','uk','ally');s('it','us','ally')}],
 [194408,'루마니아 진영 전환',(s,g,c)=>{c(['ro'],['de'],'war');c(['ro'],['jp','it','su','uk','us'],'peace')}],
 [194409,'핀란드 휴전 및 독일과 교전',(s)=>{s('fi','su','peace');s('fi','uk','peace');s('fi','de','war')}],
 [194502,'튀르키예 참전',(s)=>{s('tr','de','war');s('tr','jp','war')}],
 [194503,'아르헨티나 참전',(s)=>{s('ar','de','war');s('ar','jp','war')}],
 [194504,'칠레 대일 선전포고',(s)=>s('cl','jp','war')],
 [194508,'소련 대일 참전',(s)=>s('su','jp','war')]
];
function matrix(date){const m={};const set=(a,b,r)=>{if(a!==b)m[pair(a,b)]=r},group=(ks,r)=>{for(const a of ks)for(const b of ks)set(a,b,r)},cross=(aa,bb,r)=>{for(const a of aa)for(const b of bb)set(a,b,r)};
 for(const a of nations)for(const b of nations)set(a,b,'peace');group(core,'ally');set('jp','cn','war');
 if(date>=193905)set('de','it','ally');
 for(const [d,label,fn] of events)if(d<=date)fn(set,group,cross);
 return m;
}
window.sd33Matrix=matrix;
const locked=()=>!!state?.history33&&state.goal!=='world';
function apply(date,initial=false){const prev=state.history33?.date||date,old=state.diplomacy,next=matrix(date),prior=matrix(prev),changes=[];
 for(const [key,r] of Object.entries(next)){if(!initial&&prior[key]===r)continue;if(old[key]!==r){const [a,b]=key.split(':');if(nationOn9(a)&&nationOn9(b))changes.push(short03(a)+' / '+short03(b));if(old[key]==='ally'&&r!=='ally'&&(a===state.side||b===state.side)){const k=a===state.side?b:a;for(const i of ownedPorts06(k))if(ownFleets(i).length)relocatePlayer(i)}old[key]=r;delete state.truce[key]}}
 state.history33={date};
 if(!initial){for(const [d,label] of events)if(d>prev&&d<=date){log(state.logs,'역사 외교 · '+label);event07('역사 외교',label)}if(changes.length)log(state.logs,'외교 관계 '+changes.length+'건 변경')}
}
window.sd33Advance=date=>{if(state?.history33&&date>state.history33.date)apply(date)};
const freshBase=fresh;fresh=function(...args){if($('sd16Mode').value!=='historic'||$('historyMode').value==='free')return freshBase(...args);const save=persist;persist=()=>true;try{freshBase(...args);apply(date04(),true)}finally{persist=save}render();persist()};
const treaty=treaty07;treaty07=function(k,kind,i){if(locked()&&kind==='peace')return false;return treaty(k,kind,i)};
document.addEventListener('click',e=>{if(locked()&&e.target.closest('[data-dip],[data-dip07$=":peace"]')){e.preventDefault();e.stopImmediatePropagation();toast8('역사 외교 모드 · 주요 연대 이벤트로 변경')}},true);
const valid=validate02;validate02=function(d){const x=valid(d),s=x.state,h=s.history33;if(h!==undefined){const date=(s.startYear+Math.floor((s.turn-1)/12))*100+1+(s.turn-1)%12;if(!h||!Number.isInteger(h.date)||h.date!==date||s.history==='free'||s.alliance18)throw Error('역사 외교 연대 저장 오류')}return x};
const box=document.createElement('details');box.id='sd33History';box.innerHTML='<summary>역사 외교 연표</summary><p id="sd33HistoryMode" class="muted"></p><div id="sd33Events"></div><small>월 단위 주요 사건을 단순화합니다. 프랑스는 연합국 측 프랑스 전력, 핀란드의 독일 협력은 게임상 동맹으로 표시합니다. 항복·영토 강제 이전은 적용하지 않습니다.</small>';$('sd30Goals')?.after(box);if(!box.isConnected)$('sd29Report').after(box);
const css=document.createElement('style');css.textContent='#sd33History{border:1px solid var(--line);padding:8px;margin:6px 0;background:#193441}#sd33History[hidden]{display:none!important}#sd33History summary{cursor:pointer;min-height:30px;color:var(--gold)}#sd33Events p{font-size:12px;margin:3px 0}';document.head.append(css);
function paint(){box.hidden=building9||!state||home09||!!battle||section8!=='map';if(box.hidden)return;const h=state.history33;
 $('sd33HistoryMode').textContent=!h?'기존 저장 또는 대체역사 · 연표는 참고용':locked()?'역사 진영 유지 · 무역·지원·친선 활동 가능':'세계 제패 · 역사 시작 관계 및 연대 이벤트 적용, 수동 외교 허용';
 const date=date04(),rows=events.filter(e=>e[0]<=date).slice(-3).map(e=>[e,'발생 연대']);const future=events.filter(e=>e[0]>date).slice(0,3).map(e=>[e,'예정 연대']);$('sd33Events').replaceChildren(...[...rows,...future].map(([e,label])=>{const p=document.createElement('p');p.textContent=label+' · '+Math.floor(e[0]/100)+'년 '+e[0]%100+'월 · '+e[1];return p}));
}
function guard(){if(!locked())return;for(const b of document.querySelectorAll('[data-dip],[data-dip07$=":peace"]')){b.disabled=true;b.title='역사 진영 유지 · 연대 이벤트에 따라 변경'}}
const hq=renderHQ;renderHQ=function(){hq();guard()};const ops=draw07;draw07=function(){ops();guard()};
const ren=render;render=function(){ren();paint();guard()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const result=ss(...a);paint();guard();return result};
$('sd16Balance').querySelector('small').textContent='역사 기반 + 연대 제한: 주요 역사 외교 사건을 월 단위 반영합니다. 국가별·해상권·생존·동맹 승리는 진영 유지, 세계 제패는 수동 외교도 허용합니다. 대체역사 및 기존 저장은 유지합니다.';
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9033'};updateHome09();
})();
