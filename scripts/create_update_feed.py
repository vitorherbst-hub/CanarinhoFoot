#!/usr/bin/env python3
"""Gera um manifesto assinado para hospedagem HTTPS estática."""
import argparse
import base64
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
from urllib.parse import urlparse

def https(url):
    p = urlparse(url)
    if p.scheme != "https" or not p.hostname or p.username or p.password:
        raise ValueError("Use URL HTTPS direta, sem credenciais")
    return url

def make(args):
    if args.min_apk < 1 or args.latest_apk < args.min_apk:
        raise ValueError("Versões de APK inválidas")
    m = dict(schema=1, app_id="br.com.canarinho.footmanager",
             latest_apk=args.latest_apk, min_apk=args.min_apk,
             apk_url=https(args.apk_url), notes=args.notes, content_revision=0)
    if getattr(args, 'apk_file', None):
        raw_apk = Path(args.apk_file).read_bytes()
        if not 0 < len(raw_apk) <= 32 * 1024 * 1024:
            raise ValueError('APK fora do limite')
        m['apk_sha256'] = hashlib.sha256(raw_apk).hexdigest()
    if args.html:
        if not args.revision or not args.content_url or not args.content_min_apk:
            raise ValueError("HTML exige revisão, URL e APK mínimo")
        raw = Path(args.html).read_bytes()
        if not 0 < len(raw) <= 8 * 1024 * 1024:
            raise ValueError("HTML fora do limite")
        m.update(content_revision=args.revision, content_min_apk=args.content_min_apk,
                 content_url=https(args.content_url), content_sha256=hashlib.sha256(raw).hexdigest())
    payload = json.dumps(m, ensure_ascii=False, separators=(",", ":")).encode()
    sig = subprocess.run(["openssl", "dgst", "-sha256", "-sign", args.key],
                         input=payload, stdout=subprocess.PIPE, check=True).stdout
    envelope = json.dumps(dict(payload=base64.b64encode(payload).decode(),
                               signature=base64.b64encode(sig).decode()))
    if len(envelope.encode()) > 64 * 1024:
        raise ValueError("Manifesto excede limite")
    Path(args.out).write_text(envelope, encoding="utf-8")

def self_test():
    with tempfile.TemporaryDirectory() as d:
        p = Path(d)
        key, pub, html, out = [p / n for n in ("private.pem","public.pem","index.html","feed.json")]
        subprocess.run(["openssl","genpkey","-algorithm","RSA","-pkeyopt","rsa_keygen_bits:2048","-out",str(key)],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        subprocess.run(["openssl","pkey","-in",str(key),"-pubout","-out",str(pub)],check=True)
        html.write_text("<html>Teste</html>")
        make(argparse.Namespace(min_apk=35,latest_apk=35,apk_url="https://example.com/app.apk",notes="Teste",html=str(html),revision=36,content_url="https://example.com/index.html",content_min_apk=35,apk_file=str(html),key=str(key),out=str(out)))
        e=json.loads(out.read_text()); body=base64.b64decode(e["payload"]); sig=p/"signature"; sig.write_bytes(base64.b64decode(e["signature"]))
        def verify(data):
            return subprocess.run(["openssl","dgst","-sha256","-verify",str(pub),"-signature",str(sig)],input=data,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL).returncode
        assert verify(body)==0 and verify(body+b" ")!=0
        assert json.loads(body)["content_sha256"]==hashlib.sha256(html.read_bytes()).hexdigest()
        assert json.loads(body)["content_revision"]==36
        assert json.loads(body)["apk_sha256"]==hashlib.sha256(html.read_bytes()).hexdigest()
        try: https("http://example.com")
        except ValueError: pass
        else: raise AssertionError("HTTP aceito")
        print("Manifesto: assinatura, adulteração, hash, revisão e HTTPS OK")

if __name__ == "__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--self-test",action="store_true")
    p.add_argument("--apk-file"); p.add_argument("--key"); p.add_argument("--out"); p.add_argument("--apk-url")
    p.add_argument("--latest-apk",type=int); p.add_argument("--min-apk",type=int)
    p.add_argument("--notes",default=""); p.add_argument("--html"); p.add_argument("--revision",type=int)
    p.add_argument("--content-url"); p.add_argument("--content-min-apk",type=int)
    args=p.parse_args()
    if args.self_test: self_test()
    else: make(args)
