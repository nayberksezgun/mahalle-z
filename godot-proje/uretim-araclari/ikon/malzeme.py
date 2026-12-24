from ikon_lib import *
# ---------------- ahşap
@ikon('dal')
def dal():
    s = Ikon(); s.par(S([(13, 17), (12, 11), (8, 7)], 1.3, .7), 'ahsap', 1.4, .1); s.par(S([(18, 13), (23, 14), (27, 18)], 1.2, .6), 'ahsap', 1.4, .1)
    s.par(S([(4, 27), (11, 20), (19, 12), (27, 4)], 2.2, 1), 'ahsap', 2.2, .2, damar((.7, -.7), 4, .8)); s.par(E(4.6, 26.6, 2, 2), 'ip', 1, .7)
    s.par(E(7, 5.4, 2.8, 1.5, 40), 'yaprak', 1.2, .3); s.par(E(28, 20, 2.6, 1.4, 70), 'yaprak', 1.2, .2); return s
def kutuk(s, x, y, b, r=3.6):
    s.par(K(x, y, x+b, y-b*.42, r), 'ahsap', r, .05, damar((.92, -.39), 5, .9)); s.par(E(x, y, r*.8, r), 'ip', 1, .5); s.par(E(x, y, r*.45, r*.55), 'ip', 0, .1, cizgi=False); s.nok(('ip', 1), (int(x), int(y)))
@ikon('odun')
def odun():
    s = Ikon(); kutuk(s, 9, 16, 16); kutuk(s, 6.4, 23.6, 16); kutuk(s, 14.5, 23.2, 13); return s
def tahta(s, x, y, b, g, k, ramp='ahsap', kat=.6, doku=None):
    """3/4 üstten yatay tahta: x,y sol-ön üst köşe, b boy, g genişlik, k kalınlık"""
    dx, dy = b*.86, -b*.40; gx, gy = g*.62, g*.42
    ust = P((x, y), (x+dx, y+dy), (x+dx+gx, y+dy+gy), (x+gx, y+gy)); on = P((x+gx, y+gy), (x+dx+gx, y+dy+gy), (x+dx+gx, y+dy+gy+k), (x+gx, y+gy+k)); yan = P((x, y), (x+gx, y+gy), (x+gx, y+gy+k), (x, y+k))
    s.par(ust | on | yan, ramp, 0, 0); s.par(ust, ramp, 0, kat+.2, doku or damar((.9, -.42), 6, .9), cizgi=False); s.par(on, ramp, 0, -.75, cizgi=False); s.par(yan, ramp, 0, .1, cizgi=False)
@ikon('kalas')
def kalas():
    s = Ikon(); tahta(s, 1.5, 21.5, 27, 8, 3.4, 'ahsap', .3); tahta(s, 4, 13.5, 25, 8, 3.4, 'ip', .5); s.nok(('metal', 0), (8, 14), (24, 7), (9, 16)); return s
@ikon('kontrplak')
def kontr():
    s = Ikon()
    tahta(s, 1.5, 15, 20, 17, 5, 'ip', .7, dizi(damar((.9, -.42), 9, .7), leke(6, .03, -1)))
    for i, r in ((1, ('ip', 3)), (3, ('ip', 3))): s.yol(r, (12, 22+i), (29, 14+i)); s.yol(r, (2, 15+i), (11, 22+i))
    for i in (0, 2, 4): s.yol(('ahsap', 1), (12, 22+i), (29, 14+i), ustune=True)
    return s
@ikon('sap')
def sap():
    s = Ikon(); s.par(S([(5, 27), (12, 20.5), (20, 12), (27, 5)], 2.3, 2), 'ahsap', 2.2, .3, damar((.7, -.7), 6, .7)); s.par(K(5, 27, 9, 23, 2.5), 'kahve', 2.4, .5, cizgili(2) if 0 else lambda x, y, t: t+np.where(np.floor(x-y) % 3 < 1, -1, 0)); s.par(E(26.8, 5.2, 1.6, 1.6), 'ip', 1, .7); return s
