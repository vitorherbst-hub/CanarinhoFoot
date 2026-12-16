const assert=require('node:assert/strict'),fs=require('node:fs');
const h=fs.readFileSync('app/src/main/assets/index.html','utf8');
const source=h.split('/* BEGIN MEDICAL_92 */')[1].split('const medicalRenderBase92=')[0];
const {medicalRisk92,injuryPlan92}=new Function(source+';return {medicalRisk92,injuryPlan92}')();
let seed=74012;const rand=()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296};
const p={fit:80,age:26,pos:'DEF'};assert(medicalRisk92(p)<.002);assert(medicalRisk92({...p,fit:50})>medicalRisk92(p));assert(medicalRisk92(p,5)<medicalRisk92(p,1));
assert.equal(injuryPlan92(()=>.999,1).games,20);assert.equal(injuryPlan92(()=>.54,1).type,'Pancada');
// Monte Carlo of per-minute event mechanism, with 11 equally eligible players and fixed fitness.
function sim(newRules){let total={injuries:0,reds:0,unavailable:0,twoInj:0,twoRed:0,six:0};let bans=[],health=[];for(let match=0;match<10000;match++){if(match%38===0){bans=[];health=[]}bans=bans.map(n=>n-1).filter(n=>n>0);health=health.map(n=>n-1).filter(n=>n>0);let injured=0,reds=0,yellows=new Set();for(let min=1;min<=90;min++){let r=rand();if(r<(newRules?.01888:.0246)){let id=Math.floor(rand()*11),direct=r<(newRules?.00048:.0016),second=yellows.has(id);if(direct||second){if(!newRules||rand()<(reds?.25:1)*(direct?1:.35)){reds++;bans.push(2);yellows.delete(id)}}else yellows.add(id)}if(min<90&&(!newRules||injured<2)&&rand()<(newRules?medicalRisk92(p)*(injured?.25:1):.00248+.0012)){injured++;let n=newRules?injuryPlan92(rand,1).games:3;health.push(n+1)}}total.injuries+=injured;total.reds+=reds;total.twoInj+=Number(injured>=2);total.twoRed+=Number(reds>=2);total.six+=Number(bans.length+health.length>=6);total.unavailable+=bans.length+health.length}return total}
const old=sim(false),next=sim(true);assert(next.injuries<old.injuries*.6);assert(next.reds<old.reds*.5);assert(next.twoInj<old.twoInj*.5);assert(next.twoRed<old.twoRed*.5);console.log(JSON.stringify({old,next}));
