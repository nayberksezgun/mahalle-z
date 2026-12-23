#!/usr/bin/env python3
"""Oyuncu kıyafetleri -> varliklar/kiyafet/*.glb  (hepsi aynı iskelet; karakter.gd bölge bölge takar)
bas_<meslek>_<e|k>   yüz + yan/arka saç (şapkanın altında da görünür)
sac_<meslek>_<e|k>   tepe saçı (şapka takılınca gizlenir)
sapka_<meslek>_<e|k> meslek şapkası   kask_1..3 bulunan başlıklar
ust_*  gövde + kollar   el_0..3 eller/eldiven   pan_*_a/_b pantolon (üst/alt)   ayak_0..3
Kullanım: python3 kiyafet_uret.py [ad süzgeci]"""
import sys
from parca import *
CIK=os.path.join(KOK,'varliklar','kiyafet'); os.makedirs(CIK,exist_ok=True); SUZ=sys.argv[1] if len(sys.argv)>1 else ''
def yaz_(ad,P,olcek=.8):
    if SUZ in ad: yaz(P,os.path.join(CIK,ad+'.glb'),olcek,ad)
hx=lambda h:np.array([int(h[i:i+2],16) for i in (1,3,5)])/255
kod=lambda c:'#'+''.join('%02x'%int(np.clip(q,0,1)*255) for q in c)
rnd=np.random.default_rng(4); GR=rnd.random((400,400))
def gur(s,b=.018): return GR[np.floor(s.X/b).astype(int)%400,np.floor(s.Y/b).astype(int)%400]
LUM=np.array([.3,.59,.11])
def ton(s,m,renk,k=.8,orta=None):   # bölgeyi kendi gölgesini koruyarak boya
    L=s.im@LUM; o=np.median(L[m]) if orta is None else orta; f=np.clip(1+(L/max(o,.02)-1)*k,.45,1.45); s.im[m]=np.clip(hx(renk)[None]*f[m][:,None],0,1)
def temiz(m,sert=.5,ek=4):          # arka resmin stüdyo zeminini at (bacak arası, omuz kenarı beyazlığı)
    g=m.im; m.bg=((g.min(-1)>sert)&(g.max(-1)-g.min(-1)<.12)&m.arka)|((g.min(-1)>.72)&(g.max(-1)-g.min(-1)<.08)&~m.arka); return m.zemin_doldur(ek)
KOLD=lambda m:(np.stack([abs(m.X),m.Y],-1)-OM)@KY/KU
TEN='#d6a382'
CENE={'itfaiyeci_e':.262,'itfaiyeci_k':.262,'doktor_e':.258,'doktor_k':.254,'insaat_e':.252,'insaat_k':.263,'asker_e':.258,'asker_k':.263,'ciftci_e':.258,'ciftci_k':.266,'issiz_e':.272,'issiz_k':.263}   # çenenin alt ucu
YUZ={ # dosya: (şapka kesim y, saç rengi, açık saç rengi, saç biçimi)
 'itfaiyeci_e':(.381,'#35231a','#432d21','kisa'),'itfaiyeci_k':(.381,'#3d271c','#4c3224','kuyruk'),'doktor_e':(.393,'#3b271c','#4a3224','kisa'),'doktor_k':(.393,'#38241b','#463024','kuyruk'),
 'insaat_e':(.374,'#33241b','#413024','kisa'),'insaat_k':(.379,'#4a2f20','#5a3b29','kuyruk'),'asker_e':(.381,'#3a2c22','#48382b','asker'),'asker_k':(.381,'#2a221f','#38302b','kuyruk'),
 'ciftci_e':(.392,'#48301f','#573c28','kisa'),'ciftci_k':(.392,'#2b221e','#39302a','orgu'),'issiz_e':(.385,'#292524','#37322f','daginik'),'issiz_k':(.398,'#262221','#332e2c','kisa_k')}
def renkte(m): 
    uv=m.T[:,:,6:8].mean(1); H,W=m.im.shape[:2]; return m.im[np.clip((uv[:,1]*H).astype(int),0,H-1),np.clip((uv[:,0]*W).astype(int),0,W-1)]
