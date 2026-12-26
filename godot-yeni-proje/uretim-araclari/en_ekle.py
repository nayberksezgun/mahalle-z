#!/usr/bin/env python3
"""İngilizceye tek tek çeviri ekler/düzeltir: python en_ekle.py "Türkçe" "English" ["Türkçe2" "English2" ...]"""
import sys, json, gzip, os
KOK = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
D = json.load(open(KOK + '/uretim-araclari/en.json'))
a = sys.argv[1:]
for t, e in zip(a[::2], a[1::2]): D[t] = e
with gzip.GzipFile(KOK + '/veri/en.gz', 'wb', 9, mtime=0) as g: g.write(json.dumps(D, ensure_ascii=False, separators=(',', ':'), sort_keys=True).encode())
json.dump(D, open(KOK + '/uretim-araclari/en.json', 'w'), ensure_ascii=False, indent=0, sort_keys=True)
print(len(D))
