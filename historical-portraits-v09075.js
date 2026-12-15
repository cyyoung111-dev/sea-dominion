/* v0.9075 historical archive portraits. Only individually reviewed Commons files.
   Online images are displayed as photographs, never invented likenesses.
   Offline fallback is the existing labelled fictional illustration. */
(()=>{
const rows=[
 [
  "Chester Nimitz",
  "Chester Nimitz-fleet-admiral.jpg",
  "U.S. Navy / NARA, 80-G-K-6651",
  "PD-USGov-Military-Navy"
 ],
 [
  "Raymond Spruance",
  "Ray Spruance.jpg",
  "U.S. Navy / NARA, 80-G-225341 (1944)",
  "PD-USGov-Military-Navy"
 ],
 [
  "William Halsey",
  "Admiral William F. Halsey.jpg",
  "U.S. Navy, 80-G-205279 (1943)",
  "PD-USGov-Military-Navy"
 ],
 [
  "Marc Mitscher",
  "Vice Admiral Marc A. Mitscher during World War II (80-G-424169).jpg",
  "U.S. Navy / NHHC, 80-G-424169 (1944–45)",
  "PD-USGov-Military-Navy"
 ],
 [
  "Willis Lee",
  "AdmiralLee.jpg",
  "U.S. Navy / NHHC, NH 95009",
  "PD-USGov-Military-Navy"
 ],
 [
  "Thomas Kinkaid",
  "Thomas C. Kinkaid.jpg",
  "U.S. Navy / NARA, 80-G-K-2749 (1945)",
  "PD-USGov-Military-Navy"
 ],
 [
  "Charles Lockwood",
  "NH 58424 Vice Admiral Charles A. Lockwood Jr., Portrait.jpg",
  "U.S. Navy / NHHC, NH 58424",
  "PD-USGov-Military-Navy"
 ],
 [
  "Ernest King",
  "Ernest King.jpg",
  "U.S. Navy (c. 1942)",
  "PD-USGov-Military-Navy"
 ],
 [
  "Isoroku Yamamoto",
  "Portrait of Yamamoto Isoroku (cropped).jpg",
  "National Diet Library, Papers of Takagi Kiyohisa 118 (by 1943)",
  "PD-Japan-oldphoto"
 ],
 [
  "Jisaburō Ozawa",
  "Jisaburo Ozawa 1941.jpg",
  "Wikimedia Commons historical photograph (1941)",
  "PD-Japan-oldphoto"
 ],
 [
  "Takeo Kurita",
  "Kurita.jpg",
  "Wikimedia Commons historical portrait (1944)",
  "PD-Japan-oldphoto"
 ],
 [
  "Chūichi Nagumo",
  "Chūichi Nagumo.jpg",
  "Wikimedia Commons historical photograph",
  "PD-Japan-oldphoto"
 ],
 [
  "Andrew Cunningham",
  "Career of Admiral Sir Andrew Cunningham A9760.jpg",
  "Imperial War Museums, A 9760",
  "PD-UKGov"
 ],
 [
  "John Tovey",
  "Tovey-TR 002931.jpg",
  "Imperial War Museums, TR 2931",
  "PD-UKGov"
 ],
 [
  "Bruce Fraser",
  "BruceFraser.JPG",
  "Royal Navy / Imperial War Museums A 30245 (1945)",
  "PD-UKGov"
 ],
 [
  "Bertram Ramsay",
  "Admiral Sir Bertram Ramsay TR2626.jpg",
  "British official photographer / IWM TR 2626",
  "PD-UKGov"
 ],
 [
  "Karl Dönitz",
  "Karl Dönitz.jpg",
  "Imperial War Museums A 14899; Commons post-work W.wolny",
  "PD-UKGov"
 ],
 [
  "Erich Raeder",
  "Erich Raeder.jpg",
  "Imperial War Museums A 14906; Commons post-work W.wolny",
  "PD-UKGov"
 ]
];
const esc=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const catalog=new Map(rows.map(([en,file,credit,license])=>[en,Object.freeze({en,file,credit,license,source:'https://commons.wikimedia.org/wiki/File:'+encodeURIComponent(file.replaceAll(' ','_')),image:'https://commons.wikimedia.org/wiki/Special:FilePath/'+encodeURIComponent(file.replaceAll(' ','_'))+'?width=320'})]));
const pref='sd83.archivePortraits';
let show=true;try{show=localStorage.getItem(pref)!=='off'}catch{}
const oldPortrait=portrait8;
function markup(p){
 const fallback=oldPortrait(p),v=catalog.get(p.en);
 if(!show||!v)return fallback;
 return '<span class="sd83Portrait" data-sd83-person="'+esc(p.en)+'" title="'+esc(p.name+' · '+v.credit+' · '+v.license+' (사진 로딩 실패 시 창작 삽화)')+'">'+fallback+'<img class="sd83Photo" src="'+esc(v.image)+'" alt="'+esc(p.name+' 실제 기록 사진')+'" loading="lazy" decoding="async" referrerpolicy="no-referrer" onload="this.parentElement.dataset.sd83Ready=\'yes\'" onerror="this.parentElement.dataset.sd83Ready=\'no\';this.remove()"></span>'
}
portrait8=markup;
// Replace the old two-person optional picture renderer. Do not alter the
// original person IDs, ability values, portraits in saves or game commands.
portraitCards02=function(){
 if(tab!=='people'||section8!=='people')return;
 const host=$('peopleView');if(!host)return;
 let toggle=host.querySelector('#photoToggle02');
 if(!toggle){const line=document.createElement('div');line.className='row sd83PortraitOptions';line.innerHTML='<label><input id="photoToggle02" type="checkbox"> 실제 기록 사진 우선 (인터넷 필요)</label><small id="sd83Coverage"></small>';host.prepend(line);toggle=line.querySelector('input')}
 toggle.checked=show;toggle.onchange=()=>{show=toggle.checked;onlinePortraits02=false;try{localStorage.setItem(pref,show?'on':'off')}catch{}const command=$('sd80Command');if(command)delete command.dataset.key;render()};
 const label=host.querySelector('#sd83Coverage');if(label)label.textContent='확인된 기록 사진 '+catalog.size+'명 · 미확보 인물은 기존 삽화';
 for(const card of host.querySelectorAll('.person-card')){
  const p=PEOPLE.find(x=>x.name===card.querySelector('.person-top b')?.textContent),m=card.querySelector('.monogram');if(!p||!m)continue;const v=catalog.get(p.en);
  if(show&&v&&!m.querySelector('.sd83Portrait'))m.innerHTML=markup(p);
  if((!show||!v)&&m.querySelector('.sd83Portrait'))m.innerHTML=oldPortrait(p);
  if(v&&!card.querySelector('.sd83Source')){const a=document.createElement('a');a.className='sd83Source';a.href=v.source;a.target='_blank';a.rel='noopener noreferrer';a.title=v.credit+' · '+v.license;a.textContent='기록 사진 출처';card.append(a)}
 }
};
onlinePortraits02=false;
const style=document.createElement('style');style.id='sd83PortraitTheme';style.textContent='.sd83Portrait{display:block;position:relative;overflow:hidden;width:100%;height:100%;min-height:0;background:#223846}.sd83Portrait>svg{display:block;width:100%;height:100%}.sd83Portrait>.sd83Photo{position:absolute;inset:0;width:100%;height:100%;object-fit:cover;object-position:center 22%;image-rendering:auto!important;visibility:hidden;pointer-events:none}.sd83Portrait[data-sd83-ready=yes]>.sd83Photo{visibility:visible}.sd83Portrait[data-sd83-ready=yes]>svg{visibility:hidden}.sd83Source{font-size:10px;color:#dbc398;display:inline-block;margin-top:3px}.sd83PortraitOptions{align-items:center;flex-wrap:wrap;gap:5px}.sd83PortraitOptions small{font-size:11px;color:var(--muted)}';document.head.append(style);
window.sd83Portraits={count:catalog.size,entries:()=>Array.from(catalog.values()),get:en=>catalog.get(en)||null,enabled:()=>show};
})();