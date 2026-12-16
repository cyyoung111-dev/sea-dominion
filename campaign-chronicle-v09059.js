/* v0.9059: actual national turn settlements and campaign chronicle. */
(()=>{
const keys=["gold","fuel","stock","steel","food","oil","parts","ports","ships"];
function appendRecord(h,r){const p=h.at(-1);if(p&&r.turn<=p.turn)return h.slice();return [...(p&&r.turn!==p.turn+1?[]:h),r].slice(-12)}
function validHistory(h,turn){return Array.isArray(h)&&h.length<=12&&h.every((r,i)=>r&&Number.isInteger(r.turn)&&r.turn>=2&&r.turn<=turn&&(!i||r.turn===h[i-1].turn+1)&&[r.before,r.after].every(v=>v&&typeof v==='object'&&!Array.isArray(v)&&keys.every(k=>Number.isFinite(v[k])&&(!['ports','ships'].includes(k)||Number.isInteger(v[k])&&v[k]>=0)))&&[r.changes,r.events].every((a,j)=>Array.isArray(a)&&a.length<=(j?6:8)&&a.every(t=>typeof t==='string'&&t.length<=1000)))}
function delta(h,k){return h.length&&keys.includes(k)?h.at(-1).after[k]-h[0].before[k]:null}
const labels={gold:'군자금',fuel:'연료',stock:'군수물자',steel:'철강',food:'식량',oil:'석유',parts:'부품',ports:'항구',ships:'함정'};
function snapshot(){const r=eco06().res;return {gold:state.gold,fuel:state.fuel,stock:state.stock,steel:r.steel,food:r.food,oil:r.oil,parts:r.parts,ports:ownCount(),ships:state.ships.filter(s=>SHIPS[s.k]?.side===state.side).length}}
const records=()=>state?.chronicle69||[];
window.sd69Chronicle={appendRecord,validHistory,delta,snapshot};
const previousTurn=endTurn;endTurn=function(){
 if(!state||battle||ended())return previousTurn();
 const original=state,turn=state.turn,before=snapshot(),result=previousTurn();
 if(state===original&&state.turn===turn+1){const report=state.monthly29,record={turn:state.turn,before,after:snapshot(),changes:report?.to===state.turn?report.changes.slice(0,8):[],events:report?.to===state.turn?report.events.slice(0,6):[]};state.chronicle69=appendRecord(records(),record);paint();persist()}
 return result
};
const previousValidate=validate02;validate02=function(d){const x=previousValidate(d);if(x.state.chronicle69!==undefined&&!validHistory(x.state.chronicle69,x.state.turn))throw Error('국가 연대기 저장 오류');return x};
const box=document.createElement('details');box.id='sd69Chronicle';box.hidden=true;box.innerHTML='<summary></summary><p class="muted">실제 진행한 턴의 정산 직전·직후 기록입니다. 최근 12턴까지 보존합니다. 기간 증감은 최초 정산 직전부터 마지막 정산 직후까지의 순변화로, 중간 플레이어 명령도 포함합니다. 이전 저장의 미기록 기간은 복원하지 않습니다.</p><div id="sd69Trend"></div><label for="sd69Month">열람할 정산 월</label><select id="sd69Month"></select><div id="sd69Detail"></div>';
$('sd29Details').after(box);
const css=document.createElement('style');css.textContent='#sd69Chronicle{border:1px solid #657d79;background:#193441;margin:6px 0;padding:8px}#sd69Chronicle[hidden]{display:none!important}#sd69Chronicle summary{cursor:pointer;min-height:42px;color:var(--gold);font-weight:bold;display:flex;align-items:center}#sd69Chronicle:not([open])>:not(summary){display:none!important}#sd69Trend{display:grid;grid-template-columns:repeat(auto-fit,minmax(96px,1fr));gap:4px;margin:6px 0}#sd69Trend>div{padding:5px;background:#274650;min-width:0}#sd69Trend b,#sd69Trend small{display:block;overflow-wrap:anywhere}#sd69Chronicle select{width:100%;min-height:42px;margin:4px 0}#sd69Chronicle p{font-size:12px;line-height:1.5;overflow-wrap:anywhere}#sd69Detail table{width:100%;font-size:12px;table-layout:fixed;border-collapse:collapse}#sd69Detail th,#sd69Detail td{padding:5px 2px;border-bottom:1px solid #365366;text-align:right;overflow-wrap:anywhere}#sd69Detail th:first-child{text-align:left}';document.head.append(css);
const fmt=(k,n)=>k==='ports'?money(n)+'곳':k==='ships'?money(n)+'척':k==='gold'?sd54Units.shortGold(n):sd54Units.amount(k,n);
const signed=(k,n)=>(n>0?'+':'')+fmt(k,n);
const month=t=>{const d=campaignDate104(state,t);return startLabel104(Math.floor(d/100),d%100)};
let session=null,selected=null,last=null;
function detail(){
 const host=$('sd69Detail'),r=records().find(x=>x.turn===selected);host.replaceChildren();if(!r)return;
 const title=document.createElement('p');title.textContent=month(r.turn)+' · '+r.turn+'턴 진입 정산';host.append(title);
 const table=document.createElement('table');table.innerHTML='<thead><tr><th>항목</th><th>직전</th><th>직후</th><th>정산 증감</th></tr></thead>';const body=document.createElement('tbody');
 for(const k of keys){const tr=document.createElement('tr');for(const [i,t] of [labels[k],fmt(k,r.before[k]),fmt(k,r.after[k]),signed(k,r.after[k]-r.before[k])].entries()){const e=document.createElement(i===0?'th':'td');if(i===0)e.scope='row';e.textContent=t;tr.append(e)}body.append(tr)}table.append(body);host.append(table);
 for(const [label,list] of [['세계 정세',r.changes],['주요 정산 사건',r.events]]){const h=document.createElement('b');h.textContent=label;host.append(h);for(const t of list.length?list:['기록 없음']){const p=document.createElement('p');p.textContent=t;host.append(p)}}
}
function paint(){
 box.hidden=!state||building9||home09||!!battle||section8!=='map';if(box.hidden)return;
 if(session!==state){session=state;selected=null;last=null;box.open=false}
 const history=records(),current=history.at(-1)?.turn??null;
 if(current!==last){selected=current;last=current}
 if(!history.some(r=>r.turn===selected))selected=current;
 box.querySelector('summary').textContent='국가 연대기 · '+history.length+'/12턴'+(history.length?' · '+month(history[0].turn)+'~'+month(current):' · 첫 정산 후 기록');
 const trend=$('sd69Trend');trend.replaceChildren();
 for(const k of ['gold','fuel','stock','ports','ships']){const tile=document.createElement('div'),label=document.createElement('small'),b=document.createElement('b');label.textContent=labels[k];const n=delta(history,k);b.textContent=n===null?'—':signed(k,n);b.style.color=n<0?'#f18d88':n>0?'#b7d9c6':'var(--muted)';tile.append(label,b);trend.append(tile)}
 const select=$('sd69Month');select.replaceChildren();select.disabled=!history.length;if(!history.length)select.add(new Option('아직 기록 없음',''));else for(const r of history.slice().reverse())select.add(new Option(month(r.turn)+' · '+r.turn+'턴',r.turn));select.value=selected??'';detail()
}
$('sd69Month').onchange=e=>{selected=Number(e.target.value);detail()};
const renderBefore=render;render=function(){renderBefore();paint()};const sectionBefore=sectionSwitch8;sectionSwitch8=function(...a){const result=sectionBefore(...a);paint();return result};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9059'};updateHome09();paint();
})();
