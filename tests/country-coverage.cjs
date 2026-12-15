const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const countries=['us','jp','uk','de','it','fr','su','nl','au','ca','cn','br','pl','no','gr','nz','fi','ro','th','se','tr','es','pt','ar','za','dk','cl'];
const levels=['easy','normal','hard','expert'],folder=process.argv[2]||'country-results',rows=new Map(),issues=[];
for(const file of fs.readdirSync(folder).filter(f=>/^active-.*\.json$/.test(f))){
 const r=JSON.parse(fs.readFileSync(path.join(folder,file),'utf8')),key=r.side+':'+r.difficulty;
 if(!countries.includes(r.side)||!levels.includes(r.difficulty)||r.seed!==2909029||r.limit!==120||r.errors!==0||rows.has(key)){issues.push('invalid/duplicate '+file);continue}
 rows.set(key,r);
 if(!Number.isInteger(r.summary.turns)||r.summary.turns<0||r.summary.turns>120||r.summary.turns!==120&&!r.outcome.ended||!Number.isFinite(r.summary.end.gold)||r.summary.end.gold<0)issues.push('invalid outcome '+key);
}
const lines=['# All-country active play coverage','','Automated scripted decisions, not a human enjoyment or universal winnability certification.','', '| Country | Easy | Normal | Hard | Expert |','|---|---|---|---|---|'];
for(const k of countries){const cells=[];for(const d of levels){const r=rows.get(k+':'+d);if(!r){issues.push('missing '+k+':'+d);cells.push('MISSING');continue}const t=r.summary,e=t.end,status=r.outcome.win?'WIN':r.outcome.ended?'ENDED':'LIMIT';cells.push(status+' / '+t.turns+'T / '+e.ports+'P / '+e.ships+'S / '+t.battles+'B')}
 lines.push('| '+k+' | '+cells.join(' | ')+' |')}
const won=[...rows.values()].filter(r=>r.outcome.win).length,ended=[...rows.values()].filter(r=>r.outcome.ended&&!r.outcome.win).length,limit=[...rows.values()].filter(r=>!r.outcome.ended).length;
lines.push('', 'Coverage '+rows.size+'/'+(countries.length*levels.length)+'. Wins '+won+'; defeats '+ended+'; unfinished '+limit+'.', 'T=turns, P=ports, S=ships, B=battles. LIMIT means no ending within 120 turns, not a pass for balance.','',...issues.map(x=>'- '+x));
const report=lines.join('\n');console.log(report);if(process.env.GITHUB_STEP_SUMMARY)fs.appendFileSync(process.env.GITHUB_STEP_SUMMARY,report+'\n');
assert.deepEqual(issues,[]);assert.equal(rows.size,countries.length*levels.length);