def bas(f):
    ky,S,S2,bic=YUZ[f]; kad=f.endswith('_k'); m=M(f); on=~m.arka
    r=m.im; ck=on&(abs(m.X)<.08)&(m.Y>.33)&(m.Y<.372)&(r[...,0]>.55)&(r[...,0]>r[...,2]*1.2); ten=kod(np.percentile(r[ck],70,0))
    # çene kayışı, bone, kask yeşili yüzde kalmasın
    ys=on&(r[...,1]>=r[...,0]*.93)&(r[...,1]>r[...,2]*1.12)&(m.Y<ky+.01)&(m.Y>.24)
    if f.startswith('asker'): ys=nd.binary_dilation(ys,iterations=3)&on&(m.Y<ky+.01); r[ys&(m.Y<.335)]=hx('#6f5544' if not kad else ten)*.96; r[ys&(m.Y>=.335)]=hx(S)
    yk=on&(m.Y<.30)&(m.Y>.23)&(abs(m.X)<.10); kt=(r[...,0]>r[...,2]*1.12)&((r[...,0]>.45)|(r.max(-1)<.42))&(r[...,0]-r[...,2]<.42); r[yk&~kt]=hx(S if not kad else ten)*.8   # yaka rengi çeneye sızmasın
    mv=on&((r[...,2]>r[...,0]+.06)|((f.startswith('itf'))&(r[...,0]>.55)&(r[...,1]<.3))|((f.startswith('ins'))&(r[...,0]>.6)&(r[...,2]<.25)))&(m.Y<ky+.02); r[mv]=hx(S)
    if f=='issiz_e': b=on&(m.Y<.36)&(m.Y>.24)&(r[...,2]>r[...,0]+.012); r[nd.binary_dilation(b,iterations=2)&on&(m.Y<.36)&(abs(m.X)>.055)]=hx(S)
    yc=CENE[f]; P=m.T[:,:,:3].mean(1); m.T=m.T[(m.T[:,:,6].mean(1)<.5)&(abs(P[:,0])<.115)&(P[:,1]>yc-.02)&(P[:,2]>-.07)]
    m.kes([0,1,0],ky).kes([0,0,-1],.035).kes([0,-1,0],-yc); U=m.kop(); U.T=m.T[m.T[:,:,1].mean(1)>=.318]; A=m.kop(); A.T=m.T[m.T[:,:,1].mean(1)<.318]; e=.078 if kad else .074
    A.kes([1,0,0],e).kes([-1,0,0],e).kes([0,0,-1],-.012); m.T=np.concatenate([U.T,A.T])
    V=m.T[:,:,:3].reshape(-1,3); s=(V[:,1]>.345)&(abs(V[:,0])<.05)&(V[:,2]>.05); zf=float(np.percentile(V[s][:,2],35)); w=float(np.clip(np.percentile(abs(V[V[:,1]>.35][:,0]),93),.086,.101)); zb=-.106
    y0=.398; H='Head'
    alt=[(-w+.008,.305,zb+.012,w-.008,min(ky+.012,.394),.022,ten,H)]                                   # kafa içi
    alt+=[(-w-.002,.352,zb,-w+.014,y0,-.012,S,H),(w-.014,.352,zb,w+.002,y0,-.012,S,H),(-w+.004,.330 if not kad else .312,zb-.006,w-.004,y0,zb+.022,S,H),
          (-w-.001,.372,-.012,-w+.012,y0,.030,S,H),(w-.012,.372,-.012,w+.001,y0,.030,S,H)]
    alt+=[(-.052,.20,-.055,.052,.335,.034,kod(hx(ten)*.93),'Neck')]
    if not kad: alt+=[(-w+.006,.318,zb+.004,w-.006,.335,-.03,S2,H)]
    if kad:
        alt+=[(-w-.003,.322,-.10,-w+.012,.372,-.030,S,H),(w-.012,.322,-.10,w+.003,.372,-.030,S,H)]
        if bic=='kuyruk': alt+=[(-.026,.335,zb-.034,.026,.375,zb-.004,'#7a2f2f',H),(-.034,.285,zb-.046,.034,.345,zb-.006,S,H),(-.028,.215,zb-.042,.028,.290,zb-.004,S2,H),(-.018,.165,zb-.034,.018,.220,zb-.004,S,H)]
        if bic=='orgu':
            for q in (-1,1): alt+=[tuple([min(q*.080,q*.112),.300,.0,max(q*.080,q*.112),.345,.040,S,H]),tuple([min(q*.086,q*.118),.262,.018,max(q*.086,q*.118),.302,.056,S2,H]),tuple([min(q*.084,q*.112),.225,.030,max(q*.084,q*.112),.262,.066,S,H]),tuple([min(q*.088,q*.108),.212,.036,max(q*.088,q*.108),.226,.060,'#b0423a',H])]
        if bic=='kisa_k': alt+=[(-w-.006,.300,-.09,-w+.012,.40,.020,S2,H),(w-.012,.300,-.09,w+.006,.40,.020,S2,H)]
    if bic=='daginik': alt+=[(-w-.012,.345,-.06,-w,.392,.010,S2,H),(w,.352,-.05,w+.012,.396,.014,S2,H),(-.07,.312,zb-.014,-.02,.36,zb,S2,H),(.0,.318,zb-.012,.06,.37,zb,S,H)]
    # tepe
    t0=ky-.002; u=[(-w+.012,ky-.004,.0,w-.012,ky+.040,zf-.001,ten,H),(-w-.003,y0-.004,zb-.002,w+.003,.462,zf-.030,S,H),(-w+.004,.460,zb+.010,w-.004,.480,zf-.016,S2,H),(-w+.022,.478,zb+.030,w-.022,.492,zf-.04,S,H)]
    if bic=='asker': u+=[(-w+.006,.432,zf-.034,w-.006,.466,zf+.004,S2,H)]
    elif bic in('kisa','daginik'): u+=[(-w+.002,.418,zf-.034,-.050,.464,zf+.013,S,H),(-.052,.430,zf-.034,.014,.470,zf+.018,S2,H),(.012,.422,zf-.034,w-.002,.464,zf+.012,S,H),(-w+.002,ky,zf-.034,-w+.018,.424,zf+.006,S,H),(w-.018,ky,zf-.034,w-.002,.424,zf+.006,S,H),(.018,.468,.02,.062,.498,zf,S2,H),(-.036,.470,.03,.022,.488,zf+.008,S,H)]
    else: u+=[(-w-.001,.408,zf-.036,-.012,.466,zf+.014,S,H),(-.014,.428,zf-.036,.034,.470,zf+.017,S2,H),(.032,.412,zf-.036,w+.001,.466,zf+.013,S,H),(-w-.001,ky-.02,zf-.036,-w+.017,.412,zf+.008,S2,H),(w-.017,ky-.02,zf-.036,w+.001,.414,zf+.008,S2,H)]
    if bic=='daginik': u+=[(-.082,.476,-.05,-.03,.506,.02,S2,H),(.03,.480,-.08,.08,.510,-.01,S,H),(-w-.012,.42,-.05,-w,.462,.03,S2,H),(w,.43,-.06,w+.012,.47,.01,S2,H)]
    m.T[:,:,8:]=0; m.T[:,:,8+KEM.index('Head')]=1   # yüz, saç ve şapka birlikte dönsün
    yaz_('bas_'+f,[m,kutular(alt,3,.0125,.16)],1.0); yaz_('sac_'+f,[kutular(u,5,.0125,.16)])
    print('   ',f,'ten',ten,'zf %.3f w %.3f'%(zf,w)); return ten
