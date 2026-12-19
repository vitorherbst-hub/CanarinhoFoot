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

const physBlock=h.slice(h.indexOf('function physical84('),h.indexOf('function selectPenalty84('));
const phys=new Function(h.split('/* BEGIN SPORT_RULES_107 */')[1].split('/* END SPORT_RULES_107 */')[0]+physBlock+';return {physical84,fatigue84,recovery84,marketAge84,ageFilter84}')();
for(const [age,loss] of [[20,16],[27,18],[32,22],[35,27],[39,32]]){const p={age,pos:'ATA'};let n=0;for(let m=5;m<=90;m+=5)n+=phys.fatigue84(p,m);assert.equal(n,loss);assert(phys.physical84({...p,pos:'GOL'}).loss<loss);}
assert.equal(phys.physical84({}).age,null);assert(phys.ageFilter84({age:20},'young'));assert(!phys.ageFilter84({age:35},'young'));assert(phys.ageFilter84({age:35},'veteran'));assert.equal(phys.recovery84({age:39},90),17);assert.equal(phys.recovery84({age:20},0),25);assert.equal(phys.recovery84({age:20},45),19);assert(h.includes('fatigue84(s.players[j],m.minute)'));assert(h.includes('marketAgeInfo84(p)'));assert(h.includes('ageFilter84(p,age)')&&h.includes('age:marketAgeFilter84,ownClub:s.club'));assert(h.includes('return penaltyChoice84();'));assert(h.includes('class="pen-card84"'));console.log('Age, fatigue, recovery, market and penalty cards OK');
