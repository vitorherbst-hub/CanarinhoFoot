#!/usr/bin/env python3
"""Prepare embedded club crests from a pinned source, never at runtime."""
import argparse,os,base64,concurrent.futures,hashlib,json,re,time,urllib.parse,urllib.request,xml.etree.ElementTree as ET
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
CONFIG=json.loads((ROOT/'game-src/crests73.json').read_text())
HTML=ROOT/'app/src/main/assets/index.html'
MARK='/* CREST_PACK_73 */{}'
MAX=8*1024*1024
MAX_SVG=2*1024*1024  # Sevilla has a verified 1,347,524-byte source SVG.

def fetch(url,limit):
    for n in range(3):
        try:
            headers={'User-Agent':'Canarinho-Crest-Build/73','Accept':'*/*'}
            if urllib.parse.urlsplit(url).netloc=='api.github.com' and os.environ.get('GH_TOKEN'):
                headers['Authorization']='Bearer '+os.environ['GH_TOKEN']
            req=urllib.request.Request(url,headers=headers)
            with urllib.request.urlopen(req,timeout=25) as r:
                b=r.read(limit+1)
            if len(b)>limit: raise ValueError('Asset exceeds limit')
            return b
        except Exception:
            if n==2: raise
            time.sleep(2**n)

def validate_svg(data):
    if b'<!ENTITY' in data.upper() or len(data)>MAX_SVG: raise ValueError('Unsafe SVG')
    tree=ET.fromstring(data)
    if tree.tag!='{http://www.w3.org/2000/svg}svg' and tree.tag!='svg':raise ValueError('Not SVG')
    for el in tree.iter():
        tag=el.tag.rsplit('}',1)[-1].lower() if isinstance(el.tag,str) else ''
        if tag in ('script','foreignobject','iframe','object','embed'):raise ValueError('Active SVG element')
        for key,value in el.attrib.items():
            name=key.rsplit('}',1)[-1].lower();v=value.strip().lower()
            if name.startswith('on'):raise ValueError('Active SVG attribute')
            if name=='href' and not(v.startswith('#') or v.startswith('data:image/png;base64,') or v.startswith('data:image/jpeg;base64,')):raise ValueError('External SVG reference')
    return data

def get_pack():
    repo,rev=CONFIG['repository'],CONFIG['revision']
    commit=json.loads(fetch(f'https://api.github.com/repos/{repo}/commits/{rev}',2*1024*1024))
    if commit.get('sha')!=rev:raise ValueError('Source revision not verified')
    tree_sha=commit['commit']['tree']['sha']
    tree=json.loads(fetch(f'https://api.github.com/repos/{repo}/git/trees/{tree_sha}?recursive=1',32*1024*1024))
    if tree.get('truncated') or tree.get('sha')!=tree_sha:raise ValueError('Source tree not verified')
    blobs={x['path']:x for x in tree['tree'] if x['type']=='blob'}
    def load(item):
        name,path=item
        if path not in blobs:raise ValueError('Missing source path '+path)
        entry=blobs[path]
        if not 0<entry['size']<=MAX_SVG:raise ValueError('Asset exceeds limit: '+path)
        data=fetch(f'https://raw.githubusercontent.com/{repo}/{rev}/'+urllib.parse.quote(path),entry['size'])
        sha=hashlib.sha1(f'blob {len(data)}\0'.encode()+data).hexdigest()
        if len(data)!=entry['size'] or sha!=entry['sha']:raise ValueError('Hash mismatch '+path)
        try:validate_svg(data)
        except (ValueError,ET.ParseError) as e:raise ValueError(f'{path}: {e}') from e
        return name,{'source_sha':sha,'data':'data:image/svg+xml;base64,'+base64.b64encode(data).decode()}
    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
        items=dict(pool.map(load,CONFIG['clubs'].items()))
    return {'revision':rev,'items':items}

def apply_pack(pack):
    if pack['revision']!=CONFIG['revision'] or set(pack['items'])!=set(CONFIG['clubs']):raise ValueError('Wrong crest pack')
    images={}
    for name,item in pack['items'].items():
        uri=item['data'];prefix='data:image/svg+xml;base64,'
        if not uri.startswith(prefix):raise ValueError('Wrong image type')
        data=base64.b64decode(uri[len(prefix):],validate=True);validate_svg(data)
        if hashlib.sha1(f'blob {len(data)}\0'.encode()+data).hexdigest()!=item['source_sha']:raise ValueError('Corrupt crest '+name)
        images[name]=uri
    s=HTML.read_text(encoding='utf-8')
    if s.count(MARK)!=1:raise ValueError('Expected unmodified source bundle')
    result=s.replace(MARK,json.dumps(images,ensure_ascii=False,separators=(',',':')))
    encoded=result.encode('utf-8')
    if len(encoded)>MAX:raise ValueError('HTML exceeds Android limit')
    HTML.write_bytes(encoded)
    print(f'{len(images)} embedded crests; {len(encoded)} bytes; SHA256 {hashlib.sha256(encoded).hexdigest()}')

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--pack',type=Path);p.add_argument('--out',type=Path,default=ROOT/'.generated/crests73.json');a=p.parse_args()
    pack=json.loads(a.pack.read_text()) if a.pack else get_pack()
    apply_pack(pack)
    if not a.pack:
        a.out.parent.mkdir(parents=True,exist_ok=True);a.out.write_text(json.dumps(pack,ensure_ascii=False,separators=(',',':')),encoding='utf-8')