def sapka(f,k,ad,alt,boya=None,buyut=1.04,dy=0.0):
    m=temiz(M(f),.62,2)
    if boya: boya(m)
    c=renkte(m); P=m.T[:,:,:3].mean(1); koyu=c.max(1)<.36; ten=(c[:,0]>.5)&(c[:,0]>c[:,2]*1.2)&(c[:,1]>.36)&(c[:,2]>.28); ic=(abs(P[:,0])<.106)&(P[:,2]>-.113)&(koyu|ten|(P[:,2]>.02))
    m.T=m.T[(P[:,1]>k-.012)|((P[:,1]>alt-.01)&~ic)]; m.kes([0,-1,0],-alt)
    if f.startswith('itf'):   # ön yüzdeki arma arkaya ve tepeye yansımasın
        c=renkte(m); a=(m.T[:,:,2].mean(1)<.055)&(c[:,1]>.42); k=np.where(~a&(c[:,0]>.55)&(c[:,1]<.3)&(m.T[:,:,2].mean(1)<.02))[0][0]; m.T[a,:,6:8]=m.T[k,:,6:8].mean(0)
    m.T[:,:,0]*=buyut; m.T[:,:,2]=-.008+(m.T[:,:,2]+.008)*buyut; m.T[:,:,1]+=dy; m.T[:,:,8:]=0; m.T[:,:,8+KEM.index('Head')]=1; yaz_(ad,[m],.9)
