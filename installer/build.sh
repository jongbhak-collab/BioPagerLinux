#!/bin/sh
# Builds dist/BioPagerLinux-Setup.sh and dist/BioPagerLinux.plasmoid
set -eu
cd "$(dirname "$0")/.."
python3 - <<'PY'
import base64, gzip, hashlib, io, json, os, tarfile, textwrap, zipfile
version = json.load(open("package/metadata.json"))["KPlugin"]["Version"]
files = sorted(os.path.join(d, f) for d, _, fs in os.walk("package") for f in fs)
os.makedirs("dist", exist_ok=True)

raw = io.BytesIO()
with tarfile.open(fileobj=raw, mode="w") as tar:
    for path, name in [(f, f) for f in files] + [("assets/BioPagerLinux-icon.svg", "icon.svg")]:
        data = open(path, "rb").read()
        info = tarfile.TarInfo(name); info.size = len(data); info.mode = 0o644
        tar.addfile(info, io.BytesIO(data))
payload = "\n".join(textwrap.wrap(base64.b64encode(gzip.compress(raw.getvalue(), mtime=0)).decode(), 76))
script = open("installer/setup.sh.in").read().replace("@VERSION@", version).replace("@PAYLOAD@", payload)
open("dist/BioPagerLinux-Setup.sh", "w").write(script)
os.chmod("dist/BioPagerLinux-Setup.sh", 0o755)

with zipfile.ZipFile("dist/BioPagerLinux.plasmoid", "w", zipfile.ZIP_DEFLATED) as z:
    for f in files:
        z.writestr(zipfile.ZipInfo(os.path.relpath(f, "package")), open(f, "rb").read())

names = ["BioPagerLinux-Setup.sh", "BioPagerLinux.plasmoid"]
with open("dist/SHA256SUMS.txt", "w") as out:
    for n in names:
        out.write(hashlib.sha256(open("dist/" + n, "rb").read()).hexdigest() + "  " + n + "\n")
PY
ls -l dist
