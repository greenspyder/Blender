# Verificação de algoritmo (porta Python de trechos do GDScript): NÃO é execução no Godot.
import math, collections
def sphere_profile(r,R): return [(r*math.cos(math.pi*k/R), r*math.sin(math.pi*k/R)) for k in range(R+1)]
def capsule_profile(r,hh,R,cyl):
    hr=max(2,R//2); p=[]
    for k in range(hr+1):
        th=0.5*math.pi*k/hr; p.append((hh+r*math.cos(th), r*math.sin(th)))
    for c in range(1,cyl+1):
        t=c/(cyl+1); p.append((hh-2*hh*t, r))
    for k in range(hr+1):
        th=0.5*math.pi+0.5*math.pi*k/hr; p.append((-hh+r*math.cos(th), r*math.sin(th)))
    return p
def build(prof,segs):
    V=[];rs=[];pole=[]
    for y,rho in prof:
        rs.append(len(V))
        if rho<1e-6: pole.append(1); V.append((0,y,0))
        else:
            pole.append(0)
            for s in range(segs):
                ph=2*math.pi*s/segs; V.append((rho*math.cos(ph),y,rho*math.sin(ph)))
    T=[]
    for i in range(len(prof)-1):
        a0,b0,ap,bp=rs[i],rs[i+1],pole[i],pole[i+1]
        for s in range(segs):
            s1=(s+1)%segs
            if ap and bp: continue
            elif ap: T.append((a0,b0+s,b0+s1))
            elif bp: T.append((a0+s,b0,a0+s1))
            else: T.append((a0+s,b0+s,b0+s1)); T.append((a0+s,b0+s1,a0+s1))
    return V,T
def cross(a,b): return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def vol(V,T): return sum(dot(V[a],cross(V[b],V[c])) for a,b,c in T)/6
for name,prof,segs,exact in [("S mobile",sphere_profile(0.035,10),16,4/3*math.pi*0.035**3),
                              ("M high",sphere_profile(0.05,16),24,4/3*math.pi*0.05**3),
                              ("CAP mobile",capsule_profile(0.035,0.05,10,3),16,math.pi*0.035**2*0.1+4/3*math.pi*0.035**3)]:
    V,T=build(prof,segs)
    v=vol(V,T)
    if v<0: T=[(a,c,b) for a,b,c in T]; v=-v
    # fechada e orientada: cada aresta dirigida aparece 1x e a reversa 1x
    E=collections.Counter()
    for a,b,c in T:
        for i,j in ((a,b),(b,c),(c,a)): E[(i,j)]+=1
    closed=all(E[(j,i)]==1 and n==1 for (i,j),n in E.items())
    euler=len(V)-len(E)//2+len(T)
    elen=[math.dist(V[i],V[j]) for (i,j) in E]
    print(f"{name}: n={len(V)} tris={len(T)} fechada_orientada={closed} euler={euler} V/Vexata={v/exact:.3f} aresta media={1000*sum(elen)/len(elen):.1f}mm max={1000*max(elen):.1f}mm")
# jiggle: senoide amortecida sintética
def analyze(s,dt):
    n=len(s); tail=max(1,int(0.3/dt)); base=sum(s[n-tail:])/tail
    y=[v-base for v in s]; s0=max(y,key=abs)
    last=max(i for i in range(n) if abs(y[i])>0.1*abs(s0))
    tc=[];ic=[]
    for i in range(1,n):
        if (y[i-1]>0 and y[i]<=0) or (y[i-1]<0 and y[i]>=0):
            f=y[i-1]/(y[i-1]-y[i]); tc.append((i-1+f)*dt); ic.append(i)
    half=(tc[-1]-tc[0])/(len(tc)-1); freq=1/(2*half)
    amps=[max(abs(y[i]) for i in range(ic[k],ic[k+1])) for k in range(len(ic)-1)]
    r=[math.log(amps[k]/amps[k+1]) for k in range(len(amps)-1)]
    d=2*sum(r)/len(r); z=d/math.sqrt(4*math.pi**2+d*d)
    return freq,z,(last+1)*dt,len(tc)
dt=1/60
for f,z in [(7,0.15),(5,0.08),(9,0.3)]:
    w=2*math.pi*f; wd=w*math.sqrt(1-z*z)
    s=[0.008*math.exp(-z*w*k*dt)*math.cos(wd*k*dt) for k in range(int(1.3/dt))]
    print(f"sintético f={f} z={z} -> medido f={analyze(s,dt)[0]:.2f} z={analyze(s,dt)[1]:.3f} settle={analyze(s,dt)[2]:.2f}s cruz={analyze(s,dt)[3]}")
