/* v0.9029: monthly command report and decision-first campaign guidance. */
(()=>{
const metrics=()=>({gold:state.gold,fuel:state.fuel,stock:state.stock,ports:ownCount(),ships:state.ships.filter(s=>SHIPS[s.k]?.side===state.side).length});
const mkeys=['gold','fuel','stock','ports','ships'];
const labels={gold:'자금',fuel:'연료',stock:'군수',ports:'항구',ships:'함정'};
const capture=()=>({turn:state.turn,values:metrics(),owners:state.cities.map(c=>c.owner),relations:{...state.diplomacy},logs:state.logs.slice()});
function report(old){const now=metrics(),changes=[];for(let i=0;i<CITIES.length;i++)if(portOn9(i)&&old.owners[i]!==state.cities[i].owner)changes.push(name(i)+' · '+short03(old.owners[i])+' → '+short03(state.cities[i].owner));
 const relNames={ally:'동맹',peace:'평화',war:'교전',truce:'휴전'};
 for(const [key,value] of Object.entries(state.diplomacy))if(old.relations[key]!==value){const [a,b]=key.split(':');if(nationOn9(a)&&nationOn9(b))changes.push(short03(a)+' / '+short03(b)+' · '+(relNames[old.relations[key]]||'미정')+' → '+(relNames[value]||value))}
 let count=state.logs.length;for(let i=0;i<state.logs.length;i++){if(old.logs.length&&state.logs[i]===old.logs[0]&&old.logs.slice(0,Math.min(3,state.logs.length-i)).every((v,j)=>v===state.logs[i+j])){count=i;break}}
 const events=state.logs.slice(0,count).slice(0,12);
 return {from:old.turn,to:state.turn,values:now,delta:Object.fromEntries(mkeys.map(k=>[k,now[k]-old.values[k]])),changes:changes.slice(0,16),events};
}
const box=document.createElement('section');box.id='sd29Report';box.hidden=true;box.innerHTML='<div class="sd29Title"><b id="sd29Heading">작전 회의</b><span id="sd29Date"></span></div><div id="sd29Metrics"></div><details id="sd29Details"><summary>지난 턴 정산 · 세계 정세</summary><div id="sd29Changes"></div><div id="sd29Events"></div></details><div id="sd29Advice"></div>';$('sd23Guide').before(box);
const css=document.createElement('style');css.textContent=`
#sd29Report{border:1px solid #627775;background:#162d39;margin:6px 0;padding:8px}#sd29Report[hidden]{display:none!important}.sd29Title{display:flex;justify-content:space-between;gap:5px;align-items:center;color:var(--gold);font-size:14px}#sd29Date{font-size:12px;color:var(--muted)}#sd29Metrics{display:grid;grid-template-columns:repeat(auto-fit,minmax(80px,1fr));gap:4px;margin:6px 0}.sd29Stat{padding:5px;background:#213c48;min-width:0}.sd29Stat small{display:block}.sd29Stat b{font-size:15px;display:block}.sd29Stat em{font-size:11px;font-style:normal;font-variant-numeric:tabular-nums}#sd29Details summary{min-height:32px;cursor:pointer;color:#c3d1d0}#sd29Details p{font-size:12px;margin:3px 0}#sd29Advice{display:grid;gap:5px;margin-top:5px}#sd29Advice button{display:flex;text-align:left;align-items:center;min-height:42px;gap:6px;white-space:normal}#sd29Advice button span{display:block}#sd29Advice button small{display:block;margin-top:2px}#sd29Advice .sd28Icon{width:32px;height:22px}#sd29Advice button:disabled{opacity:.6}
`;document.head.append(css);
function paint(){
 box.hidden=building9||!state||home09||!!battle||section8!=='map';if(box.hidden)return;
 const r=state.monthly29,v=metrics();$('sd29Heading').textContent=ended()?'최종 작전 보고':'작전 회의';$('sd29Date').textContent=Math.floor(date04()/100)+'년 '+date04()%100+'월 · '+state.turn+'턴';
 $('sd29Metrics').innerHTML=mkeys.map(k=>{const d=r?.delta?.[k];return '<div class="sd29Stat"><small>'+labels[k]+'</small><b>'+money(v[k])+'</b><em style="color:'+(d<0?'#f18d88':d>0?'#6bd4a5':'var(--muted)')+'">'+(Number.isFinite(d)?(d>0?'+':'')+d+' / 정산':'현재 보유')+'</em></div>'}).join('');
 $('sd29Details').hidden=!r;
 if(r){$('sd29Changes').replaceChildren(...(r.changes.length?r.changes:['공개 영토·외교 변동 없음']).map(x=>{const e=document.createElement('p');e.textContent=x;return e}));$('sd29Events').replaceChildren(...r.events.map(x=>{const e=document.createElement('p');e.textContent=x;return e}))}
 const host=$('sd29Advice');host.replaceChildren();if(ended())return;
 const low=state.fleets.filter(f=>f.supply<2).length,empty=state.fleets.filter(f=>f.commander==null).length;
 const exposed=ownedPorts06(state.side).filter(i=>neighbors(i).some(j=>state.cities[j].owner!=='neutral'&&relation(state.side,state.cities[j].owner)==='war')&&!ownFleets(i).some(f=>shipsIn(f).length)&&!cityShips(i).some(s=>SHIPS[s.k]?.side===state.side&&total(s.hp)>0));
 const damaged=state.ships.filter(s=>SHIPS[s.k]?.side===state.side&&total(s.hp)<shipMax(s)).length;
 const advice=[];
 if(exposed.length)advice.push(['map','전선 방어',name(exposed[0])+' 등 무방비 인접 항구 '+exposed.length+'개',()=>choosePort(exposed[0],true)]);
 if(low||damaged||empty)advice.push(['fleet','함대 정비', '보급 부족 '+low+' · 손상 함정 '+damaged+' · 사령관 공석 '+empty,()=>sectionSwitch8('fleet')]);
 if(state.gold<upkeep02()+Math.max(30,prefs01().reserve))advice.push(['eco','재정 점검','유지비 '+upkeep02()+'금 · 예상 세입 '+income()+'금',()=>openEco06()]);
 if(!advice.length||advice.length<3)advice.push(['map','다음 작전','정찰 후 이동·공격·방어 여부를 결정',()=>$('sd23Next').click()]);
 if(advice.length<3)advice.push(['dip','외교·교역','동맹 지원과 무역·우호도 확인',()=>sectionSwitch8('dip')]);
 for(const [k,title,msg,fn] of advice.slice(0,3)){const b=document.createElement('button');b.type='button';b.innerHTML=window.sd28Icon(k)+'<span><b>'+html8(title)+'</b><small>'+html8(msg)+'</small></span>';b.onclick=fn;host.append(b)}
}
const end=endTurn;endTurn=function(){if(!state||battle||ended())return end();const before=capture();const result=end();if(state.turn>before.turn){state.monthly29=report(before);paint();persist()}return result};
const valid=validate02;validate02=function(d){const x=valid(d),r=x.state.monthly29;if(r!==undefined){if(!r||!Number.isInteger(r.from)||!Number.isInteger(r.to)||r.from<1||r.to!==r.from+1||r.to>x.state.turn||mkeys.some(k=>!Number.isFinite(r.values?.[k])||!Number.isFinite(r.delta?.[k]))||!Array.isArray(r.changes)||r.changes.length>16||!Array.isArray(r.events)||r.events.length>12||[...r.changes,...r.events].some(t=>typeof t!=='string'||t.length>1000))throw Error('월간 작전 보고 저장 오류')}return x};
const ren=render;render=function(){ren();paint()};
const ss=sectionSwitch8;sectionSwitch8=function(...a){const result=ss(...a);paint();return result};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9029'};updateHome09();
})();