def ust(f,alt,ad,boya=None,sert=.5,ek=4,sec=None,yaz=True,bogaz=.322):
    m=temiz(M(f),sert,ek) if sert else M(f).zemin_doldur(1)
    if boya: boya(m)
    c=renkte(m); P=m.T[:,:,:3].mean(1); W=m.T[:,:,8:].mean(1); basi=(abs(P[:,0])<.112)&(((P[:,1]>.335)&(W[:,3]+W[:,4]>.5))|((P[:,1]>.27)&(c[:,0]>c[:,2]*1.25)&(abs(P[:,0])<.09)&(P[:,2]>.03)&(c.max(1)>(.0 if sec is None else sec))))
    m.T=m.T[~(basi|((P[:,1]>bogaz)&(abs(P[:,0])<.118)&(W[:,5:13].sum(1)<.98)))]; W=m.T[:,:,8:].mean(1); kl=W[:,5:13].sum(1)>.6; g=m.kop(); g.T=m.T[~kl]; g.kes([0,-1,0],-alt)
    P=g.T[:,:,:3].mean(1); o=g.kop(); o.T=g.T[abs(P[:,0])<.09]; o.kes([0,1,0],.318); g.T=g.T[abs(P[:,0])>=.09]; m.T=m.T[kl]
    L=[]
    for q in (1,-1):
        a=m.kop(); a.T=m.T[m.T[:,:,0].mean(1)*q>0]; n=[KY[0]*q,KY[1],0]; a.kes(n,OM@KY+1.0*KU); L.append(a.T)
    m.T=np.concatenate([g.T,o.T]+L)
    if yaz: yaz_(ad,[m])
    return m
def sis(m,k):   # kol parçalarını eksen çevresinde şişir
    T=m.T; q=np.sign(T[:,:,0].mean(1))[:,None]; t=((abs(T[:,:,0])-OM[0])*KY[0]+(T[:,:,1]-OM[1])*KY[1]); cx=OM[0]+KY[0]*t; cy=OM[1]+KY[1]*t
    T[:,:,0]=q*(cx+(abs(T[:,:,0])-cx)*k); T[:,:,1]=cy+(T[:,:,1]-cy)*k; T[:,:,2]*=k; return m
def el(ad,k0,boya,sisir):
    m=M('doktor_e').zemin_doldur(1); boya(m); W=m.T[:,:,8:].mean(1); m.T=m.T[W[:,5:13].sum(1)>.6]; L=[]
    for q in (1,-1):
        a=m.kop(); a.T=m.T[m.T[:,:,0].mean(1)*q>0]; a.kes([-KY[0]*q,-KY[1],0],-(OM@KY+k0*KU)); L.append(a.T)
    m.T=np.concatenate(L); yaz_(ad,[sis(m,sisir)],.8)
def bacak(f,ad,hem,ustk=-.03,boya=None,sert=.5,ekle=None,ustk2=None):
    """hem: paçanın bittiği y; ayakkabıya kadar uzatılır"""
    m=temiz(M(f),sert) if sert else M(f).zemin_doldur(1)
    if boya: boya(m)
    W=m.T[:,:,8:].mean(1); P=m.T[:,:,:3].mean(1); m.T=m.T[(W[:,5:13].sum(1)<.25)&(P[:,1]<.03)]; m.kes([0,1,0],ustk).kes([0,-1,0],-hem)
    y=m.T[:,:,1]; a=hem+.12; m.T[:,:,1]=np.where(y<a,-.425+(y-hem)*(a+.425)/(a-hem),y)
    y=m.T[:,:,1]; k=1-.13*np.clip((-.315-y)/.03,0,1)*(0 if f=='npc_yusuf_e' else 1); q=np.sign(m.T[:,:,0].mean(1))[:,None]*.07; m.T[:,:,0]=q+(m.T[:,:,0]-q)*k; m.T[:,:,2]=.005+(m.T[:,:,2]-.005)*k   # çizmenin içine girsin
    A=m.kop().kes([0,-1,0],.2215); B=m.kes([0,1,0],-.2215); yaz_(ad+'_a',[A]+(ekle or [])); yaz_(ad+'_b',[B])
