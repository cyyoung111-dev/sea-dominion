/* Read-only display enhancement for two individually researched subjects. */
(()=>{
const root=new URL('.',document.currentScript.src);
const asset=n=>new URL(n,root).href;
const style=document.createElement('style');
style.textContent=`.sdNamedNimitz{display:block;width:100%;height:100%;min-height:42px;background:#345362 center/cover no-repeat;background-image:url("${asset('nimitz-panel.webp')}");background-size:200% auto;background-position:left 35%;}.sdNamedEnterprise{display:block;width:100%;height:100%;aspect-ratio:320/116;object-fit:cover;object-position:center 52%;}.sdNamedStock[hidden]{display:none!important}`;
document.head.append(style);
const prev=portraitCards02;
portraitCards02=function(...args){
 const value=prev.apply(this,args);
 const host=document.getElementById('peopleView');
 for(const card of host?.querySelectorAll('.person-card')||[]){
  const name=card.querySelector('.person-top b')?.textContent?.trim();
  if(name!=='체스터 니미츠')continue;
  const art=card.querySelector('.person-top .monogram');
  if(!art||art.querySelector('.sdNamedNimitz'))continue;
  const frame=document.createElement('span');frame.className='sdNamedNimitz';
  frame.setAttribute('role','img');frame.setAttribute('aria-label','체스터 니미츠 제복 삽화 · 실제 사진 아님');
  const check=new Image();check.onload=()=>{if(art.isConnected&&!art.querySelector('.sdNamedNimitz'))art.replaceChildren(frame)};check.src=asset('nimitz-panel.webp');
 }
 return value;
};
const ship=sd82Art.ship;
sd82Art.ship=function(q){
 const orig=ship(q);
 if(q!==SHIPS.usEnterprise||q.foreign05||q.serial06)return orig;
 return '<img class="sdNamedEnterprise" loading="lazy" decoding="async" alt="USS 엔터프라이즈 CV-6의 1942년 모습을 참고한 삽화 · 실제 사진 아님" src="'+asset('enterprise-cv6.webp')+'">'+orig.replace('<svg class="','<svg hidden class="sdNamedStock ');
};
document.addEventListener('error',e=>{
 const img=e.target;if(!img?.classList?.contains('sdNamedEnterprise'))return;
 img.nextElementSibling?.removeAttribute('hidden');img.remove();
},true);
const updateLabels=()=>{
 for(const card of document.querySelectorAll('[data-sd87-ship="usEnterprise"]')){
  const label=card.querySelector('.sd87Label');
  if(label&&label.textContent!=='실함 기반 삽화 · 상세에 기록 사진'&&card.querySelector('.sdNamedEnterprise'))label.textContent='실함 기반 삽화 · 상세에 기록 사진';
 }
};
new MutationObserver(updateLabels).observe(document.getElementById('yardView'),{childList:true,subtree:true});
})();
