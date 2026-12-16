import importlib.util,hashlib,base64,tempfile,json
from pathlib import Path
p=Path(__file__).with_name('prepare_crests73.py');s=importlib.util.spec_from_file_location('crests',p);m=importlib.util.module_from_spec(s);s.loader.exec_module(m)
svg=b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><circle cx="32" cy="32" r="30"/></svg>'
assert m.validate_svg(svg)==svg
large=svg.replace(b'</svg>',b'<!--'+b'a'*1347524+b'--> </svg>')
assert len(large)>1024*1024 and m.validate_svg(large)==large
for bad in [b'<html/>',b'<svg xmlns="http://www.w3.org/2000/svg"><script/></svg>',b'<svg xmlns="http://www.w3.org/2000/svg" onload="x"/>']:
    try:m.validate_svg(bad)
    except ValueError:pass
    else:raise AssertionError('Unsafe SVG accepted')
assert len(m.CONFIG['clubs'])==138 and len(m.CONFIG['fallback'])==5
assert 'Vasco' in m.CONFIG['clubs'] and 'Cruzeiro' in m.CONFIG['clubs']
sha=hashlib.sha1(f'blob {len(svg)}\0'.encode()+svg).hexdigest();uri='data:image/svg+xml;base64,'+base64.b64encode(svg).decode()
with tempfile.TemporaryDirectory() as d:
    m.HTML=Path(d)/'index.html';m.HTML.write_text('const REAL_CRESTS73='+m.MARK+';')
    pack={'revision':m.CONFIG['revision'],'items':{name:{'source_sha':sha,'data':uri} for name in m.CONFIG['clubs']}}
    m.apply_pack(pack);assert m.MARK not in m.HTML.read_text() and 'Cruzeiro' in m.HTML.read_text()
print('PASS: catalogo, SVG seguro, integridade e incorporacao local simulada')
