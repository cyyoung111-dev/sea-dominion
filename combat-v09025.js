/* v0.9025: one assisted fleet order, same public-information scoring as automated play. */
(()=>{
const css=document.createElement('style');css.textContent='#sd25Assist{display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin:5px 0}#sd25Assist[hidden]{display:none!important}#sd25Order{min-height:44px;flex:1}#sd25Hint{font-size:12px;color:var(--muted);flex:1 1 120px}';document.head.append(css);
const box=document.createElement('div');box.id='sd25Assist';box.hidden=true;box.innerHTML='<button type="button" id="sd25Order">함대 추천 행동 1회</button><span id="sd25Hint" aria-live="polite"></span>';$('sd23Last').after(box);
const oldCan=canTarget8;canTarget8=function(i){return !battle?.terrain16?.includes(i)&&oldCan(i)};
let running=false;
function refresh(){const b=battle;box.hidden=!b||b.done||!!b.deploy01;const btn=$('sd25Order');btn.disabled=box.hidden||autoBattle01||running;$('sd25Hint').textContent=box.hidden?'':autoBattle01?'자동 해전 진행 중':'함정·무기·좌표를 추천하여 1회 실행 · 자동 연속 공격 아님';}
$('sd25Order').onclick=()=>{const b=battle;if(running||!b||b.done||b.deploy01||autoBattle01)return;running=true;try{
 const a=bestShot02(b.enemy,b.n,b.own.ships,b.ap,b.sonar,b.round);
 if(!a){toast8('가능한 공격 없음 · 보급 또는 퇴각을 선택하세요');return}
 const previous=b.selected,previousMode=mode;b.selected=a.s.id;mode=a.w;
 if(!canTarget8(a.i)){b.selected=previous;mode=previousMode;toast8('추천 행동을 실행할 수 없습니다');return}
 if($('battleView').classList.contains('own-focus02'))$('boardSwitch02').click();
 aim8=a.i;drawAim8();$('fire8').click();
 }finally{running=false;refresh()}};
const rb=renderBattle;renderBattle=function(){rb();refresh()};
const rr=render;render=function(){rr();refresh()};
const oldHome=updateHome09;updateHome09=function(){oldHome();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9025'};updateHome09();
})();
