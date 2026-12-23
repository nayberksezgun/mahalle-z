#!/usr/bin/env python3
"""Köpekler (5 tür), geyik, tavşan, yaban domuzu -> varliklar/hayvanlar.glb. Parçalar: _g gövde, _b baş, _k kuyruk, _o ön bacak, _a arka bacak.
Parçanın başlangıç noktası eklem yeridir; eklem yerleri de veri/hayvanlar.json'a yazılır. Ön taraf +z.
Kullanım: python3 hayvanlar.py <ham.glb>   ardından nesne_hafiflet.py"""
import sys, json, math, numpy as np
from voxel_modeller import Voxel, hs, hexc, yaz_glb
def E(c, r, renk, rot=0.0): return ('e', np.array(c, float), np.array(r, float), renk, rot)          # elipsoit, x ekseninde rot
def K(a, b, r0, r1, renk): return ('k', np.array(a, float), np.array(b, float), (r0, r1), renk)      # sivrilen kapsül
def ic(p, P):
    if p[0] == 'e':
        d = P-p[1]; c, s = math.cos(p[4]), math.sin(p[4]); y = d[..., 1]*c+d[..., 2]*s; z = -d[..., 1]*s+d[..., 2]*c
        return (d[..., 0]/p[2][0])**2+(y/p[2][1])**2+(z/p[2][2])**2 <= 1
    a, b = p[1], p[2]; ab = b-a; t = np.clip(((P-a)@ab)/(ab@ab), 0, 1); q = a+t[..., None]*ab; return np.linalg.norm(P-q, axis=-1) <= p[3][0]+(p[3][1]-p[3][0])*t
