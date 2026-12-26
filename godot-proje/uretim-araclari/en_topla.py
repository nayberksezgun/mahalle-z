#!/usr/bin/env python3
"""İngilizce sözlük: /tmp/en/*.txt ("sıra|çeviri") + /tmp/cl.json -> veri/en.gz {türkçe: ingilizce}. Biçim işaretleri (%d, %s) tutmayanı yazar."""
import json,re,glob
L=json.load(open('/tmp/cl.json')); D={}; kotu=[]
def bic(t): return [x for x in re.findall(r'%(?:%|\.?\d*[dsf])',t)]
for f in sorted(glob.glob('/tmp/en/*.txt')):
    for ln in open(f):
        i,_,e=ln.rstrip('\n').partition('|')
        if not e: continue
        t=L[int(i)]
        a,b=[x for x in bic(t) if x!='%%'],[x for x in bic(e) if x!='%%']
        if '%%' in e and not a: e=e.replace('%%','%')
        if a!=b: kotu.append((i,t,e))
        for x,y in (('\\n','\n'),('\\"','"')): t=t.replace(x,y); e=e.replace(x,y)
        if t!=e: D[t]=e
D.update({'Eczane':'Pharmacy','Hastane':'Hospital','Karakol':'Police Station','Okul':'School','Otogar':'Bus Station','Eski Belediye':'Old Town Hall','Market':'Market','Atlas’la':'with Atlas','Dil':'Language','%d %s':'%d %s'}); D.pop('%d %s'); D.update({'ADI': 'NAME', 'AL': 'TAKE', 'ARA': 'SEARCH', 'ARTISI': 'UPSIDE', 'ATIF': 'CREDIT', 'Al': 'Take', 'At': 'Drop', 'BAK': 'LOOK', 'BANT': 'TAPE', 'BESLE': 'FEED', 'BOSTAN': 'GARDEN', 'BUHAR': 'STEAM', 'Bende.': 'I have it.', 'Bitti.': "It's over.", 'Burada.': 'Here.', 'CAN': 'HEALTH', 'CESET': 'CORPSE', 'DEFTER': 'NOTEBOOK', 'DEVAM': 'CONTINUE', 'DOKTOR': 'DOCTOR', 'DOLANDI': 'TANGLED', 'DOLDUR': 'FILL', 'DONUYOR': 'FREEZING', 'DOSYALAR': 'FILES', 'DURUM': 'STATUS', 'Dayan.': 'Hold on.', 'Derede.': 'In the creek.', 'Dibinde.': 'At the bottom.', 'Ev': 'House', 'HAL': 'HALL', 'HATIRA': 'MEMORY', 'HAYDUT': 'BANDIT', 'Hay...': 'Oh…', 'ISLAK': 'WET', 'IZGARA': 'GRATE', 'KALKAN': 'BLOCKED', 'KAMYONET': 'TRUCK', 'KANIYOR': 'BLEEDING', 'KAPAT': 'CLOSE', 'KARANLIKTASIN': 'IN THE DARK', 'KAYITLAR': 'RECORDS', 'KAYNAT': 'BOIL', 'KAZ': 'DIG', 'KAZAN': 'BOILER', 'KOKU': 'SCENT', 'KULLAN': 'USE', 'KUR': 'PLACE', 'Kupkuru.': 'Bone dry.', 'Malz.': 'Mats', 'MEKTUP': 'LETTER', 'MEMUR': 'CLERK', 'NOT': 'NOTE', 'OCAK': 'FURNACE', 'OKU': 'READ', 'ONAR': 'REPAIR', 'ONAYLANDI': 'APPROVED', 'OTOGAR': 'BUS STATION', 'PANO': 'BOARD', 'PRES': 'PRESS', 'SEKRETER': 'SECRETARY', 'SEN': 'YOU', 'SES': 'NOISE', 'SU': 'WATER', 'Son Vapur': 'The Last Ferry', 'Su': 'Water', 'TAMAM': 'DONE', 'TASARIM': 'DESIGN', 'TOK': 'FULL', 'TOPAL': 'LIMPY', 'Tamam.': 'All right.', 'UYKUSUZ': 'SLEEPY', 'UYU': 'SLEEP', 'UZAK': 'FAR', 'VAPUR': 'FERRY', 'YABANCI': 'STRANGER', 'YAKALA': 'CATCH', 'YAKIN': 'NEAR', 'YAVER': 'ADJUTANT', 'ZIRH': 'ARMOR', 'eski sen': 'your old self', 'Aksiyon': 'Action'})
import gzip,os
KOK=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
with gzip.GzipFile(KOK+'/veri/en.gz','wb',9,mtime=0) as g: g.write(json.dumps(D,ensure_ascii=False,separators=(',',':'),sort_keys=True).encode())
json.dump(D,open(KOK+'/uretim-araclari/en.json','w'),ensure_ascii=False,indent=0,sort_keys=True)
print(len(L),len(D)); [print(k) for k in kotu]
import os
yok=[ (i,t) for i,t in enumerate(L) if t.replace('\\n','\n') not in D]; print(len(yok)); print(' ~ '.join(t for _,t in yok if len(t)>3)[:3500])
