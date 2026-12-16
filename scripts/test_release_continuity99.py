"""Synthetic signed feed + fake apksigner output; not a real APK or production key."""
import base64, hashlib, json, os, pathlib, subprocess, tempfile, sys
script=pathlib.Path(__file__).with_name('verify_previous_release.py').resolve()
with tempfile.TemporaryDirectory() as td:
    t=pathlib.Path(td); priv=t/'key.pem'; pub=t/'pub.pem'; dist=t/'dist'; dist.mkdir()
    subprocess.run(['openssl','genpkey','-algorithm','RSA','-pkeyopt','rsa_keygen_bits:2048','-out',str(priv)],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    subprocess.run(['openssl','pkey','-in',str(priv),'-pubout','-out',str(pub)],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    old=dist/'Canarinho-85.apk';old.write_bytes(b'synthetic-old');new=t/'new.apk';new.write_bytes(b'synthetic-new')
    sdk=t/'sdk';signer=sdk/'build-tools/35.0.0/apksigner';signer.parent.mkdir(parents=True)
    signer.write_text('#!/bin/sh\ncase "$*" in *new.apk*) echo "Signer #1 certificate SHA-256 digest: ${NEW_CERT:-aabb}";; *) echo "Signer #1 certificate SHA-256 digest: aabb";; esac\n');signer.chmod(0o700)
    env=dict(os.environ,ANDROID_HOME=str(sdk));env.pop('NEW_CERT',None)
    def feed(hashvalue):
        p=json.dumps(dict(schema=1,app_id='br.com.canarinho.footmanager',latest_apk=85,apk_sha256=hashvalue)).encode()
        s=subprocess.check_output(['openssl','dgst','-sha256','-sign',str(priv)],input=p)
        (dist/'updates.json').write_text(json.dumps(dict(payload=base64.b64encode(p).decode(),signature=base64.b64encode(s).decode())))
    def check(code=99,cert=None):
        e=dict(env)
        if cert:e['NEW_CERT']=cert
        return subprocess.run([sys.executable,str(script),str(dist),str(pub),str(code),str(new)],env=e,capture_output=True,text=True)
    feed(hashlib.sha256(old.read_bytes()).hexdigest()); assert check().returncode==0
    assert check(85).returncode!=0;assert check(cert='ccdd').returncode!=0
    old.write_bytes(b'changed');assert 'diverge' in check().stderr
    feed('');assert 'SHA-256 valido' in check().stderr
    feed(hashlib.sha256(old.read_bytes()).hexdigest());f=dist/'updates.json';m=json.loads(f.read_text());m['signature']=base64.b64encode(b'bad').decode();f.write_text(json.dumps(m));assert check().returncode!=0
print('PASS: continuity synthetic feed signature, prior APK hash, version and certificate mismatch')