@ikon('yDal')
def ydal():
    s = Ikon(); s.par(S([(4, 28), (13, 20), (21, 11), (28, 3)], 1.7, .8), 'ip', 1.6, .3)
    for t in (.24, .42, .58, .74, .88): x, y = 4+24*t, 28-25*t; s.nok(('ip', 0), (int(x), int(y)), (int(x+1), int(y+1)))
    s.par(K(4, 28, 8.4, 23.6, 2), 'kahve', 1.8, .5); 
    return s
@ikon('ip')
def ip():
    s = Ikon(); bur = lambda x, y, t: t+np.where(np.floor(x*1.0+y*1.6) % 3 < 1, -1, 0)
    s.par(S([(20, 21), (25, 24), (26, 28)], 1.1), 'ip', 1.1, .3, bur)
    for i, (rx, ry, y) in enumerate(((11, 7, 19), (10.4, 6.6, 16.4), (9.8, 6.2, 13.8))): s.par(halka(15, y, rx, rx-3, ry), 'ip', 1.6, .25, bur)
    s.par(Q(12.5, 18, 5, 5), 'pas', 2, .4, lambda x, y, t: t+np.where(np.floor(y) % 2 < 1, -.8, 0)); return s
# ---------------- metal
@ikon('civi')
def civi():
    s = Ikon()
    def c(x0, y0, a, L, k=0):                            # baş (x0,y0), yön a derece
        ux, uy = math.cos(math.radians(a)), math.sin(math.radians(a)); x1, y1 = x0+ux*L, y0+uy*L
        s.par(P((x0-uy*1.5, y0+ux*1.5), (x0+uy*1.5, y0-ux*1.5), (x1-ux*4+uy*1.5, y1-uy*4-ux*1.5), (x1, y1), (x1-ux*4-uy*1.5, y1-uy*4+ux*1.5)), 'metal', 1.6, .3+k)
        s.par(D(x0, y0, 2.6, 8.4, a), 'metal', 1.2, .9+k); s.nok(('pas', 2), (int(x0+ux*L*.6), int(y0+uy*L*.6)), (int(x0+ux*L*.6+ux), int(y0+uy*L*.6+uy)))
    c(24.5, 6, 104, 22, -.2); c(16, 4.4, 97, 23.5, .1); c(7, 6, 84, 22); return s
@ikon('deri')
def deri():
    """tabaklanmış post: boyun, dört bacak, kuyruk; kenarı açık, ortası sırt çizgisi"""
    s = Ikon(); sol = [(16, 1.6), (14, 2.4), (13.2, 5), (12, 7.4), (9, 8), (5.4, 5.6), (2.4, 6.6), (3, 9.6), (6.6, 12), (7.4, 16), (6, 20), (2.6, 23), (2.8, 26.6), (6, 27), (9.6, 23.8), (12.6, 24), (14.6, 26), (15.2, 29.4), (16, 30.4)]
    g = P(egri(sol+[(32-x, y) for x, y in sol[::-1][1:]], 10)); s.par(g, 'ahsap', 1.6, .75)
    ic = edt(np.pad(g, 1))[1:-1, 1:-1] > 2.3; s.par(ic, 'pas', 3, .15, leke(61, .05, -.8), cizgi=False)
    s.par(P(egri([(16, 6), (17.4, 12), (17, 20), (16, 25), (15, 20), (14.6, 12), (16, 6)])), 'pas', 0, -.6, cizgi=False)
    for x, y in ((10, 11), (11, 18), (21, 12), (20, 20)): s.yol(('pas', 1), (x, y), (x+1, y+1))
    return s
