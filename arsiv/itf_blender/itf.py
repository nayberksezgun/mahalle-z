import bpy, bmesh, math
from mathutils import Vector

def hexc(h):
    h=h.lstrip('#'); c=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return (c[0],c[1],c[2],1)

TEN0=(0.851,0.6431,0.4784); SAC0=(0.102,0.0784,0.0627)

def build(name, shapes):
    me=bpy.data.meshes.new(name); ob=bpy.data.objects.new(name,me)
    bpy.context.collection.objects.link(ob)
    bm=bmesh.new(); col=bm.loops.layers.color.new("Col")
    for s in shapes:
        cx,cy,cz=s['c']; sx,sy,sz=s['s']; tb=s.get('tb',1.0); tt=s.get('tt',1.0)
        before=set(bm.faces)
        g=bmesh.ops.create_cube(bm,size=1.0)
        vs=g['verts']
        for v in vs:
            t=v.co.z+0.5   # 0 alt 1 üst (blender z = gltf y)
            k=tb+(tt-tb)*t
            v.co=Vector((v.co.x*sx*k, v.co.y*sz*k, v.co.z*sy))
            # gltf (x,y,z) -> blender (x,-z,y)
            v.co+=Vector((cx,-cz,cy))
        edges=list({e for v in vs for e in v.link_edges})
        b=s.get('bev',0.025)
        if b>0:
            bmesh.ops.bevel(bm,geom=edges,offset=b,segments=1,affect='EDGES')
        faces=set(bm.faces)-before
        for f in faces:
            f.material_index=s.get('m',0)
            for l in f.loops: l[col]=hexc(s['col']) if isinstance(s['col'],str) else (tuple(s['col'])+(1,))[:4]
    bm.to_mesh(me); bm.free()
    print([a.name for a in me.color_attributes]) if name=='m_itf_leg' else None
    me.color_attributes.active_color=me.color_attributes['Col']
    me.color_attributes.render_color_index=list(me.color_attributes.keys()).index('Col')
    me.polygons.foreach_set('use_smooth',[False]*len(me.polygons))
    mats=[bpy.data.materials.get('mA') or bpy.data.materials.new('mA'), bpy.data.materials.get('mB') or bpy.data.materials.new('mB')]
    for m in mats: m.use_nodes=True
    for m in mats: me.materials.append(m)
    return ob

JK='#d2bb92'; JK2='#a88f66'; STR='#d6e02e'; GRY='#a9a9a0'; PANT='#4a4a46'; BOOT='#6a5038'; GLV='#7a644a'; PACK='#5b5a3c'; STRAP='#3a3a2e'
SKIN=TEN0; HAIR=SAC0

# --- bacak: pivot kalça (0,0,0), aşağı -0.88
leg=[dict(c=(0,-0.40,0),s=(0.21,0.78,0.22),tb=0.92,tt=1.0,col=PANT),
     dict(c=(0,-0.52,0.115),s=(0.20,0.14,0.04),col='#3a3a38',bev=0.01),
     dict(c=(0,-0.80,0.03),s=(0.235,0.17,0.31),tb=1.0,tt=0.9,col=BOOT),
     dict(c=(0,-0.865,0.03),s=(0.245,0.04,0.33),col='#2a1f16',bev=0.01)]
# --- kol: pivot omuz, aşağı -0.78
arm=[dict(c=(0,-0.29,0),s=(0.19,0.58,0.20),tb=0.92,tt=1.0,col=JK),
     dict(c=(0,-0.22,0),s=(0.205,0.07,0.215),col=STR,bev=0.008),
     dict(c=(0,-0.22,0),s=(0.21,0.025,0.22),col=GRY,bev=0.005),
     dict(c=(0,-0.575,0),s=(0.2,0.05,0.21),col=JK2),
     dict(c=(0,-0.69,0.01),s=(0.165,0.17,0.19),tb=0.9,tt=1.0,col=GLV),
     dict(c=(0,-0.62,0.0),s=(0.19,0.04,0.2),col='#2a2a28',bev=0.005)]
# --- gövde: mutlak (0.88..1.48)
tor=[dict(c=(0,1.18,0),s=(0.50,0.62,0.29),tb=0.96,tt=1.0,col=JK),
     dict(c=(0,0.93,0),s=(0.52,0.07,0.31),col=STR,bev=0.008),
     dict(c=(0,0.93,0),s=(0.525,0.025,0.315),col=GRY,bev=0.004),
     dict(c=(0,1.12,0),s=(0.515,0.06,0.30),col=STR,bev=0.008),
     dict(c=(0,1.12,0),s=(0.52,0.022,0.305),col=GRY,bev=0.004),
     dict(c=(0,1.40,0.0),s=(0.30,0.10,0.26),col=JK2),                       # yaka
     dict(c=(0,1.18,0.148),s=(0.05,0.60,0.02),col='#2a2a28',bev=0.004),     # fermuar
     dict(c=(-0.13,1.00,0.16),s=(0.15,0.11,0.05),col=JK2),                  # cep
     dict(c=(0.13,1.00,0.16),s=(0.15,0.11,0.05),col=JK2),
     dict(c=(0,1.14,-0.22),s=(0.36,0.46,0.17),col=PACK,bev=0.03),           # sırt çantası
     dict(c=(0,1.30,-0.22),s=(0.30,0.10,0.18),col='#4a4a30',bev=0.02),
     dict(c=(-0.17,1.20,0.0),s=(0.05,0.50,0.31),col=STRAP,bev=0.006),       # askılar
     dict(c=(0.17,1.20,0.0),s=(0.05,0.50,0.31),col=STRAP,bev=0.006),
     dict(c=(0,1.30,0.152),s=(0.34,0.035,0.02),col=STRAP,bev=0.004),
     dict(c=(0,0.90,0.0),s=(0.53,0.06,0.32),col='#3a3a2e',bev=0.006)]       # kemer
