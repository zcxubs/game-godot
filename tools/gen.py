# Membuat model, tekstur, dan cahaya toko ke data/scene.dat (dijalankan saat build)
import numpy as np, math, random, os, struct
from PIL import Image, ImageDraw, ImageFont
random.seed(3); g=np.random.default_rng(1); S=128; T=[]; CACHE={}
F='/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf'
def noise(c,v=14,f=1):
    n=g.normal(0,1,(S,S)); big=np.array(Image.fromarray((g.random((9,9))*255).astype(np.uint8)).resize((S,S),2))/255-.5
    a=np.clip(np.array(c)+n[...,None]*v+big[...,None]*v*3*f,0,255)
    return np.dstack([a,np.full((S,S),255)]).astype(float)/255
def solid(c):
    if c not in CACHE: CACHE[c]=noise(c,5,.5)
    return CACHE[c]
def lines(c,step,dark,vert=True):
    a=noise(c,8)
    for k in range(0,S,step):
        if vert: a[:,k:k+2,:3]*=dark
        else: a[k:k+2,:,:3]*=dark
    return a
def grime(t,drip=.35,low=.3):
    t=t.copy(); r=random.Random(11)
    big=np.array(Image.fromarray((g.random((7,7))*255).astype(np.uint8)).resize((S,S),2))/255
    t[...,:3]*=(.72+.4*big)[...,None]
    for _ in range(26):
        x=r.randrange(S-3); n=r.randrange(20,80); w=r.choice([1,2,3])
        t[:n,x:x+w,:3]*=1-drip*np.linspace(1,0,n)[:,None,None]
    t[-30:,:,:3]*=1-low*np.linspace(0,1,30)[:,None,None]
    return np.clip(t,0,1)
def stone():
    i=Image.fromarray((noise((55,52,48),10)*255).astype(np.uint8),'RGBA'); d=ImageDraw.Draw(i); y=0
    while y<S:
        h=random.randint(11,19); x=-random.randint(0,15)
        while x<S:
            w=random.randint(14,32); c=random.choice([(128,114,92),(108,104,96),(140,128,108),(94,82,68),(120,100,80)])
            d.polygon([(x+2,y+2),(x+w-1,y+1),(x+w,y+h-2),(x+3,y+h-1)],c); x+=w
        y+=h
    return np.array(i,float)/255
def leaf():
    i=Image.new('RGBA',(S,S)); d=ImageDraw.Draw(i)
    for _ in range(380):
        x,y=random.gauss(64,25),random.gauss(64,22); a=random.uniform(0,6.3); l=random.uniform(5,10)
        c=random.choice([(58,84,40),(76,100,48),(44,68,36),(92,108,52)])
        d.polygon([(x,y),(x+l*math.cos(a),y+l*math.sin(a)),(x+l*.5*math.cos(a+1),y+l*.5*math.sin(a+1))],c)
    return np.array(i,float)/255
STONE=grime(stone()); SIDING=grime(lines((112,116,108),12,.65),.45,.1); ROOF=lines((74,52,42),9,.55,False)
ASPH=noise((66,62,56),10,.6); WALK=lines((140,134,120),64,.6); BARK=lines((82,64,46),8,.6); METAL=noise((128,132,136),6); DIRT=noise((48,52,34),20); LEAF=leaf()
def quad(p,tex,uv=((0,0),(1,0),(1,1),(0,1)),e=0):
    for i in ((0,1,2),(0,2,3)): T.append((np.array([p[k] for k in i],float),np.array([uv[k] for k in i],float),tex,e))
def rect(x0,y0,x1,y1,z,tex,s=None,e=0):
    u,v=((x1-x0)/s,(y1-y0)/s) if s else (1,1)
    quad([(x0,y0,z),(x1,y0,z),(x1,y1,z),(x0,y1,z)],tex,((0,v),(u,v),(u,0),(0,0)),e)