@ikon('boru')
def boru():
    s = Ikon(); d = leke(12, .1, -1)
    s.par(Q(4, 18, 17, 7), 'pas', 3.4, .5, d); s.par(Q(17, 5, 7, 16), 'pas', 3.4, .5, d); s.par(E(20, 21, 5, 5), 'pas', 3.6, .5, d); s.par(Q(17.6, 14, 5.8, 6), 'pas', 3.4, .5, d, cizgi=False); s.par(Q(11, 18.6, 7, 5.8), 'pas', 3.4, .5, d, cizgi=False)
    s.par(Q(15.4, 3, 10.2, 4), 'metal', 2, .3); s.par(Q(2.4, 16.4, 4, 10.2), 'metal', 2, .3); s.par(E(20.5, 4, 3, 1), 'siyah', 0, -1, cizgi=False)
    s.nok(('metal', 0), (17, 5), (23, 5), (4, 18), (4, 24)); s.nok(('camgobegi', 2), (13, 19), (19, 11), (20, 12), (22, 22)); return s
@ikon('jenParca')
def jp():
    s = Ikon(); s.par(Q(4, 12, 17, 13), 'zeytin', 2, .2, leke(13, .08, -1))                          # karbüratör/bobin bloğu
    for i in range(4): s.par(Q(6+i*3.4, 6, 2.2, 8), 'pas', 1.2, .8)
    s.par(Q(5, 4.4, 15, 2.6), 'metal', 1.2, .4); s.par(Q(20, 14.5, 8, 7), 'metal', 3, .3); s.par(E(28, 18, 1.8, 3.4), 'metal', 0, -.8); s.par(E(9.6, 19, 3.4, 3.4), 'metal', 1.4, .3); s.par(E(9.6, 19, 1.4, 1.4), 'siyah', 0, -.6, cizgi=False)
    s.par(S([(16, 22), (19, 27), (25, 27)], .9), 'kirmizi', .9, .7); s.nok(('altin', 3), (16, 16), (17, 16)); s.nok(('altin', 1), (16, 17), (17, 17)); s.nok(('metal', 3), (5, 13), (19, 13), (5, 23), (19, 23)); return s
# ---------------- anahtarlar
def anah(s, ramp, bas, etiket=None, dis=((21, 21), (24, 24))):
    s.par(K(12, 12, 26, 26, 1.7), ramp, 1.6, .3)
    for x, y in dis: s.par(P((x+.6, y-.6), (x+4.4, y-4.4), (x+6, y-2.8), (x+2.6, y+.6)), ramp, 1, .3)
    if bas == 'yuvarlak': s.par(halka(9.5, 9.5, 6.4, 3), ramp, 1.8, .3)
    elif bas == 'yonca':
        for x, y in ((7, 11.6), (11.6, 7), (6.4, 6.4)): s.par(halka(x, y, 3.8, 1.5), ramp, 1.4, .3)
    else: s.par(D(9.5, 9.5, 11, 9, 45) & ~E(8.4, 8.4, 2, 2), ramp, 2, .3)
    return s
@ikon('anahtar', 'hKey', 'sanKey')
def anahtar(ad):
    s = Ikon()
    if ad == 'anahtar':                                  # hücre anahtarı: paslı demir + numaralı künye
        anah(s, 'pas', 'yuvarlak'); s.par(S([(6, 13), (4, 17), (6, 20)], .7), 'metal', .7, .5); s.par(P((3, 20), (9, 20), (10, 28), (2, 28)), 'krem', 1, .6); s.yol(('kirmizi', 2), (5, 23), (7, 23), (6, 26)); return s
    if ad == 'hKey':                                     # B Blok 7 numara: pirinç, köşeli baş
        anah(s, 'altin', 'kose', dis=((20, 20), (24, 24))); s.yol(('altin', 0), (10, 10), (12, 10), (11, 13)); return s
    anah(s, 'altin', 'yonca', dis=((21, 21), (24.6, 24.6))); s.par(S([(4, 10), (2.6, 16), (5, 22)], .8), 'yaprak', .8, .4); s.par(E(5, 24, 2.4, 1.5, 60), 'yaprak', 1, .5)   # bahçe: yonca baş + yeşil kurdele
    return s
