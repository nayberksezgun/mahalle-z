from PIL import Image, ImageDraw, ImageFont
V='/home/claude/mahalle-z/godot-proje/varliklar/'; f=lambda n:ImageFont.truetype(V+'font/Rubik.ttf',n)
AD=['Dalgıç çanı','Kabloyu izle','Kayıp dalgıç','B-7 kafesleri','Su altı kapağı']
def etiket(d,x,y,i,sag=True,n=22):
    t=AD[i]; w=d.textlength(t,font=f(n)); r=n*.8; d.ellipse((x-r,y-r,x+r,y+r),fill='#f0b43c',outline='#1a1408',width=2); d.text((x,y),str(i+1),font=f(n),fill='#1a1408',anchor='mm')
    a=x+r+6 if sag else x-r-6-w-14; d.rounded_rectangle((a,y-r,a+w+14,y+r),6,fill=(8,14,18)); d.text((a+7,y),t,font=f(n),fill='#f4ecd8',anchor='lm')
def hud(im,hava,der,gorev):
    d=ImageDraw.Draw(im,'RGBA'); W,H=im.size; k=W/390
    d.rounded_rectangle((14*k,16*k,176*k,64*k),8*k,fill=(8,14,18,170)); d.text((24*k,30*k),'HAVA',font=f(int(12*k)),fill='#cfe8ea',anchor='lm'); d.text((166*k,30*k),'%d m'%der,font=f(int(12*k)),fill='#f0b43c',anchor='rm')
    for i in range(12): d.rectangle(((24+i*12)*k,42*k,(24+i*12+9)*k,54*k),fill=('#5ad0dc' if hava>.3 else '#e0563c') if i<hava*12 else (40,56,62,220))
    t=gorev; w=d.textlength(t,font=f(int(13*k))); d.rounded_rectangle((14*k,72*k,30*k+w+10*k,98*k),8*k,fill=(8,14,18,170)); d.text((26*k,85*k),t,font=f(int(13*k)),fill='#f4ecd8',anchor='lm')
    d.ellipse((26*k,H-140*k,126*k,H-40*k),outline=(230,240,240,110),width=int(2*k),fill=(8,14,18,70)); d.ellipse((70*k,H-108*k,110*k,H-68*k),fill=(220,232,232,150))
    for x,y,r,p in((338,92,34,'act.png'),(268,64,24,'hand.png')):
        d.ellipse(((x-r)*k,H-(y+r)*k,(x+r)*k,H-(y-r)*k),fill=(8,14,18,150),outline=(230,240,240,120),width=int(2*k)); q=Image.open(V+'arayuz/'+p).convert('RGBA'); n=int(r*1.25*k); q.thumbnail((n,n)); im.paste(q,(int(x*k-q.width/2),int(H-y*k-q.height/2)),q)
    return im
G=['Dalgıç çanına gir','Kayıp dalgıcı bul','Kafesleri kontrol et','Kapağı aç']; HV=[.92,.6,.75,.25]
def serit(L,ad,bas,der):
    w,h=480,1000; o=Image.new('RGB',(4*w+5*20,h+90),'#0b1216'); d=ImageDraw.Draw(o); d.text((22,36),bas,font=f(30),fill='#f4ecd8',anchor='lm')
    for i,m in enumerate(L): o.paste(hud(m.convert('RGB').resize((w,h),0 if ad[0]=='2' else 1),HV[i],der[i],G[i]),(20+i*(w+20),70))
    o.save('/tmp/yan/%s.png'%ad)
# 1: üstten
U=[Image.open('/tmp/yan/u%d.png'%i) for i in range(4)]; w0,h0=U[0].size; print(w0,h0)
serit(U,'1-ustten-telefon','1) ÜSTTEN: oyunun şimdiki görünüşü',[14,26,38,52])
g=Image.open('/tmp/gz/ust_genel.png').convert('RGB'); d=ImageDraw.Draw(g); py=lambda z:1050+(z-57)*16.33; px=lambda x:450+(x-24)*17.8
for i,x,z,s in((0,14.6,92.8,1),(1,30.5,80.2,1),(2,31.4,61.4,1),(3,18.5,56.4,1),(4,30,3.2,1)): etiket(d,px(x),py(z),i,s,20)
g.crop((0,70,900,2000)).save('/tmp/yan/1-ustten-harita.png')
# 2: karşıdan
g=Image.open('/tmp/yan/genel.png').convert('RGB'); P=20; L=[]
for x,y in((23.8,14.5),(58.4,28.75),(54,46),(82.4,62.5)):
    a,b=int(x*P)-96,int((y+14)*P)-276; q=Image.new('RGB',(192,400)); q.paste(g.crop((a,b,a+192,b+400)),(0,0)); L.append(q)
serit(L,'2-karsidan-telefon','2) KARŞIDAN: iki boyutlu',[14,28,46,62])
d=ImageDraw.Draw(g)
for i,x,y,s in((0,30.6,12.2,1),(1,40,19,1),(2,56,25,1),(3,45,41.4,1),(4,79,56.2,1)): etiket(d,x*P,(y+14)*P,i,s,24)
g.save('/tmp/yan/2-karsidan-harita.png')
