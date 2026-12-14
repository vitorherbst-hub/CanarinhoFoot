const assert=require('node:assert/strict');
const onlinePositions72=['GOL','DEF','MEI','ATA'];
function onlineFit72(p,l){return !p.ends||Date.parse(p.ends)<=Date.parse(l.cutoff)}
function lineupMatches80(l,ids,tactic){return !!(l.prepared&&l.tactic===tactic&&Array.isArray(l.lineup)&&l.lineup.length===11&&ids.length===11&&l.lineup.every((n,i)=>n===ids[i]))}
function lineupCanSave80(r,d){return d.ids.length===11&&new Set(d.ids).size===11&&d.ids.every(n=>r.players.some(p=>p.num===n&&onlineFit72(p,r.league)))&&d.ids.filter(n=>r.players.some(p=>p.num===n&&p.pos==='GOL')).length===1}
function lineupSavedIds80(r){const ids=r.league.lineup||[],grouped=onlinePositions72.flatMap(pos=>ids.filter(n=>r.players.some(p=>p.num===n&&p.pos===pos)));return grouped.length===11&&new Set(grouped).size===11?grouped:null}

const ids=Array.from({length:11},(_,i)=>i+1),players=ids.map((num,i)=>({num,pos:i===0?'GOL':'DEF'})),league={prepared:true,tactic:'balanced',lineup:ids,cutoff:'2026-12-14T22:30:00Z'};
assert.equal(lineupMatches80(league,ids,'balanced'),true);
assert.equal(lineupMatches80({...league,prepared:false},ids,'balanced'),false);
assert.equal(lineupMatches80(league,ids.slice().reverse(),'balanced'),false);
assert.equal(lineupCanSave80({league,players},{ids}),true);
assert.equal(lineupCanSave80({league,players},{ids:[1,1,...ids.slice(2)]}),false);
players[0].ends='2026-12-14T23:00:00Z';assert.equal(lineupCanSave80({league,players},{ids}),false);