# ---------------- sağlık
@ikon('bandaj')
def bandaj():
    """yan yatmış sargı rulosu: önde sarım, arkada silindir, yere açılan uç"""
    s = Ikon(); dok = lambda x, y, t: t+np.where((np.floor(x)+np.floor(y)) % 4 < 1, -.45, 0)
    s.par(P(egri([(12, 24.4), (20, 26.4), (27, 25), (30.4, 26.4), (30, 29.6), (24, 29), (16, 29.6), (9, 27), (12, 24.4)], 10)), 'krem', 1.4, .5, dok)
    s.par(K(11, 16, 22, 12.4, 9.2), 'krem', 8, .25, dok); s.par(E(10.6, 16.4, 8.2, 9.4), 'krem', 1.4, .9)
    for r in (6, 3.6): s.par(E(10.6, 16.4, r, r*1.15) & ~E(10.6, 16.4, r-1, (r-1)*1.15), 'krem', 0, -.7, cizgi=False)
    s.par(E(10.6, 16.4, 1.5, 1.8), 'krem', 0, -1.6, cizgi=False); s.par(D(23.4, 11.6, 6.4, 2.2, -18) | D(23.4, 11.6, 2.2, 6.4, -18), 'kirmizi', 0, .7, cizgi=False); return s
def arti(s, cx, cy, r, k, ramp, kat=.6): s.par(Q(cx-r, cy-k, 2*r, 2*k) | Q(cx-k, cy-r, 2*k, 2*r), ramp, 0, kat, cizgi=False)
@ikon('ilacKutu')
def ilac():
    s = Ikon(); s.par(P((3, 12), (20, 12), (20, 27), (3, 27)), 'krem', 1.4, .6); s.par(P((3, 12), (8, 7.4), (25, 7.4), (20, 12)), 'krem', 0, 1.2); s.par(P((20, 12), (25, 7.4), (25, 22), (20, 27)), 'krem', 0, -.7); s.par(Q(3.8, 23, 15.6, 2), 'yaprak', 0, .2, cizgi=False); arti(s, 11.5, 17.5, 4, 1.5, 'yaprak', .7)
    s.par(Q(21.5, 18, 7, 10), 'turuncu', 3, .2); s.par(Q(20.7, 15.4, 8.6, 3.4), 'krem', 2, .7); s.par(Q(22, 21, 6, 4), 'krem', 0, .8, cizgi=False); s.nok(('yaprak', 1), (23, 22), (24, 22), (25, 22), (23, 24), (24, 24)); return s
@ikon('ilkYardim')
def ilk():
    s = Ikon(); s.par(S([(11, 9), (11.6, 5), (20.4, 5), (21, 9)], 1.2), 'siyah', 1, .4); s.par(P((4, 9), (28, 9), (29, 26.6), (3, 26.6)), 'kirmizi', 2.6, .45, leke(14, .04, -1)); s.yol(('kirmizi', 0), (4, 14), (27, 14)); s.par(E(16, 18.6, 6, 5.8), 'krem', 1, .6); arti(s, 16, 18.6, 4, 1.4, 'kirmizi', .5)
    s.par(Q(8, 12.6, 3, 3.4), 'metal', 1, .6); s.par(Q(21, 12.6, 3, 3.4), 'metal', 1, .6); return s
@ikon('hastaDosya')
def hasta():
    s = Ikon(); s.par(P((5, 4), (24, 4), (24, 27), (5, 27)), 'bez', 1, -.3); s.par(P((8, 3), (26, 5), (24, 27), (6, 25)), 'krem', 0, .9)
    for i in range(4): s.yol(('krem', 0), (11, 9+i*2), (21-(i % 2)*3, 10+i*2))
    s.par(P((3, 11), (12, 11), (14, 14), (28, 14), (27, 28.6), (4, 28.6)), 'bez', 1.6, .35, leke(15, .05, -1)); arti(s, 15.6, 21, 4, 1.4, 'kirmizi', .6); s.par(S([(20, 2), (20, 8)], .7), 'metal', .7, .8); return s