def box(x,y,z,w,h,d,tex,e=0):
    p=[(x+i*w,y+j*h,z+k*d) for i in (0,1) for j in (0,1) for k in (0,1)]
    for f in ((0,4,6,2),(1,5,7,3),(0,4,5,1),(2,6,7,3),(0,1,3,2),(4,5,7,6)): quad([p[i] for i in f],tex,e=e)
def cyl(a,b,r,tex,n=8,r2=None,e=0,cap=False):
    a,b=np.array(a,float),np.array(b,float); ax=(b-a)/np.linalg.norm(b-a)
    u=np.cross(ax,(0,1,0) if abs(ax[1])<.9 else (1,0,0)); u/=np.linalg.norm(u); v=np.cross(ax,u)
    R=r if r2 is None else r2
    for i in range(n):
        d0,d1=[u*math.cos(t)+v*math.sin(t) for t in (2*math.pi*i/n,2*math.pi*(i+1)/n)]
        quad([a+d0*r,a+d1*r,b+d1*R,b+d0*R],tex,e=e)
        if cap: quad([b,b+d0*R,b+d1*R,b],tex,e=e)
def label(text,x0,y0,x1,y1,bg,fg,z,e=0):
    f=ImageFont.truetype(F,48); w=int(f.getlength(text))+24
    i=Image.new('RGBA',(w,64),bg); ImageDraw.Draw(i).text((12,4),text,fg,f); rect(x0,y0,x1,y1,z,np.array(i,float)/255,e=e)

# ---------- luar (dinding depan di z=-3.6) ----------
for x in range(-20,20,2):
    for z in range(-18,18,2):
        if not (-6<=x<6 and -16<=z<-4): quad([(x,0,z),(x+2,0,z),(x+2,0,z+2),(x,0,z+2)],DIRT if z<-6 else ASPH)
box(-6,0,-3.6,12,.03,1.3,WALK)
for x in (-5.5,-2.7,.1,2.9,5.7): box(x,.001,-2,.08,.008,3.4,solid((170,140,50)))
def seg(x0,y0,x1,y1):
    quad([(x0,y0,-3.6),(x1,y0,-3.6),(x1,y1,-3.6),(x0,y1,-3.6)],STONE,((x0/1.8,-y0/1.8),(x1/1.8,-y0/1.8),(x1/1.8,-y1/1.8),(x0/1.8,-y1/1.8)))
for q in ((-6,0,-3.9,2.7),(-3.9,0,-2.6,1),(-3.9,2,-2.6,2.7),(-2.6,0,-.95,2.7),(-.95,2.3,.95,2.7),(.95,0,2,2.7),(2,0,5.2,.7),(2,2.35,5.2,2.7),(5.2,0,6,2.7)): seg(*q)
rect(-6,2.7,6,3.7,-3.55,SIDING,1.5)
for x in (-6,6): quad([(x,0,-3.6),(x,0,-15),(x,3.7,-15),(x,3.7,-3.6)],SIDING)
quad([(-2.6,3.7,-3.55),(2.6,3.7,-3.55),(0,5.1,-3.55),(0,5.1,-3.55)],SIDING,((0,1),(3,1),(1.5,0),(1.5,0)))
for s in (-1,1):
    quad([(s*2.75,3.68,-3.4),(0,5.2,-3.4),(0,5.2,-6),(s*2.75,3.68,-6)],ROOF,((0,0),(2,0),(2,2),(0,2)))
    quad([(s*6.2,3.65,-3.4),(s*2.4,3.65,-3.4),(s*2.4,4.35,-5.5),(s*6.2,4.35,-5.5)],ROOF,((0,0),(3,0),(3,2),(0,2)))
