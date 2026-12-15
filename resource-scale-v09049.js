/* v0.9049: fictional national-scale resource denominations; internal game points unchanged. */
(()=>{
const scales={gold:{factor:1000000,unit:'가상 군자금'},fuel:{factor:100,unit:'t'},stock:{factor:100,unit:'상자'},steel:{factor:100,unit:'t'},food:{factor:100,unit:'t'},oil:{factor:100,unit:'t'},parts:{factor:100,unit:'t'}};
const labels={gold:'군자금',fuel:'연료',stock:'군수물자',steel:'철강',food:'식량',oil:'석유',parts:'군수 부품'};
function amount(k,n){const s=scales[k];if(!s||!Number.isFinite(n))return '—';return (n*s.factor).toLocaleString('ko-KR')+(k==='gold'?'':s.unit)}
function shortGold(n){const v=n*scales.gold.factor;return Math.abs(v)>=100000000?(v/100000000).toLocaleString('ko-KR',{maximumFractionDigits:2})+'억':(v/10000).toLocaleString('ko-KR')+'만'}
const raw=(k,n)=>money(n)+(k==='gold'?'금':'점');
const dual=(k,n)=>amount(k,n)+' ('+raw(k,n)+')';
window.sd54Units={amount,shortGold,dual,scales:Object.freeze(Object.fromEntries(Object.entries(scales).map(([k,v])=>[k,Object.freeze({...v})])))};
const css=document.createElement('style');css.textContent=`
#sd54National{margin:5px 0;padding:8px;border:1px solid #657d79;background:#193441;color:#eef0e3}#sd54National[hidden]{display:none!important}#sd54National summary{font-size:13px;color:var(--gold);cursor:pointer;line-height:1.6}#sd54National .sd54Grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(120px,1fr));gap:4px;margin:6px 0}.sd54Grid>div{padding:5px;background:#274650;min-width:0}.sd54Grid b,.sd54Grid small{display:block;overflow-wrap:anywhere}.sd54Grid b{font-size:16px;color:#f0d49a}.sd54Grid small{font-size:11px;color:#c4d3d4}#sd54National p,#sd54EcoNote,#sd54TradeUnits{font-size:12px;line-height:1.5;color:#c4d3d4;margin:5px 0}.ecoTotals06 .sd54Raw{font-size:11px;display:block;color:var(--muted)}.ecoTotals06 b{overflow-wrap:anywhere}#sd54National:not([open])>:not(summary){display:none!important}
`;document.head.append(css);
const box=document.createElement('details');box.id='sd54National';box.hidden=true;box.innerHTML='<summary></summary><div class="sd54Grid"></div><p>국가 규모 환산 단위 (가상 게임 설정): 1금 = 군자금 100만, 철강·식량·석유·연료·부품 1점 = 100t, 군수물자 1점 = 100상자. 명령 비용과 계약 입력에는 기존 게임 점수를 함께 사용합니다. 실제 역사 통계나 실물 환율이 아닙니다.</p>';
$('campaign').before(box);
function balances(){const r=eco06().res;return {gold:state.gold,fuel:state.fuel,stock:state.stock,steel:r.steel,food:r.food,oil:r.oil,parts:r.parts}}
function tile(k,n){const e=document.createElement('div');e.dataset.sd54Resource=k;const l=document.createElement('small');l.textContent=labels[k];const b=document.createElement('b');b.textContent=k==='gold'?shortGold(n):amount(k,n);const p=document.createElement('small');p.textContent=raw(k,n);e.append(l,b,p);return e}
function paint(){
 box.hidden=!state||building9||home09||!!battle;if(box.hidden)return;
 const v=balances();box.querySelector('summary').textContent='국가 자원 · 군자금 '+shortGold(v.gold)+' · 연료 '+amount('fuel',v.fuel)+' · 군수 '+amount('stock',v.stock);
 box.querySelector('.sd54Grid').replaceChildren(...Object.entries(v).map(([k,n])=>tile(k,n)));
 const compact=$('sd15Compact');if(compact?.children.length>=4){compact.children[1].textContent='군자금 '+shortGold(v.gold);compact.children[1].title=dual('gold',v.gold);compact.children[2].textContent='연료 '+amount('fuel',v.fuel);compact.children[2].title=dual('fuel',v.fuel)}
}
function economy(){
 if(!state||building9||home09||battle)return;
 const totals=$('ecoBody06')?.querySelector('.ecoTotals06');if(!totals)return;const v=balances();
 ['steel','food','oil','parts','gold'].forEach((k,i)=>{const e=totals.children[i];if(!e)return;const b=e.querySelector('b');if(!b)return;b.textContent=k==='gold'?shortGold(v[k]):amount(k,v[k]);let n=e.querySelector('.sd54Raw');if(!n){n=document.createElement('small');n.className='sd54Raw';e.append(n)}n.textContent=raw(k,v[k])});
 let note=$('sd54EcoNote');if(!note){note=document.createElement('p');note.id='sd54EcoNote';totals.after(note)}note.textContent='국가 규모 환산 · 1자원점 = 100t / 1금 = 가상 군자금 100만 · 기존 명령 비용과 거래 입력은 점수 기준';
 const qty=$('tradeQty06'),res=$('tradeR06'),nation=$('tradeK06');
 if(qty&&res&&nation){let e=$('sd54TradeUnits');if(!e){e=document.createElement('p');e.id='sd54TradeUnits';qty.closest('.ecoForm06').after(e)}
 const sync=()=>{const n=Math.min(20,Math.max(1,Math.round(Number(qty.value)||1))),k=res.value,c=nation.value,price=c?price06(k,c):0;e.textContent='계약 수량 '+amount(k,n)+'/턴 ('+n+'점)'+(price?' · 기준 계약금 '+shortGold(n*price)+' ('+money(n*price)+'금) / 턴 · 실제 거래량·손실에 따라 달라짐':'')};
 qty.addEventListener('input',sync);qty.addEventListener('change',sync);sync();
 }
 const forecasts=$('sd34Trade')?.querySelectorAll('.sd34Forecast>div');if(forecasts?.length===4){const keys=['steel','food','oil','parts'];forecasts.forEach((el,i)=>{const k=keys[i],small=el.querySelector('small'),b=el.querySelector('b'),n=Number(b?.textContent);if(small)small.textContent=labels[k]+' '+amount(k,v[k])+' ('+v[k]+'점)';if(b&&Number.isFinite(n))b.textContent=(n>=0?'+':'')+amount(k,n)+' / 턴'})}
}
const ren=render;render=function(){ren();paint()};
const ss=sectionSwitch8;sectionSwitch8=function(...a){const r=ss(...a);paint();return r};
const draw=drawEco06;drawEco06=function(){draw();economy()};
paint();
})();
