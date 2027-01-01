#!/usr/bin/env python3
"""Karantina kontrol noktası (açılış fikri): tabela, bariyer, kum torbası, askeri kamyon, kokpit panosu.
python3 kontrol_model.py <cikti.glb>"""
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from voxel_modeller import Voxel, hs, hexc, yaz_glb
import heli_esnaf as H
from heli_model import PAS, PAS2, cember
import numpy as np
from PIL import Image, ImageDraw, ImageFont
def _yaz(t,punto=12):
    f=ImageFont.truetype(H.FONT,punto); f.set_variation_by_axes([620]); w=int(f.getlength(t))+4
    im=Image.new('L',(w,punto*2),0); ImageDraw.Draw(im).text((2,2),t,font=f,fill=255)
    a=np.array(im)>105; y,x=np.where(a); return a[y.min():y.max()+1,x.min():x.max()+1]
H.yaz=_yaz
HAKI='#5d6238'; HAKI2='#4a4f2d'; DEM='#6f7477'

def pasli(c,s=3,e=.12):
    def f(i,j,k): return PAS if hs(i//2,j//2,k//2,s)<e else (PAS2 if hs(i,j,k,s+1)<e*.4 else c)
    return f

def tabela():
    v=Voxel(.1); f=Voxel(.04)
    for s in(-1,1):
        v.box(3.5*s-.1,0,-.1,3.5*s+.1,5.0,.1,pasli(DEM)); v.box(3.5*s-.3,0,-.3,3.5*s+.3,.25,.3,'#8b8d88')
        v.line((3.5*s,3.2,0),(2.6*s,4.9,0),DEM)
    for y in(3.35,4.9): v.box(-3.5,y,-.1,3.5,y+.1,.1,pasli(DEM,5))
    H.tabela(f,'KARANTİNA BÖLGESİ',0,4.18,.14,1,'#e6dfc6','#1d1d1f',None,'#a82a22',16,6,.03,satir=('GİRİŞ YASAK',19,'#b3261e'))
    return v,f
def bariyer():
    v=Voxel(.05)
    for i in range(0,84):
        c='#b8392e' if (i//9)%2 else '#ddd6c2'
        for a in(0,1,2):
            for b in(0,1): v.put(-2.1+i*.05,a*.05,b*.05,c if hs(i//2,a,b)>.07 else PAS,.06)
    return v
def direk():
    v=Voxel(.05); v.box(-.2,0,-.2,.2,.1,.2,'#8b8d88'); v.box(-.12,.1,-.12,.12,1.05,.12,pasli('#c9a63a',4)); v.box(-.3,.35,-.15,-.12,.75,.15,pasli('#54575a',4)); v.box(-.06,1.05,-.06,.06,1.12,.06,'#3a3a3a'); return v
def lamba(): v=Voxel(.05); v.box(-.1,0,-.1,.1,.2,.1,'#ff4030',0); return v
def kum():
    v=Voxel(.05); n=0
    for j,(a,b) in enumerate(((-1.35,5),(-1.1,4),(-.85,3))):
        for q in range(b):
            x=a+q*.55; z=(hs(q,j,3)-.5)*.08; c=['#9a8a63','#8c7c57','#a3946d'][(q+j)%3]
            for i in range(-5,6):
                for k in range(-4,5):
                    for y in range(0,5):
                        if (abs(i)/5.6)**4+(abs(k)/4.6)**4+((y-2)/2.9)**4<=1: v.put(x+i*.05,j*.23+y*.05,z+k*.05,c if abs(i)!=5 else '#6f6244',.05)
    return v
def kamyon():
    v=Voxel(.1); t=pasli(HAKI,7,.1)
    v.box(-2.9,.55,-.95,2.7,.75,.95,'#33352a')
    # kabin
    v.box(1.3,.7,-1.0,2.1,2.3,1.0,t); v.box(2.1,.7,-.9,2.9,1.45,.9,t); v.box(2.9,.7,-.7,3.0,1.3,.7,'#2b2d22')
    for q in range(6): v.box(2.95,.75,-.6+q*.22,3.02,1.25,-.5+q*.22,HAKI2)
    v.box(2.05,1.55,-.85,2.12,2.15,-.05,'#2b3a42'); v.box(2.05,1.55,.1,2.12,2.15,.85,'#9fb4b8')
    for s in(-1,1):
        v.box(1.5,1.55,s*1.0-.02,1.95,2.1,s*1.0+.02,'#26323a'); v.box(2.9,.95,s*.75-.12,3.05,1.2,s*.75+.12,'#d9cf9a' if s>0 else '#2a2a28')
    v.box(2.9,.5,-1.0,3.1,.7,1.0,'#3a3c30')
    # kasa ve yırtık branda
    v.box(-2.9,.75,-1.0,1.2,1.3,1.0,t); v.erase(-2.8,.85,-.9,1.1,1.4,.9)
    for i in range(-29,12):
        for a in range(0,33):
            th=math.pi*a/32; z=math.cos(th)*1.0; y=1.3+math.sin(th)**.6*1.25
            kemer=i in(-29,-19,-9,1,11)
            if kemer: v.put(i*.1,y,z,'#3a3c30')
            elif hs(i//5,a//6,2)>.24: v.put(i*.1,y,z,'#6c6e4a' if (i//5+a//6)%2 else '#62643f',.05)
    for x in(-2.2,-1.2,2.3):
        for s in(-.9,.8): cember(v,x,.45,s,.45,gen=2)
    for p in((-.5,),(0,)): v.box(-.6+p[0],1.5,1.0,-.3+p[0],1.6,1.03,'#d8d3c0')
    return v
def pano():
    """kokpit panosu: bakan +z'de, üstte dört köşe cam çerçevesi"""
    v=Voxel(.02); g=lambda i,j,k:'#7a4422' if hs(i//3,j//3,1,2)<.06 else '#3c4146'
    v.box(-.62,-.46,-.05,.62,.14,.05,g); v.box(-.66,.14,-.14,.66,.19,.09,'#25282b')
    for x,y,r in((-.35,-.1,.2),(.1,-.1,.2),(-.35,-.38,.0),(.46,0,.1),(.46,-.24,.1)):
        n=int(r/.02)
        for a in range(-n,n+1):
            for b in range(-n,n+1):
                d=math.hypot(a,b)
                if n and d<=n+.3:
                    th=math.atan2(b,a); tik=abs((th*6/math.pi+.0)%1)<.16 or abs((th*6/math.pi)%1)>.84
                    if d>n-1.2: v.put(x+a*.02,y+b*.02,.06,'#a9adb0'); v.put(x+a*.02,y+b*.02,.08,'#8a8f92')
                    else: v.put(x+a*.02,y+b*.02,.05,'#e8e2c8' if tik and d>n-(4 if n>6 else 3) else('#b8392e' if n>6 and d>n-3 and -.5<th<.6 else '#14171a'),0)
    for q in range(7):
        x=-.5+q*.15; v.box(x,-.42,.05,x+.04,-.38,.09,['#b8392e','#c9a63a','#8a8f92'][q%3]); 
    # dizel bant, iliştirilmiş not
    v.box(.28,-.42,.05,.56,-.38,.07,'#9a9a92'); v.box(-.12,-.45,.05,-.06,-.3,.07,'#9a9a92')
    return v
def cerceve():
    v=Voxel(.04)
    for s in(-1,1): v.line((.66*s,.15,-.1),(.52*s,1.25,.1),'#4a4f54',1); 
    v.line((0,.15,-.14),(0,1.25,.0),'#4a4f54'); v.box(-.7,1.2,-.1,.7,1.45,.3,'#2f3337')
    return v
def ibre():
    v=Voxel(.01); v.box(-.01,-.03,0,.01,.14,.01,'#ffb03a',0); v.box(-.02,-.02,0,.02,.02,.02,'#c9cdd0',0); return v
def isikcik(): v=Voxel(.02); v.box(-.03,-.03,0,.03,.03,.03,'#ff3626',0); return v

a,b=tabela()
M={'knTabela':a,'knTabelaY':b,'knBariyer':bariyer(),'knDirek':direk(),'knLamba':lamba(),'knKum':kum(),'knKamyon':kamyon(),'knPano':pano(),'knCerceve':cerceve(),'knIbre':ibre(),'knIsik':isikcik()}
e=Voxel.mesh; Voxel.mesh=lambda s,ground=False:e(s,False)
yaz_glb(M,sys.argv[1])
