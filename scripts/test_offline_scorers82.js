const assert=require('node:assert/strict'),fs=require('node:fs');const h=fs.readFileSync('app/src/main/assets/index.html','utf8');
const block=h.slice(h.indexOf('function scoringCompetitions82'),h.indexOf('function scoringTable82'));
const {scoringCompetitions82,scoringRows82}=new Function(block+';return {scoringCompetitions82,scoringRows82}')();
const A='Brasileirão Série A',B='Brasileirão Série B',cup='Copa do Brasil';
const c={year:2032,club:3,divisions:{B:[8]},comps:{cdb:{name:cup}},season30:{year:2032,players:{a:{name:'A',g:12,j:10,comp:A},b:{name:'B',g:12,j:8,comp:A},c:{name:'C',g:0,j:9,comp:A},d:{name:'D',g:20,j:8,comp:cup},e:{name:'E',g:99,j:0,comp:A}}}};
assert.deepEqual(scoringCompetitions82(c),[A,cup]);assert.deepEqual(scoringRows82(c,A).map(x=>x.name),['B','A']);assert.deepEqual(scoringRows82(c,cup).map(x=>x.name),['D']);assert.deepEqual(scoringRows82({...c,year:2033},A),[]);assert.equal(scoringCompetitions82({...c,club:8})[0],B);
assert(h.includes('scoringHome82()+'));assert(h.includes('ARTILHEIROS DOS CAMPEONATOS'));assert(h.includes("tab!=='Artilheiros'"));assert(h.includes('END OFFLINE_FINANCE_81'));console.log('Offline scorers OK');

const penaltyBlock=h.slice(h.indexOf('function penaltyGoals83('),h.indexOf('function penaltyChoiceHTML65('));
const penaltyGoals83=new Function('statKey30',penaltyBlock+';return penaltyGoals83')((p,team)=>p.uid||'fallback:'+team+':'+p.name);
const career={year:2032,club:3,players:[{uid:'p1',name:'Ronaldo'},{uid:'p2',name:'Zico'}],season30:{year:2032,players:{x:{id:'p1',club:3,comp:A,g:8},y:{id:'p1',club:4,comp:A,g:2},z:{id:'p1',club:3,comp:cup,g:5},w:{id:'p2',club:3,comp:A,g:2}}}};
const match={own:{goals:[{team:3,player:0,name:'Ronaldo'},{team:4,name:'Ronaldo'},{team:3,player:1,name:'Zico'}]}};
assert.equal(penaltyGoals83(career,match,0,A),11);assert.equal(penaltyGoals83(career,match,0,cup),6);assert.equal(penaltyGoals83(career,match,1,A),3);assert.equal(penaltyGoals83({...career,year:2033},match,0,A),1);assert.equal(penaltyGoals83(career,{...match,done:true},0,A),10);assert(h.includes('penaltyGoals83(s,m,j,comp)'));console.log('Penalty competition goals OK');
