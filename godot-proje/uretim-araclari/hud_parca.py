# Tahta HUD parçaları -> varliklar/arayuz/hud/*.png (1x; oyunda 2x çizilir). Palet: palet_mahalle_z.json
import json, math, os
from PIL import Image, ImageDraw
A = os.path.dirname(os.path.abspath(__file__)); K = A + '/../varliklar'; CIK = K + '/arayuz/hud'; os.makedirs(CIK, exist_ok=True)
P = {k: tuple(int(v[i:i+2], 16) for i in (1, 3, 5)) + ((int(v[7:9], 16) if len(v) > 7 else 255),) for k, v in json.load(open(A + '/palet_mahalle_z.json'))['colors'].items()}
W, H = 195, 422
def c(k, a=None):
    q = P[k] if isinstance(k, str) else k
    return q if a is None else q[:3] + (a,)
def yeni(): 
    im = Image.new('RGBA', (W, H)); return im, ImageDraw.Draw(im)
def koy(im, o, x, y): im.alpha_composite(o, (int(x), int(y)))
def izgara(rows, L):
    o = Image.new('RGBA', (len(rows[0]), len(rows)))
    for y, r in enumerate(rows):
        for x, q in enumerate(r):
            if q != '.': o.putpixel((x, y), L[q])
    return o
hx = lambda s: tuple(int(s[i:i+2], 16) for i in (1, 3, 5)) + (255,)
O = P['out']
IK = {
 'can': izgara(["..oo...oo..", ".orro.orro.", "orwrrorrrro", "orwrrrrrrdo", "orrrrrrrrdo", ".orrrrrrdo.", "..orrrrdo..", "...orrdo...", "....odo....", ".....o....."], {'o': O, 'r': hx('#d8402f'), 'w': hx('#f7a08c'), 'd': hx('#952a23')}),
 'enerji': izgara(["....oooo...", "...oyyyo...", "...oyyo....", "..oyyyoo...", ".oyyyyyyo..", ".ooowyyo...", "...oyyo....", "..oyyo.....", "..oyo......", "..oo......."], {'o': O, 'y': hx('#f0c53a'), 'w': hx('#fbeaa0')}),
 'aclik': izgara(["......ooo..", ".....obbbo.", "....obwbbdo", "...obwbbbdo", "...obbbbddo", "...obbbddo.", "..ooddddo..", "ooceoooo...", "oceo.......", ".oo........"], {'o': O, 'b': hx('#c4773a'), 'w': hx('#eab07a'), 'd': hx('#8a4a22'), 'c': P['crm3'], 'e': P['crm2']}),
 'su': izgara([".....o.....", "....obo....", "....obo....", "...obbbo...", "..obbbbbo..", "..obwbbbo..", ".obwbbbbdo.", ".obwbbbddo.", "..obbbddo..", "...ooooo..."], {'o': O, 'b': hx('#3f9ad8'), 'w': hx('#bfe4f8'), 'd': hx('#2d5680')}),
 'soguk': izgara(["....w....", ".w..w..w.", "..w.w.w..", "...www...", "wwwwwwwww", "...www...", "..w.w.w..", ".w..w..w.", "....w...."], {'w': hx('#bfe4f8')}),
 'islak': izgara([".b..b....", ".b..b..b.", "....b..b.", "..b....b.", "..b..b...", ".....b..b", "b..b....b", "b..b.....", "........."], {'b': hx('#7fbfe8')}),
 'kan': izgara(["....r....", "...rr....", "...rrr...", "..rrrr...", "..rrrrr..", ".rrwrrrr.", ".rrwrrrr.", "..rrrrr..", "...rrr..."], {'r': hx('#e0483a'), 'w': hx('#f7a08c')}),
}
def simge(f, boy=None):   # eski düğmeden krem çizimi ayıkla
    a = Image.open(K + '/arayuz/%s.png' % f).convert('RGBA')
    if a.width == 110: a = a.resize((22, 22), 0)
    o = Image.new('RGBA', a.size); m = a.width / 2 - .5
    for y in range(a.height):
        for x in range(a.width):
            q = a.getpixel((x, y))
            if math.hypot(x - m, y - m) < 8.3 and min(q[:3]) > 150 and q[3] > 200: o.putpixel((x, y), (255, 255, 255, 255))
    return o.crop(o.getbbox())
def boya(a, r):
    o = Image.new('RGBA', a.size); o.paste(r, (0, 0), a.split()[3]); return o
KOS, EGIL = simge('run'), simge('crouch')
el0 = Image.open(K + '/arayuz/el.png').convert('RGBA')
EL = Image.new('RGBA', el0.size); EL.paste((255,)*4, (0, 0), el0.split()[3])

