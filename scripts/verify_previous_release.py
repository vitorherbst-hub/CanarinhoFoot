#!/usr/bin/env python3
"""Bloqueia regressão de versão e troca acidental dos certificados."""
import base64
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

dist, pub, code, new_apk = sys.argv[1:]
dist = Path(dist)
code = int(code)
e = json.loads((dist / "updates.json").read_text(encoding="utf-8"))
payload = base64.b64decode(e["payload"], validate=True)
signature = base64.b64decode(e["signature"], validate=True)
with tempfile.TemporaryDirectory() as tmp:
    sig = Path(tmp) / "signature"
    sig.write_bytes(signature)
    subprocess.run(["openssl", "dgst", "-sha256", "-verify", pub, "-signature", str(sig)], input=payload, check=True)
m = json.loads(payload)
if m["app_id"] != "br.com.canarinho.footmanager" or m["schema"] != 1:
    raise SystemExit("Manifesto anterior incorreto")
previous = int(m["latest_apk"])
if code <= previous:
    raise SystemExit("Aumente versionCode: a versão anterior já foi publicada")
apksigner = str(Path(os.environ["ANDROID_HOME"]) / "build-tools/35.0.0/apksigner")
def certificate(path):
    out = subprocess.check_output([apksigner, "verify", "--print-certs", str(path)], text=True)
    certs = re.findall(r"Signer #\d+ certificate SHA-256 digest: ([a-fA-F0-9]+)", out)
    if not certs:
        raise SystemExit("Certificado APK não identificado")
    return sorted(c.lower() for c in certs)
previous_apk = dist / f"Canarinho-{previous}.apk"
expected = m.get("apk_sha256", "")
if not re.fullmatch(r"[a-fA-F0-9]{64}", expected):
    raise SystemExit("Manifesto anterior sem SHA-256 valido")
with previous_apk.open("rb") as f:
    actual = hashlib.file_digest(f, "sha256").hexdigest()
if actual != expected.lower():
    raise SystemExit("APK anterior diverge do manifesto assinado")
if certificate(previous_apk) != certificate(new_apk):
    raise SystemExit("Certificado diferente da versão publicada: atualização Android bloqueada")
print("Continuidade de versão e assinaturas OK")