def ayak(f,ad,ust,boya=None,sisir=1.0,sert=.5,uza=None):
    m=temiz(M(f),sert) if sert else M(f).zemin_doldur(1)
    if boya: boya(m)
    P=m.T[:,:,:3].mean(1); m.T=m.T[P[:,1]<ust+.12]; m.kes([0,1,0],ust); T=m.T; T[:,:,1]=T[:,:,1] if uza is None else np.where(T[:,:,1]>-.47,-.47+(T[:,:,1]+.47)*(uza+.47)/(ust+.47),T[:,:,1]); q=np.sign(T[:,:,0].mean(1))[:,None]*.07; T[:,:,0]=q+(T[:,:,0]-q)*sisir; T[:,:,2]=.01+(T[:,:,2]-.01)*sisir; yaz_(ad,[m])
# ================= başlar ve meslek şapkaları =================
if any(k in SUZ or SUZ in k for k in('bas_','sac_')) or SUZ=='':
    for f in YUZ: bas(f)
def arkaboya(renk):
    def f(m):   # arka resimden sızan ten/beyaz lekeler şapkanın rengine döner
        g=m.im; h=hx(renk); fark=abs(g/np.maximum(g.max(-1,keepdims=True),.05)-h/h.max()).max(-1); a=m.arka&(m.Y>.365)&(fark>.17); g[a]=(h*(.85+.15*gur(m,.0125)[...,None]))[a]
    return f
for c in 'ek':
    sapka('itfaiyeci_'+c,.398,'sapka_itfaiyeci_'+c,.376,arkaboya('#b3222a')); sapka('insaat_'+c,.396,'sapka_insaat_'+c,.372,None,1.05 if c=='e' else 1.13); sapka('ciftci_'+c,.404,'sapka_ciftci_'+c,.384,arkaboya('#c9a35c'))
# ================= bulunan başlıklar =================
sapka('npc_orhan_e',.402,'kask_1',.396,None,1.11,-.018)
sapka('asker_e',.398,'kask_3',.366,lambda m:ton(m,m.Y>.30,'#6f767b',.9),1.05)
K1,K2,K3='#3c4148','#2d3136','#565d66'; H='Head'
yaz_('kask_2',[kutular([(-.108,.318,-.118,.108,.470,.060,K1,H),(-.100,.470,-.104,.100,.492,.070,K1,H),(-.078,.490,-.080,.078,.508,.050,K3,H),(-.108,.418,.058,.108,.472,.104,K1,H),(-.096,.470,.066,.096,.486,.094,K1,H),
  (-.108,.288,.020,.108,.336,.112,K1,H),(-.092,.276,.040,.092,.292,.116,K2,H),(-.110,.336,.030,-.094,.420,.100,K2,H),(.094,.336,.030,.110,.420,.100,K2,H),(-.097,.346,.098,.097,.420,.109,'#27506b',H),(-.090,.396,.109,.020,.408,.112,'#6fa3bd',H),(.04,.396,.109,.07,.408,.112,'#6fa3bd',H),
  (-.016,.420,-.121,.016,.508,.106,'#b0392f',H),(-.040,.298,.111,.040,.312,.119,K3,H)],7,.0125,.14)],1)
# ================= gövdeler =================
TIS,T2,T3='#742c36','#64252e','#83363f'
def tis_kol(renk,ten=TEN):
    t=temiz(M('zombi_normal'),.62,2); Kt=KOLD(t); dik=abs((np.stack([abs(t.X),t.Y],-1)-OM)@np.array([KY[1],-KY[0]])); KOL=(abs(t.X)>.118)&((dik<.062)|(abs(t.X)>.16)); mavi=t.im[...,2]>t.im[...,0]+.02; g=gur(t)
    alt=(Kt>.42+.07*np.floor(gur(t,.02)*3)/3)&KOL; alt=np.where(t.arka,alt,alt|((Kt>.30)&KOL&~mavi)); te=alt; ti=~te
    ton(t,te,ten,.35); ton(t,ti&mavi,renk,.6); t.im[ti&(t.arka|~mavi)]=(hx(renk)*(.88+.14*g[...,None]))[ti&(t.arka|~mavi)]; t.im[t.arka&te]=(hx(ten)*(.90+.10*g[...,None]))[t.arka&te]; return t
