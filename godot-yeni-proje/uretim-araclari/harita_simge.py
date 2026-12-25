# Harita simgeleri (pixel-sprite kiti) -> varliklar/arayuz/harita/*.png ; 1x çizilir
import os, sys
A = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, A)
from sprite_kit import Sprite, load_palette, sprite_sheet
P = load_palette(A + '/palet_mahalle_z.json')
P.update({'mv1': '#2d5680', 'mv2': '#4a9ad8', 'mv3': '#a8dcf8', 'sr1': '#b0791c', 'sr2': '#ffd23f', 'sr3': '#fff3b0', 'kr1': '#8a1f16', 'kr2': '#e0483a', 'kr3': '#ff9a80', 'ys1': '#1c7a5e', 'ys2': '#35d09a', 'ys3': '#c0ffe4', 'ten': '#e8b88a'} if isinstance(next(iter(P.values())), str) else {k: tuple(int(v[i:i+2], 16) for i in (1, 3, 5)) + (255,) for k, v in {'mv1': '#2d5680', 'mv2': '#4a9ad8', 'mv3': '#a8dcf8', 'sr1': '#b0791c', 'sr2': '#ffd23f', 'sr3': '#fff3b0', 'kr1': '#8a1f16', 'kr2': '#e0483a', 'kr3': '#ff9a80', 'ys1': '#1c7a5e', 'ys2': '#35d09a', 'ys3': '#c0ffe4', 'ten': '#e8b88a'}.items()})
L = {'.': None, 'm': 'mv1', 'M': 'mv2', 'N': 'mv3', 't': 'ten', 's': 'sr1', 'S': 'sr2', 'T': 'sr3', 'k': 'kr1', 'K': 'kr2', 'L': 'kr3', 'y': 'ys1', 'Y': 'ys2', 'Z': 'ys3', 'w': 'crm3', 'c': 'crm2', 'g': 'crm1', 'd': 'wd1', 'D': 'wd2', 'E': 'wd3', 'o': 'out', 'z': 'olv1', 'x': 'olv2', 'v': 'olv3', 'b': 'gls1', 'B': 'gls3', '1': 'met1', '2': 'met2', '3': 'met3'}
R = {
 'kisi': ["...Mt...", "..Mttt..", "..tttt..", "...tt...", ".NMMMMm.", ".MMMMMm.", ".MMMMMm."],
 'gorevli': ["..SS..", ".TSSs.", ".TSSs.", ".TSSs.", "..Ss..", "......", ".TSSs.", "..Ss.."],
 'kasa': ["EEEEEE", "DdDDdD", "DdDDdD", "SSSSSS", "DdDDdD", "ddDDdd"],
 'kasa_k': ["EEE", "SSS", "ddd"],
 'haydut': [".wwwww.", "wwwwwwc", "wKKwKKc", "wKKwKKc", "wwwowwc", ".wwwwc.", ".wowoc."],
 'hedef': ["...S...", "..TSS..", ".TTSSS.", "TTTSSSS", ".SSSss.", "..Sss..", "...s..."],
 'isaret': ["1YYYY..", "1ZYYYYY", "1ZYYYYy", "1YYYyy.", "1yy....", "1......", "1......", "1......"],
 'kamyonet': [".vvvv...", ".vBBv...", ".vBBvxxx", ".xxxxxxx", ".xxxxxzz", ".1oo1oo1", "..oo.oo."],
 'us': ["...KK...", "..LKKk..", ".LKKKkk.", "LKKKKkkk", ".wwwwcc.", ".wdwwbc.", ".wdwwcc."],
 'mezar': ["..ccc..", ".cwwgg.", ".cwogg.", ".coog..", ".cwogg.", ".cwogg.", "1111111"],
 'kopru': ["K.....K", "KK...KK", ".LK.Kk.", "..LKk..", ".KkLKk.", "KK...KK", "K.....K"],
}
C = A + '/../varliklar/arayuz/harita'; os.makedirs(C, exist_ok=True); hep = []
for ad, r in R.items():
    w, h = max(map(len, r)), len(r); r = [q.ljust(w, '.') for q in r]
    s = Sprite.from_grid(['.' * (w + 2)] + ['.' + q + '.' for q in r] + ['.' * (w + 2)], L, P); s.outline('out'); s.save(C + '/%s.png' % ad); hep.append(ad)
if len(sys.argv) > 1:
    from PIL import Image
    W = Image.new('RGB', (len(hep) * 110, 330), (90, 110, 60))
    for i in range(len(hep)):
        W.paste((160, 138, 94), (i * 110, 220, i * 110 + 110, 330)); a = Image.open(C + '/%s.png' % hep[i]).convert('RGBA'); b = a.resize((a.width * 9, a.height * 9), 0); W.paste(b, (i * 110 + 6, 8), b); W.paste(a, (i * 110 + 40, 130), a); q = a.resize((a.width * 3, a.height * 3), 0); W.paste(q, (i * 110 + 35, 250), q)
    W.save(sys.argv[1])
