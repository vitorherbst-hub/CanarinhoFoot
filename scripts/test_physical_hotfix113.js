const assert=require('node:assert/strict'),fs=require('node:fs'),vm=require('node:vm');
const h=fs.readFileSync('app/src/main/assets/index.html','utf8');
const sport=h.split('/* BEGIN SPORT_RULES_107 */')[1].split('/* END SPORT_RULES_107 */')[0];
const recover=h.match(/function recovery84\(p,mins\)\{[^\n]+\}/)[0];
const c=vm.createContext({});vm.runInContext(sport+'\nfunction physical84(p){return sportPhysical107(p)}\n'+recover,c);
for(const [age,loss,starter,bench] of [[23,16,12,25],[29,18,12,23],[33,22,13,21],[36,27,15,19],[40,32,17,17]]){
 const p={age,pos:'DEF'};assert.equal(c.recovery84(p,0),bench);assert.equal(c.recovery84(p,90),starter);assert.equal(c.recovery84(p,45),Math.round((starter+bench)/2));assert.equal(c.sportPhysical107(p).loss,loss);
 assert.equal(c.recovery84(p,-10),bench);assert.equal(c.recovery84(p,100),starter);assert.equal(c.sportPhysical107({...p,pos:'GOL'}).loss,Math.round(loss*.75));
}
assert(h.includes('recovery84(p,m._minutes85?.[i]??0)'));assert(h.includes('recovery84(p,mins)'));
console.log('PASS: recovery interpolated by minutes, ages, goalkeeper and bounds');