def kollar(t):
    W=t.T[:,:,8:].mean(1); P=t.T[:,:,:3].mean(1); k=t.kop(); k.T=t.T[(W[:,5:13].sum(1)>.5)&(abs(P[:,0])>.112)&(P[:,1]<.34)&~((abs(P[:,0])<.15)&(P[:,1]<.13))]; L=[]
    for q in (1,-1):
        a=k.kop(); a.T=k.T[k.T[:,:,0].mean(1)*q>0]; a.kes([KY[0]*q,KY[1],0],OM@KY+1.0*KU); L.append(a.T)
    k.T=np.concatenate(L); return k
def G(y0,y1,w,z0,z1,c,b): return (-w,y0,z0,w,y1,z1,c,b)
def tisort(TIS,T2,T3,baski=True):
    L=[G(-.045,-.012,.121,-.081,.087,T2,'Hips'),G(-.012,.06,.117,-.076,.081,TIS,'Spine'),G(.06,.14,.119,-.078,.083,TIS,'Spine'),G(.14,.236,.121,-.080,.087,TIS,'Chest'),G(.236,.250,.112,-.070,.074,TIS,'Chest'),(-.066,.240,-.070,.066,.262,.066,T2,'Chest'),
     (-.05,.038,.081,.03,.050,.0845,T2,'Spine'),(.02,.078,.083,.10,.090,.0865,T2,'Spine'),(-.10,.112,.083,-.03,.124,.0865,T2,'Spine'),(-.117,.0,.081,-.085,.012,.084,T2,'Hips'),(-.06,.05,-.080,.05,.062,-.076,T2,'Spine'),(-.09,.13,-.082,.01,.142,-.078,T2,'Spine')]
    if baski: L+=[(-.05,.150,.087,.05,.1875,.0885,T3,'Chest'),(-.0375,.1625,.0885,-.0125,.175,.0895,'#c9b79a','Chest'),(.0,.1625,.0885,.0375,.175,.0895,'#c9b79a','Chest')]
    return L
yaz_('ust_temel',[kutular(tisort(TIS,T2,T3),9,.0125,.10),kollar(tis_kol(TIS))])
# yırtık tişört: solmuş mavi, yırtıklardan ten ve atlet görünür
B1,B2,B3='#6f8a92','#5d767e','#84a0a7'; te=kod(hx(TEN)*.95)
yir=[(-.09,.168,.0868,-.045,.205,.0878,te,'Chest'),(-.045,.155,.0868,-.02,.18,.0878,te,'Chest'),(.035,.02,.0812,.09,.045,.0862,te,'Spine'),(.055,.045,.0812,.09,.07,.0862,te,'Spine'),(-.10,-.045,.0868,-.06,-.02,.0882,'#4a3a30','Hips'),(.0,-.045,.0868,.025,-.03,.0882,'#4a3a30','Hips'),(.07,-.045,.0868,.10,-.012,.0882,'#4a3a30','Hips'),
     (.03,.10,-.0832,.08,.15,-.0772,te,'Spine'),(-.09,.02,-.0802,-.05,.05,-.0752,te,'Spine'),(-.03,-.045,-.0822,.02,-.02,-.0802,'#4a3a30','Hips')]
yaz_('ust_1',[kutular(tisort(B1,B2,B3,False)+yir,11,.0125,.16),kollar(tis_kol(B1))])
def deri(m):
    tn=(m.im[...,0]>m.im[...,2]*1.25)&(m.im[...,0]>.5); ic=(abs(m.X)<.034)&~m.arka&(m.Y>-.05)&(m.Y<.30); ton(m,~ic&~tn,'#4f321f',.85); ton(m,ic&~tn,'#5a5a58',.6)
