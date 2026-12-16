const { chromium } = require('playwright');
const assert = require('node:assert/strict');
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '..');
const server = http.createServer((req,res)=>{
  const file = path.resolve(root, '.' + new URL(req.url,'http://localhost').pathname.replace(/\/$/,'/index.html'));
  if(!file.startsWith(root + path.sep)||!fs.existsSync(file)||!fs.statSync(file).isFile()){res.writeHead(404).end();return}
  res.setHeader('Content-Type',file.endsWith('.js')?'application/javascript; charset=utf-8':file.endsWith('.css')?'text/css; charset=utf-8':'text/html; charset=utf-8');
  fs.createReadStream(file).pipe(res);
});
const shotDir=path.join(root,'test-screenshots');fs.mkdirSync(shotDir,{recursive:true});
const profiles = [[320,640,true],[390,844,true],[412,915,true],[891,411,true],[1280,800,false]];
(async()=>{
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  const url='http://127.0.0.1:'+server.address().port+'/';
  const browser=await chromium.launch({headless:true});
  try {
    for(const [width,height,mobile] of profiles){
      const ctx=await browser.newContext({viewport:{width,height},isMobile:mobile,hasTouch:mobile});
      const errors=[];
      await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());
      const p=await ctx.newPage();p.setDefaultTimeout(12000);p.on('pageerror',e=>{errors.push(e.stack||e.message);console.error('PAGE ERROR',e.stack||e.message)});
      p.on('dialog',d=>d.accept());
      await p.goto(url);

      const release=await p.evaluate(()=>SD_RELEASE);
      assert.match(release,/^0\.\d{4}$/,'release must remain pre-1.0');
      assert.ok((await p.title()).includes('v'+release),'browser title release mismatch');
      assert.ok((await p.locator('.home-status09 b').innerText()).includes('v'+release),'home release mismatch');
      assert.equal(await p.evaluate(()=>snapshot08().release),release,'cloud snapshot release mismatch');
      // Verify actual Korean glyph rendering, not only DOM strings or font availability.
      if(process.platform==='linux'){
        await p.evaluate(()=>{const e=document.createElement('div');e.id='sdKoreanGlyphProbe';e.textContent='해양패권한글검증';e.style.cssText='position:fixed;top:0;left:0;z-index:2147483647;display:block;visibility:visible;opacity:1;font:inherit;white-space:nowrap;pointer-events:none';document.body.append(e)});
        const cdp=await ctx.newCDPSession(p);
        try{
          await cdp.send('DOM.enable');await cdp.send('CSS.enable');
          const {root}=await cdp.send('DOM.getDocument');const {nodeId}=await cdp.send('DOM.querySelector',{nodeId:root.nodeId,selector:'#sdKoreanGlyphProbe'});
          // Wait for a real painted glyph run; an empty CDP response before paint is not a missing font.
          await p.evaluate(async()=>{await document.fonts.ready;const e=document.querySelector('#sdKoreanGlyphProbe');e.getBoundingClientRect();await new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r)))});
          await p.locator('#sdKoreanGlyphProbe').screenshot({animations:'disabled'});
          let {fonts}=await cdp.send('CSS.getPlatformFontsForNode',{nodeId});
          if(!fonts.length){await p.evaluate(()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r))));({fonts}=await cdp.send('CSS.getPlatformFontsForNode',{nodeId}))}
          assert.ok(fonts.some(f=>/Noto Sans CJK KR|Noto Sans KR|Nanum|Malgun|UnDotum|UnGothic/i.test(f.familyName)&&f.glyphCount===8),'Korean glyph fallback missing: '+JSON.stringify(fonts));
          console.log('KOREAN_GLYPH_RENDER_PASS',fonts.map(f=>f.familyName).join(','));
        }finally{await cdp.detach();await p.evaluate(()=>document.querySelector('#sdKoreanGlyphProbe')?.remove())}
      }
      assert.ok(await p.locator('#home09 .sd67Title').isVisible());assert.ok(await p.locator('#home09 .sd82Title').isVisible());
      assert.ok(await p.evaluate(()=>{
        const brand=$('home09').querySelector('.home-brand09'),k=brand.querySelector('.home-kicker09'),h=brand.querySelector('h1');
        return k.scrollWidth<=k.clientWidth+1&&k.getBoundingClientRect().bottom<=h.getBoundingClientRect().top;
      }),'hero labels overlap or overflow');
      assert.equal(await p.locator('#nav8').isVisible(),false,'home must not expose campaign navigation');
      assert.ok(await p.locator('#homeNew09').evaluate(e=>getComputedStyle(e,'::before').maskImage.startsWith('url(')),'main menu command icon is styled');
      assert.ok(await p.locator('#homeNew09 > small').evaluate(e=>e.getBoundingClientRect().width>=90),'menu caption must not collapse into the icon column');
      if(width<=390)assert.ok(await p.locator('#homeTutorial09').evaluate(e=>e.getBoundingClientRect().bottom<=innerHeight),'four primary menu actions are visible in short portrait');

      if(width>height&&mobile)assert.ok((await p.locator('#homeNew09').boundingBox()).y<height-44,'landscape primary action is below the fold');
      const visual=await p.evaluate(async()=>{
        const decode=async s=>{const temp=document.createElement('div');temp.innerHTML=s;const svg=temp.firstElementChild,href=svg.querySelector('image').getAttribute('href'),image=new Image();image.src=href;await image.decode();const c=document.createElement('canvas');c.width=image.naturalWidth;c.height=image.naturalHeight;const g=c.getContext('2d');g.drawImage(image,0,0);const a=g.getImageData(0,0,c.width,c.height).data,colors=new Set();for(let i=0;i<a.length;i+=4)colors.add([a[i],a[i+1],a[i+2]].join(','));return {w:c.width,h:c.height,colors:colors.size,href}};
        const title=await decode(sd67Art.title()),ships=await Promise.all(['BB','CV','SS','DD','CL','CA','AO'].map(abbr=>decode(sd67Art.ship({abbr}))));
        return {title:[title.w,title.h,title.colors],ships:ships.map(x=>[x.w,x.h,x.colors]),distinct:new Set(ships.map(x=>x.href)).size}
      });assert.equal(visual.title[0],640);assert.equal(visual.title[1],300);assert.ok(visual.title[2]>=20);assert.equal(visual.distinct,7);assert.ok(await p.evaluate(async()=>{const a=['BB','CV','CA','CL','DD','SS','AO','FF'].map(abbr=>sd82Art.ship({abbr}));const parse=s=>{const d=new DOMParser().parseFromString(s,'image/svg+xml');const href=d.querySelector('image').getAttribute('href');return new DOMParser().parseFromString(decodeURIComponent(href.split(',')[1]),'image/svg+xml')};const docs=a.map(parse);const title=parse(sd82Art.title());const all=[...docs,title],urls=all.map(d=>d.querySelector('image.sd98Painting')?.getAttribute('href'));const valid=await Promise.all(urls.map(async(u,i)=>{const im=new Image();im.src=u;await im.decode();return im.naturalWidth===(i===8?640:320)&&im.naturalHeight===(i===8?300:116)}));const tileUrls=['water','terrain','miss','hit'].map(sd82Art.tile);const tileValid=await Promise.all(tileUrls.map(async(u)=>{const im=new Image();im.src=u;await im.decode();return im.naturalWidth===96&&im.naturalHeight===96}));return new Set(urls).size===9&&all.every(d=>!d.querySelector('parsererror'))&&urls.every(u=>u.startsWith('data:image/jpeg;base64,'))&&valid.every(Boolean)&&new Set(tileUrls).size===4&&tileValid.every(Boolean)}),'eight ship paintings, cover and four tactical tile decodes');console.log('PAINTED_FLEET_AND_TACTICAL_TILE_PASS',width,height);assert.equal(await p.evaluate(()=>new Set(['BB','CV','CA','CL','DD','SS','AO'].map(t=>sd82Art.tactical(t))).size),7);assert.deepEqual(await p.evaluate(()=>['본토 군항','조선소','무역항','유전','전초기지'].map(sd82Art.role)),['base','yard','trade','oil','outpost']);assert.ok(visual.ships.every(x=>x[0]===320&&x[1]===116&&x[2]>=16));assert.ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2),'main artwork overflow');
      if(width===320){
        const asset=await p.evaluate(()=>{
          const esc=s=>String(s).replace(/[&<>"']/g,x=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[x]));
          const people=['Chester Nimitz','Isoroku Yamamoto','Andrew Cunningham'].map(en=>PEOPLE.find(x=>x.en===en)).filter(Boolean);
          const ships=['jpYamato','usEnterprise','usGato'].map(k=>SHIPS[k]).filter(Boolean);
          return '<style>body{margin:0;background:#152a37;color:#f2d7a2;font:16px sans-serif;padding:20px}h1{font-size:23px}h2{font-size:18px}.sample{display:grid;grid-template-columns:repeat(3,1fr);gap:10px}article{padding:8px;border:1px solid #bda77e;background:#263e4a;text-align:center}svg{width:100%;height:auto;display:block}small{display:block;color:#d4dcd6;font-size:12px;margin-top:4px}.portrait svg{max-width:144px;margin:auto}</style><h1>SEA DOMINION · v'+esc(SD_RELEASE)+'</h1><h2>인물 · 기존 창작 대체 삽화</h2><div class="sample">'+people.map(q=>'<article class="portrait">'+sd79Visual.portrait(q)+'<b>'+esc(q.name)+'</b><small>실제 얼굴 고증 아님</small></article>').join('')+'</div><h2>함정 · 현재 함종 기반 식별 삽화</h2><div class="sample">'+ships.map(q=>'<article>'+sd82Art.ship(q)+'<b>'+esc(q.name)+'</b><small>실제 사진 아님</small></article>').join('')+'</div>';
        });
        const preview=await ctx.newPage();await preview.setViewportSize({width:1000,height:550});await preview.setContent(asset);await preview.locator('svg image').evaluateAll(async nodes=>{await Promise.all(nodes.map(n=>{const im=new Image();im.src=n.getAttribute('href');return im.decode()}))});await preview.screenshot({path:path.join(shotDir,'asset-samples.png'),fullPage:true});await preview.close();
      }
      await p.screenshot({path:path.join(shotDir,'retro-title-'+width+'x'+height+'.png')});console.log('RASTER_ART_7_CLASS_PASS',width,height);
      assert.equal(await p.locator('#sd12Training,#sd12Academy').count(),0);assert.equal(await p.getByText('초보자 실습 캠페인',{exact:true}).count(),0);
      const snapshot=await p.evaluate(()=>({state:JSON.stringify(state),save:JSON.stringify(menuLocal09()?.d??null)}));
      await p.locator('#homeTutorial09').click();assert.ok(await p.locator('#tutorial9').isVisible());assert.ok((await p.locator('#sd63AcademyIntro').innerText()).includes('22개'));
      assert.equal(await p.locator('#sd11AcademyIndex optgroup').count(),5);assert.equal(await p.locator('#sd11AcademyIndex option').count(),22);
      for(let i=0;i<22;i++){await p.locator('#sd11AcademyIndex').selectOption(String(i));assert.ok((await p.locator('#lessonTitle9').innerText()).startsWith((i+1)+'. '));assert.equal(await p.locator('#sd11LessonSteps li').count(),3);assert.equal(await p.locator('#practice9').isVisible(),i===6);assert.ok(!await p.locator('#lessonGo9').isVisible())}
      await p.locator('#sd11AcademyIndex').selectOption('6');await p.locator('#practiceModes9 [data-mode9="sonar"]').click();await p.locator('#practiceGrid9 button').nth(8).click();await p.locator('#practiceModes9 [data-mode9="shell"]').click();await p.locator('#practiceGrid9 button').nth(8).click();await p.locator('#practiceGrid9 button').nth(9).click();await p.locator('#practicePass9').click();await p.locator('#practiceGrid9 button').nth(15).click();assert.ok((await p.locator('#practiceStatus9').innerText()).includes('훈련 승리'));
      await p.screenshot({path:path.join(shotDir,'academy-'+width+'x'+height+'.png')});
      await p.locator('#lessonSkip9').click();assert.deepEqual(await p.evaluate(()=>({state:JSON.stringify(state),save:JSON.stringify(menuLocal09()?.d??null)})),snapshot);assert.ok(await p.locator('#homeNew09').isVisible());console.log('NAVAL_ACADEMY_22_PASS',width,height);
      await p.locator('#homeNew09').click();
      await p.locator('#sd16Mode').selectOption('alliance');
      await p.locator('#goal').selectOption('coalition');
      await p.locator('#reset').click();
      const navMap=p.locator('#nav8 #mapTab8');assert.equal(await navMap.getAttribute('aria-current'),'page');
      assert.equal(await navMap.evaluate(e=>getComputedStyle(e,'::after').height),'2px','active tab retains an underline independent of color');
      if(mobile)assert.ok(await navMap.evaluate(e=>e.getBoundingClientRect().height>=44),'primary touch navigation target must be at least 44px high');

      await p.locator('#sd37Council').waitFor({state:'visible'});assert.ok(await p.locator('#sd42More').isVisible());assert.equal(await p.locator('#sd42More').evaluate(e=>e.open),false);assert.equal(await p.locator('#sd23Guide').isVisible(),false);await p.locator('#sd42More > summary').click();await p.locator('#sd23Guide').waitFor({state:'visible'});
      assert.ok(await p.locator('#sd26Diplomacy').isVisible());assert.ok(await p.locator('#sd37Council').isVisible());
      assert.ok(await p.evaluate(()=>!!($('sd37Council').compareDocumentPosition($('mapWork8'))&Node.DOCUMENT_POSITION_FOLLOWING)),'council must precede the map');
      assert.equal(await p.locator('#sd37Council').count(),1);assert.equal(await p.locator('#sd81Execute').count(),1);
      assert.equal(await p.locator('#endTurn').getAttribute('data-sd89-idle'),String(await p.evaluate(()=>sd89UX.idleFleets().length)));
      assert.equal(await p.locator('#nav8 .sd89MenuGroup').count(),2);
      const uxBefore=await p.evaluate(()=>({gold:state.gold,fuel:state.fuel,turn:state.turn}));
      await p.locator('#fleetTab').click();
      assert.equal(await p.locator('.sd89FleetCard').count(),await p.evaluate(()=>state.fleets.length));
      const fleetPlate=p.locator('.sd89FleetCard[aria-pressed="true"]');
      assert.ok(await fleetPlate.locator('.sd77FleetPlate svg').isVisible(),'selected fleet needs an illustrated hull');
      assert.equal(await fleetPlate.locator('.sd77FleetPips i.ready').count(),await p.evaluate(()=>active().supply));
      await fleetPlate.scrollIntoViewIfNeeded();
      await p.screenshot({path:path.join(shotDir,'fleet-plate-'+width+'x'+height+'.png')});
      assert.equal(await p.locator('.sd89FleetCard[aria-pressed="true"]').count(),1);
      if(await p.locator('.sd89FleetCard').count()>1){const b=p.locator('.sd89FleetCard').last(),id=Number(await b.getAttribute('data-sd89-fleet'));await b.click();assert.equal(await p.evaluate(()=>state.active),id)}
      await p.keyboard.press('1');assert.equal(await p.evaluate(()=>section8),'map');
      await p.keyboard.press('3');assert.equal(await p.evaluate(()=>section8),'eco');
      await p.keyboard.press('1');assert.equal(await p.evaluate(()=>section8),'map');
      assert.deepEqual(await p.evaluate(()=>({gold:state.gold,fuel:state.fuel,turn:state.turn})),uxBefore);
      assert.ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2),'player command overflow');
      const choices=p.locator('#sd37Choices button[data-sd37]:enabled');
      assert.equal(await p.locator('#sd37Choices').getAttribute('aria-describedby'),'sd81ScrollHint');
      if(await choices.count()>1){
        const before=await p.evaluate(()=>JSON.stringify({turn:state.turn,gold:state.gold,active:state.active,selectedCity}));
        await choices.first().focus();await p.keyboard.press('ArrowRight');
        assert.equal(await choices.nth(1).evaluate(el=>el===document.activeElement),true);
        await p.keyboard.press('End');assert.equal(await choices.last().evaluate(el=>el===document.activeElement),true);
        await p.keyboard.press('Home');assert.equal(await choices.first().evaluate(el=>el===document.activeElement),true);
        assert.equal(await p.evaluate(()=>JSON.stringify({turn:state.turn,gold:state.gold,active:state.active,selectedCity})),before,'focus navigation must not place orders');
      }
      const plate=p.locator('#atlas > rect[fill="url(#sd77ChartInk)"]');
      assert.equal(await plate.count(),1);assert.equal(await plate.getAttribute('pointer-events'),'none');
      assert.ok(await p.locator('#atlas #sd77ChartInk path').count());
      assert.ok(await p.locator('#sd81Selected').isVisible());assert.equal(await p.locator('#sd81Shortcuts button').count(),3);const option=p.locator('#sd37Choices [data-sd37]').first();if(await option.count()){const old=await p.evaluate(()=>({gold:state.gold,fuel:state.fuel,turn:state.turn}));await option.click();assert.equal(await p.evaluate(()=>launchError(selectedCity)),'');assert.deepEqual(await p.evaluate(()=>({gold:state.gold,fuel:state.fuel,turn:state.turn})),old);assert.ok(await p.locator('#sd81Execute').isEnabled(),'legal council choice must enable execution');assert.ok(await p.locator('#sd81Target').innerText());const sync=await p.evaluate(()=>{const b=$('launch'),m=$('sd10Launch'),x=$('sd81Execute');b.disabled=m.disabled=x.disabled=true;sd81SyncCouncil();return {canonical:!b.disabled,mobile:!m.disabled,council:!x.disabled,error:launchError(selectedCity)}});assert.deepEqual(sync,{canonical:true,mobile:true,council:true,error:''});assert.ok(await p.locator('#sd37Choices [aria-pressed="true"]').count()>0);}
      assert.ok(await p.locator('#atlas .sd28PortMarker').count()>0);assert.ok(await p.evaluate(()=>{const r=$('atlas').querySelector('.sd13-selected')?.getBoundingClientRect();return r&&r.width>16&&r.width<32}),'map selection halo is not screen-sized');assert.equal(await p.locator('#atlas .sd79Compass').count(),1);assert.ok(await p.locator('#atlas .sd80PortSprite').count()>0);assert.ok(await p.locator('#atlas .sd80PortSprite[data-sd82-role]').count()>0);assert.ok(await p.locator('#atlas path[fill="url(#sd80Relief)"]').count()>0,'world relief must be visible, not overridden');assert.equal(await p.locator('#sd86AtlasLegend span').count(),5);assert.equal(await p.locator('#atlas #sd80Relief image').count(),1);if(height>500)assert.ok(await p.locator('#sd80Command').isVisible());assert.ok(await p.locator('#nav8 .sd28Icon').count()>=9);assert.ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2),'command council overflow');await p.locator('#sd37Council').scrollIntoViewIfNeeded();await p.screenshot({path:path.join(shotDir,'council-'+width+'x'+height+'.png')});await p.locator('.atlas-frame').scrollIntoViewIfNeeded();await p.screenshot({path:path.join(shotDir,'map-'+width+'x'+height+'.png')});
      assert.ok(await p.evaluate(()=>{const a=$('atlas'),s=[...a.querySelectorAll('[data-sd100-shelf]')];return s.length===4&&s.every(layer=>layer.getAttribute('pointer-events')==='none'&&layer.getAttribute('aria-hidden')==='true'&&layer.childElementCount===3&&layer.nextElementSibling?.hasAttribute('data-atlas-land'));}),'coastal decoration stays behind geographic paths and cannot intercept input');
      await p.locator('#navEco06').click();assert.equal(await p.locator('#sd37Council').isVisible(),false);assert.ok(await p.locator('#sd27Workspace #eco06[open]').isVisible());assert.ok(await p.locator('#eco06 .sd86Banner .sd28Scene').isVisible());assert.equal(await p.locator('#eco06 .sd86Banner').count(),1);assert.ok(await p.locator('#sd34Trade').isVisible());await p.locator('[data-eco-tab="cities"]').click();assert.ok(await p.locator('#sd34City').isVisible());assert.ok(await p.locator('#sd34City .sd86PortBrief .sd77HarborPlate').isVisible());if(width===390||width===1280){const port=p.locator('#sd34City .sd86PortBrief .sd77HarborPlate');await port.scrollIntoViewIfNeeded();await p.screenshot({path:path.join(shotDir,'harbor-plate-'+width+'x'+height+'.png')});}assert.equal(await p.locator('#sd34City .sd86Levels .sd86Track').count(),3);if(width===390){const before=await p.evaluate(()=>{const i=+$('sd34Port').value;return {i,gold:state.gold,commerce:state.cities[i].commerce,cost:devCost(state.cities[i],'commerce')}});const b=p.locator('[data-sd34="commerce"]');if(await b.isEnabled()){await b.click();const after=await p.evaluate(i=>({gold:state.gold,commerce:state.cities[i].commerce}),before.i);assert.deepEqual(after,{gold:before.gold-before.cost,commerce:before.commerce+1});assert.ok(await b.isDisabled());}}await p.locator('[data-eco-tab="trade"]').click();await p.screenshot({path:path.join(shotDir,'economy-'+width+'x'+height+'.png')});assert.equal(await p.locator('dialog:modal').count(),0);assert.ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2),'inline economy overflow');await p.locator('#mapTab8').click();assert.ok(await p.locator('#sd37Council').isVisible());
      assert.ok(await p.evaluate(()=>window.sd26PixelArt&&window.sd26Ship(Object.values(SHIPS)[0]).includes('data:image/svg+xml,')));
      console.log('Profile '+width+'x'+height+' campaign started');
      const initial=await p.evaluate(()=>{
        const d=menuLocal09().d;validate02(d);
        return {turn:state.turn,release:d.release,goal:state.goal,active:state.active,share:state.alliance18?.share};
      });
      assert.equal(initial.turn,1);assert.equal(initial.goal,'coalition');if(width===390){await p.evaluate(()=>returnHome09());const saved=await p.evaluate(()=>JSON.stringify(menuLocal09().d));await p.locator('#homeTutorial09').click();await p.locator('#sd11AcademyIndex').selectOption('14');await p.locator('#lessonSkip9').click();assert.equal(await p.evaluate(()=>JSON.stringify(menuLocal09().d)),saved);await p.locator('#homeContinue09').click();assert.equal(await p.evaluate(()=>state.turn),1);assert.equal(await p.evaluate(()=>state.goal),'coalition');await p.locator('#sd37Council').waitFor({state:'visible'});if(!await p.locator('#sd42More').evaluate(e=>e.open))await p.locator('#sd42More > summary').click();console.log('ACADEMY_EXISTING_SAVE_PASS')}
      assert.ok(Number(initial.release)>=0.9042);assert.ok(Number.isFinite(initial.share));
      if(await p.locator('#sd23Next').isEnabled()){
        await p.locator('#sd23Next').click();
        assert.equal(await p.evaluate(()=>launchError(selectedCity)),'');
      }
      if(width===1280){
        await p.locator('#intelNav03').click();assert.equal(await p.locator('#sd37Council').isVisible(),false,'intelligence must hide the map council');assert.ok(await p.locator('#intelDialog03 .sd86Banner').isVisible());assert.ok(await p.locator('#intelBudget03.sd86IntelBudget').count());
        const peers=await p.evaluate(()=> (state.activeNations9||nations).filter(k=>k!==state.side&&relation(state.side,k)==='war'&&count03(k)>0));
        assert.ok(peers.length>=2);
        await p.locator('#sd28TargetA').selectOption(peers[0]);await p.locator('#sd28TargetB').selectOption(peers[1]);
        const oldGold=await p.evaluate(()=>{state.gold=Math.max(state.gold,prefs01().reserve+180);drawIntel03();return state.gold});assert.ok(oldGold>=180,'insufficient test scenario gold');const odds=await p.evaluate(([a,b])=>{const plan=sd59IntelPlan('split',a,b),gold=state.gold;try{state.gold=Math.max(0,prefs01().reserve+79);return {plan,blocked:sd59IntelPlan('split',a,b).reason,expert:sd59IntelChance(35,45,'expert'),normal:sd59IntelChance(35,45,'normal')}}finally{state.gold=gold}},peers.slice(0,2));assert.ok(odds.plan.ok);assert.equal(odds.blocked,'예비 자금 부족');assert.ok(odds.expert<odds.normal);assert.ok((await p.locator('[data-sd28-action="split"] small').innerText()).includes('성공 '+odds.plan.chance+'%'));await p.evaluate(()=>{window.sd28TestRandom=Math.random;Math.random=()=>0});
        await p.locator('[data-sd28-action="split"]').click();
        assert.equal(await p.evaluate(([a,b])=>relation(a,b),peers.slice(0,2)),'peace');
        assert.ok(await p.locator('[data-sd28-action="conflict"]').isEnabled(),'conflict must be available after successful split');await p.locator('[data-sd28-action="conflict"]').click();
        assert.equal(await p.evaluate(([a,b])=>relation(a,b),peers.slice(0,2)),'war');
        assert.equal(await p.evaluate(()=>state.gold),oldGold-180);assert.equal(await p.evaluate(()=>slots03()),0);
        await p.evaluate(()=>{Math.random=window.sd28TestRandom;delete window.sd28TestRandom;validate02(menuLocal09().d)});
        await p.locator('#mapTab8').click();
      }
      await p.locator('#sd23Manage').click();
      assert.equal(await p.evaluate(()=>section8),'fleet');
      assert.ok(await p.locator('#sd31Ready').isVisible());assert.ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2),'readiness overflow');
      if(width===390){
        const before=await p.evaluate(()=>{const f=active(),s=shipsIn(f)[0];if(!s||!mine(f.city)||!connectedSupply(f.city))throw Error('fixture requires home fleet');f.supply=1;s.ammo=0;render();persist();return {stock:state.stock,id:f.id,gold:state.gold}});
        await p.locator('[data-sd31="supply"]').click();const after=await p.evaluate(()=>({stock:state.stock,supply:active().supply,ammo:shipsIn(active()).every(s=>s.ammo===ammoMax(s)),gold:state.gold}));assert.deepEqual(after,{stock:before.stock-8,supply:3,ammo:true,gold:before.gold});assert.ok(await p.locator('[data-sd31="supply"]').isDisabled());await p.evaluate(()=>validate02(menuLocal09().d));
      }
      await p.evaluate(()=>sectionSwitch8('map'));
      assert.equal(await p.locator('#sd23Guide').isVisible(),true);
      assert.ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2),'map overflows viewport');
      await p.reload();await p.locator('#homeContinue09').click();
      assert.equal(await p.evaluate(()=>state.turn),1);assert.equal(await p.locator('#sd42More').evaluate(e=>e.open),false);
      assert.equal(await p.evaluate(()=>state.goal),'coalition');
      // Actual legal attack, if the generated small scenario has one. Never fabricate an enemy.
      const target=await p.evaluate(()=>{
        const old=state.active;
        for(const f of state.fleets){
          state.active=f.id;
          for(const i of neighbors(f.city)){
            if(!friendly(i)&&cityShips(i).length&&!launchError(i))return {fleet:f.id,port:i};
          }
        }
        state.active=old;return null;
      });
      assert.ok(target,'expected legal battle in default campaign');
      if(target){
        await p.evaluate(({fleet,port})=>{state.active=fleet;choosePort(port,true)},target);
        const attackButton=p.locator(mobile?'#sd10Launch':'#launch');
        if(width===891){
          const layout=await p.evaluate(()=>({land:document.body.classList.contains('sd17-land'),mobile:document.body.classList.contains('sd17-mobile'),width:innerWidth,height:innerHeight,section:section8,ancestors:(()=>{const out=[];for(let e=$('sd10Launch');e;e=e.parentElement){const c=getComputedStyle(e);out.push({id:e.id,display:c.display,visibility:c.visibility,rect:[e.clientWidth,e.clientHeight]})}return out})()}));
          assert.ok(await attackButton.isVisible(),'landscape attack control unavailable: '+JSON.stringify(layout));
          assert.ok(layout.land&&layout.mobile,'landscape compact mode not active: '+JSON.stringify(layout));
        }
        await attackButton.click();
        console.log('Attack launched',width,height);
        assert.ok(await p.locator('#sd35Posture').isVisible());
        const posture=width===390?'scan':width===1280?'rush':'balanced';
        const base=await p.evaluate(()=>({ap:apMax(),sonar:battle.sonar}));
        await p.locator('[data-sd35="'+posture+'"]').click();
        if(mobile)assert.ok(await p.evaluate(w=>innerWidth<=w+2&&document.documentElement.scrollWidth<=w+2,width),'deployment must not zoom or overflow horizontally');
        await p.locator('#deployDone01').click();
        const opening=await p.evaluate(()=>({kind:battle.posture35.kind,ap:battle.ap,sonar:battle.sonar}));
        assert.deepEqual(opening,{kind:posture,ap:Math.max(1,base.ap+(posture==='scan'?-1:posture==='rush'?1:0)),sonar:base.sonar+(posture==='scan'?2:posture==='rush'?-2:0)});
        console.log('Deployment complete',width,height);
        // Artwork must preserve the existing public state and not reveal enemy vessels or mines.
        const engraving=await p.evaluate(()=>{
          const grid=$('enemyGrid'),own=$('ownGrid'),keys=['terrain16','mine16','spent16','hit','sunk','miss','scan'];
          const before=JSON.stringify(battle),fixtures=keys.map(k=>{
            const cell=document.createElement('button');cell.className='cell '+k+(['terrain16','spent16'].includes(k)?' miss':'');cell.textContent=k==='scan'?'2':'?';cell.hidden=true;grid.append(cell);return cell;
          });
          const art=fixtures.map(e=>getComputedStyle(e).backgroundImage);fixtures.forEach(e=>e.remove());
          return {count:new Set(art).size,all:art.every(x=>x.includes('data:image/svg+xml')&&x.includes('data:image/jpeg;base64,')),same:before===JSON.stringify(battle),terrain:[...grid.querySelectorAll('.terrain16')].every(e=>e.disabled&&getComputedStyle(e).backgroundImage.includes('data:image/jpeg;base64,')),terrainCount:grid.querySelectorAll('.terrain16').length,hidden:grid.querySelectorAll('.sd80TacticalSprite,.mine16').length,ownShips:own.querySelectorAll('.sd80TacticalSprite[data-sd82-hull]').length};
        });
        assert.ok(engraving.all&&engraving.count===7&&engraving.same&&engraving.terrain&&engraving.terrainCount>0&&engraving.hidden===0&&engraving.ownShips>0,'tactical artwork / fog / terrain regression '+JSON.stringify(engraving));
        for(const board of ['#ownGrid','#enemyGrid'])assert.equal(await p.locator(board).evaluate(el=>getComputedStyle(el.closest('.board')).borderInlineStartWidth),'3px');
        console.log('TACTICAL_ENGRAVINGS_FOG_PASS',width,height);
        // Selected ship information must not be hidden with optional commands.
        const commandPlacement=await p.evaluate(()=>{const el=$('sd90CombatStatus');return {insideOptional:!!el.closest('#sd10BattleMore'),hiddenAncestor:!!el.closest('details:not([open])'),connected:el.isConnected}});
        assert.deepEqual(commandPlacement,{insideOptional:false,hiddenAncestor:false,connected:true});
        assert.ok(await p.locator('#sd90CombatStatus').isVisible(),'friendly status must be visible');
        if(mobile){const fold=p.locator('#sd10BattleMore');if(await fold.count()){await fold.evaluate(e=>{e.open=false});assert.ok(await p.locator('#sd90CombatStatus').isVisible(),'selected ship stays visible while commands are collapsed')}}

        assert.equal(await p.locator('#sd90CombatStatus .sd90Pips .ready').count(),await p.evaluate(()=>battle.ap));
        assert.equal(await p.locator('#sd90Legend .sd90Mark').count(),6);
        const beforeBrief=await p.evaluate(()=>JSON.stringify(battle));await p.evaluate(()=>sd90Tactical.paint());assert.equal(await p.evaluate(()=>JSON.stringify(battle)),beforeBrief);
        assert.ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2),'tactical command overflow');
        await p.locator('#sd90CombatStatus').scrollIntoViewIfNeeded();await p.screenshot({path:path.join(shotDir,'tactical-status-'+width+'x'+height+'.png')});

        assert.ok(await p.locator('#sd60BattleReport summary').isVisible());await p.locator('#sd60BattleReport summary').click();
        const ledger=await p.evaluate(()=>{const a=battle.own.ships.map(s=>({hp:total(s.hp),max:shipMax(s),ammo:s.ammo||0,special:s.special||0})),r=sd60FleetStatus(a);return {alive:r.alive,readiness:r.readiness,count:a.length,selected:battle.selected}});
        assert.equal(await p.locator('[data-sd60-ship]').count(),ledger.count);assert.ok((await p.locator('#sd60BattleReport summary').innerText()).includes('내구 '+ledger.readiness+'%'));
        const ship=p.locator('[data-sd60-ship]:enabled').first();if(await ship.count()){const id=Number(await ship.getAttribute('data-sd60-ship'));await ship.click();assert.equal(await p.evaluate(()=>battle.selected),id)}
        await p.locator('#sd60BattleReport summary').click();
        console.log('BATTLE_LEDGER_PASS',width,height);
        assert.ok(await p.locator('#sd66Support summary').isVisible());
        if(width===390){
          // Isolated fixture for the second support command; use a living own ship and a non-destroyed damaged compartment.
          const fixture=await p.evaluate(()=>{const ship=battle.own.ships.find(s=>total(s.hp)>0&&SHIPS[s.k].armor+(s.upgrade||0)>=2)||battle.own.ships.find(s=>total(s.hp)>0);if(!ship)throw Error('missing living ship for repair fixture');
            const base=state.ships.find(s=>s.id===ship.id),part=ship.hp.findIndex(h=>h>0),saved={hp:ship.hp[part],ap:battle.ap,stock:state.stock,mode,round:battle.round,upgrade:ship.upgrade??null,baseUpgrade:base.upgrade??null};
            if(SHIPS[ship.k].armor+(ship.upgrade||0)<2){ship.upgrade=1;base.upgrade=1}const max=SHIPS[ship.k].armor+(ship.upgrade||0);ship.hp[part]=max-1;battle.ap=Math.max(3,battle.ap);state.stock=Math.max(6,state.stock);renderBattle();return {id:ship.id,part,max,saved,ap:battle.ap,stock:state.stock,round:battle.round}});
          if(fixture){
            await p.locator('#sd66Support summary').click();await p.locator('#sd66Target').selectOption(fixture.id+':'+fixture.part);await p.locator('[data-sd66="repair"]').click();
            const actual=await p.evaluate(({id,part})=>({hp:battle.own.ships.find(s=>s.id===id).hp[part],ap:battle.ap,stock:state.stock,record:battle.support66,rejected:sd66Support.apply('scan')}),fixture);
            assert.deepEqual(actual,{hp:fixture.max,ap:fixture.ap-2,stock:fixture.stock-6,record:{kind:'repair',round:fixture.round,stock:6,ship:fixture.id,part:fixture.part},rejected:false});
            await p.evaluate(()=>validate02(menuLocal09().d));await p.reload();await p.locator('#homeContinue09').click();assert.deepEqual(await p.evaluate(()=>battle.support66),actual.record);assert.equal(await p.evaluate(()=>sd66Support.plan('repair').ok),false);
            await p.evaluate(({id,part,saved})=>{const ship=battle.own.ships.find(s=>s.id===id),base=state.ships.find(s=>s.id===id);ship.hp[part]=saved.hp;if(saved.upgrade===null)delete ship.upgrade;else ship.upgrade=saved.upgrade;if(saved.baseUpgrade===null)delete base.upgrade;else base.upgrade=saved.baseUpgrade;battle.ap=saved.ap;state.stock=saved.stock;mode=saved.mode;delete battle.support66;render();persist()},fixture);
            console.log('BATTLE_SUPPORT_REPAIR_AND_RELOAD_PASS');
          }else console.log('BATTLE_SUPPORT_REPAIR_FIXTURE_UNAVAILABLE');
        }
        if(width===1280){
          const check=await p.evaluate(()=>{const before=JSON.stringify({state,battle}),plan=sd66Support.plan('scan'),repair=sd66Support.plan('repair');return {beforeSame:before===JSON.stringify({state,battle}),plan,repairable:repair.candidates.length,stock:state.stock,ap:battle.ap,sonar:battle.sonar,round:battle.round}});assert.ok(check.beforeSame&&check.plan.ok&&check.ap>=2);
          await p.locator('#sd66Support summary').click();await p.locator('[data-sd66="scan"]').click();
          const used=await p.evaluate(()=>({stock:state.stock,ap:battle.ap,sonar:battle.sonar,record:battle.support66,rejected:sd66Support.apply('scan')}));assert.deepEqual(used,{stock:check.stock-4,ap:check.ap-1,sonar:check.sonar+1,record:{kind:'scan',round:check.round,stock:4},rejected:false});
          await p.evaluate(()=>validate02(menuLocal09().d));await p.reload();await p.locator('#homeContinue09').click();assert.deepEqual(await p.evaluate(()=>battle.support66),used.record);assert.equal(await p.evaluate(()=>sd66Support.plan('scan').ok),false);
          console.log('BATTLE_SUPPORT_ONCE_AND_RELOAD_PASS');
        }


        if(mobile){
          // Public recommendation and single-order path; no hidden enemy coordinates supplied.
          await p.evaluate(()=>{mode='sonar';renderBattle()});
          const direct=p.locator('#sd23Direct');
          assert.ok(await direct.isVisible()&&await direct.isEnabled(),'mobile recommendation unavailable');
          if(await direct.isVisible()&&await direct.isEnabled()){
            const before=await p.evaluate(()=>({ap:battle.ap,sonar:battle.sonar,logs:battle.logs.length}));
            console.log('Executing recommendation',width,height);
            await direct.click();
            const after=await p.evaluate(()=>({ap:battle.ap,sonar:battle.sonar,logs:battle.logs.length}));
            assert.ok(after.ap<before.ap||after.sonar<before.sonar||after.logs>before.logs,'recommendation did not execute');
          }
          assert.ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2),'battle overflows viewport');
        }
        const order=p.locator('#sd25Order');
        assert.ok(await order.isVisible()&&await order.isEnabled(),'fleet recommendation unavailable');
        const before=await p.evaluate(()=>({ap:battle.ap,round:battle.round,sonar:battle.sonar,logs:battle.logs.length,ammo:battle.own.ships.reduce((n,s)=>n+s.ammo+s.special,0)}));
        await order.click();
        const after=await p.evaluate(()=>({ap:battle.ap,round:battle.round,sonar:battle.sonar,logs:battle.logs.length,ammo:battle.own.ships.reduce((n,s)=>n+s.ammo+s.special,0),done:battle.done}));
        assert.ok(after.ap<before.ap||after.round>before.round||after.sonar<before.sonar||after.ammo<before.ammo||after.done,'fleet order did not execute');
        await p.evaluate(()=>{if(battle.terrain16?.some(i=>canTarget8(i)))throw Error('terrain target accepted');validate02(menuLocal09().d)});
        await p.reload();await p.locator('#homeContinue09').click();
        assert.equal(await p.evaluate(()=>battle.round),after.round);assert.equal(await p.evaluate(()=>battle.posture35.kind),posture);
        await p.evaluate(()=>validate02(menuLocal09().d));
        if(width===1280||width===390){await p.locator('#enemyGrid').scrollIntoViewIfNeeded();await p.screenshot({path:path.join(shotDir,'tactical-grid-'+width+'x'+height+'.png')});}
        await p.screenshot({path:path.join(shotDir,'battle-'+width+'x'+height+'.png')});console.log('Fleet order and battle reload passed',width,height);
        if(width===1280){
          // Isolated test concludes the existing battle with the ordinary game result handler.
          const before=await p.evaluate(()=>{const ids=battle.own.ships.map(s=>s.id);if(!battle.done)finish(false,true);const r=sd66Support.outcome();return {ids,report:r,actual:state.ships.filter(s=>ids.includes(s.id)).length,unchangedGold:state.gold}});
          assert.equal(before.report.total,before.ids.length);assert.equal(before.report.survivors,before.actual);assert.equal(before.report.survivors+before.report.lost,before.report.total);assert.equal(await p.locator('[data-sd66-outcome]').count(),before.ids.length);
          assert.ok(await p.locator('#sd66AfterAction').isVisible());await p.reload();await p.locator('#homeContinue09').click();assert.deepEqual(await p.evaluate(()=>sd66Support.outcome()),before.report);await p.evaluate(()=>validate02(menuLocal09().d));
          const recovery=p.locator('#sd66Recovery');if(await recovery.isEnabled()){await recovery.click();assert.ok(await p.locator('#sd65Command summary').isVisible());assert.equal(await p.evaluate(()=>state.gold),before.unchangedGold);assert.equal(await p.evaluate(()=>!!battle),false)}
          console.log('BATTLE_AFTER_ACTION_RECONCILE_PASS');
        }

      }
      assert.deepEqual(errors,[]);
      console.log(JSON.stringify({width,height,initial,battle:!!target,errors:errors.length}));
      await ctx.close();
    }
    // Real touch input on the narrowest viewport, with an isolated save slot.
    const narrow=await browser.newContext({viewport:{width:320,height:640},isMobile:true,hasTouch:true});
    await narrow.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());
    const np=await narrow.newPage(),narrowErrors=[];np.on('pageerror',e=>narrowErrors.push(e.message));
    await np.goto(url);await np.locator('#homeNew09').tap();
    const initialCampaignChoice=await np.evaluate(()=>({side:$('startSide').value,year:$('startYear').value,save:JSON.stringify(state),sectors:sd98Campaign.sectors()}));
    assert.deepEqual(initialCampaignChoice.sectors.flatMap(s=>s.keys).sort(),await np.evaluate(()=>[...nations].sort()),'all countries reachable in exactly one sector');
    assert.ok(await np.evaluate(()=>!!($('sd98YearStage').compareDocumentPosition($('countryGrid8'))&Node.DOCUMENT_POSITION_FOLLOWING)&&!!($('sd30Preview').compareDocumentPosition($('sd91Brief'))&Node.DOCUMENT_POSITION_FOLLOWING)),'year precedes nations, goal precedes map');
    await np.locator('#sd98Years [data-year="1939"]').tap();assert.equal(await np.locator('#startYear').inputValue(),'1939');
    await np.locator('#sd98Sectors [data-sector="asia"]').tap();
    assert.deepEqual(await np.locator('#countryGrid8 button:visible').evaluateAll(bs=>bs.map(b=>b.dataset.country8).sort()),['cn','jp','th']);
    await np.locator('#countryGrid8 [data-country8="jp"]').tap();assert.equal(await np.locator('#startSide').inputValue(),'jp');
    assert.match(await np.locator('#sd103Region').innerText(),/1939년.*동아시아/);
    const earlyRegion=await np.locator('#sd103Region').innerText();
    await np.locator('#sd98Years [data-year="1944"]').tap();
    assert.notEqual(await np.locator('#sd103Region').innerText(),earlyRegion);
    assert.match(await np.locator('#sd103CountryTitle').innerText(),/일본제국.*1944년/);assert.ok(await np.locator('#sd103CountryTitle > .sd103TitleFlag').evaluate(async e=>{await e.decode();return e.src===flagData.jp&&e.complete;}));
    assert.doesNotMatch(await np.locator('#sd103Country .sd103History .sd103Stamp').innerText(),/년|월/);
    assert.equal((await np.locator('#countryGrid8 [data-country8="jp"]').innerText()).trim(),'일본제국');const priorBriefMode=await np.locator('#sd16Mode').inputValue(),priorBriefHistory=await np.locator('#historyMode').inputValue();await np.locator('#sd16Mode').selectOption('historic');await np.locator('#historyMode').selectOption('guided');assert.deepEqual(await np.locator('#sd103Country .sd103NowState dt').allTextContents(),['교전','동맹','중립','그 외']);await np.locator('#sd98Years [data-year="1942"]').tap();assert.equal(await np.locator('#sd103Country .sd103Ports [data-port="사이판"] dd').innerText(),'군항');await np.locator('#sd98Years [data-year="1939"]').tap();await np.locator('#sd16Mode').selectOption(priorBriefMode);await np.locator('#historyMode').selectOption(priorBriefHistory);
    assert.match(await np.locator('#sd103Country').innerText(),/요코스카/);
    const modeBefore=await np.locator('#goal').inputValue();
    await np.locator('#goal').selectOption('sea');assert.match(await np.locator('#sd103Country').innerText(),/55%/);
    await np.locator('#goal').selectOption(modeBefore);
    await np.locator('#sd98Years [data-year="1939"]').tap();
    const briefingCoverage=await np.evaluate(()=>{
      const side=$('startSide'),year=$('startYear'),goal=$('goal'),before=[side.value,year.value,goal.value];const entries=new Set(),regions=new Set(),goals=new Set(),rationales=new Set();goal.value='national';
      try{for(const y of ['1939','1940','1941','1942','1943','1944']){year.value=y;for(const region of sd98Campaign.sectors())for(const k of region.keys){side.value=k;sd103Brief.paint(region.key);const node=$('sd103Country'),expected=sd103Brief.goalText('national',k,+$('portCount9').value,$('difficulty').value);if(node.dataset.country===k&&node.dataset.year===y&&node.textContent.includes(expected.title)&&node.querySelectorAll('li').length>=3&&node.querySelector('.sd103Context .sd103NowState')?.textContent){entries.add(k+':'+y);goals.add(expected.title);rationales.add(node.querySelector('.sd103Why p').textContent);regions.add($('sd103Region').textContent)}}}}
      finally{[side.value,year.value,goal.value]=before;setupPreview8()}
      return {entries:entries.size,regions:regions.size,goals:goals.size,rationales:rationales.size};
    });
    assert.deepEqual(briefingCoverage,{entries:162,regions:36,goals:27,rationales:27});

    const datedEnsigns=await np.evaluate(()=>{
      const starts=[1939,1940,1941,1942,1943,1944];
      const seen=starts.flatMap(y=>nations.map(k=>[k,y,sdPeriodNationName(k,y),sdEraEnsign(k,y).src]));
      return {coverage:seen.filter(([,,name,src])=>!!name&&src.startsWith('data:image/svg+xml,')).length,spanish:[sdEraEnsign('es',1939,1).kind,sdEraEnsign('es',1939,4).kind],thai:[sdPeriodNationName('th',1939),sdPeriodNationName('th',1942),sdEraEnsign('th',1939).src===sdEraEnsign('th',1942).src],france:sdEraEnsign('fr',1940).src===flagData.fr,italy:sdPeriodNationName('it',1944)};
    });
    assert.deepEqual(datedEnsigns,{coverage:162,spanish:['civil-overlap','naval-1938'],thai:['시암','태국',true],france:true,italy:'이탈리아 왕국'});
    assert.equal(await np.locator('#setup8 .sd91Map > svg').count(),1);
    await np.locator('#sd106MapJump').tap();await np.waitForFunction(()=>document.activeElement.id==='sd106Faction');
    await np.locator('#sd106Faction [data-faction="war"]').tap();
    assert.equal(await np.locator('#sd106Faction [data-faction="war"]').getAttribute('aria-pressed'),'true');
    assert.ok(await np.evaluate(()=>[...$('sd91Brief').querySelectorAll('[data-faction-matched=true]')].every(e=>e.dataset.relation==='war')));
    await np.locator('#sdHistoricalBriefing > summary').tap();assert.equal(await np.locator('#sdHistoricalBriefing svg').count(),0);
    await np.locator('#sdHistoricalBriefing > summary').tap();await np.locator('#sd106Faction [data-faction="all"]').tap();await np.locator('#sd98LocalMap').tap();
    const regionalBounds=await np.evaluate(()=>sd98Map.bounds());assert.ok(regionalBounds[2]<180);
    await np.locator('#sd98WorldMap').tap();assert.equal(await np.evaluate(()=>sd98Map.bounds()[2]),360);
    await np.locator('#sd98LocalMap').tap();await np.locator('#sd98MapIn').tap();assert.ok(await np.evaluate(()=>sd98Map.bounds()[2])<regionalBounds[2]);
    await np.locator('#sd98LocalMap').tap();
    const previewMap=np.locator('#sd91Brief .sd91Map svg');await previewMap.scrollIntoViewIfNeeded();const mapBox=await previewMap.boundingBox();assert.ok(mapBox&&mapBox.width>=240&&mapBox.height>=200,'mobile campaign map size');
    assert.equal(await np.locator('#sd91Brief #sd98PreviewRelief image').count(),1,'campaign map reuses visible world relief');
    const historicPort=np.locator('#sd91Brief select[aria-label="시나리오 역사 항구"]');
    const visibleHistory=await np.evaluate(()=>{const map=$('sd91Brief').querySelector('svg'),bounds=map.getBoundingClientRect(),m=map.getScreenCTM(),sel=$('sd91Brief').querySelector('select');return [...map.querySelectorAll('[data-sd91-port]')].filter(dot=>+dot.getAttribute('opacity')>=.5&&[...sel.options].some(o=>o.value===dot.dataset.sd91Port)).map(dot=>{const p=map.createSVGPoint();p.x=+dot.getAttribute('cx');p.y=+dot.getAttribute('cy');const q=p.matrixTransform(m);return {id:dot.dataset.sd91Port,x:q.x,y:q.y}}).find(q=>q.x>bounds.left+15&&q.x<bounds.right-15&&q.y>bounds.top+15&&q.y<bounds.bottom-15&&q.id!==sel.value)});
    if(visibleHistory){await np.touchscreen.tap(visibleHistory.x,visibleHistory.y);assert.equal(await historicPort.inputValue(),visibleHistory.id,'tapping a visible historical port opens its record');}

    assert.equal(await np.locator('#sd30Preview').isVisible(),false,'duplicate prose does not compete with briefing');
    assert.ok(await np.locator('#sd103Country ul').isVisible()&&await np.locator('#goal').isVisible()&&await np.locator('#sd91Brief #sd106Faction').isVisible());
    assert.ok(await np.locator('#sd103Country .sd103Context').isVisible()&&await np.locator('#sd103Country .sd103Why').isVisible());assert.equal(await np.locator('#sd103Region .sd103More').getAttribute('open'),null);assert.equal(await np.locator('#sd103Country .sd103Context').evaluate(e=>e.nextElementSibling.classList.contains('sd103History')),true);
    assert.deepEqual(await np.locator('#sd106Faction [data-faction-list]').evaluateAll(es=>es.map(e=>e.dataset.factionList)),['war','ally','neutral','other']);
    assert.equal(await np.locator('#sd106Scope').isChecked(),false);
    assert.equal(new Set(await np.locator('#sd106Faction [data-faction-nation]').evaluateAll(es=>es.map(e=>e.dataset.factionNation))).size,26);
    assert.equal(await np.locator('#sd103Country .sd103Context h5').innerText(),'현재 상황');assert.doesNotMatch(await np.locator('#sd103Country .sd103Context').innerText(),/시작 연·월에 따라|출발 여건이 다릅니다/);assert.equal(await np.locator('#sd103Country .sd103Why h5').innerText(),'목표의 배경');assert.deepEqual(await np.locator('#sd103Country .sd103Block h5').allTextContents(),['현재 상황','권역 정세','목표의 배경','엔딩 조건']);assert.ok(await np.locator('#sd103Country .sd103Block h5').evaluateAll(xs=>xs.every(e=>e.nextElementSibling?.classList.contains('sd103BlockBody'))));
    await np.locator('#sd91Brief .sd91Map').screenshot({path:path.join(shotDir,'campaign-regional-map-320x640.png')});
    await np.locator('#startSide').selectOption(initialCampaignChoice.side);await np.locator('#startYear').selectOption(initialCampaignChoice.year);
    assert.equal(await np.evaluate(()=>JSON.stringify(state)),initialCampaignChoice.save,'preview selections must not modify active campaign');
    console.log('CAMPAIGN_SECTOR_MAP_PASS',mapBox.width,mapBox.height);

    await np.locator('#sd16Mode').selectOption('alliance');await np.locator('#goal').selectOption('coalition');await np.locator('#reset').tap();
    const viewState=await np.evaluate(()=>JSON.stringify(snapshot08().state));
    await np.locator('[data-live-faction="ally"]').tap();
    assert.equal(await np.locator('[data-live-faction="ally"]').getAttribute('aria-pressed'),'true');
    assert.ok(await np.evaluate(()=>[...$('atlas').querySelectorAll('[data-port]')].every(e=>Number(e.dataset.port)===selectedCity||sd106Atlas.matches(+e.dataset.port))));
    await np.locator('[data-live-faction="all"]').tap();
    assert.equal(await np.evaluate(()=>JSON.stringify(snapshot08().state)),viewState,'changing the map view does not issue an order');

    const recommendation=np.locator('#sd37Choices [data-sd37="move"]').first();
    const destination=Number(await recommendation.getAttribute('data-sd37-port'));
    const fleet=Number(await recommendation.getAttribute('data-sd37-fleet'));
    const turn=await np.evaluate(()=>state.turn);
    await recommendation.tap();
    const execute=np.locator('#sd81Execute');assert.ok(await execute.isEnabled(),'320px touch must enable the chosen council order');
    await execute.scrollIntoViewIfNeeded();await np.screenshot({path:path.join(shotDir,'council-ready-320x640.png')});
    await execute.tap();
    assert.deepEqual(await np.evaluate(id=>{const f=state.fleets.find(item=>item.id===id);return {port:f.city,used:f.used,turn:state.turn};},fleet),
      {port:destination,used:turn,turn},'the same turn must record exactly the selected move');
    assert.ok(await execute.isDisabled(),'a completed move must not be available a second time');
    assert.deepEqual(narrowErrors,[]);console.log('COUNCIL_TOUCH_EXECUTED_320x640',fleet,destination,turn);await narrow.close();
    const ctx=await browser.newContext({viewport:{width:1280,height:800}});await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());
    const p=await ctx.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.message));p.on('dialog',d=>d.accept());await p.goto(url);await p.locator('#homeNew09').click();
    assert.equal(await p.locator('#sd16Mode').inputValue(),'historic');
    await p.locator('#startYear').selectOption('1943');await p.locator('#reset').click();
    assert.ok(await p.evaluate(()=>!state.alliance18&&relation('us','uk')==='ally'&&relation('su','jp')==='peace'));
    assert.ok(await p.locator('#sd26Perspective').isVisible());
    const other=await p.evaluate(()=> (state.activeNations9||nations).find(k=>k!==state.side));
    await p.locator('#sd26Perspective').selectOption(other);
    assert.ok(await p.evaluate(k=>[...$('atlas').querySelectorAll('[data-port] title')].some(e=>e.textContent.includes(short03(k)+' 기준')),other));
    await p.evaluate(()=>sectionSwitch8('people'));
    assert.ok(await p.locator('.sd26Portrait').count()>0);
    assert.deepEqual(await p.evaluate(()=>({leaders:sd84Leadership.count,extras:sd84Leadership.extraCount,photos:sd84Leadership.photoCount,hitler:sd84Leadership.current('de',194301)?.name,successor:sd84Leadership.current('de',194505)?.name,save:state.personData.length===PEOPLE.length})),{leaders:51,extras:15,photos:21,hitler:'아돌프 히틀러',successor:'카를 되니츠',save:true});
    assert.ok(await p.locator('#sd84Leadership').isVisible());
    await p.locator('#sd84Leadership select').first().selectOption('de');
    await p.locator('#sd84Leadership input').fill('히틀러');
    assert.equal(await p.locator('#sd84Grid [data-sd84-name="아돌프 히틀러"]').count(),1);
    assert.equal(await p.locator('#sd84Grid button').count(),0);
    assert.ok(await p.locator('#sd84Grid a[href="https://creativecommons.org/licenses/by-sa/3.0/de/"]').count()>0);
    await p.screenshot({path:path.join(shotDir,'national-leadership-1280x800.png')});
    await p.locator('#sd84Leadership select').first().selectOption('ca');
    await p.locator('#sd84Leadership input').fill('매켄지 킹');
    assert.equal(await p.locator('#sd84Grid [data-sd84-name="윌리엄 라이언 매켄지 킹"]').count(),1);
    assert.ok(await p.locator('#sd84Grid a[href="https://creativecommons.org/licenses/by-sa/3.0/nl/"]').count()>0);
    await p.locator('#sd84Leadership input').fill('');
    await p.locator('#sd84Leadership select').first().selectOption('own');
    await p.locator('#sd84Leadership > summary').click();

    assert.equal(await p.evaluate(()=>sd83Portraits.count),26);assert.ok(await p.evaluate(()=>sd83Portraits.entries().every(x=>PEOPLE.some(q=>q.en===x.en)&&x.source.startsWith('https://commons.wikimedia.org/wiki/File:')&&x.license.startsWith('PD-'))));
    assert.equal(await p.locator('#photoToggle02,.sd83Photo,.sd84Photo,.sd16Photo img,.sd101RecordPhoto').count(),0,'gallery and standard panels do not load real images');
    assert.ok(await p.locator('.sd101LeaderArt').count()>0);
    assert.ok(await p.evaluate(()=>!portrait8(PEOPLE.find(q=>q.en==='Chester Nimitz')).includes('wikimedia.org')));

    assert.ok(await p.locator('.sd47Portrait').count()>0);assert.ok(await p.locator('.sd79Portrait image').count()>0);assert.ok(await p.locator('#sd80RosterMode').isVisible());await p.locator('#sd80RosterMode').click();assert.equal(await p.locator('.sd80Gallery').count(),0);await p.locator('#sd80RosterMode').click();assert.equal(await p.locator('.sd80Gallery').count(),1);
    assert.ok(await p.locator('.sd47Portrait').evaluateAll(nodes=>nodes.every(n=>n.getAttribute('viewBox')==='0 0 144 172')));
    const art=await p.evaluate(()=>{const a=PEOPLE.filter(x=>x.side==='us'||x.side==='jp').map(x=>sd26Portrait(x));return {distinct:new Set(a.map(s=>s.slice(s.indexOf('>')+1))).size,ships:['BB','CV','SS','DD','AO'].map(abbr=>sd26Ship({abbr})).map(s=>s.slice(s.indexOf('>')+1))}});
    assert.ok(art.distinct>=10);assert.equal(new Set(art.ships).size,5);
    await p.screenshot({path:path.join(shotDir,'retro-portraits-v09047.png')});
    await p.evaluate(()=>sectionSwitch8('map'));
    assert.deepEqual(await p.evaluate(()=>({ships:sd85Archive.ships().length,ports:sd85Archive.ports().length,valid:sd85Archive.ships().every(v=>!!SHIPS[v.key]),ff:sd82Art.tactical('FF')!==sd82Art.tactical('DD')&&sd26Ship({abbr:'FF'})!==sd26Ship({abbr:'DD'})})),{ships:46,ports:1,valid:true,ff:true});
    const allArt=await p.evaluate(()=>{const all=sd87Fleet.rows().filter(x=>!x.derived),a=all.map(x=>sd82Art.ship(x.q));return {total:all.length,distinct:new Set(a).size,all:a.every(x=>x.includes('sd87NamedShip')&&x.includes('data:image/svg+xml,')&&!/\\b(NaN|undefined|Infinity)\\b/.test(x)),cache:sd82Art.cacheSize(),countries:new Set(all.filter(x=>x.q.side!=='neutral').map(x=>x.q.side)).size}});
    assert.ok(allArt.total>=321&&allArt.distinct===allArt.total&&allArt.all&&allArt.cache<=90&&allArt.countries===27,'full named vessel artwork coverage');
    await p.evaluate(()=>sectionSwitch8('yard'));
    assert.ok(await p.locator('#yardView .sd87Directory').count());
    await p.locator('#yardView .sd87Directory summary').click();
    await p.locator('#yardView .sd87Directory select').first().selectOption('all');
    await p.locator('#yardView .sd87Directory select[aria-label="함정 도감 그래픽 종류"]').selectOption('photo');
    assert.ok((await p.locator('#yardView .sd87Count').innerText()).includes('검색 46종'));
    assert.equal(await p.locator('#yardView .sd87Grid article').count(),18);
    await p.locator('#yardView .sd87Pager button').last().click();
    assert.equal(await p.locator('#yardView .sd87Grid article').count(),18);
    await p.locator('#yardView .sd87Pager button').last().click();
    assert.equal(await p.locator('#yardView .sd87Grid article').count(),10);
    await p.locator('#yardView .sd87Directory select[aria-label="함정 도감 그래픽 종류"]').selectOption('art');
    assert.ok((await p.locator('#yardView .sd87Count').innerText()).includes('기록 사진 연결 0종'));
    await p.locator('#yardView .sd87Directory select[aria-label="함정 도감 그래픽 종류"]').selectOption('all');
    await p.locator('#yardView .sd87Directory input').fill('Richelieu');
    assert.equal(await p.locator('#yardView .sd87Grid [data-sd87-ship="frRichelieu"]').count(),1);
    assert.ok(await p.locator('#yardView .sd87Grid [data-sd87-ship="frRichelieu"] a').count());
    const record=p.locator('#yardView .sd87Grid [data-sd87-ship="frRichelieu"] .sd101Archive');
    assert.equal(await record.locator('img').count(),0);assert.ok(await p.locator('#yardView .sd87Grid [data-sd87-ship="frRichelieu"] .sd87NamedShip image').count());
    let requests=0;
    await p.route(/commons\.wikimedia\.org\/wiki\/Special:FilePath/,r=>{requests++;return r.fulfill({contentType:'image/svg+xml',body:'<svg xmlns="http://www.w3.org/2000/svg" width="20" height="10"><rect width="20" height="10"/></svg>'})});
    await record.locator('summary').click();await record.locator('img').waitFor({state:'visible'});await record.locator('img').evaluate(im=>im.decode());assert.equal(requests,1);
    assert.equal(await p.locator('img.sd101RecordPhoto').count(),1);
    await record.locator('summary').click();await record.locator('img').waitFor({state:'detached'});assert.equal(requests,1);

    await p.screenshot({path:path.join(shotDir,'vessel-directory-1280x800.png')});
    await p.evaluate(()=>sectionSwitch8('map'));
    const portArt=await p.evaluate(()=>{const ids=CITIES.map((_,i)=>i).filter(portOn9),sample=[...new Map(ids.map(i=>[theaterOf(i),i])).values()];return sample.map(i=>sd47Harbor(i))});
    const iso=await p.evaluate(()=>{const before=JSON.stringify(state),ids=CITIES.map((_,i)=>i).filter(portOn9),samples=[...new Map(ids.map(i=>[sd82Art.role(CITIES[i][3]),i])).values()];const decoded=samples.map(i=>{const node=new DOMParser().parseFromString(sd47Harbor(i),'image/svg+xml');const href=node.querySelector('image')?.getAttribute('href');const svg=new DOMParser().parseFromString(decodeURIComponent(href.split(',')[1]),'image/svg+xml');return !svg.querySelector('parsererror')&&(node.documentElement.classList.contains('sd98Painted')?svg.querySelector('image.sd98Painting')?.getAttribute('href').startsWith('data:image/jpeg;base64,'):svg.querySelectorAll('polygon').length>=50&&svg.querySelectorAll('path').length>=100&&node.documentElement.classList.contains('sd78Isometric'))});return {decoded,unchanged:before===JSON.stringify(state)}});assert.ok(iso.decoded.length>=2&&iso.decoded.every(Boolean)&&iso.unchanged,'isometric harbor art / valid SVG / state integrity');console.log('HARBOR_ART_PASS',iso.decoded.length);
    const paintCheck=await p.evaluate(async()=>{const before=JSON.stringify(state),parse=s=>{const x=new DOMParser().parseFromString(s,'image/svg+xml');return new DOMParser().parseFromString(decodeURIComponent(x.querySelector('image').getAttribute('href').split(',')[1]),'image/svg+xml')};const urls=[];for(const kind of ['base','yard','trade','oil']){const i=CITIES.findIndex(c=>sd82Art.role(c[3])===kind);if(i<0)continue;const art=parse(sd47Harbor(i)),url=art.querySelector('image.sd98Painting')?.getAttribute('href');if(!url)return {ok:false};const img=new Image();img.src=url;await img.decode();if(img.naturalWidth!==480||img.naturalHeight!==180)return {ok:false};urls.push(url)}return {ok:urls.length===4&&new Set(urls).size===4,unchanged:before===JSON.stringify(state)}});assert.deepEqual(paintCheck,{ok:true,unchanged:true});
    assert.ok(portArt.length>=2);assert.ok(portArt.every(x=>x.includes('data:image/svg+xml,')&&x.includes('sd82Harbor')));assert.ok(await p.evaluate(()=>sd79Visual.cacheSize()<=sd79Visual.limit));assert.ok(portArt.every(s=>s.includes('viewBox="0 0 480 180"')&&!/\b(NaN|undefined|Infinity)\b/.test(s)));assert.equal(new Set(portArt.map(s=>s.slice(s.indexOf('>')+1))).size,portArt.length);
    await p.evaluate(()=>choosePort(selectedCity,true));assert.ok(await p.locator('.sd47Harbor').count()>0);
    await p.evaluate(()=>sectionSwitch8('map'));
    const portDetails=p.locator('#detail02');if(await portDetails.getAttribute('aria-pressed')!=='true')await portDetails.click();
    const harbor=p.locator('.sd47Harbor:visible').first();await harbor.scrollIntoViewIfNeeded({timeout:5000});
    await p.screenshot({path:path.join(shotDir,'harbor-art-1280x800.png')});
    await p.screenshot({path:path.join(shotDir,'retro-harbor-v09047.png')});
    await p.evaluate(()=>sectionSwitch8('people'));
    assert.ok(await p.locator('#sd32Personnel').isVisible());
    const training= p.locator('[data-sd32-train]:enabled').first();
    assert.ok(await training.count()>0);const trainee=Number(await training.getAttribute('data-sd32-train'));const gold=await p.evaluate(()=>state.gold);
    await training.click();assert.deepEqual(await p.evaluate(()=>({j:ops07().academy.j,ready:ops07().academy.ready,gold:state.gold})),{j:trainee,ready:3,gold:gold-30});
    assert.equal(await p.locator('[data-sd32-train]:enabled').count(),0);await p.evaluate(()=>validate02(menuLocal09().d));

    await p.evaluate(()=>sectionSwitch8('map'));
    await p.locator('#sd26DipGo').click();assert.equal(await p.evaluate(()=>section8),'dip');
    const peer=await p.evaluate(()=> (state.activeNations9||nations).find(k=>k!==state.side&&relation(state.side,k)!=='war'&&ownedPorts06(k).length));
    assert.ok(await p.locator('#dipView .sd86Banner').isVisible());assert.equal(await p.locator('#sd86DipSummary>div').count(),4);assert.equal(await p.locator('#sd27Affinity [data-sd86-relation]').count(),await p.locator('#sd27Affinity [data-affinity-nation]').count());await p.screenshot({path:path.join(shotDir,'diplomacy-1280x800.png')});
    assert.ok(peer);const before=await p.evaluate(k=>({score:sd27Affinity(state.side,k),gold:state.gold,rel:relation(state.side,k)}),peer);
    await p.locator('[data-affinity-nation="'+peer+'"] button').click();const after=await p.evaluate(k=>({score:sd27Affinity(state.side,k),gold:state.gold,rel:relation(state.side,k)}),peer);
    assert.equal(after.score,before.score+8);assert.equal(after.gold,before.gold-20);assert.equal(after.rel,before.rel);assert.ok(await p.locator('[data-affinity-nation="'+peer+'"] button').isDisabled());
    for(const [id,nav] of [['eco06','navEco06'],['intelDialog03','intelNav03'],['design05','navDesign05'],['ops07','navOps07']]){await p.evaluate(nav=>$(nav).click(),nav);assert.ok(await p.locator('#sd27Workspace #'+id+'[open]').isVisible());assert.equal(await p.locator('dialog:modal').count(),0);assert.ok(await p.locator('#nav8 .sd28Icon').count()>=9);}
    await p.evaluate(()=>sectionSwitch8('map'));assert.ok(await p.locator('#sd27Workspace').isHidden());
    await p.locator('#intelNav03').click();assert.equal(await p.locator('[data-sd28-action]:enabled').count(),0);
    await p.evaluate(()=>validate02(menuLocal09().d));assert.deepEqual(errors,[]);console.log('Historical default, pixel portraits and diplomatic atlas verified');await ctx.close();
    const coupCtx=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true});
    await coupCtx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());
    const cp=await coupCtx.newPage(),coupErrors=[];cp.on('pageerror',e=>coupErrors.push(e.message));cp.on('dialog',d=>d.accept());await cp.goto(url);await cp.locator('#homeNew09').click();await cp.locator('#sd16Mode').selectOption('alliance');await cp.locator('#reset').click();
    // This is an isolated two-target intelligence fixture, not a coalition balance assertion.
    // The automatically balanced opposing coalition may legitimately have only one country.
    const peers=await cp.evaluate(()=>{const ks=(state.activeNations9||nations).filter(k=>k!==state.side&&count03(k)>0).slice(0,2);if(ks.length!==2)throw Error('two active target nations required');for(const k of ks){state.diplomacy[pair(state.side,k)]='war';delete state.truce[pair(state.side,k)]}state.diplomacy[pair(ks[0],ks[1])]='ally';delete state.truce[pair(ks[0],ks[1])];render();persist();return ks});
    await cp.locator('#intelNav03').click();assert.equal(peers.length,2);
    await cp.locator('#sd28TargetA').selectOption(peers[0]);await cp.locator('#sd28TargetB').selectOption(peers[1]);await cp.screenshot({path:path.join(shotDir,'intelligence-390x844.png'),fullPage:true});
    const baseline=await cp.evaluate(k=>{state.gold=Math.max(state.gold,prefs01().reserve+200);drawIntel03();const i=ownedPorts06(k)[0];return {i,r:production06(i),gold:state.gold,turn:state.turn}},peers[0]);
    await cp.evaluate(()=>{window.sd28TestRandom=Math.random;Math.random=()=>0});await cp.locator('[data-sd28-action="cabinet"]').click();
    const changed=await cp.evaluate(({i,k})=>({r:production06(i),gold:state.gold,until:state.cabinet28[k],slots:slots03()}),{i:baseline.i,k:peers[0]});
    assert.equal(changed.gold,baseline.gold-120);assert.equal(changed.until,baseline.turn+4);assert.equal(changed.slots,1);for(const k of Object.keys(baseline.r))assert.equal(changed.r[k],Math.floor(baseline.r[k]*.8));
    await cp.evaluate(()=>{Math.random=()=>.999999});await cp.locator('[data-sd28-action="split"]').click();
    assert.equal(await cp.evaluate(([a,b])=>relation(a,b),peers.slice(0,2)),'ally');assert.equal(await cp.evaluate(()=>state.gold),baseline.gold-200);assert.equal(await cp.evaluate(()=>slots03()),0);
    await cp.evaluate(()=>{Math.random=window.sd28TestRandom;delete window.sd28TestRandom;validate02(menuLocal09().d)});
    await cp.reload();await cp.locator('#homeContinue09').click();assert.equal(await cp.evaluate(k=>state.cabinet28[k],peers[0]),changed.until);assert.deepEqual(coupErrors,[]);console.log('Cabinet event, failed action charge, production modifier and save restore passed');await coupCtx.close();
    // Isolated national-goal UI regression: navigating to a candidate does not issue an order.
    for(const [w,h] of [[320,640],[1280,800]]) {
     const c=await browser.newContext({viewport:{width:w,height:h},isMobile:w===320,hasTouch:w===320});await c.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());const p=await c.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.message));await p.goto(url); const act=sel=>w===320?p.locator(sel).tap():p.locator(sel).click();
     await act('#homeNew09');await p.locator('#sd16Mode').selectOption('alliance');await p.locator('#goal').selectOption('national');await act('#reset');assert.equal(await p.evaluate(()=>SD_RELEASE),await p.evaluate(()=>snapshot08().release));
     const read=()=>p.evaluate(()=>JSON.stringify({goal:goalStatus(),turn:state.turn,gold:state.gold,fuel:state.fuel,fleets:state.fleets,battle}));
     const a=await read();assert.ok(await p.locator('#sd99ObjectiveDesk').isVisible());assert.match(await p.locator('#sd99ObjectiveDesk strong').innerText(),/목표 해역/);
     const checks=await p.locator('#sd99ObjectiveDesk [data-sd99-port]').evaluateAll(bs=>bs.map(b=>Number(b.dataset.sd99Port)));
     assert.equal(new Set(checks).size,checks.length);assert.ok(checks.length<=2);assert.ok(checks.every(i=>Number.isInteger(i)));
     await p.locator('#sd99ObjectiveDesk').screenshot({path:path.join(shotDir,'goal-desk-'+w+'.png')});
     const bsel=checks.length?'#sd99ObjectiveDesk [data-sd99-port]':'#sd99ObjectiveDesk button';
     const l=p.locator(bsel).first();if(w===320)await l.tap();else await l.click();assert.equal(await read(),a);assert.equal(await p.evaluate(()=>section8),'map');if(checks.length)assert.equal(await p.evaluate(()=>selectedCity),checks[0]);
     // Isolated fixture: move the objective's home to an existing opposing side and persist no external data.
     await p.evaluate(()=>{state.cities[state.national30.home].owner='jp';render()});
     assert.match(await p.locator('#sd99ObjectiveDesk strong').innerText(),/우선 목표.*회복/);assert.equal(await p.evaluate(()=>state.cities[state.national30.home].owner),'jp');
     const r=await p.evaluate(()=>snapshot08());assert.equal(r.version,9);assert.deepEqual(errors,[]);console.log('PASS',w,h,'candidateCount',checks.length,'no-turn-or-resource-change','lost-home-priority');
     await c.close();
    }
  } finally {await browser.close();server.close()}
})().catch(e=>{console.error(e);server.close();process.exitCode=1});
