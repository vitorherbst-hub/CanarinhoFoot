const assert=require('node:assert/strict'),fs=require('node:fs');
const html=fs.readFileSync('app/src/main/assets/index.html','utf8');
function extract(name){const begin=html.indexOf('function '+name+'(');assert(begin>=0,name);const p=html.indexOf('{',begin);let depth=1,i=p+1;while(depth&&i<html.length){if(html[i]==='{')depth++;if(html[i]==='}')depth--;i++}return html.slice(begin,i)}
const clamp=(n,a,b)=>Math.max(a,Math.min(b,n));
const skills=[92,99,94,99,95,93,94,88,99,89,90,88,94,94,99,99,92,87,97,99,99,93,90,94,99,90,99,99,90,95,89,98,99,92,91];
const legends=[12,21,23,29,31,32,34];
let s={club:3,players:skills.map((skill,i)=>({skill,legend:legends.includes(i)}))};let div='A',base=65000;
const division=()=>div,stadiumData31=()=>({base});
const logic=new Function('s','clamp','division','stadiumData31',['salary64','payroll64','media64','wageRound64','visitor81','matchFinance81'].map(extract).join('\n')+'\nreturn {salary64,payroll64,media64,wageRound64,visitor81,matchFinance81}')(s,clamp,division,stadiumData31);
const {salary64,wageRound64,media64,visitor81,matchFinance81}=logic;
const wage=wageRound64();assert(wage>=1200&&wage<=1350,wage);assert.equal(media64(),850);assert.equal(visitor81({id:'liga'}),350);assert.equal(visitor81({id:'cdb'}),200);assert(salary64({skill:99})>salary64({skill:85}));assert(salary64({skill:99})<140);
const home=1920+45+148+media64()-762-wage-75,away=visitor81({id:'liga'})+45+148+media64()-85-wage-75;
assert(home>0);assert((home+away)*19>0);assert((home+away)*19<30000);
const prior=s.players;s.players=Array.from({length:22},()=>({skill:75}));base=18000;assert(wageRound64()<600);assert(media64()>=700);div='B';assert(media64()>=330&&media64()<=450);assert.equal(visitor81({id:'liga'}),180);s.players=prior;div='A';base=65000;
const a=matchFinance81({TV:100},{TV:950,Salarios:-wage},10000,10850-wage,2032,3,37,'Liga','5 × 2');assert.equal(a.net,850-wage);assert.equal(a.income,850);assert.equal(a.expense,wage);assert.equal(a.rows.length,2);
assert(html.includes('revenue:g.a===s.club?gross:visitor81(e)'));assert(html.includes('p.lastRound===s.round'));assert(html.includes('s._lastFinance81=matchFinance81'));
console.log({wage,home,away,projected:(home+away)*19});
