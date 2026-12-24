#!/usr/bin/env python3
"""GLB'den kullanılmayan modelleri atar. Kullanım: glb_ayikla.py <dosya.glb> ad,ad,..."""
import json, struct, sys
f, at = sys.argv[1], set(sys.argv[2].split(',')); b = open(f, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); bn = b[28 + n:]
kal = [q for q in j['nodes'] if q.get('name') not in at and 'children' not in q]; ms = sorted({q['mesh'] for q in kal if 'mesh' in q}); M = [j['meshes'][m] for m in ms]; acs = []; bv = []; ob = bytearray(); mp = {}
def al(i):
    if i in mp: return mp[i]
    a = dict(j['accessors'][i]); v = dict(j['bufferViews'][a['bufferView']]); o = v.get('byteOffset', 0)
    while len(ob) % 4: ob.append(0)
    yo = len(ob); ob.extend(bn[o:o + v['byteLength']]); v['byteOffset'] = yo; bv.append(v); a['bufferView'] = len(bv) - 1; acs.append(a); mp[i] = len(acs) - 1; return mp[i]
for m in M:
    for p in m['primitives']:
        p['attributes'] = {k: al(i) for k, i in p['attributes'].items()}
        if 'indices' in p: p['indices'] = al(p['indices'])
for q in kal:
    if 'mesh' in q: q['mesh'] = ms.index(q['mesh'])
j.update(nodes=kal, meshes=M, accessors=acs, bufferViews=bv, scenes=[{'nodes': list(range(len(kal)))}], scene=0); j['buffers'] = [{'byteLength': len(ob)}]
s = json.dumps(j, separators=(',', ':')).encode(); s += b' ' * (-len(s) % 4); ob += b'\0' * (-len(ob) % 4)
open(f, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(s) + len(ob)) + struct.pack('<I4s', len(s), b'JSON') + s + struct.pack('<I4s', len(ob), b'BIN\0') + bytes(ob)); print(len(b), '->', 28 + len(s) + len(ob))
