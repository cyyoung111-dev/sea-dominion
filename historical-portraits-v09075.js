/* v0.9075 historical archive portraits. Only individually reviewed Commons files.
   Online images are displayed as photographs, never invented likenesses.
   Offline fallback is the existing labelled fictional illustration. */
(()=>{
const rows=[
["John S. McCain Sr.","RAdm John S McCain, Sr, by Steichen.jpg","Edward Steichen / U.S. Navy / NARA, 1943","PD-USGov-Military-Navy"],
["Richmond Kelly Turner","Richmond K. Turner.jpg","U.S. Navy / NHHC 80-G-309643, March 1945; photographer unknown","PD-USGov-Military-Navy"],
["Richard O’Kane","Richard Dick O'Kane.jpg","U.S. Navy, photographer unknown, 7 February 1943","PD-USGov-Military-Navy"],
["Nobutake Kondō","Kondō Nobutake.JPG","Japanese Navy Ministry, November 1940","PD-Japan-oldphoto"],
["Mineichi Koga","Koga Mineichi.jpg","U.S. Navy archive as credited by Commons, 1943; photographer unspecified","PD-Japan-oldphoto"],
["Jesse Oldendorf","Jesse Oldendorf.jpg","U.S. Navy official portrait; date unspecified","PD-USGov-Military-Navy"],
["Frank Jack Fletcher","Frank Jack Fletcher-g14193.jpg","U.S. Navy, 80-G-14193 (1942)","PD-USGov-Military-Navy"],
["Karel Doorman","Doorman, Karel.jpg","Commons, 1935 photograph; author unspecified","PD-mark"],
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
  if(v&&!card.querySelector('.sd83Source')){const a=document.createElement('a');a.className='sd83Source';a.href=v.source;a.target='_blank';a.rel='noopener noreferrer';a.title=v.credit+' · '+v.license;a.textContent='기록 사진 출처';const credit=document.createElement('small');credit.className='sd83Credit';credit.textContent=v.credit+' · '+v.license;card.append(a,credit)}
 }
};
onlinePortraits02=false;
const style=document.createElement('style');style.id='sd83PortraitTheme';style.textContent='.sd83Portrait{display:block;position:relative;overflow:hidden;width:100%;height:100%;min-height:0;background:#223846}.sd83Portrait>svg{display:block;width:100%;height:100%}.sd83Portrait>.sd83Photo{position:absolute;inset:0;width:100%;height:100%;object-fit:cover;object-position:center 22%;image-rendering:auto!important;visibility:hidden;pointer-events:none}.sd83Portrait[data-sd83-ready=yes]>.sd83Photo{visibility:visible}.sd83Portrait[data-sd83-ready=yes]>svg{visibility:hidden} .sd83Credit{display:block;font-size:10px;line-height:1.4;overflow-wrap:anywhere;color:var(--muted)}.sd83Source{font-size:10px;color:#dbc398;display:inline-block;margin-top:3px}.sd83PortraitOptions{align-items:center;flex-wrap:wrap;gap:5px}.sd83PortraitOptions small{font-size:11px;color:var(--muted)}';document.head.append(style);
window.sd83Portraits={count:catalog.size,entries:()=>Array.from(catalog.values()),get:en=>catalog.get(en)||null,enabled:()=>show};
})();

/* National leadership and historical command directory. Read-only records,
   separate from PEOPLE indices and all existing save/assignment mechanics. */