# ---------------- kartlar
@ikon('kartGri', 'kartMavi', 'kartKirmizi')
def kart(ad):
    r = {'kartGri': 'metal', 'kartMavi': 'mavi', 'kartKirmizi': 'kirmizi'}[ad]; s = Ikon()
    s.par(S([(16, 8), (12, 3), (20, 1.6), (17, 8)], .7), 'siyah', .7, .6)                                         # boyun ipi
    s.par(P((4, 9), (28, 9), (28, 26), (4, 26)), 'krem', 1.2, .4); s.par(Q(5, 10, 22, 5), r, 1, .5, cizgi=False); s.par(Q(13, 7.6, 6, 2.6), 'metal', 1, .4)
    s.par(Q(6.4, 16.4, 6.6, 7.6), r, 0, -.6); s.par(E(9.7, 19, 1.7, 1.9), 'ten', 0, .4, cizgi=False); s.par(E(9.7, 23.2, 2.8, 2), 'siyah', 0, .2, cizgi=False)      # vesikalık
    s.yol(('krem', 0), (15, 17), (25, 17)); s.yol(('krem', 0), (15, 19), (22, 19)); s.par(Q(15, 21.6, 11, 2.4), 'siyah', 0, -.6, lambda x, y, t: t+np.where(np.floor(x*1.0) % 3 < 1, 3, 0), cizgi=False)
    s.yol(('krem', 3), (8, 12), (13, 12)); s.nok(('altin', 3), (24, 11), (25, 11), (24, 12)); s.nok(('altin', 1), (25, 12), (24, 13)); return s
# ---------------- kâğıtlar
def satir(s, xs, ys, renk=('krem', 0)):
    for (a, b), y in zip(xs, ys): s.yol(renk, (a, y), (b, y))
@ikon('depoListe')
def depo():
    s = Ikon(); s.par(P((5, 5), (27, 5), (27, 28.6), (5, 28.6)), 'ahsap', 1.4, -.1); s.par(P((7, 7), (25, 7), (25, 24), (22, 27), (7, 27)), 'bez', 0, 1, leke(16, .05, -1)); s.par(P((25, 24), (22, 27), (21.6, 23.6)), 'bez', 0, 0)
    s.par(Q(11.5, 3, 9, 4), 'metal', 1.4, .3); satir(s, ((12, 22), (12, 19), (12, 21), (12, 18)), (11, 14, 17, 20), ('bez', 0))
    for y in (11, 14, 17): s.nok(('kirmizi', 2), (9, y), (10, y))
    s.nok(('bez', 0), (9, 20), (10, 20)); s.par(P((13, 21.4), (20, 21.4), (18.4, 23.4), (20, 25.6), (13, 25.6)), 'siyah', 0, -1, cizgi=False); s.nok(('krem', 3), (15, 23), (17, 23)); return s
@ikon('kroki')
def kroki():
    s = Ikon(); s.par(P((4, 7), (27, 4), (29, 25), (6, 28)), 'mavi', 1.4, .2, leke(23, .05, -1)); s.par(P((27, 4), (24, 9.6), (27.6, 9.4)), 'krem', 0, .4)             # kıvrık köşe
    s.yol(('krem', 3), (8, 12), (14, 11), (14, 17), (22, 16), (22, 22)); s.yol(('krem', 3), (9, 22), (14, 21.5), (14, 17)); s.yol(('krem', 2), (10, 25), (24, 23.4))
    for p in ((8, 12), (22, 22), (9, 22)): s.par(E(p[0], p[1], 1.7, 1.7), 'krem', 0, .7, cizgi=False)
    s.par(P((19, 6.6), (15.6, 12), (18.2, 11.8), (16.8, 16), (21.6, 10), (18.8, 10.2)), 'altin', 1.2, .7); return s
