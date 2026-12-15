const {chromium}=require('playwright');
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path'),http=require('node:http');
const root=path.resolve(__dirname,'..');
const server=http.createServer((req,res)=>{const file=path.resolve(root,'.'+new URL(req.url,'http://localhost').pathname.replace(/\/$/,'/index.html'));if(!file.startsWith(root+path.sep)||!fs.existsSync(file)||!fs.statSync(file).isFile()){res.writeHead(404).end();return}res.setHeader('Content-Type',file.endsWith('.js')?'application/javascript; charset=utf-8':'text/html; charset=utf-8');fs.createReadStream(file).pipe(res)});
(async()=>{await new Promise(r=>server.listen(0,'127.0.0.1',r));const url='http://127.0.0.1:'+server.address().port+'/';const browser=await chromium.launch({headless:true});
try{
 for(const side of ['tr','es','pt','ar','za','dk','cl','us']){
  const ctx=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true});await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());const p=await ctx.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.stack||e.message));p.on('dialog',d=>d.accept());await p.goto(url);await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption(side);await p.locator('#sd16Mode').selectOption('historic');await p.locator('#historyMode').selectOption('guided');await p.locator('#startYear').selectOption('1943');await p.locator('#goal').selectOption('national');await p.evaluate(()=>{$('size9').value='small';applyPreset9()});
  if(side==='ar'){await p.locator('#startYear').selectOption('1939');const service=await p.evaluate(()=>({early:startingShip93('arLa Argentina',1939),later:startingShip93('arLa Argentina',1941),previous:historicShip('ptDouro',1935),available:historicShip('ptDouro',1936),turkey:historicShip('trKocatepe',1931),preview:$('countryPreview8').textContent.includes('편성 가능 명부 5척')}));assert.deepEqual(service,{early:false,later:true,previous:false,available:true,turkey:true,preview:true});await p.locator('#startYear').selectOption('1943')}
  const expected=await p.evaluate(()=>sd92Regional.participants($('startSide').value,4));
  const map=await p.evaluate(()=>{const marks=[...document.querySelectorAll('#sd91Brief [data-sd91-port]')],rings=[...document.querySelectorAll('#sd91Brief [data-sd91-anchor]')];return {marks:marks.length,dim:marks.some(m=>m.dataset.sd91Participant==='false'),rings:rings.length,valid:rings.every(r=>sd92Regional.anchorIds($('startSide').value).includes(+r.dataset.sd91Anchor))}});
  assert.equal(map.marks,187);assert.equal(map.dim,true);assert.ok(map.rings>0);assert.equal(map.valid,true);
  await p.locator('#sd92Regional').uncheck();assert.equal(await p.locator('#sd91Brief [data-sd91-anchor]').count(),0);await p.locator('#sd92Regional').check();
  await p.locator('#reset').click();
  const s=await p.evaluate(()=>{const d=validate02(menuLocal09().d);return {n:nations.length,p:CITIES.length,people:PEOPLE.length,ships:Object.keys(SHIPS).filter(k=>!SHIPS[k].foreign05&&!SHIPS[k].serial06).length,active:state.activeNations9,home:mine(HOMES[state.side]),fleet:state.fleets.some(f=>shipsIn(f).length>0),scope:!!state.national30?.scope92,valid:!!d,win:goalStatus().win}});
  assert.deepEqual(s,{n:27,p:187,people:391,ships:321,active:expected,home:true,fleet:true,scope:true,valid:true,win:false});await p.reload();assert.ok(await p.locator('#homeContinue09').isEnabled());await p.locator('#homeContinue09').click();assert.equal(await p.evaluate(()=>state.side),side);
  if(side==='us'){const test=await p.evaluate(()=>{const old=JSON.parse(localStorage.getItem(KEY02)),s=old.state,L=sd93Expansion.legacy;
   // Small US fixture only has legacy participants/ports; remove the expansion
   // suffix to reproduce the previous serialized schema.
   if(s.activeNations9.some(k=>!L.nations.includes(k))||s.activePorts9.some(i=>i>=L.ports))throw Error('legacy fixture includes new identifiers');
   s.cities.length=L.ports;s.personData.length=L.people;if(s.startOwners01)s.startOwners01.length=L.ports;if(s.economy06){s.economy06.cities.length=L.ports;for(const k of sd93Expansion.keys)delete s.economy06.foreign[k]}
   const city=JSON.stringify(s.cities),people=JSON.stringify(s.personData),gold=s.gold,active=JSON.stringify(s.activePorts9),ships=JSON.stringify(s.ships);
   const v=validate02(old).state;return {prefix:JSON.stringify(v.cities.slice(0,L.ports))===city&&JSON.stringify(v.personData.slice(0,L.people))===people,active:JSON.stringify(v.activePorts9)===active,ships:JSON.stringify(v.ships)===ships,gold:v.gold===gold,inactive:v.cities.slice(L.ports).every(c=>c.owner==='inactive'),len:v.cities.length};
  });assert.deepEqual(test,{prefix:true,active:true,ships:true,gold:true,inactive:true,len:187})}
  assert.deepEqual(errors,[]);console.log('EXPANSION_START_RELOAD_PASS '+side);await ctx.close()
 }
}finally{await browser.close();server.close()}})().catch(e=>{console.error(e);server.close();process.exitCode=1});