(()=>{
const photos=new Map([["네빌 체임벌린","Neville Chamberlain during the Second World War in France O2170.jpg","Lt G. Keating / War Office / IWM O2170, 15 Dec 1939","PD-UKGov; PD-scan"],["클레먼트 애틀리","Clement Attlee Potsdam 1945.jpg","U.S. Army Signal Corps / NARA NAID 198848, 1 Aug 1945; cropped","PD-USGov-Military-Army"],["윌리엄 라이언 매켄지 킹","William Lyon Mackenzie King 1942.jpg","Yousuf Karsh / Fotocollectie Anefo, Nationaal Archief, 1942; original photograph PD Canada/PD-1996, scan CC BY-SA","CC BY-SA 3.0 NL","https://creativecommons.org/licenses/by-sa/3.0/nl/"],["호콘 7세","Haakon VII FSA.jpg","U.S. FSA/OWI archive as credited by Commons, 1942","PD-USGov-FSA-OWI; PD-Norway"],["존 커틴","JohnCurtin.jpg","Australian Parliamentary Education Office, 1941–1945","PD-Australia-CC"],["조지 C. 마셜","General George C. Marshall, LOC portrait.jpg","Library of Congress, 1944; photographer unknown","PD-US-not renewed"],["헨리 아널드","Henry H. Arnold.jpg","U.S. Air Force; date and photographer unspecified","PD-USGov-Military-Air Force"],["코델 헐","Cordell Hull cph.3a36596.jpg","Harris & Ewing / Library of Congress cph.3a36596, 1936","Public domain; LOC no known restrictions"],["아돌프 히틀러","Hitler portrait crop.jpg","Bundesarchiv, Bild 183-H1216-0500-002 / CC-BY-SA 3.0; Commons cropped version","CC BY-SA 3.0 DE","https://creativecommons.org/licenses/by-sa/3.0/de/"],["프랭클린 D. 루스벨트","Franklin-roosevelt.JPG","U.S. federal government, 1944","Public domain"],["윈스턴 처칠","Winston Churchill As Prime Minister 1940-45 H3512.jpg","Imperial War Museums H3512 / UK Government","PD-UKGov"],["히로히토","Emperor Shōwa official portrait 1 (cropped2).jpg","Commons archival photograph; cropped version","PD-Japan-oldphoto"],["이오시프 스탈린","Stalin in 1943.png","U.S. Government / Library of Congress, Tehran 1943; extracted image","Public domain"],["베니토 무솔리니","Duce Benito Mussolini.jpg","Commons, Italian historical photograph 1937–1940","Public domain"],["샤를 드골","De Gaulle-OWI.jpg","U.S. Office of War Information, WWII","Public domain"],["장제스","Chiang Kai-shek.jpg","Library of Congress, March 1945","Public domain"],["해리 S. 트루먼","Harry S Truman, bw half-length photo portrait, facing front, 1945.jpg","Library of Congress, 1945","Public domain (US)"],["도조 히데키","Hideki Tōjō portrait.jpg","Commons archival photograph","PD-Japan-oldphoto"],["드와이트 아이젠하워","Dwight D Eisenhower.jpg","U.S. Army, 1943","Public domain"],["더글러스 맥아더","Portrait of General Douglas MacArthur.jpg","Commons archival portrait, 1945","Public domain"],["버나드 몽고메리","General Sir Bernard Montgomery in England, 1943 TR1040.jpg","War Office / IWM TR1040, 1943","PD-UKGov"]].map(([name,file,credit,license,licenseUrl])=>[name,{file,credit,license,licenseUrl,source:'https://commons.wikimedia.org/wiki/File:'+encodeURIComponent(file.replaceAll(' ','_')),image:'https://commons.wikimedia.org/wiki/Special:FilePath/'+encodeURIComponent(file.replaceAll(' ','_'))+'?width=320'}]));
const extra=[["jp","도조 히데키","Hideki Tōjō","politics","총리 (1941–1944)",194110,194407,"일본의 침략전쟁을 지휘한 전시 총리. 전후 전범 재판에서 유죄 판결."],["jp","고노에 후미마로","Fumimaro Konoe","politics","총리 (1937–1939, 1940–1941)",193706,194110,"전시 내각의 정치 지도자."],["jp","고이소 구니아키","Kuniaki Koiso","politics","총리 (1944–1945)",194407,194504,"전시 내각의 정치 지도자."],["us","드와이트 아이젠하워","Dwight D. Eisenhower","army","연합군 최고사령관",194312,194505,"유럽 연합군 지휘."],["us","더글러스 맥아더","Douglas MacArthur","army","남서태평양 연합군 최고사령관",194204,194509,"태평양 연합군 지휘."],["us","조지 C. 마셜","George C. Marshall","army","육군참모총장",193909,194511,"미국 육군 전시 조직."],["us","헨리 아널드","Henry H. Arnold","air","육군항공군 사령관",194203,194602,"미국 육군항공군 지휘."],["uk","버나드 몽고메리","Bernard Montgomery","army","육군 지휘관",194208,194505,"북아프리카·유럽 전선 지휘."],["uk","아서 해리스","Arthur Harris","air","폭격기사령부 사령관",194202,194509,"영국 공군 전시 지휘."],["su","게오르기 주코프","Georgy Zhukov","army","소련 육군 지휘관",193901,194505,"소련 육군의 전시 작전 지휘."],["de","에르빈 롬멜","Erwin Rommel","army","독일 육군 지휘관",193901,194410,"독일군의 북아프리카 및 서유럽 전선 지휘."],["de","게르트 폰 룬트슈테트","Gerd von Rundstedt","army","독일 육군 지휘관",193909,194503,"독일 육군 전선 지휘."],["us","코델 헐","Cordell Hull","politics","국무장관",193303,194411,"미국 외교 정책 담당."],["uk","앤서니 이든","Anthony Eden","politics","외무장관",194012,194507,"영국 전시 외교 담당."],["su","뱌체슬라프 몰로토프","Vyacheslav Molotov","politics","외무인민위원",193905,194903,"소련 전시 외교 담당."]].map(([side,name,en,kind,role,from,to,note])=>({side,name,en,kind,role,from,to,note}));
const context={'아돌프 히틀러':'나치 독일의 독재자. 제2차 세계대전과 홀로코스트의 책임자.','베니토 무솔리니':'이탈리아 파시스트 독재자.','이오시프 스탈린':'소련의 독재자.','히로히토':'일본의 전시 국가원수.'};
const records=[];
for(const [side,rows] of Object.entries(LEAD04)){
 for(let i=0;i<rows.length;i++){const [from,name,role]=rows[i];records.push({side,name,kind:'leader',role,from,to:rows[i+1]?.[0]??null,note:context[name]||'당시 국가 대표 · 게임의 역사 연표 기준'})}
}
const unique=Array.from(new Set(records.map(r=>r.side+':'+r.name))).length;
const current=(side,d)=>{const row=leader04(side,d);return row?records.find(r=>r.side===side&&r.from===row[0]):null};
const el=(tag,cls,content)=>{const node=document.createElement(tag);if(cls)node.className=cls;if(content!==undefined)node.textContent=content;return node};
const dateText=d=>d?Math.floor(d/100)+'년 '+d%100+'월':'';
function portrait(r){
 const box=el('div','sd84Frame');box.append(el('span','sd84Initial',r.name),el('small','sd84NoPhoto','기록 사진 미표시'));
 const archived=photos.get(r.name),naval=PEOPLE.find(p=>p.name===r.name),v=archived||(naval&&sd83Portraits.get(naval.en));
 if(v&&sd83Portraits.enabled()){
  const img=el('img','sd84Photo');img.alt=r.name+' 기록 사진';img.loading='lazy';img.decoding='async';img.referrerPolicy='no-referrer';
  img.addEventListener('load',()=>box.dataset.ready='yes');img.addEventListener('error',()=>{img.remove();delete box.dataset.ready});img.src=v.image;box.append(img)
 }
 return {box,v};
}
function card(r,d,compact=false){
 const box=el('article','sd84Card'+(compact?' sd84Compact':''));box.dataset.sd84Name=r.name;box.dataset.sd84Kind=r.kind;
 const {box:frame,v}=portrait(r),info=el('div','sd84Info');
 const active=r.kind==='leader'&&current(r.side,d)?.from===r.from;
 info.append(el('small','sd84Role',(SIDES[r.side]||r.side)+' · '+(active?'현재 국가 대표':r.role)),el('strong','sd84Name',r.name));
 if(active)info.append(el('small','sd84Dates',r.role));
 else info.append(el('small','sd84Dates',dateText(r.from)+(r.to?' – '+dateText(r.to):' 이후')));
 if(!compact)info.append(el('p','sd84Note',r.note));
 if(v){const link=el('a','sd84Source','사진 출처 · '+v.license);link.href=v.source;link.target='_blank';link.rel='noopener noreferrer';link.title=v.credit;info.append(link);
 info.append(el('small','sd84Credit',v.credit));if(v.licenseUrl){const lic=el('a','sd84Source','라이선스 전문');lic.href=v.licenseUrl;lic.target='_blank';lic.rel='noopener noreferrer';info.append(lic)}}
 box.append(frame,info);return box
}
let scope='own',kind='all',query='';
function mount(){
 if(!state||home09||building9||battle||section8!=='people')return;
 const host=$('peopleView');if(!host)return;
 const d=date04(),key=[state.side,d,sd83Portraits.enabled()].join(':');
 let panel=host.querySelector('#sd84Leadership');
 if(panel?.dataset.key===key)return;
 panel?.remove();panel=el('details','sd84Panel');panel.id='sd84Leadership';panel.dataset.key=key;panel.open=true;
 panel.append(el('summary','sd84Heading','국가 지도부 · 역사 인물 '+(unique+extra.length)+'명'));
 panel.append(el('p','sd84Intro','국가 대표 및 주요 육군·공군·외교 인물. 역사 기록 열람 전용으로 함대 영입·보직·능력치에 영향을 주지 않습니다.'));
 const top=current(state.side,d);if(top)panel.append(card(top,d,true));
 const filters=el('div','sd84Filters'),country=el('select'),category=el('select'),search=el('input');
 country.setAttribute('aria-label','지도부 국가');country.add(new Option('자국 지도부','own'));country.add(new Option(nations.length+'개국 전체','all'));for(const k of Object.keys(LEAD04))country.add(new Option(SIDES[k]||k,k));country.value=scope;
 category.setAttribute('aria-label','지도부 인물 분류');for(const [k,v] of [['all','모든 인물'],['leader','국가 대표'],['politics','정치·외교'],['army','육군'],['air','공군']])category.add(new Option(v,k));category.value=kind;
 search.type='search';search.placeholder='지도부 이름 검색';search.setAttribute('aria-label','지도부 이름 검색');search.value=query;
 const count=el('small','sd84Count'),grid=el('div','sd84Grid');grid.id='sd84Grid';
 const paint=()=>{
 const side=scope==='own'?state.side:scope,q=query.trim().toLowerCase();
 const filtered=[...records,...extra].filter(r=>(side==='all'||side===r.side)&&(kind==='all'||kind===r.kind)&&(!q||(r.name+' '+(r.en||'')+' '+r.role).toLowerCase().includes(q)));
 grid.replaceChildren();for(const r of filtered)grid.append(card(r,d));count.textContent='검색 결과 '+filtered.length+'건 · 지도자 연표는 동일 인물의 직책 변경 포함';if(!filtered.length)grid.append(el('p','sd84Note','해당 인물 없음'));
 };
 country.onchange=()=>{scope=country.value;paint()};category.onchange=()=>{kind=category.value;paint()};search.oninput=()=>{query=search.value;paint()};
 filters.append(country,category,search);panel.append(filters,count,grid);host.prepend(panel);paint();
}
function preview(){
 const host=$('countryPreview8'),side=$('startSide')?.value,y=Number($('startYear')?.value);if(!host||!side||!y)return;host.querySelector('#sd84Preview')?.remove();
 const r=current(side,y*100+1);if(!r)return;const box=card(r,y*100+1,true);box.id='sd84Preview';host.append(box)
}
const prev=renderPersonnel;renderPersonnel=function(...a){const out=prev(...a);mount();return out};
const hq=renderHQ;renderHQ=function(...a){const out=hq(...a);mount();return out};
const sw=sectionSwitch8;sectionSwitch8=function(...a){const out=sw(...a);mount();return out};
const setup=setupPreview8;setupPreview8=function(...a){const out=setup(...a);preview();return out};
const st= document.createElement('style');st.id='sd84DirectoryStyle';st.textContent=`
.sd84Panel{margin:6px 0 10px;padding:8px;border:1px solid #aa9875;background:#203a48;color:#f1e7ce;border-radius:3px}
.sd84Heading{cursor:pointer;font-weight:800;color:#efd4a1;min-height:44px;display:flex;align-items:center}
.sd84Heading::before{content:'▸';margin-right:7px}.sd84Panel[open]>.sd84Heading::before{content:'▾'}
.sd84Intro,.sd84Count{font-size:12px;color:#cbd3c9;margin:4px 0 8px}
.sd84Filters{display:grid;grid-template-columns:1fr 1fr 1.2fr;gap:5px;margin:8px 0}.sd84Filters>*{min-width:0;width:100%;min-height:44px}
.sd84Grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(100%,230px),1fr));gap:6px;max-height:480px;overflow:auto}
.sd84Card{display:grid;grid-template-columns:76px minmax(0,1fr);gap:8px;align-items:start;min-width:0;padding:7px;border:1px solid #8b876e;background:linear-gradient(145deg,#344e55,#223845);border-radius:3px;color:#f3e9cf}
.sd84Compact{grid-template-columns:62px minmax(0,1fr);margin:6px 0}
.sd84Frame{width:100%;aspect-ratio:3/4;position:relative;display:flex;flex-direction:column;justify-content:center;align-items:center;text-align:center;overflow:hidden;background:repeating-linear-gradient(135deg,#263a42 0 3px,#31444a 3px 4px);border:2px solid #ac9b79}
.sd84Initial{font-size:12px;font-weight:800;padding:3px;overflow-wrap:anywhere}.sd84NoPhoto{font-size:9px;color:#dad0b3}.sd84Photo{position:absolute;inset:0;width:100%;height:100%;object-fit:cover;object-position:center 20%;visibility:hidden}.sd84Frame[data-ready=yes]>.sd84Photo{visibility:visible}
.sd84Info{min-width:0;display:flex;flex-direction:column;gap:3px}.sd84Role{font-size:11px;color:#c7cfc0}.sd84Name{font-size:15px;line-height:1.25;color:#f2d6a1;overflow-wrap:anywhere}.sd84Dates,.sd84Note,.sd84Source,.sd84Credit{font-size:11px;line-height:1.35;overflow-wrap:anywhere}.sd84Note{margin:3px 0;color:#e5dfcc}.sd84Source{color:#e5c997;text-decoration:underline}
body.sd26-retro .sd80Gallery .person-top .monogram{border:2px solid #ac9b79;background:#203846;box-shadow:0 0 0 1px #182c37}
@media(max-width:620px){.sd84Filters{grid-template-columns:1fr 1fr}.sd84Filters input{grid-column:1/-1}.sd84Grid{grid-template-columns:1fr;max-height:360px}.sd84Card{grid-template-columns:65px minmax(0,1fr)}.sd84Compact{grid-template-columns:52px minmax(0,1fr)}}
`;document.head.append(st);
window.sd84Leadership={count:unique,extraCount:extra.length,photoCount:photos.size,current,records:()=>[...records,...extra].map(x=>({...x})),mount};
})();