def dol(par, eklem, r=.045, jit=.05, boya=None, ayna=False):
    """par: parça listesi (sonraki öncekinin üstüne boyanır); eklem: başlangıç noktası; ayna: x simetrik ek parçalar"""
    L = []
    for p in par:
        L.append(p)
        if ayna or (len(p) > 5 and p[5]): pass
    v = Voxel(r); n = 46; ix = np.arange(-n, n); X, Y, Z = np.meshgrid((ix+.5)*r, (np.arange(0, 2*n)+.5)*r, (ix+.5)*r, indexing='ij'); P = np.stack([X, Y, Z], -1); renk = np.empty(X.shape, object); dolu = np.zeros(X.shape, bool)
    for p in L:
        m = ic(p, P)|(ic(p, P*np.array([-1, 1, 1])) if p[-1] == 'S' or (p[0] == 'k' and abs(p[1][0]) > .001 and AYN) or (p[0] == 'e' and abs(p[1][0]) > .001 and AYN) else False); c = p[4] if p[0] == 'k' else p[3]
        if c is None: dolu &= ~m; continue
        renk[m] = c; dolu |= m
    e = np.round(np.array(eklem)/r)*r
    for i, j, k in np.argwhere(dolu):
        x, y, z = P[i, j, k]; c = hexc(renk[i, j, k]); f = 1.0
        if boya: c = boya(x, y, z, c, renk[i, j, k])
        q = hs(i//2, j//2, k//2, 5); f *= .93+.13*q                                  # tüy öbekleri
        if j+1 < dolu.shape[1] and not dolu[i, j+1, k]: f *= 1.05                       # sırt biraz açık
        if j > 0 and not dolu[i, j-1, k]: f *= .86
        v.put(x-e[0], y-e[1], z-e[2], np.clip(c*f, 0, 1), jit)
    return v, [float(t) for t in e]
AYN = True
M, J = {}, {}
def ekle(ad, parca, par, eklem, **a):
    M['%s_%s' % (ad, parca)], e = dol(par, eklem, **a); J.setdefault(ad, {})[parca] = e
GOZ, BURUN = '#15120f', '#1c1816'
def kopek(ad, b, l, d, tur):
    R = .04; tuylu = tur in ('kurt', 'tuylu'); g = 1.12 if tur == 'kangal' else 1.0
    def boya(x, y, z, c, h):
        if tur == 'kurt' and h == b and y > .5 and z < .3: c = c*(.62+.25*hs(int(x*30), int(y*30), int(z*25), 3))
        if tur == 'siyah' and h == b and .12 < z < .2 and y < .52: c = hexc(l)
        if tur == 'sokak' and h == b and hs(int(x*9+50), int(y*9), int(z*9+50), 2) > .8: c = c*.86
        return c
    govde = [K((0, .47, -.24), (0, .49, .16), .118*g, .145*g, b), K((0, .40, -.02), (0, .42, .22), .10*g, .115*g, b), E((0, .43, .27), (.115*g, .13, .09), l if tur != 'kangal' else b), K((0, .35, -.12), (0, .36, .14), .075, .085, l), K((0, .50, .2), (0, .60, .31), .10*g, .085*g, b), E((.075, .44, -.25), (.075, .13, .10), b)]
    if tuylu: govde += [E((0, .47, .22), (.165, .17, .13), b if tur == 'kurt' else l), E((0, .47, -.05), (.155, .15, .30), b)] + ([K((0, .37, -.12), (0, .36, .2), .09, .11, l)] if tur == 'kurt' else [])
    ekle(ad, 'g', govde, (0, 0, 0), r=R, boya=boya)
    by, bz = .66, .38
    bas = [E((0, by, bz), (.108*g, .10, .115), b), K((0, by-.035, bz+.08), (0, by-.045, bz+.19), .062, .048, l if tur != 'kangal' else d), E((0, by-.015, bz+.235), (.028, .024, .024), BURUN), E((.052, by+.035, bz+.095), (.021, .021, .022), GOZ), E((.075, by-.03, bz+.05), (.05, .05, .05), l if tur not in ('kangal',) else d)]
    if tur == 'siyah': bas += [K((0, by+.09, bz+.05), (0, by+.01, bz+.12), .028, .03, l)]
    if tur == 'kurt': bas += [K((.062, by+.07, bz-.02), (.075, by+.19, bz-.03), .04, .012, b), E((.062, by+.10, bz+.005), (.02, .045, .02), '#7a6058')]
    elif tur == 'tuylu': bas += [E((0, by+.03, bz-.01), (.125, .105, .115), b), E((.115, by-.01, bz-.02), (.04, .10, .055), d), K((0, by-.035, bz+.08), (0, by-.045, bz+.16), .062, .05, l), E((0, by-.015, bz+.2), (.028, .024, .024), BURUN), E((.05, by+.035, bz+.1), (.021, .021, .022), GOZ)]
    else: bas += [K((.09, by+.075, bz-.01), (.125, by-.03, bz+.01), .034, .028, d)]
    ekle(ad, 'b', bas, (0, .58, .28), r=R, boya=boya)
    ky = [K((0, .53, -.32), (0, .60, -.44), .034, .03, b), K((0, .60, -.44), (0, .74, -.46), .03, .02, d if tur != 'siyah' else l)]
    if tur == 'kangal': ky = [K((0, .53, -.32), (0, .66, -.44), .04, .036, b), K((0, .66, -.44), (0, .77, -.38), .036, .036, b), K((0, .77, -.38), (0, .72, -.30), .034, .026, d)]
    if tuylu: ky = [K((0, .50, -.32), (0, .46, -.42), .045, .07, b), K((0, .46, -.42), (0, .36, -.5), .07, .04, d)] if tur == 'kurt' else [K((0, .55, -.3), (0, .72, -.36), .06, .075, b), K((0, .72, -.36), (0, .74, -.24), .07, .05, l)]
    ekle(ad, 'k', ky, (0, .52, -.31), r=R, boya=boya)
    AY = globals(); AY['AYN'] = False
    corap = l if tur != 'kangal' else b
    ekle(ad, 'o', [K((0, .42, .19), (0, .22, .19), .052*g, .036, b), K((0, .22, .19), (0, .04, .19), .034, .032, corap), E((0, .03, .21), (.042, .034, .055), corap)], (0, .42, .19), r=R, boya=boya)
    ekle(ad, 'a', [K((0, .42, -.24), (0, .26, -.20), .062*g, .044, b), K((0, .26, -.20), (0, .17, -.28), .038, .032, b), K((0, .17, -.28), (0, .04, -.25), .032, .032, corap), E((0, .03, -.23), (.042, .034, .055), corap)], (0, .42, -.24), r=R, boya=boya); AY['AYN'] = True
    J[ad]['bx'] = [.09*g, .085*g]
def geyik():
    b, l, d = '#93663c', '#d6c6a4', '#4c3422'; R = .05
    def boya(x, y, z, c, h):
        if h == b and y > .86 and hs(int(x*20+40), int(y*20), int(z*20+40), 4) > .9: c = hexc('#c9ab7c')                    # benekler
        if h == b and y > .98 and abs(x) < .06: c = c*.72                                                                        # sırt çizgisi
        return c
    ekle('geyik', 'g', [K((0, .90, -.34), (0, .92, .26), .185, .20, b), E((0, .84, .05), (.185, .20, .36), b), K((0, .74, -.25), (0, .74, .25), .11, .13, l), E((0, .90, -.50), (.12, .13, .06), l), K((0, .98, .30), (0, 1.26, .48), .135, .095, b), K((0, .93, .42), (0, 1.15, .53), .07, .055, l), E((.09, .86, -.36), (.10, .20, .14), b), K((0, 1.0, -.50), (0, .92, -.58), .035, .04, '#5a4028')], (0, 0, 0), r=R, boya=boya)
    boy = '#cbb98f'; H = '#8a7550'
    ekle('geyik', 'b', [E((0, 1.36, .54), (.095, .10, .13), b), K((0, 1.33, .62), (0, 1.29, .76), .072, .052, b), K((0, 1.27, .64), (0, 1.26, .74), .05, .042, l), E((0, 1.30, .815), (.036, .032, .026), BURUN), E((.082, 1.39, .60), (.025, .028, .03), GOZ), K((.09, 1.41, .48), (.23, 1.47, .44), .034, .018, d), E((.15, 1.44, .465), (.05, .022, .02), l),
        K((.05, 1.44, .50), (.12, 1.64, .43), .044, .042, H), K((.12, 1.64, .43), (.27, 1.84, .43), .042, .04, H), K((.27, 1.84, .43), (.27, 1.98, .50), .04, .036, boy), K((.12, 1.62, .44), (.14, 1.72, .60), .04, .036, boy), K((.19, 1.74, .43), (.12, 1.92, .42), .04, .036, boy)], (0, 1.20, .44), r=R)
    globals()['AYN'] = False
    ekle('geyik', 'o', [K((0, .84, .26), (0, .50, .27), .075, .048, b), K((0, .50, .27), (0, .10, .26), .04, .036, d), E((0, .05, .27), (.045, .055, .055), '#241a14')], (0, .84, .26), r=R)
    ekle('geyik', 'a', [K((0, .84, -.36), (0, .56, -.30), .10, .055, b), K((0, .56, -.30), (0, .42, -.40), .046, .04, b), K((0, .42, -.40), (0, .10, -.36), .038, .036, d), E((0, .05, -.35), (.045, .055, .055), '#241a14')], (0, .84, -.36), r=R); globals()['AYN'] = True
    J['geyik']['bx'] = [.11, .10]
def tavsan():
    b, l, d = '#a58d6c', '#ece4d4', '#6e5a43'; R = .028
    boya = lambda x, y, z, c, h: c*(.92+.12*hs(int(x*40+50), int(y*40), int(z*40+50), 6)) if h == b else c
    ekle('tavsan', 'g', [E((0, .175, -.08), (.105, .125, .135), b), E((0, .16, .05), (.082, .095, .11), b), E((0, .10, .02), (.06, .05, .12), l), E((0, .16, -.215), (.045, .045, .04), l), E((.075, .12, -.10), (.05, .085, .085), b)], (0, 0, 0), r=R, boya=boya)
    ekle('tavsan', 'b', [E((0, .27, .13), (.066, .064, .08), b), E((0, .245, .19), (.04, .035, .035), l), E((0, .262, .225), (.014, .012, .012), '#b07a70'), E((.06, .285, .155), (.024, .024, .024), GOZ), K((.034, .32, .10), (.05, .50, .05), .028, .024, b), K((.034, .36, .115), (.05, .47, .085), .017, .015, '#c79a8c'), E((.05, .505, .05), (.024, .02, .022), d)], (0, .22, .09), r=R, boya=boya)
    globals()['AYN'] = False
    ekle('tavsan', 'o', [K((0, .12, .10), (0, .03, .12), .026, .022, b), E((0, .018, .13), (.024, .02, .035), l)], (0, .12, .10), r=R)
    ekle('tavsan', 'a', [E((0, .10, -.10), (.032, .07, .06), b), E((0, .02, -.06), (.028, .022, .085), l)], (0, .12, -.10), r=R); globals()['AYN'] = True
    J['tavsan']['bx'] = [.05, .075]
def domuz():
    b, l, d = '#4b3b31', '#6d564a', '#241a15'; R = .05
    def boya(x, y, z, c, h):
        if h == b: c = c*(.78+.42*hs(int(x*22+50), int(y*9), int(z*22+50), 7))
        return c
    ekle('domuz', 'g', [E((0, .58, -.10), (.27, .27, .46), b), E((0, .64, .20), (.27, .31, .32), b), E((0, .42, .02), (.20, .13, .38), l), K((0, .88, -.30), (0, .99, .22), .045, .075, d), K((0, .99, .22), (0, .90, .46), .075, .05, d), K((0, .62, -.52), (.0, .50, -.62), .025, .02, d)], (0, 0, 0), r=R, boya=boya)
    ekle('domuz', 'b', [E((0, .58, .54), (.19, .20, .22), b), K((0, .52, .66), (0, .44, .90), .125, .085, l), E((0, .44, .96), (.085, .075, .035), '#8a6a60'), E((.035, .45, .99), (.018, .02, .015), d), E((.13, .66, .68), (.025, .025, .03), GOZ), K((.14, .74, .50), (.21, .88, .46), .055, .02, d), K((.09, .40, .84), (.155, .52, .90), .022, .014, '#ece2c8')], (0, .60, .42), r=R, boya=boya)
    globals()['AYN'] = False
    ekle('domuz', 'o', [K((0, .46, .26), (0, .22, .26), .09, .055, b), K((0, .22, .26), (0, .08, .26), .05, .045, d), E((0, .04, .27), (.055, .045, .065), '#15100d')], (0, .44, .26), r=R, boya=boya)
    ekle('domuz', 'a', [K((0, .48, -.34), (0, .24, -.32), .12, .06, b), K((0, .24, -.32), (0, .08, -.34), .05, .045, d), E((0, .04, -.33), (.055, .045, .065), '#15100d')], (0, .44, -.34), r=R, boya=boya); globals()['AYN'] = True
    J['domuz']['bx'] = [.16, .16]
if __name__ == '__main__':
    for i, (b, l, d, t) in enumerate((('#b5874a', '#dcc193', '#7e5a2a', 'sokak'), ('#2c2c30', '#e4e0d6', '#1b1b1f', 'siyah'), ('#c9a870', '#dcc490', '#2e2723', 'kangal'), ('#7a7b7e', '#bdbab2', '#434448', 'kurt'), ('#7a5230', '#dcc7a2', '#4c331d', 'tuylu'))): kopek('kopek%d' % i, b, l, d, t)
    geyik(); tavsan(); domuz(); yaz_glb(M, sys.argv[1]); json.dump({k: {a: [round(q, 4) for q in v] for a, v in d.items()} for k, d in J.items()}, open('../veri/hayvanlar.json', 'w'), separators=(',', ':')); print(len(M), 'parça')
