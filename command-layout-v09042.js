/* v0.9042: consolidate redundant command advice; preserve every existing control. */
(()=>{
const council=$('sd37Council'),oldGuide=$('sd23Guide'),advice=$('sd29Advice'),recovery=$('sd38Recovery');
const fold=document.createElement('details');fold.id='sd42More';fold.hidden=true;
const summary=document.createElement('summary');summary.textContent='추가 작전 안내 · 상세 추천';fold.append(summary);recovery.after(fold);
fold.append(advice,oldGuide);
const css=document.createElement('style');css.textContent=`
#sd42More{margin:6px 0;padding:0 8px 5px;border:1px solid #657d79;background:#193441}#sd42More[hidden]{display:none!important}#sd42More summary{min-height:42px;display:flex;align-items:center;cursor:pointer;color:var(--gold);font-weight:600}#sd42More summary:before{content:'＋';margin-right:7px}#sd42More[open] summary:before{content:'−'}#sd42More:not([open])>*:not(summary){display:none!important}#sd42More #sd23Guide{margin:5px 0}#sd42More #sd29Advice{margin:5px 0}#sd37Council h3{font-size:15px}#sd37Council #sd37Choices button{min-height:44px}#sd38Recovery.sd42Quiet{display:none!important}
`;document.head.append(css);
let lastState=null;
function paint(){const ready=!!state&&!building9&&!home09&&!battle&&section8==='map'&&!ended();fold.hidden=!ready;if(!ready){recovery.classList.remove('sd42Quiet');return}if(lastState!==state){lastState=state;fold.open=false}
 const g=state.national30;if(g){const conditions=goalStatus().conditions||[],onlyTime=conditions.some(x=>!x.ok)&&conditions.filter(x=>!x.ok).every(x=>x.label==='경과 턴');recovery.classList.toggle('sd42Quiet',onlyTime&&mine(g.home))}else recovery.classList.remove('sd42Quiet');
}
const ren=render;render=function(){ren();paint()};
const ss=sectionSwitch8;sectionSwitch8=function(...a){const x=ss(...a);paint();return x};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9042'};updateHome09();
})();