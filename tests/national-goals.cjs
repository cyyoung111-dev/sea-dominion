const { chromium } = require('playwright');
const assert = require('node:assert/strict');
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '..');
const server = http.createServer((req,res)=>{
  const file = path.resolve(root, '.' + new URL(req.url,'http://localhost').pathname.replace(/\/$/,'/index.html'));
  if(!file.startsWith(root + path.sep)||!fs.existsSync(file)||!fs.statSync(file).isFile()){res.writeHead(404).end();return}
  res.setHeader('Content-Type',file.endsWith('.js')?'application/javascript; charset=utf-8':'text/html; charset=utf-8');
  fs.createReadStream(file).pipe(res);
});


(async()=>{
 await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));const url='http://127.0.0.1:'+server.address().port+'/';const browser=await chromium.launch({headless:true});
 try{
 const page=await browser.newPage();await page.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());await page.goto(url);const ks=await page.evaluate(()=>nations.slice());
 const calibrated=await page.evaluate(()=>{const base={kind:'major',growth:5,ports:154,initial:19,available:100,regional:47,initialFriendly:16,gold:340,net:0,commerce:3,cap:5},levels=['easy','normal','hard','expert'];return {jp:levels.map(difficulty=>sd48Targets({...base,difficulty})),us:levels.map(difficulty=>sd48Targets({...base,initial:14,initialFriendly:30,difficulty})),se:levels.map(difficulty=>sd48Targets({...base,kind:'neutral',growth:0,initial:6,net:80,commerce:2,difficulty})),tiny:sd48Targets({...base,ports:2,initial:2,available:0,regional:2,initialFriendly:2,difficulty:'expert'})}});
 assert.deepEqual(calibrated.jp.map(x=>x.regionTarget),[21,23,25,27]);assert.deepEqual(calibrated.us.map(x=>x.regionTarget),[31,31,33,36]);assert.deepEqual(calibrated.jp.map(x=>x.own),[22,24,25,26]);assert.deepEqual(calibrated.se.map(x=>x.gold),[980,1300,1620,1940]);assert.equal(calibrated.tiny.own,2);assert.equal(calibrated.tiny.regionTarget,2);
 console.log('CALIBRATED_GOALS '+JSON.stringify(calibrated));await page.close();
 for(const side of ks){const ctx=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true});await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());
 const p=await ctx.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.stack||e.message));p.on('dialog',d=>d.accept());await p.goto(url);await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption(side);await p.locator('#goal').selectOption('national');await p.locator('#sd16Mode').selectOption('historic');
 assert.ok((await p.locator('#sd30Preview').innerText()).includes('턴'));
 await p.evaluate(()=>{$('size9').value='world';applyPreset9()});await p.locator('#reset').click();
 const g=await p.evaluate(()=>{validate02(menuLocal09().d);return {side:state.side,goal:state.national30,status:goalStatus(),ports:portCount9()}});
 assert.equal(g.ports,202);assert.equal(g.side,side);assert.ok(g.goal.title);assert.equal(g.status.win,false);assert.ok(g.status.conditions.every(x=>Number.isFinite(x.value)&&Number.isFinite(x.target)&&x.target>0));assert.ok(await p.locator('#sd30Goals').isVisible());
 assert.ok(await p.locator('#sd50Body').isVisible(),'new campaign briefing must be visible without expanding statistics');assert.ok(await p.locator('#sd50Brief').evaluate(e=>!e.closest('details')),'briefing must not be inside collapsible statistics');assert.equal(await p.locator('#sd50Title').innerText(),g.goal.title);
 if(['us','jp','uk','de','pl','se'].includes(side)){const dir=path.join(root,'test-screenshots');fs.mkdirSync(dir,{recursive:true});await p.locator('#sd50Brief').screenshot({path:path.join(dir,'campaign-goals-'+side+'.png')})}
 assert.deepEqual(await p.evaluate(()=>sd50Briefing().rows),g.status.conditions);
 assert.equal(await p.locator('#sd50Rows .sd50Row').count(),g.status.conditions.length);
 assert.ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2),'briefing horizontal overflow');
 await p.locator('#sd50Start').click();assert.ok(!await p.locator('#sd50Body').isVisible());
 await p.locator('#sd50Toggle').click();assert.ok(await p.locator('#sd50Body').isVisible());await p.locator('#sd50Toggle').click();

 await p.reload();await p.locator('#homeContinue09').click();assert.deepEqual(await p.evaluate(()=>state.national30),g.goal);assert.ok(await p.locator('#sd50Toggle').isVisible());await p.locator('#sd50Toggle').click();assert.deepEqual(await p.evaluate(()=>sd50Briefing().rows),g.status.conditions);await p.locator('#sd50Toggle').click();
 if(['small','neutral'].includes(g.goal.kind)){
  assert.ok(g.goal.program61);assert.equal(await p.evaluate(()=>sd61Program().count),0);assert.ok(g.status.conditions.some(x=>x.label==='국가 발전 과제'&&x.target===g.goal.program61.target));
  await p.evaluate(()=>openEco06());await p.locator('[data-eco-tab="cities"]').click();assert.ok(await p.locator('#sd61Program').isVisible());assert.equal(await p.locator('[data-sd61-track]').count(),5);
  if(['pl','se'].includes(side)){
   const pre=await p.evaluate(()=>({gold:state.gold,count:sd61Program().count}));const action=p.locator('[data-sd61-action="civil"]');assert.ok(await action.isEnabled());const price=Number((await action.innerText()).match(/(\d+)금$/)[1]);await action.click();
   const post=await p.evaluate(()=>({gold:state.gold,count:sd61Program().count,civil:state.national30.program61.civil.slice()}));assert.equal(post.gold,pre.gold-price);assert.equal(post.count,pre.count+1);assert.equal(post.civil.length,1);assert.equal(await p.locator('[data-sd61-action="civil"]').count(),0);
   const trade=p.locator('[data-sd61-action="trade"]');if(await trade.count()){await trade.click();assert.equal(await p.evaluate(()=>sd61Program().count),post.count+1)}
   await p.evaluate(()=>validate02(menuLocal09().d));const saved=await p.evaluate(()=>sd61Program());await p.reload();await p.locator('#homeContinue09').click();assert.deepEqual(await p.evaluate(()=>sd61Program()),saved);console.log('NATIONAL_DEVELOPMENT_ACTIONS_PASS '+side);
  }
  await p.evaluate(()=>sectionSwitch8('map'));
 }else assert.equal(g.goal.program61,undefined);
 // Isolated boundary test, not actual campaign progression. Never writes a real user save.
 const check=await p.evaluate(()=>{const g=state.national30;state.turn=g.turns+1;state.gold=Math.max(state.gold,g.gold);state.cities[g.home].commerce=Math.max(state.cities[g.home].commerce,g.commerce);
 for(let i=0;i<CITIES.length;i++)if(portOn9(i))state.cities[i].owner=state.side;
 if(g.neutral)for(const k of nations)if(k!==state.side)state.diplomacy[pair(state.side,k)]='peace';
 if(g.program61){g.program61.civil=[g.home];const j=state.people.find(j=>allowedPerson(j));if(j!==undefined)state.personData[j].rank=1;const b=g.program61.ports.find(x=>x.fort<Math.min(3,profiles05[x.i].cap.port-1));if(b)eco06().cities[b.i].fort=b.fort+1;}
 const win=goalStatus().win;state.turn=g.turns;const early=goalStatus().win;state.turn=g.turns+1;state.cities[g.home].owner='neutral';const lost=goalStatus().win;return {win,early,lost}});
 assert.deepEqual(check,{win:true,early:false,lost:false});
 if(['us','jp','pl','se'].includes(side)){
  await p.evaluate(()=>{const g=state.national30;state.cities[g.home].owner=state.side;if(state.history33)state.history33.date=date04();render();persist()});
  assert.ok(await p.locator('#sd36Ending').isVisible());assert.ok((await p.locator('#sd36Ending h2').innerText()).startsWith('승리'));assert.ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2));
  await p.reload();await p.locator('#homeContinue09').click();assert.ok(await p.locator('#sd36Ending').isVisible());
  await p.evaluate(()=>{for(const c of state.cities)if(c.owner===state.side)c.owner='neutral';render()});
  assert.ok((await p.locator('#sd36Ending h2').innerText()).startsWith('패배'));
 }
