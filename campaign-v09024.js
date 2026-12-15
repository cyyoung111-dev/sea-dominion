/* v0.9024: nation-specific strategic priorities; use public geography, friendly ownership and own forces only. */
(()=>{
const style={us:'carrier',jp:'carrier',uk:'escort',de:'sub',it:'surface',fr:'surface',su:'coastal',nl:'escort',au:'escort',ca:'escort',pl:'coastal',no:'escort',gr:'coastal',nz:'escort',cn:'coastal',fi:'coastal',ro:'coastal',br:'escort',th:'coastal',se:'coastal'};
window.sd24StrategicScore=(side,source,target,force,garrison)=>{
 const type=style[side]||'surface',adj=neighbors(target),friendlyPort=i=>state.cities[i].owner===side||relation(side,state.cities[i].owner)==='ally',connected=adj.filter(friendlyPort).length;
 const otherThreat=neighbors(source).filter(i=>i!==target&&relation(side,state.cities[i].owner)==='war').length;
 const remaining=garrison.length-force.length,home=source===HOMES[side],size=CITIES[target][1],special=specialty06(target);
 let score=Math.min(3,connected)*1.2;
 if(otherThreat&&remaining===0)score-=home?7:Math.min(4,otherThreat*1.5);
 if(type==='carrier')score+=size>=3?2:0;
 if(type==='escort')score+=special==='trade'||special==='base'?3:0;
 if(type==='sub')score+=special==='oil'||special==='trade'?3:0;
 if(type==='surface')score+=size>=3?2:0;
 if(type==='coastal')score+=connected>=2?3:0;
 return score;
};
const oldHome=updateHome09;updateHome09=function(){oldHome();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9024'};updateHome09();
})();