FR=solid((205,205,195)); DARK=solid((28,32,32))
for k in range(5): box(2+k*.79,.7,-3.56,.07,1.65,.04,DARK)
for y in (.7,1.5,2.35): box(2,y,-3.56,3.23,.07,.04,DARK)
for y in (1,2): box(-3.95,y,-3.56,1.4,.07,.04,FR)
label('TOKO BERKAH',-2.5,2.78,1.5,3.38,(0,0,0,0),(215,40,35,255),-3.48,.75)
label('MINIMARKET',1.65,2.9,3.2,3.22,(50,40,30,255),(220,200,150,255),-3.48,.5)
label('PROMO 5RB',-.6,2.36,.6,2.66,(225,225,210,255),(160,40,40,255),-3.5,.45)
label('BUKA 24 JAM',-2,1.7,-1.15,2,(40,90,60,255),(230,240,220,255),-3.56)
cyl((0,4.35,-3.45),(0,4.6,-3.45),.11,solid((255,225,160)),e=1,cap=True)
for x in (-3.2,-1.5,1.5,3.2): cyl((x,0,-2.45),(x,1,-2.45),.06,solid((45,60,95)))
for a,b in ((-3.2,-1.5),(1.5,3.2)): box(a,.9,-2.49,b-a,.09,.08,solid((45,60,95)))
for x in (-3.9,3.4):
    box(x,0,-2.9,.5,.99,.45,solid((55,65,100))); cyl((x,.99,-2.68),(x+.5,.99,-2.68),.23,solid((45,55,88)))
TRIM=grime(solid((70,62,52))); PIPE=solid((95,98,96)); WH=grime(solid((170,168,158))); BLK=solid((22,22,22))
box(-6.15,2.64,-3.62,12.3,.14,.2,TRIM); box(-6.15,3.66,-3.6,3.5,.12,.3,TRIM); box(2.65,3.66,-3.6,3.5,.12,.3,TRIM)
for x in (-5.9,5.78): cyl((x,0,-3.45),(x,3.65,-3.45),.06,PIPE,6)
box(4.9,2.85,-3.55,.85,.55,.35,WH); cyl((5.25,3.12,-3.2),(5.25,3.12,-3.17),.2,BLK,10,cap=True)
box(-5.55,1.2,-3.55,.4,.55,.1,PIPE)
for a,b in (((-5.35,1.75,-3.5),(-5.35,2.6,-3.5)),((-5.35,2.6,-3.5),(-1,2.62,-3.45))): cyl(a,b,.015,BLK,4)
for n,(x,y,c,tx) in enumerate([(-5.05,.75,(190,170,60),'KOPI 3RB'),(-4.6,1.25,(170,60,50),'PULSA'),(1.15,.9,(200,195,180),'ES BATU'),(5.35,1.0,(80,110,140),'TOKEN')]):
    label(tx,x,y,x+.6,y+.36,c+(255,),(30,25,20,255),-3.565+n*.001)
for k in range(5):
    x=1.9+k*.36; cyl((x,0,-3.15),(x,.46,-3.15),.15,solid((70,120,170))); cyl((x,.46,-3.15),(x,.58,-3.15),.15,solid((70,120,170)),8,.05)
for k in range(3): cyl((4.35+k*.34,0,-3.1),(4.35+k*.34,.4,-3.1),.15,grime(solid((90,160,90))),8,cap=True)
RED=grime(solid((165,50,40)))
for x,y in ((-4.9,0),(-4.85,.3),(-4.4,0)): box(x,y,-3.2,.42,.28,.32,RED)
for _ in range(70):
    x,z=random.uniform(-6,6),random.uniform(-2.3,3); q=random.uniform(.03,.09)
    quad([(x,.012,z),(x+q,.012,z+q*.3),(x+q*.6,.012,z+q),(x-q*.2,.012,z+q*.7)],solid(random.choice([(140,135,120),(90,70,40),(100,40,35),(60,70,50)])))
for x,z,rx,rz in ((1.6,.8,.8,.5),(4.2,1.6,.6,.7),(-4.6,.1,.5,.4)):
    i=Image.new('RGBA',(S,S)); d=ImageDraw.Draw(i)
    for _ in range(420):
        a,b=random.gauss(64,22),random.gauss(64,22); d.ellipse((a-2,b-2,a+3,b+3),(24,21,18,255))
    quad([(x-rx,.006,z-rz),(x+rx,.006,z-rz),(x+rx,.006,z+rz),(x-rx,.006,z+rz)],np.array(i,float)/255)
