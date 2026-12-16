/* Live campaign relation overlay. It only changes view state, never diplomatic or save state. */
(()=>{
const svg=$('atlas'),frame=svg.closest('.atlas-frame'),panel=document.createElement('section');
panel.id='sd106Live';panel.setAttribute('aria-label','작전 지도 세력 필터');
const bar=document.createElement('div'),names=document.createElement('p');
bar.className='sd106LiveBar';bar.setAttribute('role','group');bar.setAttribute('aria-label','플레이 중인 국가 관계');
names.id='sd106LiveNames';names.setAttribute('aria-live','polite');panel.append(bar,names);frame.before(panel);
const labels={all:'전체',own:'자국',ally:'동맹',war:'교전',neutral:'중립',other:'그 외'};
const colors={all:'#d5c899',own:'#ead5a1',ally:'#89c6b2',war:'#efa28c',neutral:'#e0c068',other:'#adc4d1'};
const rel=k=>k===state.side?'own':k==='neutral'?'unclaimed':sdBriefFactionKind(state.side,k,nations.filter(nationOn9),relation);
let current='all',last=null,key='';
const btns={};
for(const k of Object.keys(labels)){
 const b=document.createElement('button');b.type='button';b.dataset.liveFaction=k;b.style.setProperty('--f106',colors[k]);bar.append(b);btns[k]=b;
 b.onclick=()=>{current=k;$('mapNation').value='all';drawAtlas()};
}
function sync(){if(last!==state){last=state;current='all';key=''}}
function matches(i){sync();if($('mapNation').value!=='all')current='all';return current==='all'||rel(state.cities[i].owner)===current}
function paint(){
 if(!state||home09||battle)return;
 sync();const active=nations.filter(nationOn9),signature=[current,...active.map(k=>k+':'+rel(k))].join('|');if(signature===key)return;key=signature;
 for(const [k,b] of Object.entries(btns)){
  const n=(k==='all'?active:active.filter(side=>rel(side)===k)).length;b.textContent=labels[k]+' '+n;b.setAttribute('aria-pressed',String(k===current));
 }
 const label=k=>(SIDES[k]||k).replace(' 해군','');
 names.textContent=current==='all'?'선택하면 지도에서 해당 세력의 항구만 봅니다. 현재 선택 항구는 계속 보입니다.':labels[current]+' · '+(active.filter(k=>rel(k)===current).map(label).join(' · ')||'없음');
}
window.sd106Atlas={matches,paint};
const css=document.createElement('style');css.textContent=`
#sd106Live{background:#17323f;border:1px solid #6b8581;padding:4px;margin:3px 0;min-width:0}
#sd106Live .sd106LiveBar{display:grid;grid-template-columns:repeat(6,minmax(0,1fr));gap:3px}
#sd106Live button{min-height:44px;padding:3px 1px;text-align:center;white-space:normal;font-size:12px;color:#eef5e5;background:#27434d;border-bottom:3px solid var(--f106)}
#sd106Live button[aria-pressed=true]{background:#685337!important;color:#fff1c9!important;border-color:#e6c98a!important}
@media(max-width:760px){#sd106Live{scroll-margin-top:56px}}
#sd106LiveNames{font-size:11px;color:#d9e7df;margin:4px 2px;line-height:1.25;max-width:100%;white-space:normal;overflow-wrap:anywhere}
`;document.head.append(css);paint();
})();
