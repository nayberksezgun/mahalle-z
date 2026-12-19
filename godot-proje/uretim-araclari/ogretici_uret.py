import json, math, random
random.seed(7)
N=48; R2=N*2
src=json.load(open('/home/claude/proj/godot/veri/sessiz_vadi.json'))
nodes=[]; pick=[]; blocked=[]
def blk(x,z,r):
    blocked.append((x,z,r))
# kenar ağaç duvarı
x=1.4
while x<N-1:
    for z in (1.4,N-1.4):
        nodes.append(["tree",random.choice(["tree_8","tree_9","tree_2"]),round(x+random.uniform(-.3,.3),3),round(z+random.uniform(-.2,.2),3),round(random.uniform(0,6.28),3),round(random.uniform(1.0,1.25),3),6]); blk(x,z,0.9)
    x+=2.1
z=3.5
while z<N-3:
    for x2 in (1.4,N-1.4):
        nodes.append(["tree",random.choice(["tree_8","tree_9","tree_2"]),round(x2+random.uniform(-.2,.2),3),round(z+random.uniform(-.3,.3),3),round(random.uniform(0,6.28),3),round(random.uniform(1.0,1.25),3),6]); blk(x2,z,0.9)
    z+=2.1
# toplanabilir ağaçlar (odun)
for (x,z) in [(10,16),(13,19),(16,15),(11,22),(15,24),(8,19),(18,18),(12,12)]:
    nodes.append(["tree",random.choice(["tree_8","tree_9"]),x,z,round(random.uniform(0,6.28),3),1.05,6]); blk(x,z,0.7)
# kayalar
for (x,z,m) in [(34,15,"rock_0"),(38,18,"rock_1"),(36,22,"rock_0")]:
    nodes.append(["rock",m,x,z,round(random.uniform(0,6.28),3),1.1,6]); blk(x,z,0.8)
# hurda
for (x,z) in [(40,30),(8,34)]:
    nodes.append(["scrap","scrap",x,z,1.0,1.0,5]); blk(x,z,0.7)
# dal
for i,(x,z) in enumerate([(16,28),(18,31),(14,32),(20,27),(12,29),(17,35),(21,33),(13,36),(10,31),(15,38),(19,36),(11,34),(9,28),(22,30)]):
    pick.append(["dal","pickDal_%d"%(i%6),x,z,round(random.uniform(0,6.28),3),1.4])
# taş
for (x,z) in [(30,28),(33,31),(29,34),(35,29),(32,36),(37,33),(28,31),(34,26),(31,39)]:
    pick.append(["tas","pickTas",x,z,round(random.uniform(0,6.28),3),1.4])
# mantar / kutu
pick.append(["mantar","pickMantar_0",25,20,1.0,1.4]); pick.append(["mantar","pickMantar_0",27,18,2.0,1.4])
pick.append(["bosKonserve","pickKutu",38,39,0.5,1.4])
deco=[]
def dc(m,x,z,r=None,sc=1.0): deco.append([m,round(x,2),round(z,2),round(random.uniform(0,6.28) if r is None else r,3),sc])
# çit: kuzey zombi alanı, ortada geçit
x=12.0
while x<36.5:
    if not (21.5<x<26.5):
        dc("fenceSeg",x,17.0,0.0,1.0); blk(x,17.0,0.9)
    x+=2.0
# çimen tutamları
for i in range(110):
    x=random.uniform(3.5,N-3.5); z=random.uniform(3.5,N-3.5)
    if abs(x-24)<2.2 and z>30: continue
    dc("sprout",x,z,None,random.uniform(0.9,1.4))
# kütük, ölü ağaç, bank, meşaleler
for (x,z) in [(7,26),(41,24),(6,40),(43,36)]: dc("stump",x,z); blk(x,z,0.5)
for (x,z) in [(9,9),(40,10),(44,28)]:
    dc("deadTree",x,z,None,1.0); blk(x,z,0.6)
dc("bench",20.5,44.2,0.0,1.0); blk(20.5,44.2,0.9)
for (x,z) in [(21.5,31.5),(26.5,31.5),(21.5,17.5),(26.5,17.5),(21.5,23.5),(26.5,23.5)]:
    dc("torch",x,z,0.0,1.0); blk(x,z,0.3)
d={"seed":777,"key":6,"N":N,"R2":R2,"pc":{"x":24,"z":6},"start":{"x":24,"z":40},"crate":None,"sun":src["sun"],
 "nodes":nodes,"pickups":pick,"signs":[],"deco":deco,"pond":{"x":40,"z":42,"rx":2.6,"rz":2},"fires":[],"boats":[]}
json.dump(d,open('/home/claude/proj/godot/veri/ogretici.json','w'))
eng=bytearray(R2*R2)
for j in range(R2):
    for i in range(R2):
        cx=(i+.5)/2; cz=(j+.5)/2
        if cx<2.2 or cz<2.2 or cx>N-2.2 or cz>N-2.2: eng[j*R2+i]=1; continue
        for (x,z,r) in blocked:
            if (cx-x)**2+(cz-z)**2<r*r: eng[j*R2+i]=1;break
        if (cx-40)**2/ (2.4**2)+(cz-42)**2/(1.8**2)<1: eng[j*R2+i]=1
open('/home/claude/proj/godot/veri/ogretici_engel.bin','wb').write(bytes(eng))
open('/home/claude/proj/godot/veri/ogretici_deniz.bin','wb').write(bytes(R2*R2))
json.dump([],open('/home/claude/proj/godot/veri/ogretici_kamplar.json','w'))
json.dump([],open('/home/claude/proj/godot/veri/ogretici_npc.json','w'))
y=json.load(open('/home/claude/proj/godot/veri/yagma.json')); y2={k:v for k,v in y.items()}
y2['yerler']=[]
json.dump(y2,open('/home/claude/proj/godot/veri/ogretici_yagma.json','w'))
print(list(y.keys()))