# mobil
def car(cx,cz,ang):
    c,s=math.cos(ang),math.sin(ang)
    P=lambda x,y,z:(cx+x*c+z*s,y,cz-x*s+z*c)
    def prism(prof,side_tex,tex):
        for i in range(len(prof)):
            (x0,y0,w0),(x1,y1,w1)=prof[i],prof[(i+1)%len(prof)]
            quad([P(x0,y0,-w0),P(x1,y1,-w1),P(x1,y1,w1),P(x0,y0,w0)],tex[i] if isinstance(tex,list) else tex)
        for side in (-1,1):
            for i in range(1,len(prof)-1): quad([P(x,y,side*w) for x,y,w in (prof[0],prof[i],prof[i+1],prof[i+1])],side_tex)
    GL=solid((30,42,55))
    prism([(-2.15,.32,.8),(2.1,.32,.8),(2.2,.55,.82),(2.12,.76,.8),(.95,.92,.86),(-1.35,.94,.86),(-2.18,.86,.8)],METAL,METAL)
    prism([(-1.35,.93,.82),(.95,.91,.82),(.3,1.42,.66),(-.8,1.44,.66)],DARK,[METAL,GL,METAL,GL])
    for side in (-1,1):
        for a,b,d,e_ in ((-1.2,-.33,-.78,-.33),(-.23,.75,-.23,.28)):
            quad([P(a,.98,side*.832),P(b,.98,side*.832),P(e_,1.37,side*.69),P(d,1.37,side*.69)],GL)
        for wx in (-1.4,1.35):
            cyl(P(wx,.36,side*.66),P(wx,.36,side*.9),.36,DARK,12,cap=True)
            cyl(P(wx,.36,side*.9),P(wx,.36,side*.92),.2,solid((165,168,170)),8,cap=True)
        q=lambda x,y0,y1,z0,z1:[P(x,y0,z0),P(x,y0,z1),P(x,y1,z1),P(x,y1,z0)]
        quad(q(2.215,.55,.73,side*.38,side*.72),solid((255,230,160)),e=1)
        quad(q(-2.2,.62,.82,side*.4,side*.74),solid((190,30,25)),e=.8)
car(-2.3,.2,-1.95)
for n in range(62):
    x=random.uniform(-19,19); z=random.uniform(-17,-8); h=random.uniform(4.5,8.5)
    if n<6: x=random.choice([-1,1])*random.uniform(8,13); z=random.uniform(-7,-3)
    if abs(x)<7.5 and z>-16.5: z=random.uniform(-18,-16.5)
    cyl((x,0,z),(x,h*.75,z),.16,BARK,6,.04)
    for k in range(40):
        y=random.uniform(h*.25,h); r=(1.02-y/h)*2.4+.25; a=random.uniform(0,6.3)
        px,pz=x+math.cos(a)*r*random.random(),z+math.sin(a)*r*random.random(); q=random.uniform(.55,.95); b=random.uniform(-.7,.7)
        ux,uz=math.cos(b)*q,math.sin(b)*q
        quad([(px-ux,y-q*.7,pz-uz),(px+ux,y-q*.7,pz+uz),(px+ux,y+q*.7,pz+uz),(px-ux,y+q*.7,pz-uz)],LEAF)

# ---------- dalam (dibuat di z -7..4 lalu digeser) ----------
n0=len(T)
FLOOR=grime(lines((150,146,132),64,.7),0,0); f2=lines((150,146,132),64,.7,False); FLOOR[...,:3]=np.minimum(FLOOR[...,:3],f2[...,:3]*1.1)
WALL=grime(noise((158,150,122),7),.2,.3); CEIL=grime(lines((120,118,108),64,.65),.1,0)
WOOD=grime(lines((105,72,44),18,.75,False),.15,.1); MET=grime(solid((150,152,150)),.15,.1); BLK=solid((28,30,32))
CARD=grime(solid((150,115,70)))
for x in range(-5,5):
    for z in range(-7,4):
        for y,t in ((0,FLOOR),(3.1,CEIL)): quad([(x,y,z),(x+1,y,z),(x+1,y,z+1),(x,y,z+1)],t)