assert.deepEqual(errors,[]);console.log(JSON.stringify({side,goal:g.goal,conditions:g.status.conditions,boundary:check}));await ctx.close();
 }
 // All nations still have the world conquest option. Check minimum map and neutral alternate scenario.
 for(const side of ['us','jp','pl','se']){const ctx=await browser.newContext();await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());const p=await ctx.newPage();p.on('dialog',d=>d.accept());await p.goto(url);await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption(side);await p.locator('#sd16Mode').selectOption('alliance');await p.locator('#goal').selectOption('national');await p.evaluate(()=>{$('nationCount9').value=2;$('portCount9').value=2;updateSetup9()});await p.locator('#reset').click();assert.ok(await p.evaluate(()=>state.national30.own<=portCount9()&&!goalStatus().win&&(!state.national30.neutral)));await p.evaluate(()=>validate02(menuLocal09().d));await p.reload();await p.locator('#homeNew09').click();await p.locator('#goal').selectOption('world');await p.locator('#reset').click();assert.ok(await p.evaluate(()=>state.goal==='world'&&!state.national30&&!goalStatus().win));await ctx.close();}
 // Every non-national campaign mode must expose the same condition result as the actual victory evaluator.
 for(const mode of ['world','sea','survival','coalition']){
 const ctx=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true});await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());
 const p=await ctx.newPage();p.on('dialog',d=>d.accept());await p.goto(url);await p.locator('#homeNew09').click();await p.locator('#goal').selectOption(mode);await p.locator('#reset').click();assert.ok(await p.locator('#sd50Body').isVisible());
 const result=await p.evaluate(()=>{const b=sd50Briefing(),before=b.win===b.rows.every(x=>x.ok);for(let i=0;i<CITIES.length;i++)if(portOn9(i))state.cities[i].owner=state.side;state.turn=25;const after=sd50Briefing();return {mode:b.mode,before,after:after.win&&after.rows.every(x=>x.ok),targets:b.rows.map(x=>x.target)}});
 assert.equal(result.mode,mode);assert.ok(result.before&&result.after);assert.ok(result.targets.every(x=>Number.isFinite(x)&&x>0));await ctx.close();
 }
 console.log('NATIONAL_GOALS_27_PASS');
 }finally{await browser.close();server.close()}
})().catch(e=>{console.error(e);server.close();process.exitCode=1});