ust('murat_e',-.038,'ust_2',deri)
def yel(m):
    r=m.im; kz=(r[...,0]>r[...,2]+.16)&(m.Y<.24)&(abs(m.X)>.13)&(m.Y>.02); r[nd.binary_dilation(kz,iterations=3)]=hx('#3c4335'); ar=np.where(m.arka&(abs(m.X)>.12)&(r[...,0]>r[...,1]+.06),1,0)>0; r[ar&(m.Y>.02)]=hx('#3c4335')
ust('npc_orhan_e',-.024,'ust_3',yel,.45,5)
# önlük: ortası açık; pantolon payı ayrı parça (rengi giyilen pantolona uyar)
def onl(m):
    f=~m.arka; ac=f&(abs(m.X)<.036)&(m.Y<.318); g=gur(m,.0125); r=m.im
    r[ac]=(hx(TIS)*(.88+.14*g[...,None]))[ac]; pc=ac&(m.Y<.012); r[pc]=(hx('#39414c')*(.86+.24*g[...,None]))[pc]; r[ac&(abs(m.Y-.002)<.012)]=hx('#3a2a1e'); mv=(r[...,2]>r[...,0]+.08)&(m.Y>.2)&~ac; r[mv]=hx('#dcd8cc'); r[(m.Y<.2)&(r.max(-1)<.35)&f&~ac&(abs(m.X)<.06)]=hx('#c9c5b8')
    k=(g>.93)&(r.min(-1)>.7); r[k]*=.86; a=r.min(-1)>.62; r[a]*=np.array([.94,.92,.86])
ust('doktor_e',-.222,'ust_doktor',onl,None)
ust('asker_e',-.026,'ust_asker')
def hood(renk):
    def f(m):
        t=(m.im[...,0]>m.im[...,2]*1.25)&(m.im[...,0]>.5)&~m.arka; ton(m,m.arka,renk,.55); ton(m,~m.arka&~t&(m.Y>-.09),renk,.9)
    return f
ust('issiz_e',-.055,'ust_issiz',hood('#4b5261'),bogaz=.292)
# ================= eller =================
def elboya(renk,serit=None):
    def f(m):
        K_=KOLD(m); a=(K_>.80)&(abs(m.X)>.15); ton(m,a,renk,.75); g=gur(m,.0125)
        if serit: s=a&(np.floor(K_*KU/.0145)%2<1); m.im[s]*=serit; m.im[a&(g>.95)]=hx('#8a4a3a')*.9
    return f
el('el_0',.985,elboya(TEN),1.0); el('el_1',.93,elboya('#cfc2a2',.80),1.10); el('el_2',.92,elboya('#7d5429'),1.10); el('el_3',.90,elboya('#2f332c'),1.10)
# ================= pantolonlar =================
kemer=[kutular([G(-.060,-.020,.1165,-.079,.084,'#3a2a1e','Hips'),(-.02,-.056,.084,.02,-.030,.088,'#8a8574','Hips')],2,.0125,.12)]
bacak('npc_yusuf_e','pan_0',-.405,-.056,None,None,kemer)
def yirtikp(m):
    r=m.im; sk=(r[...,1]>r[...,0]*.99)&(r.max(-1)>.3)|((r.min(-1)>.42)); a=m.Y<.02; sk&=m.Y<-.12; ton(m,a&sk,TEN,.35); g=gur(m); ton(m,a&~sk,'#5b473a',.7)
    ar=m.arka&(m.Y<.02); r[ar]=(hx('#5b473a')*(.82+.26*g[...,None]))[ar]
bacak('zombi_normal','pan_1',-.40,-.036,yirtikp,.62,[kutular([G(-.050,-.030,.114,-.076,.080,'#4a3a2f','Hips'),(-.012,-.075,.079,.0,-.036,.086,'#a08a62','Hips'),(.008,-.066,.079,.018,-.036,.085,'#a08a62','Hips')],2,.0125,.12)])
bacak('npc_salih_e','pan_2',-.375,-.062,lambda m:ton(m,m.Y<.02,'#6a5b3f',.8),.5,kemer)
def dizb(m):
    diz=(m.Y<-.17)&(m.Y>-.27)&~m.arka&(abs(abs(m.X)-.072)<.034); g=gur(m); ton(m,(m.Y<.02),'#4a3a2e',.75); ton(m,diz,'#6e757a',.8)
