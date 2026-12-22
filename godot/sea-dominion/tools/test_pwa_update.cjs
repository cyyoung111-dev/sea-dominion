const assert=require('node:assert/strict');
const fs=require('node:fs');
const vm=require('node:vm');
const path=require('node:path');
const {execFileSync}=require('node:child_process');
const os=require('node:os');
const dir=__dirname;
let count=0;
const check=(v,msg)=>{assert.ok(v,msg);count++};
const a='a'.repeat(40), b='b'.repeat(40);
const flush=()=>new Promise(r=>setImmediate(r));
function eventTarget(extra={}) {
  const events={};
  return Object.assign({addEventListener:(k,f)=>(events[k]??=[]).push(f),
    removeEventListener:(k,f)=>events[k]=(events[k]||[]).filter(x=>x!==f),
    emit:async(k,e)=>{for(const f of [...(events[k]||[])])await f(e)}},extra);
}
async function client({remote=b,waiting=true,confirm=true,reply='approved',offline=false}={}) {
  const targets=Object.fromEntries(['sd-update','sd-update-text','sd-update-apply','sd-update-dismiss'].map(k=>[k,eventTarget({hidden:true})]));
  let reloads=0, posts=0, checks=0, confirmations=0;
  const worker=eventTarget({state:'installed',postMessage:(m,[port])=>{posts++;check(m==='sd-safe-update','only safe message');port.peer.onmessage({data:{status:reply}})}});
  const reg=eventTarget({waiting:waiting?worker:null,update:async()=>{}});
  const sw=eventTarget({getRegistration:async()=>reg,register:async()=>reg});
  const doc=eventTarget({currentScript:{dataset:{build:a}},getElementById:k=>targets[k],visibilityState:'visible'});
  const win=eventTarget({confirm:()=>{confirmations++;return confirm}});
  class Channel {constructor(){this.port1={close(){}};this.port2={peer:this.port1}}}
  const globals={document:doc,window:win,navigator:{serviceWorker:sw},location:{href:'https://example.com/game/',reload:()=>reloads++},
    URL,Date,WeakSet,MessageChannel:Channel,fetch:async()=>{checks++;if(offline)throw Error('offline');return {ok:true,text:async()=>remote}},
    setInterval:()=>0,setTimeout:()=>0,clearTimeout:()=>{}};
  vm.runInNewContext(fs.readFileSync(path.join(dir,'pwa_update.js'),'utf8'),globals);
  await flush();await flush();
  return {targets,sw,worker,reg,doc,win,click:()=>targets['sd-update-apply'].emit('click'),dismiss:()=>targets['sd-update-dismiss'].emit('click'),
    stats:()=>({reloads,posts,checks,confirmations}),activate:async()=>{worker.state='activated';await worker.emit('statechange')}};
}
async function worker({clients=['one'],origin='https://example.com',source='one',url='https://example.com/game/index.html'}={}) {
  const replies=[];let skips=0;
  const self=eventTarget({origin:'https://example.com',registration:{scope:'https://example.com/game/'},
    clients:{matchAll:async()=>clients.map(id=>({id,url:'https://example.com/game/index.html'}))},
    skipWaiting:async()=>skips++});
  vm.runInNewContext(fs.readFileSync(path.join(dir,'pwa_worker_update.js'),'utf8'),{self});
  let pending;
  await self.emit('message',{data:'sd-safe-update',source:{id:source,url},origin,ports:[{postMessage:m=>replies.push(m.status)}],waitUntil:p=>pending=p});
  await pending;
  return {replies,skips};
}
(async()=>{
  let c=await client({remote:a,waiting:false});
  check(c.targets['sd-update'].hidden,'same version no notice');
  check(c.stats().reloads===0&&c.stats().posts===0,'same version no reload');
  c=await client();
  check(!c.targets['sd-update'].hidden&&/새 버전 준비 완료/.test(c.targets['sd-update-text'].textContent),'waiting notice');
  await c.sw.emit('controllerchange');check(c.stats().reloads===0,'unrequested controller change no reload');
  await c.dismiss();check(c.targets['sd-update'].hidden,'dismiss hides notice');
  c=await client({confirm:false});await c.click();
  check(c.stats().confirmations===1&&c.stats().posts===0&&c.stats().reloads===0,'cancel protects game');
  c=await client();await c.click();
  check(c.stats().posts===1&&c.stats().reloads===0,'approval waits worker');
  await c.activate();check(c.stats().reloads===1,'only confirmed activation reloads current page');
  await c.activate();check(c.stats().reloads===1,'no double reload');
  c=await client({reply:'blocked'});await c.click();
  check(c.stats().reloads===0&&/다른 게임 창/.test(c.targets['sd-update-text'].textContent),'blocked stays in game');
  await c.activate();check(c.stats().reloads===0,'unrelated later activation does not reload blocked client');
  c=await client({waiting:false});await c.click();
  check(c.stats().posts===0&&c.stats().reloads===0,'marker ahead but worker absent never reloads');
  c=await client({waiting:false,offline:true});
  check(c.targets['sd-update'].hidden&&c.stats().reloads===0,'offline safe');
  let w=await worker();check(w.skips===1&&w.replies[0]==='approved','only one client may activate');
  w=await worker({clients:['one','two']});check(w.skips===0&&w.replies[0]==='blocked','multiple tabs protected');
  w=await worker({origin:'https://other.example'});check(w.skips===0&&w.replies[0]==='blocked','foreign origin blocked');
  w=await worker({url:'https://example.com/legacy/'});check(w.skips===0&&w.replies[0]==='blocked','legacy scope protected');
  const tmp=fs.mkdtempSync(path.join(os.tmpdir(),'sd-pwa-test-'));
  try {
    fs.writeFileSync(path.join(tmp,'index.html'),'<html lang="en"><head><title>Sea Dominion — Godot Prototype</title><link rel="manifest" href="index.manifest.json"></head><body><style>\n#status-notice {}</style><progress id="status-progress"></progress><script>const statusNotice = document.getElementById(\'status-notice\'); statusNotice.style.display = mode === \'notice\' ? \'block\' : \'none\'; statusProgress.max = total; statusProgress.removeAttribute(\'max\'); const worker = "index.service.worker.js";</script></body></html>');
    fs.writeFileSync(path.join(tmp,'index.manifest.json'),JSON.stringify({icons:[{src:'icon.png'}]}));
    fs.writeFileSync(path.join(tmp,'icon.png'),'icon');
    fs.writeFileSync(path.join(tmp,'index.service.worker.js'),'const marker = 1;');
    execFileSync('python3',[path.join(dir,'prepare_pwa.py'),tmp],{env:{...process.env,GITHUB_SHA:a}});
    const html=fs.readFileSync(path.join(tmp,'index.html'),'utf8'), sw=fs.readFileSync(path.join(tmp,'index.service.worker.js'),'utf8');
    check(html.includes('data-build="'+a+'"')&&html.includes('sd-update-apply'),'shell exact build and notice injected');
    check(sw.includes('const marker = 1;')&&sw.includes('sd-safe-update'),'old worker preserved, safe update appended');
    check(JSON.parse(fs.readFileSync(path.join(tmp,'index.manifest.json'),'utf8')).scope==='./','legacy scope preserved');
  } finally {fs.rmSync(tmp,{recursive:true,force:true})}
  console.log('PWA_SAFE_UPDATE_CHECKS '+count+' failures 0');
})().catch(error=>{console.error(error);process.exitCode=1});
