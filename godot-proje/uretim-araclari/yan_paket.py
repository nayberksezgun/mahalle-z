#!/usr/bin/env python3
"""Yan bölge paketleri: haritada geçen modelleri (ve parlayan ikizlerini) kaynak glb'lerden toplar -> varliklar/<bölge>_yan.glb. Kullanım: python3 yan_paket.py <yan.glb> <bölge>..."""
import json, struct, sys, os
V = os.path.dirname(os.path.abspath(__file__)) + '/../varliklar/'
def oku(f): b = open(f, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; return json.loads(b[20:20 + n]), b[28 + n:]
KAY = [oku(sys.argv[1])] + [oku(V + g + '.glb') for g in ('vadi', 'kasaba', 'sanat', 'ada', 'celik', 'hapis')]
HAZ = {q['name'] for g in ('objeler', 'yeni_objeler', 'ek_objeler', 'sehir', 'cali', 'ot') for q in oku(V + g + '.glb')[0]['nodes'] if 'name' in q}
for B in sys.argv[2:]:
    ad = [a for a in json.load(open('/tmp/yan_%s.json' % B)) + ['adLamba'] if a not in HAZ and not a.startswith(('tree_', 'sh_'))]; ob = bytearray(); acs, bv, ms, nd, mat = [], [], [], [], None
    for a in ad:
        bul = 0
        for j, bn in KAY:
            for q in j['nodes']:
                if q.get('name') in (a, a + 'L') and 'mesh' in q:
                    m = json.loads(json.dumps(j['meshes'][q['mesh']]))
                    def al(i):
                        c = dict(j['accessors'][i]); v = dict(j['bufferViews'][c['bufferView']]); o = v.get('byteOffset', 0)
                        while len(ob) % 4: ob.append(0)
                        v['byteOffset'] = len(ob); ob.extend(bn[o:o + v['byteLength']]); bv.append(v); c['bufferView'] = len(bv) - 1; acs.append(c); return len(acs) - 1
                    for p in m['primitives']:
                        p['attributes'] = {k: al(i) for k, i in p['attributes'].items()}
                        if 'indices' in p: p['indices'] = al(p['indices'])
                        p.pop('material', None)
                    ms.append(m); nd.append({'name': q['name'], 'mesh': len(ms) - 1}); bul = 1
            if bul: break
        if not bul: print('MODEL YOK', B, a)
    j = dict(asset={'version': '2.0'}, nodes=nd, meshes=ms, accessors=acs, bufferViews=bv, scenes=[{'nodes': list(range(len(nd)))}], scene=0, buffers=[{'byteLength': len(ob)}]); s = json.dumps(j, separators=(',', ':')).encode(); s += b' ' * (-len(s) % 4); ob += b'\0' * (-len(ob) % 4); y = V + B + '_yan.glb'
    open(y, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(s) + len(ob)) + struct.pack('<I4s', len(s), b'JSON') + s + struct.pack('<I4s', len(ob), b'BIN\0') + bytes(ob)); print(B, len(ad), 'model', len(ob) // 1024, 'KB', ad[0])
    for k, ornek in ((B + '_yan.glb', 'hapis.glb'), (B + '_zemin.png', 'hapis_zemin.png')):
        if not os.path.exists(V + k + '.import'): open(V + k + '.import', 'w').write(''.join(l for l in open(V + ornek + '.import').read().replace(ornek, k).splitlines(1) if not l.startswith('uid=')))
