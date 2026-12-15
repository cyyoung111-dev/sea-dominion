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
await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption('us');
await p.locator('#startYear').selectOption('1944');assert.ok((await p.locator('#sd91Brief h3').innerText()).includes('제해권의 전환'));
const snap=await p.evaluate(()=>{const own=(n,y)=>sd91Scenario.verified(CITIES.findIndex(c=>c[0]===n),y);return {wake41:own('웨이크섬',1941),wake44:own('웨이크섬',1944),saipan44:own('사이판',1944),kwaj44:own('콰잘레인',1944),manila41:own('마닐라',1941),manila43:own('마닐라',1943),tripoli43:own('트리폴리',1943),tripoli44:own('트리폴리',1944),count:sd91Scenario.records().length}});
assert.deepEqual(snap,{wake41:'us',wake44:'jp',saipan44:'jp',kwaj44:'jp',manila41:'us',manila43:'jp',tripoli43:'it',tripoli44:'uk',count:15});
assert.ok(await p.locator('#sd91Brief svg').isVisible());
const regional=await p.evaluate(()=>{const r=sd92Regional;return {count:Object.keys(r.profiles).length,jp:r.participants('jp',4),br:r.participants('br',4),se:r.participants('se',4),all:nations.every(k=>r.anchorIds(k).length===r.profiles[k][2].length&&r.participants(k,4).length===4&&r.participants(k,4)[0]===k&&new Set(r.participants(k,4)).size===4)}});
assert.deepEqual(regional,{count:20,jp:['jp','us','cn','uk'],br:['br','de','us','uk'],se:['se','de','fi','no'],all:true});
await p.locator('#goal').selectOption('national');assert.ok(await p.locator('#sd92Regional').isChecked());
assert.ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2));
await p.locator('#startYear').selectOption('1941');await p.locator('#historyMode').selectOption('guided');await p.locator('#goal').selectOption('national');await p.locator('#reset').click();
assert.ok(await p.evaluate(()=>state.history33.date===194101&&relation('us','jp')==='peace'&&state.national30));assert.ok(await p.evaluate(()=>state.national30.scope92&&state.national30.scope92.ports.every(portOn9)&&sd30Goal().conditions.some(x=>x.label.includes('주요 항구'))));await p.evaluate(()=>sectionSwitch8('dip'));assert.equal(await p.locator('[data-dip]:enabled').count(),0);
await p.evaluate(()=>sectionSwitch8('map'));assert.ok(await p.locator('#sd33History').isVisible());
for(let i=0;i<11;i++){await p.evaluate(()=>{endTurn();if(battle){if(!battle.done)finish(false,true);if(battle?.done)$('returnMap').click()}validate02(menuLocal09().d)});}
assert.ok(await p.evaluate(()=>state.history33.date===194112&&relation('us','jp')==='war'&&relation('us','uk')==='ally'));
await p.reload();const saved=await p.evaluate(()=>{try{const d=validate02(JSON.parse(localStorage.getItem(KEY02)));return {valid:true,scope:!!d.state.national30?.scope92}}catch(e){return {valid:false,error:e.message}}});assert.deepEqual(saved,{valid:true,scope:true});assert.equal(await p.locator('#homeContinue09').isEnabled(),true,'valid scoped campaign must be resumable after module initialization');await p.locator('#homeContinue09').click();assert.ok(await p.evaluate(()=>state.history33.date===194112&&relation('us','jp')==='war'));assert.deepEqual(errors,[]);console.log('HISTORICAL_TIMELINE_PASS');await ctx.close();
}finally{await browser.close();server.close()}})().catch(e=>{console.error(e);server.close();process.exitCode=1});
