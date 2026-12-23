import sys; sys.path.insert(0, "/root/.claude/skills/synced/1021bd4f-296c-49d2-bf8c-bb02848199ef_b84c4fa4-877d-478f-96c8-37b08517da43/pixel-sprite/scripts")
from sprite_kit import Sprite, load_palette, preview_sheet
import random
PAL = load_palette("/root/.claude/skills/synced/1021bd4f-296c-49d2-bf8c-bb02848199ef_b84c4fa4-877d-478f-96c8-37b08517da43/pixel-sprite/references/palettes/mahalle-z.json")
def bitir(s):
    s.outline("out", lit="out_lit")
    g = Sprite(32, 32, PAL)
    bb = s.bbox()
    g.ellipse((bb[0]+bb[2])/2, bb[3], (bb[2]-bb[0])/2-1, 1.6, "shadow", fill=True)
    g.paste(s); return g
def tas():
    s = Sprite(32, 32, PAL)
    # büyük kaya: üst, ön, yan yüz
    s.polygon([(5,17),(9,9),(16,6),(22,9),(24,15),(22,24),(8,25),(5,22)], "cnc1")
    s.polygon([(9,10),(16,6),(22,9),(18,13),(11,14)], "cnc3")
    s.polygon([(5,17),(9,10),(11,14),(10,24),(8,25),(5,22)], "cnc2")
    s.polygon([(18,13),(22,9),(24,15),(22,24),(17,24)], "cnc0")
    s.path([(11,14),(18,13)], "crm1"); s.path([(9,10),(11,14)], "crm1")
    s.path([(13,16),(14,18),(13,20),(14,22)], "cnc0"); s.path([(14,18),(16,19)], "cnc0")
    for p in ((12,9),(17,8),(15,11)): s.set(*p, "crm1")
    for p in ((7,19),(8,22),(7,16)): s.set(*p, "cnc1")
    for p in ((9,9),(10,9),(11,9),(9,10),(10,10),(8,11)): s.set(*p, "olv2")
    s.outline("out", lit="out_lit")
    k = Sprite(32, 32, PAL)
    k.polygon([(18,22),(21,18),(26,18),(28,22),(27,26),(19,26)], "cnc1")
    k.polygon([(20,19),(22,18),(26,18),(25,21),(20,21)], "cnc3")
    k.polygon([(18,22),(20,20),(21,22),(20,26),(19,26)], "cnc2")
    k.outline("out", lit="out_lit"); s.paste(k)
    return s
def golge(s):
    g = Sprite(32, 32, PAL); bb = s.bbox()
    g.ellipse((bb[0]+bb[2])/2, bb[3], (bb[2]-bb[0])/2-1, 1.6, "shadow", fill=True); g.paste(s); return g
def demir():
    s = Sprite(32, 32, PAL)
    # paslı inşaat demiri demeti + tel bağ
    for i, (dx, dy) in enumerate(((0,0),(3,2),(6,4),(3,-2),(6,0),(9,2))):
        k = Sprite(32, 32, PAL)
        def col(st, u, i=i):
            pas = (int(st) // 3 + i * 2) % 5 in (1, 2)
            if u < -.4: return "rst3" if pas else "met3"
            if u > .4: return "rst0" if pas else "met0"
            return "rst2" if pas else ("met1" if int(st) % 3 == 0 else "met2")
        k.stroke([(3+dx,20+dy),(19+dx,8+dy)], 3, col)
        k.dot(3+dx, 20+dy, "met2", 2)
        k.outline("out", lit="out_lit"); s.paste(k)
    t = Sprite(32, 32, PAL)
    t.path([(11,11),(13,13),(15,15),(17,17),(18,19)], "rope3"); t.path([(12,11),(14,13),(16,15),(18,17),(19,19)], "rope1")
    s.paste(t)
    return s
def celik():
    s = Sprite(32, 32, PAL)
    # I profil çelik kiriş: üst flanş, gövde, alt flanş, uç kesiti
    s.polygon([(3,13),(21,6),(28,9),(10,17)], "met3")
    s.polygon([(10,17),(28,9),(28,12),(10,20)], "met1")
    s.polygon([(3,13),(10,17),(10,20),(3,16)], "met2")
    s.polygon([(8,20),(25,12),(25,18),(8,26)], "met0")
    s.polygon([(5,17),(8,19),(8,26),(5,23)], "met1")
    s.polygon([(3,22),(10,26),(10,29),(3,25)], "met2")
    s.polygon([(10,26),(28,18),(28,21),(10,29)], "met1")
    s.path([(4,13),(21,6)], "crm3"); s.path([(10,17),(28,9)], "crm2")
    s.path([(10,26),(28,18)], "met3")
    for x, y in ((14,20),(18,18),(22,16)): s.set(x, y, "met2"); s.set(x, y+1, "out")
    for x, y in ((9,14),(16,11),(17,11),(23,9)): s.set(x, y, "met2")
    return s
R = {}
for ad, f in (("tas", tas), ("demir", demir), ("celik", celik)):
    s = f()
    if ad == "celik": s.outline("out", lit="out_lit")
    s = golge(s); print(ad, s.check()); R[ad] = s
    s.save("/tmp/gz/i_%s.png" % ad, scale=3)
preview_sheet([(k, v) for k, v in R.items()], "/tmp/gz/ikon.png", scale=9)