bacak('asker_e','pan_3',-.375,-.020,dizb)
# ================= ayaklar =================
ayak('npc_yusuf_e','ayak_0',-.405,None,1.0,None)
def bez(m): 
    g=gur(m,.0125); a=m.Y<-.38; ton(m,a,'#b9ab8c',.6); s=a&(np.floor(m.Y/.0145+np.floor(m.X/.03)*.5)%2<1); m.im[s]*=.80; m.im[a&(g>.95)]=hx('#7a5a40')
ayak('npc_yusuf_e','ayak_1',-.385,bez,1.03,None)
ayak('doktor_e','ayak_2',-.392,lambda m:ton(m,m.Y<-.30,'#2f4a2b',.55,.13),1.10,None,-.335)
ayak('asker_e','ayak_3',-.36,None,1.06)

# ================= çantalar =================
def aski(c,b='Chest'): return [t for q in (-1,1) for t in [(min(q*.055,q*.082),.075,.080,max(q*.055,q*.082),.255,.110,c,b),(min(q*.055,q*.082),.248,-.095,max(q*.055,q*.082),.264,.110,c,b)]]
D1,D2,D3='#7a5230','#5d3d22','#94683f'
yaz_('canta_1',[kutular([(-.126,-.040,-.088,.126,-.018,.094,D2,'Hips'),(-.055,-.066,.092,.055,-.004,.128,D1,'Hips'),(-.058,-.026,.094,.058,.0,.133,D3,'Hips'),(-.012,-.036,.128,.012,-.020,.137,'#c9a94e','Hips')],3,.0125,.14)])
yaz_('canta_2',[kutular([(-.085,.005,-.158,.085,.215,-.080,D1,'Chest'),(-.088,.130,-.166,.088,.228,-.080,D3,'Chest'),(-.058,.018,-.182,.058,.105,-.156,D2,'Chest'),(-.060,.088,-.186,.060,.110,-.156,D1,'Chest'),(-.045,.095,-.170,-.028,.150,-.164,D2,'Chest'),(.028,.095,-.170,.045,.150,-.164,D2,'Chest'),(-.008,.080,-.190,.008,.094,-.184,'#c9a94e','Chest')]+aski(D2),4,.0125,.14)])
Y1,Y2,Y3='#46593a','#34442c','#5a6e49'
yaz_('canta_3',[kutular([(-.105,-.025,-.182,.105,.235,-.080,Y1,'Chest'),(-.108,.165,-.190,.108,.250,-.080,Y3,'Chest'),(-.066,-.010,-.214,.066,.100,-.180,Y2,'Chest'),(-.068,.078,-.218,.068,.106,-.180,Y3,'Chest'),(-.136,-.005,-.165,-.103,.105,-.095,Y2,'Chest'),(.103,-.005,-.165,.136,.105,-.095,Y2,'Chest'),
  (-.120,.250,-.170,.120,.298,-.112,'#8a7a58','Chest'),(-.080,.246,-.174,-.062,.302,-.108,D2,'Chest'),(.062,.246,-.174,.080,.302,-.108,D2,'Chest'),(-.122,.262,-.156,-.119,.286,-.126,'#6d5f43','Chest'),(-.010,.070,-.222,.010,.084,-.216,'#b9b49f','Chest')]+aski(Y2),6,.0125,.16)])
O1,O2,O3='#2f5f9e','#23487a','#4a7dbd'
yaz_('canta_4',[kutular([(-.080,.015,-.150,.080,.215,-.080,O1,'Chest'),(-.066,.213,-.140,.066,.228,-.084,O1,'Chest'),(-.060,.022,-.172,.060,.112,-.148,O2,'Chest'),(-.062,.100,-.174,.062,.108,-.150,'#d9c04a','Chest'),(-.030,.135,-.154,.030,.185,-.149,'#d8d2bd','Chest'),(-.014,.148,-.157,.014,.172,-.153,'#b0392f','Chest'),(-.018,.226,-.122,.018,.244,-.108,O2,'Chest'),(-.094,.03,-.130,-.079,.10,-.095,O3,'Chest'),(.079,.03,-.130,.094,.10,-.095,O3,'Chest')]+aski(O2),8,.0125,.14)])