def orta(im, o, x, y): koy(im, o, round(x - o.width / 2), round(y - o.height / 2))
def daire(d, x, y, r, f=None, o=None, w=1): d.ellipse((x - r, y - r, x + r, y + r), fill=f, outline=o, width=w)
def tahta(im, x, y, w, h, sira=None, tohum=0):
    d = ImageDraw.Draw(im); import random; rr = random.Random(tohum)
    d.rectangle((x, y, x + w - 1, y + h - 1), fill=O); n = sira or max(1, h // 11); hh = (h - 2) / n
    for i in range(n):
        y0 = y + 1 + round(i * hh); y1 = y + round((i + 1) * hh)
        a, b, k = rr.choice([('wd2', 'wd3', 'wd1'), ('wd2', 'wd3', 'wd1'), ('wd1', 'wd2', 'wd0')])
        d.rectangle((x + 1, y0, x + w - 2, y1), fill=P[a]); d.line((x + 1, y0, x + w - 2, y0), fill=P[b]); d.line((x + 1, y1, x + w - 2, y1), fill=P[k])
        for _ in range(w // 9):
            q = rr.randint(x + 3, max(x + 3, x + w - 12)); z = rr.randint(y0 + 1, max(y0 + 1, y1 - 1)); d.line((q, z, min(x + w - 3, q + rr.randint(3, 8)), z), fill=P[k])
def civi(d, x, y): d.rectangle((x, y, x + 1, y + 1), fill=P['met2']); d.point((x, y), P['met3']); d.point((x + 1, y + 1), P['met0'])
def cubuk(d, x, y, w, h, o, r, bg='wd0'):
    d.rectangle((x, y, x + w - 1, y + h - 1), fill=O); d.rectangle((x + 1, y + 1, x + w - 2, y + h - 2), fill=P[bg])
    q = round((w - 2) * o / 100)
    if q: d.rectangle((x + 1, y + 1, x + q, y + h - 2), fill=r); d.line((x + 1, y + 1, x + q, y + 1), fill=tuple(min(255, v + 45) for v in r[:3]) + (255,)); d.line((x + 1, y + h - 2, x + q, y + h - 2), fill=tuple(int(v * .7) for v in r[:3]) + (255,))
def kutuk(im, x, y, r, kor=False):
    d = ImageDraw.Draw(im); daire(d, x, y + 1, r + 1, c('out', 150)); daire(d, x, y, r, O); daire(d, x, y, r - 1, P['wd0']); daire(d, x, y, r - 3, P['wd1'])
    d.arc((x - r + 1, y - r + 1, x + r - 1, y + r - 1), 170, 290, fill=P['wd3'] if not kor else P['warn'])
    q = r - 6
    while q > 3: daire(d, x, y, q, None, c('wd0', 130)); q -= 5
    daire(d, x, y, r - 4, None, P['wd3'])

def kucuk(o, s): return o.resize((max(1, round(o.width * s)), max(1, round(o.height * s))), 0)

def t(w, h): o = Image.new('RGBA', (w, h)); return o, ImageDraw.Draw(o)
def kay(o, ad): o.save(CIK + '/%s.png' % ad)
IK['yagmur'] = izgara(["...www...", "..wwwww..", ".wwwwwww.", "wwwwwwwww", ".........", "b..b..b..", "..b..b..b", "b..b..b..", "........."], {'w': P['cnc3'], 'b': hx('#7fbfe8')})
IK['uyku'] = izgara(["zzzz.....", "..z......", ".z.......", "zzzz.zzzz", ".......z.", "......z..", ".....zzzz", ".........", "........."], {'z': P['warn']})
IK['don'] = boya(IK['soguk'], hx('#ff7a5c'))
IK['zehir'] = izgara(["...ggg...", "..ggggg..", ".gg.g.gg.", ".gg.g.gg.", ".ggggggg.", "..gg.gg..", "...ggg...", "...g.g...", "........."], {'g': hx('#8fcf4a')})
for k, o in IK.items():   # koyu kenar: her zeminde okunsun
    if k in ('can', 'enerji', 'aclik', 'su'): kay(o, 'ic_' + k); continue
    q = Image.new('RGBA', (11, 11)); m = boya(o, O)
    for x, y in ((0, 1), (2, 1), (1, 0), (1, 2)): koy(q, m, x, y)
    koy(q, o, 1, 1); kay(q, 'd_' + k)
o, d = t(106, 13); tahta(o, 0, 0, 106, 13, 1, 3); kay(o, 'serit')
o, d = t(39, 39); X = Y = 19; daire(d, X, Y, 19, O); daire(d, X, Y, 18, P['wd2']); d.arc((1, 1, 37, 37), 170, 300, fill=P['wd3']); d.arc((1, 1, 37, 37), 10, 110, fill=P['wd1']); daire(d, X, Y, 17, O); daire(d, X, Y, 16, (0, 0, 0, 0)); kay(o, 'harita')
o, d = t(23, 21); tahta(o, 4, 3, 15, 13, 1, 5); [d.rectangle((8, 6 + i * 3, 15, 6 + i * 3), fill=P['crm3']) for i in range(3)]; kay(o, 'menu')
o, d = t(119, 23); tahta(o, 0, 0, 119, 23, 2, 12); kay(o, 'kemer')
for ad, k in (('yuva', None), ('yuva_sec', P['warn'])):
    o, d = t(21, 20); d.rectangle((0, 0, 20, 19), fill=O); d.rectangle((1, 1, 19, 18), fill=P['wd0']); d.line((1, 1, 19, 1), fill=hx('#2a1c12'))
    if k: d.rectangle((0, 0, 20, 19), outline=k)
    kay(o, ad)
o, d = t(59, 59); daire(d, 29, 29, 29, c('wd0', 70), O); daire(d, 29, 29, 28, None, P['wd2']); kay(o, 'cubuk')
o, d = t(27, 28); kutuk(o, 13, 13, 12); kay(o, 'topuz')
def dugme(ad, b, r, ik, renk, kor):   # b: tuval (dokunma payı dahil)
    o, d = t(b, b); m = b // 2; kutuk(o, m, m, r, kor)
    if ik: orta(o, boya(ik, renk), m + .5, m + .5)
    kay(o, ad)
def karart(ad):
    o = Image.open(CIK + '/%s.png' % ad); r, g, b, a = o.split(); f = lambda v: int(v * .78); Image.merge('RGBA', (r.point(f), g.point(f), b.point(f), a)).save(CIK + '/%s_dn.png' % ad)
TUR = hx('#ffa64d')
dugme('vur', 47, 21, None, None, True); karart('vur')
e = izgara(["......www....", "....wwwoww...", "...wowwowoww.", "...wowwowowow", "...wowwowowow", ".wwwowwowowow", "wowwoooooooow", "woowoooooooow", ".wooooooooow.", "..wooooooow..", "...wooooow...", "...wwwwwww..."], {'w': (255,) * 4, 'o': (255, 255, 255, 70)})
dugme('el', 33, 12, None, None, False); dugme('el_on', 33, 12, None, None, True)
for ad, r in (('el', P['crm1']), ('el_on', TUR)):
    o = Image.open(CIK + '/%s.png' % ad); q = Image.new('RGBA', e.size)
    for y in range(e.height):
        for x in range(e.width):
            v = e.getpixel((x, y))[3]
            if v: q.putpixel((x, y), r[:3] + (255,) if v > 200 else tuple(int(u * .45) for u in r[:3]) + (255,))
    orta(o, q, 16.5, 16.5); kay(o, ad)
dugme('egil', 27, 11, EGIL, P['crm3'], False); dugme('egil_on', 27, 11, EGIL, TUR, True)
dugme('kos', 27, 11, KOS, P['crm3'], False); dugme('kos_on', 27, 11, KOS, TUR, True)
# ---- yükleme çubuğu (oyuk 5,5 - 119,11)
o, d = t(125, 17); tahta(o, 0, 0, 125, 17, 1, 7); d.rectangle((4, 4, 120, 12), fill=O); d.rectangle((5, 5, 119, 11), fill=hx('#2a1c12'))
for x in (1, 122): civi(d, x, 2); civi(d, x, 13)
kay(o, 'yukleme'); o.save(A + '/../../godot/mz-yk-tahta.png')
# ---- isim etiketi / konuşma düğmesi (2x kaydedilir, 9 dilim)
o, d = t(64, 20); tahta(o, 0, 0, 64, 20, 1, 5)
import random; rr = random.Random(9); d.rectangle((1, 1, 62, 18), fill=P['wd3']); d.line((1, 1, 62, 1), fill=hx('#d3b385')); d.line((1, 18, 62, 18), fill=P['wd2'])
for _ in range(15): x, y = rr.randint(3, 50), rr.randint(4, 16); d.line((x, y, x + rr.randint(4, 11), y), fill=hx('#a9855a'))
o = o.resize((128, 40), 0); kay(o, 'etiket')
