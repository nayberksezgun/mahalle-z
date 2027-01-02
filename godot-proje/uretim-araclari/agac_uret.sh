#!/bin/bash
# agac_model.py -> hafiflet -> varliklar/agac.glb   (kök: godot-proje)
set -e; cd "$(dirname "$0")/.."; python3 uretim-araclari/agac_model.py /tmp/gor/ham.glb
python3 - ${1:-24} <<'P'
import sys,subprocess,os; sys.path.insert(0,'uretim-araclari'); import agac_hafiflet as H
j,a=H.oku('/tmp/gor/ham.glb'); ad=[n['name'] for n in j['nodes']]; top={k:sum(len(I) for _,I in H.al(j,a,k)) for k in ad}
H.yaz(j,a,'/tmp/gor/_a.glb',{k:H.kirp(H.al(j,a,k)) for k in ad}); subprocess.run([sys.executable,'uretim-araclari/nesne_hafiflet.py',sys.argv[1],'/tmp/gor/_a.glb','/tmp/gor/_b.glb'],check=True,capture_output=True)
j2,a2=H.oku('/tmp/gor/_b.glb'); Y={k:H.tasir(H.kirp(H.al(j2,a2,k))) for k in ad}; H.yaz(j2,a2,'varliklar/agac.glb',Y)
print({k:(top[k],sum(len(I) for _,I in Y[k])) for k in ad}, os.path.getsize('varliklar/agac.glb')//1024,'KB')
P
