#!/usr/bin/env python3
"""Chromium fixture parity, with identical data and edit/locked conditions; no network or server calls."""
import re, json, os, sys
from pathlib import Path
from playwright.sync_api import sync_playwright
ROOT=Path(__file__).resolve().parents[1]
html=(ROOT/'app/src/main/assets/index.html').read_text()
css='\n'.join(re.findall(r'<style(?:\s[^>]*)?>.*?</style>',html,re.S))
shared=(ROOT/'game-src/parts/00-shared-ui.js.part').read_text()
# Shared UI functions and real mode host classes. Equal fixture data; no business controller is simulated.
setup='''const esc=x=>String(x).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;');const clubs=['Canarinho'];const badgeHTML=()=>'<span>⚽</span>';'''+ '\n'.join(line for line in (ROOT/'game-src/parts/03-competicoes-navegacao.js.part').read_text().splitlines() if line.startswith(('const icons21=','function icon21('))) + '\n'+shared+'''
function mountFixture(mode,editing){const dlg=document.querySelector('#mp60'),root=document.querySelector('#mp-body60'),app=document.querySelector('#app');if(dlg.open)dlg.close();dlg.classList.remove('online72');uiGameHost111(dlg,root,false);const online=mode==='online';let entries=[];for(const [pos,n] of [['ATA',3],['MEI',3],['DEF',4],['GOL',1]])for(let j=0;j<n;j++)entries.push({pos,player:{name:['Bebeto','Ferreira','Vitor Ramos','Oscar','Kaká','Felipe Silva','Alan Franco','Arboleda','Enzo Díaz','Igor Teixeira','Rogério Ceni'][entries.length],skill:80,fit:90},...(editing?{slot:entries.length,slotMode:online?'online':'career'}:{})});
const model={mode,editing,ready:11,benchEnabled:true,benchCount:12,status:editing?'EDITANDO':'CONFIRMADA',context:'BRASILEIRÃO · RODADA 18',message:'Condição de referência igual para os dois modos.',forms:[['4-3-3','4-3-3'],['4-4-2','4-4-2']],styles:[['balanced','Equilibrado']],formation:'4-3-3',style:'balanced',formationAction:'',styleAction:'',pitch:uiPitch102({formation:'4-3-3',entries}),actions:'<button class="lab-light61">Restaurar sugestão automática</button><button class="lab-light61">Melhor equipe disponível</button>',listHint:'Lista de referência',list:'<article class="lab-player61"><strong>Atleta</strong></article>',footer:'Fim da lista'};
const dock=uiDock102({mode,active:'Táticas',primary:'<button class="thumb-main"><span class="next-action85-title">AÇÃO PRINCIPAL ▶</span><span class="next-action85-context">Brasileirão · Rodada 18</span></button>',account:'<button>Configurações</button>'});const content='<div class="club-head">'+uiHeader102({club:0,subtitle:'Técnico',season:1,round:18,mode:'Jogo'})+'</div><section class="game-sector111">'+uiTactics104(model)+'</section>'+dock;
app.innerHTML=online?'':content;if(online){dlg.classList.add('online72');uiGameHost111(dlg,root,true);root.innerHTML=content;dlg.showModal();uiMeasureDock111(dlg,root)}else{root.innerHTML='';uiMeasureDock111(document.documentElement,app)}return true;}
'''
base='<!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">'+css+'</head><body><header><h1>Canarinho Foot</h1></header><main id="app" class="game-shell111"></main><dialog id="mp60"><div class="mp-head60"><div><small>CANARINHO</small><h2>Canarinho Foot</h2></div><button>×</button></div><p id="mp-status60"></p><div id="mp-body60"></div></dialog></body></html>'
selectors=['.shared-tactics104','.lab-section61 h3','.lab-section61 small','.lineup-status23 b','.tactics-controls104 select','.pitch21','.pitch-player','.pitch-player span','.pitch-player small','.thumb-dock','.thumb-shortcuts button.active','.thumb-main','.tactics-actions104 button','.club-head']
properties=['backgroundColor','backgroundImage','color','fontFamily','fontSize','fontWeight','lineHeight','borderColor','borderRadius','borderWidth','padding','margin','boxShadow','opacity','minHeight']
output=Path(sys.argv[1]) if len(sys.argv)>1 else ROOT/'visual-v111';output.mkdir(parents=True,exist_ok=True)
results=[]
with sync_playwright() as p:
 browser=p.chromium.launch(executable_path=os.getenv('CHROMIUM','/usr/bin/chromium'),headless=True,args=['--no-sandbox'])
 for width,height in [(375,834),(834,375),(1024,768)]:
  page=browser.new_page(viewport={'width':width,'height':height},device_scale_factor=1)
  page.set_content(base);page.evaluate(setup)
  for editing in [True,False]:
   both={}
   for mode in ['career','online']:
    page.evaluate('([mode,editing])=>mountFixture(mode,editing)',[mode,editing]);page.wait_for_timeout(100)
    metrics=page.evaluate('''([selectors,props,mode])=>{const root=document.querySelector(mode==='online'?'#mp-body60':'#app');const values={};for(const sel of selectors){const e=root.querySelector(sel);const c=getComputedStyle(e),r=e.getBoundingClientRect();values[sel]={...Object.fromEntries(props.map(k=>[k,c[k]])),width:r.width,height:r.height}}const host=mode==='online'?document.querySelector('#mp60'):document.documentElement;const dock=root.querySelector('.thumb-dock');const scroll=mode==='online'?host:document.scrollingElement;scroll.scrollTop=scroll.scrollHeight;const last=root.querySelector('.shared-tactics104');return {values,overflow:host.scrollWidth>innerWidth+1,contentClear:last.getBoundingClientRect().bottom<=dock.getBoundingClientRect().top+2,active:dock.querySelector('.active')?.textContent.trim(),dockBottom:dock.getBoundingClientRect().bottom,locked:root.querySelector('select').disabled};}''',[selectors,properties,mode]);both[mode]=metrics
    page.evaluate("mode=>{(mode==='online'?document.querySelector('#mp60'):document.scrollingElement).scrollTop=0}",mode)
    if width==375:page.wait_for_timeout(100);page.screenshot(path=str(output/f'{mode}_{"edit" if editing else "locked"}.png'))
   differences=[]
   for sel in selectors:
    a,b=both['career']['values'][sel],both['online']['values'][sel]
    for k in properties+['width','height']:
     if k in ['width','height']:
      if abs(a[k]-b[k])>1:differences.append([sel,k,a[k],b[k]])
     elif a[k]!=b[k]:differences.append([sel,k,a[k],b[k]])
   results.append({'viewport':[width,height],'editing':editing,'differences':differences,'checks':{k:{x:v for x,v in d.items() if x!='values'} for k,d in both.items()}})
  page.close()
 browser.close()
(output/'paridade.json').write_text(json.dumps(results,ensure_ascii=False,indent=2))
for r in results:print(r)
assert all(not r['differences'] for r in results), 'Computed style differences'
assert all(not d['overflow'] and d['contentClear'] and d['active']=='Táticas' and abs(d['dockBottom']-r['viewport'][1])<=1 and d['locked']!=r['editing'] for r in results for d in r['checks'].values()), 'Viewport/scroll/state failure'
print('PASS V111: 14 shared components, 3 viewports, 2 equivalent states, styles and geometry within 1 CSS pixel')