for z,w in ((-7,3),(-4,3),(-1,3),(2,2)):
    for x in (-5,5): quad([(x,0,z),(x,0,z+w),(x,3.1,z+w),(x,3.1,z)],WALL,((0,1),(1,1),(1,0),(0,0)))
rect(-5,0,5,3.1,-7,WALL,2.5)
def pack(c):
    t=noise(c,6); t[50:86,14:114,:3]=(.82,.8,.72); t[60:66,24:100,:3]=np.array(c)/400; t[72:76,34:90,:3]=.25; return t
PK=[pack(c) for c in [(170,55,45),(55,95,140),(190,150,50),(70,125,75),(185,180,165),(130,75,130),(200,110,50)]]
STRIP=solid((180,60,45))
def shelf(x,z,length,face):
    for zz in np.arange(z,z+length+.01,length/3): box(x-.03,0,zz-.02,.06,1.9,.04,MET)
    box(x-.02,.05,z,.04,1.85,length,MET)
    for y in (.12,.62,1.12,1.62):
        box(x if face>0 else x-.45,y,z,.45,.04,length,MET)
        box(x+face*.45-.008,y-.04,z,.016,.07,length,STRIP)
        p=z+.05
        while p<z+length-.2:
            k=random.randrange(7); w=random.uniform(.13,.24); h=random.uniform(.2,.4)
            for j in range(random.randint(2,4)):
                if p>z+length-.2: break
                if random.random()<.85:
                    xx=x+face*.38
                    if k%3==1: cyl((xx,y+.04,p+w/2),(xx,y+.04+h,p+w/2),w*.4,PK[k],6,cap=True)
                    else: box(xx-.07,y+.04,p,.14,h,w*.9,PK[k])
                p+=w
