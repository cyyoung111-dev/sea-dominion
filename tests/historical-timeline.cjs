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



(async()=>{await new Promise(r=>server.listen(0,'127.0.0.1',r));const url='http://127.0.0.1:'+server.address().port+'/';const browser=await chromium.launch({headless:true});
try{const ctx=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true});await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());const p=await ctx.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.stack||e.message));p.on('dialog',d=>d.accept());await p.goto(url);
await p.evaluate(()=>{const m=sd33Matrix,eq=(d,a,b,r)=>{if(m(d)[pair(a,b)]!==r)throw Error('history '+d+' '+a+' '+b)};eq(193901,'us','jp','peace');eq(193909,'uk','de','war');eq(194003,'su','fi','peace');eq(194009,'de','jp','ally');eq(194106,'de','su','war');eq(194112,'us','jp','war');eq(194309,'it','de','war');eq(194409,'fi','de','war');eq(194409,'fi','su','peace');eq(194508,'su','jp','war')});
await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption('us');await p.locator('#startYear').selectOption('1941');await p.locator('#historyMode').selectOption('guided');await p.locator('#goal').selectOption('national');assert.ok(await p.locator('#sdHistoricalBriefing').isVisible());assert.match(await p.locator('#sdHistoricalBriefing').innerText(),/1941년 · 세계전쟁으로의 전환/);assert.match(await p.locator('#sdHistoricalBriefing').innerText(),/비교전/);assert.equal(await p.locator('[data-history-name="웨이크섬"]').getAttribute('data-owner'),'us');assert.equal(await p.locator('[data-history-name="베르겐"]').getAttribute('data-owner'),'de');await p.locator('#startYear').selectOption('1944');assert.equal(await p.locator('[data-history-name="웨이크섬"]').getAttribute('data-owner'),'jp');assert.equal(await p.locator('[data-history-name="타라와"]').getAttribute('data-owner'),'us');assert.equal(await p.locator('[data-history-name="사이판"]').getAttribute('data-owner'),'jp');await p.locator('#sdHistoricalRegion').selectOption('europe');assert.equal(await p.locator('[data-history-name="웨이크섬"]').count(),0);assert.equal(await p.locator('[data-history-name="베르겐"]').count(),1);await p.locator('#sdHistoricalRegion').selectOption('world');await p.locator('#startYear').selectOption('1939');assert.match(await p.locator('#sdHistoricalBriefing').innerText(),/1939년 · 전운이 감도는 바다/);await p.locator('#startYear').selectOption('1941');await p.locator('#reset').click();
assert.ok(await p.evaluate(()=>state.history33.date===194101&&relation('us','jp')==='peace'&&state.national30));await p.evaluate(()=>sectionSwitch8('dip'));assert.equal(await p.locator('[data-dip]:enabled').count(),0);
await p.evaluate(()=>sectionSwitch8('map'));assert.ok(await p.locator('#sd33History').isVisible());
for(let i=0;i<11;i++){await p.evaluate(()=>{endTurn();if(battle){if(!battle.done)finish(false,true);if(battle?.done)$('returnMap').click()}validate02(menuLocal09().d)});}
assert.ok(await p.evaluate(()=>state.history33.date===194112&&relation('us','jp')==='war'&&relation('us','uk')==='ally'));
await p.reload();await p.locator('#homeContinue09').click();assert.ok(await p.evaluate(()=>state.history33.date===194112&&relation('us','jp')==='war'));assert.deepEqual(errors,[]);console.log('HISTORICAL_TIMELINE_PASS');await ctx.close();
}finally{await browser.close();server.close()}})().catch(e=>{console.error(e);server.close();process.exitCode=1});
