import sys; sys.path.insert(0, "/root/.claude/skills/synced/1021bd4f-296c-49d2-bf8c-bb02848199ef_b84c4fa4-877d-478f-96c8-37b08517da43/pixel-sprite/scripts")
from sprite_kit import Sprite, load_palette, preview_sheet
PAL = load_palette("/root/.claude/skills/synced/1021bd4f-296c-49d2-bf8c-bb02848199ef_b84c4fa4-877d-478f-96c8-37b08517da43/pixel-sprite/references/palettes/mahalle-z.json")
def golge(s):
    g = Sprite(32, 32, PAL); bb = s.bbox()
    g.ellipse((bb[0]+bb[2])/2, bb[3], (bb[2]-bb[0])/2-1, 1.6, "shadow", fill=True); g.paste(s); return g
def bicak():
    s = Sprite(32, 32, PAL)
    # namlu: sırtı düz, ağzı kavisli
    s.polygon([(13,17),(24,6),(28,4),(27,9),(17,20)], "met2")
    s.polygon([(15,19),(26,8),(28,4),(27,10),(17,21)], "met3")
    s.path([(13,16),(24,5),(28,3)], "met1"); s.path([(17,19),(26,9),(27,6)], "crm3")
    s.set(20,12,"met1"); s.set(21,13,"met1"); s.set(18,17,"rst2"); s.set(19,16,"rst2"); s.set(23,9,"met1")
    # balçak
    s.stroke([(11,15),(18,22)], 3, lambda st,u: "met1" if u>0 else "met2")
    # sap: ahşap, perçinli
    s.stroke([(13,19),(5,27)], 5, lambda st,u: "wd0" if u>.5 else ("wd3" if u<-.5 else ("wd1" if int(st)%3==0 else "wd2")))
    for p in ((11,21),(8,24)): s.set(*p,"met3")
    s.outline("out", lit="out_lit"); return golge(s)
b = bicak(); print(b.check()); b.save("/tmp/gz/i_bicak.png", scale=3); preview_sheet([("bicak", b)], "/tmp/gz/ikon.png", scale=9)