# --- kafa: pivot boyun; 0..0.31 yukarı. yüzey0=saç/sakal, yüzey1=ten+yüz
head=[dict(c=(0,0.16,0),s=(0.25,0.28,0.25),tb=0.9,tt=1.0,col=SKIN,m=1,bev=0.035),
      dict(c=(0,0.02,0),s=(0.13,0.07,0.13),col=SKIN,m=1,bev=0.01),
      dict(c=(0,0.265,-0.01),s=(0.27,0.10,0.27),col=HAIR,m=0,bev=0.03),     # saç
      dict(c=(0,0.30,0.03),s=(0.22,0.06,0.20),col=HAIR,m=0,bev=0.02),
      dict(c=(0,0.09,0.105),s=(0.20,0.10,0.07),col=HAIR,m=0,bev=0.02),      # sakal
      dict(c=(0,0.06,0.04),s=(0.24,0.12,0.18),col=HAIR,m=0,bev=0.02),
      dict(c=(-0.055,0.185,0.125),s=(0.045,0.03,0.02),col='#1a1410',m=1,bev=0.004),
      dict(c=(0.055,0.185,0.125),s=(0.045,0.03,0.02),col='#1a1410',m=1,bev=0.004),
      dict(c=(-0.055,0.222,0.125),s=(0.065,0.02,0.02),col='#2a1c14',m=1,bev=0.004),
      dict(c=(0.055,0.222,0.125),s=(0.065,0.02,0.02),col='#2a1c14',m=1,bev=0.004),
      dict(c=(0,0.14,0.14),s=(0.04,0.07,0.04),col=(0.72,0.52,0.38,1),m=1,bev=0.008),
      dict(c=(0,0.118,0.125),s=(0.07,0.015,0.02),col='#6a3a30',m=1,bev=0.003)]
for nm,sh in [('leg',leg),('torso',tor),('arm',arm),('head',head)]:
    build('m_itf_'+nm,sh); build('f_itf_'+nm,sh)

import json, struct, numpy as np
def write_glb(objs, path):
    bin_=bytearray(); bvs=[]; accs=[]; meshes=[]; nodes=[]
    def add(arr, target, ctype, typ, mn=None, mx=None, norm=False):
        off=len(bin_); bin_.extend(arr.tobytes())
        while len(bin_)%4: bin_.append(0)
        bvs.append({"buffer":0,"byteOffset":off,"byteLength":arr.nbytes,"target":target})
        a={"bufferView":len(bvs)-1,"componentType":ctype,"count":len(arr),"type":typ}
        if mn is not None: a["min"]=mn; a["max"]=mx
        if norm: a["normalized"]=True
        accs.append(a); return len(accs)-1
    for ob in objs:
        me=ob.data; me.calc_loop_triangles()
        col=me.color_attributes['Col']
        prims=[]
        for mi in range(max(1,len(me.materials))):
            P=[];N=[];C=[]
            for t in me.loop_triangles:
                if me.polygons[t.polygon_index].material_index!=mi: continue
                nrm=me.polygons[t.polygon_index].normal
                for li,vi in zip(t.loops,t.vertices):
                    v=me.vertices[vi].co; P.append((v.x,v.z,-v.y)); N.append((nrm.x,nrm.z,-nrm.y))
                    c=col.data[li].color; C.append([round(c[0]*255),round(c[1]*255),round(c[2]*255),255])
            if not P: continue
            P=np.array(P,dtype='<f4'); N=np.array(N,dtype='<f4'); C=np.array(C,dtype='u1')
            pa=add(P,34962,5126,"VEC3",P.min(0).tolist(),P.max(0).tolist()); na=add(N,34962,5126,"VEC3"); ca=add(C,34962,5121,"VEC4",norm=True)
            prims.append({"attributes":{"POSITION":pa,"NORMAL":na,"COLOR_0":ca},"material":0})
        meshes.append({"name":ob.name,"primitives":prims}); nodes.append({"name":ob.name,"mesh":len(meshes)-1})
    j={"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":list(range(len(nodes)))}],"nodes":nodes,"meshes":meshes,
       "materials":[{"name":"mz_flat","pbrMetallicRoughness":{"baseColorFactor":[1,1,1,1],"metallicFactor":0,"roughnessFactor":1},"doubleSided":True}],
       "accessors":accs,"bufferViews":bvs,"buffers":[{"byteLength":len(bin_)}]}
    js=json.dumps(j).encode(); js+=b' '*((4-len(js)%4)%4)
    out=b'glTF'+struct.pack('<II',2,12+8+len(js)+8+len(bin_))+struct.pack('<I',len(js))+b'JSON'+js+struct.pack('<I',len(bin_))+b'BIN\x00'+bytes(bin_)
    open(path,'wb').write(out)
write_glb([o for o in bpy.data.objects if o.type=='MESH'],'/home/claude/blend/karakter2.glb')
print('ok')