shelf(-4.93,-6.4,8.4,1)
for x in (-2.2,.5): shelf(x,-4.6,4.6,1); shelf(x,-4.6,4.6,-1)
shelf(4.93,-2.6,3.6,-1)
for k in range(5):
    x=-3.9+k*1.15
    box(x,0,-7,1.1,2.4,.15,solid((190,215,225)),e=.8)
    for y in (.3,.8,1.3,1.8):
        box(x,y,-6.85,1.1,.03,.4,MET)
        for i in range(6): cyl((x+.12+i*.17,y+.03,-6.6),(x+.12+i*.17,y+.34,-6.6),.065,PK[(k+i//3+int(y*2))%7],6,cap=True)
    for xx in (x,x+1.06): box(xx,0,-6.45,.05,2.4,.05,BLK)
    box(x,0,-6.5,1.1,.25,.1,BLK); box(x,2.3,-6.5,1.1,.2,.1,BLK)
label('MINUMAN DINGIN',-2.6,2.56,.2,2.9,(35,70,110,255),(225,235,240,255),-6.95,.7)
box(2.7,0,-2.2,.8,1.0,2.8,WOOD); box(2.62,1.0,-2.28,.96,.07,2.96,grime(solid((165,155,135))))
box(2.85,1.07,-.7,.45,.14,.5,BLK); box(3.05,1.21,-.5,.05,.25,.05,BLK); box(2.98,1.4,-.7,.07,.3,.45,BLK); box(2.97,1.43,-.67,.008,.24,.39,solid((90,200,170)),e=1)
for k in range(4): cyl((3.0,1.07,-1.9+k*.25),(3.0,1.35,-1.9+k*.25),.09,PK[k],8,cap=True)
box(3.9,0,-6.2,.9,.45,.7,WOOD); box(3.95,.45,-6.15,.8,.4,.6,CARD)
for k in range(3): box(-4.3+k*.1,k*.34,2.0,.55,.33,.45,CARD)
label('KASIR',4.0,2.3,4.9,2.65,(40,55,45,255),(130,235,200,255),-6.95,.9)
lamps=[]
for x in (-3.4,-.85,2.0):
    for z in (-4.6,-1.4):
        box(x-.11,3.02,z-.65,.22,.08,1.3,MET); box(x-.06,2.99,z-.6,.12,.03,1.2,solid((235,245,225)),e=1)
        lamps.append(((x,2.75,z-7.65),(.88,.96,.86),1.5))
lamps+=[((3.3,2.1,-8.45),(1,.75,.45),1.6),((-1.3,2,-13.65),(.7,.85,1),1.6),((0,2.6,-5.15),(1,.85,.65),1.6)]
for V,U,t,e in T[n0:]: V[:,2]=np.minimum(V[:,2]-7.65,-3.66)

# ---------- cahaya dihitung per titik lalu disimpan ----------
w=(1,.8,.55)
LIGHTS=lamps+[((0,4.4,-2.7),w,1.3),((0,2.5,-2.4),w,1.6),((-4.5,3.4,-1.6),w,1.1),((4.5,3.4,-1.6),w,.8),((3.6,1.4,-3),w,1.2),((-5.2,.7,1.8),(1,.9,.55),4),((3,7,5),(.6,.7,.85),9)]
groups={}
for V,U,t,e in T:
    n=np.cross(V[1]-V[0],V[2]-V[0]); l=np.linalg.norm(n)
    if l<1e-9: continue
    n/=l
    if abs(n[1])>.9: n=np.array((0,1.0 if V[0][1]<2.9 else -1.0,0))
    elif n@(np.array((1.0,1.7,3.0 if V[:,2].mean()>-3.7 else -7.0))-V[0])<0: n=-n
    stack=[np.hstack([V,U])]; done=[]; lim=9 if t is LEAF else .5
    while stack:
        a=stack.pop(); d=np.linalg.norm(a[[1,2,0],:3]-a[:,:3],axis=1); i=int(d.argmax())
        if d[i]>lim:
            p,q,r=a[i],a[(i+1)%3],a[(i+2)%3]; m=(p+q)/2
            stack+=[np.array([p,m,r]),np.array([m,q,r])]
        else: done.append(a)
    A=np.array(done).reshape(-1,5); P=A[:,:3]; px,py,pz=P.T
    reg=(pz<-3.62)&(np.abs(px)<5.05)&(py<3.15)
    light=np.ones((len(P),3))*np.array((.15,.17,.2))
    for p,c,i in LIGHTS:
        d=np.array(p)-P; D=np.linalg.norm(d,axis=1); k=d@n/(D+1e-6)
        k=np.abs(k) if t is LEAF else np.clip(k,0,1)
        light+=(np.where(reg,p[2]<-3.62,p[2]>=-3.62)*k*i/(1+.25*D*D))[:,None]*np.array(c)
    car_=np.clip(1.25-np.sqrt(((px+2.3)/1.6)**2+((pz-.2)/2.2)**2),0,1)*(py<.05)
    wall=np.clip(1-np.abs(pz+3.55)/.6,0,1)*np.clip(1-py/.7,0,1)
    eave=np.clip((py-2.0)/.64,0,1)*(py<2.64)*(pz<-3.4)*(~reg)
    light*=((1-.75*car_)*(1-.45*wall)*(1-.45*eave))[:,None]
    if e>0: light[:]=1
    data=np.hstack([P+(0,0,3.6),A[:,3:],np.clip(light/2,0,1),(~reg)[:,None]*1.0]).astype(np.float32)
    groups.setdefault(id(t),[t,[]])[1].append(data)
os.makedirs('data',exist_ok=True)
with open('data/scene.dat','wb') as out:
    for t,parts in groups.values():
        d=np.vstack(parts); raw=(np.clip(t,0,1)*255).astype(np.uint8).tobytes()
        out.write(struct.pack('<III',t.shape[1],t.shape[0],d.size)); out.write(raw); out.write(d.tobytes())
print(len(groups),'tekstur')
