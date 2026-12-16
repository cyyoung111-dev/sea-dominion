/* v0.9036: campaign epilogue using actual game records. No changes to victory conditions. */
(()=>{
const goalNames={national:'국가별 고유 목표',world:'세계 제패',coalition:'동맹 공동 승리',sea:'해상권 장악',survival:'생존'};
function report(){
 const d=ops07(),own=ownedPorts06(state.side),initial=state.initialPorts??null;
 const battleRecords=Object.values(d.battles),wins=battleRecords.reduce((n,x)=>n+(x.wins||0),0),losses=battleRecords.reduce((n,x)=>n+(x.losses||0),0);
 const officers=Object.entries(d.officerStats).filter(([j])=>PEOPLE[j]).map(([j,v])=>({j:+j,wins:v.wins||0,losses:v.losses||0})).sort((a,b)=>b.wins-a.wins||a.losses-b.losses||a.j-b.j).slice(0,3);
 const ships=Object.values(d.shipStats).filter(x=>typeof x.name==='string').sort((a,b)=>(b.wins||0)-(a.wins||0)||(a.losses||0)-(b.losses||0)).slice(0,3);
 const result=goalStatus(),win=own.length>0&&result.win;
 const changes=Array.isArray(state.startOwners01)?{gained:own.filter(i=>state.startOwners01[i]!==state.side),lost:state.startOwners01.map((k,i)=>k===state.side&&portOn9(i)&&!mine(i)?i:-1).filter(i=>i>=0)}:null;
 return {win,title:win?(state.goal==='national'&&state.national30?state.national30.title:goalNames[state.goal]||'승리'):'해군의 마지막 기록',turn:state.turn,ports:own.length,initial,ships:shipCount03(state.side),gold:state.gold,wins,losses,sunk:d.losses||0,officers,shipsRank:ships,changes,conditions:result.conditions||[],text:result.text,history:d.history.filter(e=>['해전','영토','역사 외교','교육','외교'].includes(e.type)).slice(0,12),trade:d.trade};
}
const art=(r)=>{let color=r.win?'#cbb57d':'#879c9f',svg='<rect width="96" height="32" fill="#203e4a"/><rect y="17" width="96" height="15" fill="#254f60"/><rect x="72" y="3" width="8" height="8" fill="'+color+'"/>';for(let x=0;x<96;x+=8){let h=3+(x*13%7);svg+='<rect x="'+x+'" y="'+(17-h)+'" width="8" height="'+h+'" fill="#506860"/>'}for(let x=4;x<96;x+=13)svg+='<rect x="'+x+'" y="'+(24+x%4)+'" width="9" height="1" fill="#6c9197"/>';svg+='<path d="M14 20H82V23H75V25H23V23H14Z" fill="#b7c8c5"/><rect x="31" y="16" width="35" height="4" fill="#9cafb1"/><rect x="45" y="11" width="10" height="5" fill="#c7d1c9"/><rect x="49" y="6" width="2" height="5" fill="#c7d1c9"/><rect x="51" y="7" width="12" height="5" fill="'+color+'"/>';return '<svg class="sd36Art" viewBox="0 0 96 32" shape-rendering="crispEdges" aria-hidden="true">'+svg+'</svg>'};
const panel=document.createElement('section');panel.id='sd36Ending';panel.hidden=true;panel.setAttribute('aria-label','캠페인 최종 기록');$('campaign').prepend(panel);
const css=document.createElement('style');css.textContent=`
#sd36Ending{background:#142e3b;border:2px solid #ad9967;padding:10px;margin:8px 0}#sd36Ending[hidden]{display:none!important}.sd36Art{width:100%;max-height:150px;display:block;image-rendering:pixelated}.sd36Heading{margin:8px 0;color:var(--gold);font-size:clamp(18px,4vw,26px)}.sd36Stats{display:grid;grid-template-columns:repeat(auto-fit,minmax(105px,1fr));gap:5px}.sd36Stats div,.sd36Officer{background:#24434d;padding:7px}.sd36Stats b{display:block;font-size:16px}.sd36Officers{display:grid;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:5px}.sd36Officer{display:flex;align-items:center;gap:7px}.sd36Officer .sd26Portrait{width:42px;height:52px;flex:none}.sd36Officer small{display:block}.sd36List p{font-size:12px;margin:3px 0;overflow-wrap:anywhere}#sd36Ending details{margin:6px 0}#sd36Ending summary{cursor:pointer;min-height:32px}#sd36Ending button{min-height:42px}
`;document.head.append(css);
function el(tag,txt,cls){const e=document.createElement(tag);if(txt!=null)e.textContent=txt;if(cls)e.className=cls;return e}
function stats(host,rows){const g=el('div',null,'sd36Stats');for(const [label,value] of rows){const c=el('div');c.append(el('small',label),el('b',String(value)));g.append(c)}host.append(g)}
function details(host,label,rows){const d=el('details',null,'sd36List');d.append(el('summary',label));for(const text of rows)d.append(el('p',text));host.append(d)}
let renderedState=null,key=null;
function paint(){panel.hidden=building9||!state||home09||!!battle||!ended();if(panel.hidden){renderedState=null;key=null;return}const r=report(),k=JSON.stringify(r);if(renderedState===state&&key===k)return;renderedState=state;key=k;panel.replaceChildren();panel.insertAdjacentHTML('beforeend',art(r));
 panel.append(el('h2',(r.win?'승리 · ':'패배 · ')+r.title,'sd36Heading'),el('p',SIDES[state.side]+' · '+startLabel104(state.startYear,state.startMonth??1)+' 시작 · '+Math.floor(date04()/100)+'년 '+date04()%100+'월 · '+(r.turn-1)+'개월 경과'));
 panel.append(el('p',r.win?'선택한 캠페인의 승리 조건을 달성했습니다.':'모든 자국 항구를 상실했습니다. 더 이상 국가 운영을 계속할 수 없습니다.','muted'));
 stats(panel,[['영토',r.initial===null?String(r.ports):r.initial+' → '+r.ports],['생존 함정',r.ships+'척'],['격침 기록',r.sunk+'척'],['해전 전적',r.wins+'승 '+r.losses+'패'],['최종 자금',money(r.gold)+'금'],['수출입',money(r.trade.sell||0)+' / '+money(r.trade.buy||0)+'금']]);
 details(panel,'승리 조건 · '+r.text,r.conditions.length?r.conditions.map(x=>(x.ok?'달성':'미달')+' · '+x.label+' '+x.value+'/'+x.target):[r.text]);
 panel.append(el('h3','주요 제독의 전공'));const officers=el('div',null,'sd36Officers');for(const x of r.officers){const c=el('div',null,'sd36Officer');c.insertAdjacentHTML('beforeend',window.sd26Portrait(PEOPLE[x.j]));const text=el('div');text.append(el('b',PEOPLE[x.j].name),el('small',x.wins+'승 '+x.losses+'패'));c.append(text);officers.append(c)}if(!r.officers.length)officers.append(el('p','기록된 제독 전공 없음','muted'));panel.append(officers);
 details(panel,'주요 함정 전공',r.shipsRank.length?r.shipsRank.map(x=>x.name+' · '+(x.wins||0)+'승 '+(x.losses||0)+'패'+(x.sunk?' · 격침':'')):['기록된 함정 전공 없음']);
 if(r.changes){details(panel,'영토 변화 · 확보 '+r.changes.gained.length+' / 상실 '+r.changes.lost.length,[...r.changes.gained.map(i=>'+ '+name(i)),...r.changes.lost.map(i=>'− '+name(i))]);}
 details(panel,'최근 주요 사건',r.history.length?r.history.map(x=>x.turn+'턴 · '+x.type+' · '+x.text):['기록된 주요 사건 없음']);
 const actions=el('div',null,'row'),save=el('button','최종 기록 저장'),menu=el('button','메인 메뉴');save.type=menu.type='button';save.onclick=()=>{const lines=[SIDES[state.side]+' · '+(r.win?'승리':'패배')+' · '+r.title,'경과 턴: '+(r.turn-1),'영토: '+(r.initial??'?')+' → '+r.ports,'함정: '+r.ships+' / 격침 '+r.sunk,'해전: '+r.wins+'승 '+r.losses+'패','자금: '+r.gold,'목표: '+r.text,...r.conditions.map(x=>x.label+' '+x.value+'/'+x.target),...r.officers.map(x=>PEOPLE[x.j].name+' '+x.wins+'승 '+x.losses+'패'),...r.history.map(x=>x.turn+'턴 '+x.text)];const url=URL.createObjectURL(new Blob([lines.join('\n')],{type:'text/plain;charset=utf-8'})),a=document.createElement('a');a.href=url;a.download='sea-dominion-'+state.side+'-ending.txt';a.click();setTimeout(()=>URL.revokeObjectURL(url),1500)};menu.onclick=()=>returnHome09();actions.append(save,menu);panel.append(actions);
}
const ren=render;render=function(){ren();paint()};
const ss=sectionSwitch8;sectionSwitch8=function(...a){const x=ss(...a);paint();return x};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9036'};updateHome09();
})();