@ikon('uykuIlaci')
def uyku():
    s = Ikon(); s.par(P((11, 11), (21, 11), (25, 18), (25, 26), (22, 28.6), (10, 28.6), (7, 26), (7, 18)), 'mavi', 1.4, .5); s.par(P((8.4, 19), (23.6, 19), (23.6, 25.6), (21.4, 27.2), (10.6, 27.2), (8.4, 25.6)), 'kirmizi', 1, .5, cizgi=False)
    s.par(Q(12.6, 6, 7, 6), 'mavi', .8, .5); s.par(Q(12, 3, 8, 4), 'kahve', 1.4, .5); s.par(Q(10.6, 18.6, 11, 7), 'krem', .4, .2); s.yol(('kirmizi', 2), (13, 24), (18, 24), (13, 20.4), (18, 20.4)); s.nok(('krem', 0), (10, 15), (10, 16), (11, 14)); return s
@ikon('telsizSifre')
def sifre():
    s = Ikon(); s.par(P((6, 5), (24, 5), (24, 28), (6, 28)), 'zeytin', 1.6, .3, leke(41, .05, -1)); s.par(Q(6, 5, 3.4, 23), 'zeytin', 1, -.6, cizgi=False); s.par(Q(11, 8, 11, 8), 'krem', 0, .5); s.yol(('kirmizi', 2), (13, 10), (20, 10)); s.yol(('krem', 0), (13, 13), (18, 13))
    for y in (19, 22, 25): s.yol(('krem', 2), (12, y), (15, y)); s.yol(('krem', 1), (17, y), (21, y))
    s.par(K(24, 9, 28.4, 24, 1.4), 'metal', 1.4, .5); s.nok(('altin', 3), (28, 24), (28, 25)); return s
@ikon('fisek')
def fisek():
    s = Ikon(); s.par(K(8, 26, 20, 10, 3.6), 'kirmizi', 3, .3, leke(31, .05, -1)); s.par(K(6.4, 28, 9.6, 23.8, 4), 'altin', 2.4, .3); s.par(K(18.6, 12, 21.6, 8, 4), 'krem', 2, .5); s.par(P((20, 3), (22.4, 7), (27, 5), (25, 9.6), (29, 12), (24, 12.4), (23, 16), (20.6, 11.6)), 'altin', 1, .9); s.par(E(23.4, 8.8, 2, 2), 'krem', 0, 1, cizgi=False)
    s.yol(('krem', 3), (10, 21), (14, 24)); return s
@ikon('notMuh')
def notm():
    s = Ikon(); s.par(P((6, 4), (24, 3), (26, 26), (8, 28)), 'krem', 0, .8, leke(17, .04, -1)); s.par(P((9, 7), (22, 6.2), (22.2, 9), (9.2, 9.8)), 'kirmizi', 0, .4, cizgi=False)      # başlık şeridi: ANONS
    satir(s, ((10, 22), (10, 19), (11, 23), (11, 17)), (12, 15, 18, 21)); s.par(halka(20.4, 23, 3.8, 2.6), 'mavi', 0, .5, cizgi=False); s.nok(('mavi', 2), (20, 22), (19, 23), (21, 23), (20, 23))   # muhtarlık mührü
    s.par(E(15.6, 4, 2, 2), 'kirmizi', 1.6, .8); s.nok(('krem', 1), (24, 26), (23, 26), (25, 25)); return s
@ikon('notVer')
def notv():
    s = Ikon(); s.par(P((6, 5), (26, 5), (26, 28.6), (6, 28.6)), 'krem', 0, .2); s.par(P((5, 3), (24, 3), (24, 27), (5, 27)), 'kirmizi', 1.6, -.1, leke(18, .06, -1)); s.par(Q(5, 3, 4, 24), 'kahve', 1.4, .4); s.par(Q(11, 7, 11, 8), 'krem', 0, .7); s.yol(('krem', 0), (13, 9), (19, 9)); s.yol(('kirmizi', 2), (13, 12), (17, 12))
    for y in (6, 10, 14, 18, 22): s.nok(('ip', 3), (6, y), (7, y))
    s.par(K(25, 6, 28.4, 22, 1.2), 'altin', 1.2, .4); s.par(P((27.6, 22), (29.6, 21.6), (29.4, 25)), 'ip', 0, .8); s.nok(('siyah', 0), (29, 25)); return s
