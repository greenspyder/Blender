"""Metricas U vs T: densidade patch, domo grande preservado, areola,
vale, gap peca, perfil do bico por raio (z medio/max em aneis),
polegar, max_local (baseline denso ud0vd0 mesma topologia + coxa-
isolada K1 sem Q/R/S/T/U = alvo 6.621/5.184; combo O2), UV spot, hashes.
NOTA: max_local p99 nao comparavel entre densidades (arestas internas
da subdivisao amostram o stretch anisotropico); gate = mesma topologia."""
from base_u import mwU, dO, dO2, dK
from harness import maxlocal, pen_posed, Sim
from glblib import acc_data
import hashlib, numpy as np
from scipy.spatial import cKDTree

sim2 = Sim('proj/cage_U20.glb')
breast = (sim2.rest[:,1]>1.24)&(sim2.rest[:,1]<1.48)&(np.abs(sim2.rest[:,0])<0.13)
pen = cKDTree(np.vstack(pen_posed('proj/penis_hibana.glb')))
uv = acc_data(sim2.c.js,sim2.c.bin,sim2.prim['attributes']['TEXCOORD_0']).astype(float)
hp = np.load('hands_pov_Q10.npz')['pos']
print('verts',len(sim2.rest),'tris',len(sim2.idx)//3,'targets',len(sim2.prim['targets']))

def areola(p):
    out, centers = [], []
    for cx in (0.059,0.941):
        d = ((uv[:,0]-cx)/0.020)**2+((uv[:,1]-0.716)/0.029)**2; s = d<2.25
        c = p[np.argmin(d)]; centers.append(c)
        out.append(f"centro({c[0]:.3f},{c[1]:.3f},{c[2]:.3f}) bbox x[{p[s,0].min():.3f},{p[s,0].max():.3f}] y[{p[s,1].min():.3f},{p[s,1].max():.3f}]")
    return ' | '.join(out), centers

def vale(p):
    out = []
    for ylo in (0.68,0.72,0.76):
        vals = []
        for a,b in [(0,0.02),(0.04,0.08)]:
            s = breast&(p[:,1]>=ylo)&(p[:,1]<ylo+0.04)&(np.abs(p[:,0])>=a)&(np.abs(p[:,0])<b)
            vals.append(float(p[s,2].max()))
        out.append(f"y{ylo} prof{round((vals[1]-vals[0])*1000)}mm med{vals[0]:.3f} hump{vals[1]:.3f}")
    return ' | '.join(out)

def domo(p):
    out = []
    for side in (1,-1):
        s = breast&(np.sign(sim2.rest[:,0])==side)&(p[:,2]>0.14)
        q = p[s]
        out.append(f"s{side} x[{q[:,0].min():.3f},{q[:,0].max():.3f}] y[{q[:,1].min():.3f},{q[:,1].max():.3f}] zmax{q[:,2].max():.3f}")
    return ' | '.join(out)

def perfil_bico(p, centers):
    out = []
    for c in centers:
        r = np.linalg.norm((p-c)[:,:2],axis=1)
        bins = []
        for a,b in [(0,0.006),(0.006,0.012),(0.012,0.018),(0.018,0.026),(0.026,0.038)]:
            s = breast&(r>=a)&(r<b)&(p[:,2]>0.17)
            bins.append(f"{a*1000:.0f}-{b*1000:.0f}mm:n{s.sum()},zmed{np.median(p[s,2]):.3f},zmax{p[s,2].max():.3f}" if s.sum() else f"{a*1000:.0f}-{b*1000:.0f}mm:n0")
        out.append(' '.join(bins))
    return ' || '.join(out)

def grid_of(p):
    cell = 0.006; grid = {}
    for x,y,z in p[breast]:
        k = (int(np.floor(x/cell)),int(np.floor(y/cell)))
        if z > grid.get(k,-9): grid[k] = z
    return grid

def front_overlay(grid):
    cell = 0.006; n = tot = 0
    sel = hp[(hp[:,1]>0.58)&(hp[:,1]<0.82)&(np.abs(hp[:,0])<0.16)]
    for x,y,z in sel:
        tot += 1; kx,ky = int(np.floor(x/cell)),int(np.floor(y/cell))
        zmax = max([grid.get((kx+dx,ky+dy),-9) for dx in (-1,0,1) for dy in (-1,0,1)])
        if zmax > -9 and z > zmax-0.004: n += 1
    return n, tot

for lab,kw in [('U ud0 vd0 (=T denso)',dict()),
               ('U ud1 vd1',dict(udose=1,vdose=1)),
               ('U ud0.6 vd1',dict(udose=0.6,vdose=1)),
               ('U ud1.4 vd1',dict(udose=1.4,vdose=1)),
               ('U ud1 vd0',dict(udose=1,vdose=0)),
               ('U ud1 vd0.6',dict(udose=1,vdose=0.6)),
               ('U ud1 vd1.4',dict(udose=1,vdose=1.4)),
               ('U ud0 vd1',dict(udose=0,vdose=1))]:
    p,_ = sim2.posed(dO,mwU(**kw))
    sel = (np.abs(sim2.rest[:,0])<0.12)&(sim2.rest[:,1]>1.24)&(sim2.rest[:,1]<1.48)&(p[:,2]>0.15)
    ar, centers = areola(p)
    thumb_d = [round(float(np.linalg.norm(np.array([np.sign(c[0])*0.066,0.695])-c[:2])*1000)) for c in centers]
    print(lab,maxlocal(sim2.rest,p,sim2.idx),'frontz',round(float(p[sel,2].max()),3),
          'gap_peca_mm',round(float(pen.query(p[sel])[0].min()*1000),1),
          'frenteQ10',front_overlay(grid_of(p)),'polegar_areola_xy_mm',thumb_d,flush=True)
    print('  domo',domo(p)); print('  areola',ar)
    print('  vale',vale(p)); print('  bico',perfil_bico(p,centers))

for thigh in ('a','b'):
    p,_ = sim2.posed(dK,mwU('b2',thigh,qdose=0,thighslim=0,rdose=0,rthigh=0,ndose=0,sdose=0,
                             fvol=0,fshort=0,tuck=0,pdose=0,bdose=0,npdose=0,thdose=0,udose=0,vdose=0))
    print(f'coxa-isolada semQ/R/S/T/U grointopo_{thigh}',maxlocal(sim2.rest,p,sim2.idx),
          '(alvo glob6.621 leg5.184)',flush=True)
p,_ = sim2.posed(dO2,mwU(udose=1,vdose=1))
print('comboU dictO2',maxlocal(sim2.rest,p,sim2.idx))
tris = sim2.idx.reshape(-1,3); SPOTS = [(0.059,0.716,0.020,0.029),(0.941,0.716,0.020,0.029)]
T = np.clip(uv,0,1)[tris]
def in_spot(q):
    out = np.zeros(len(q),bool)
    for cx,cy,rx,ry in SPOTS: out |= (((q[:,0]-cx)/(rx*1.15))**2+((q[:,1]-cy)/(ry*1.15))**2<1)
    return out
cand = np.zeros(len(tris),bool)
for k in range(3): cand |= in_spot(T[:,k])
cand |= in_spot(T.mean(1))
for a,b in [(0,1),(1,2),(2,0)]:
    for t in np.arange(0.05,1.0,0.05): cand |= in_spot(T[:,a]*(1-t)+T[:,b]*t)
cent = sim2.rest[tris].mean(1)
breast_c = (cent[:,1]>1.30)&(cent[:,1]<1.45)&(np.abs(cent[:,0])<0.10)
print('UV cage_U20 tris cruzando spot: nao-peito',int((cand&~breast_c).sum()),
      'peito(areola)',int((cand&breast_c).sum()),'verts',len(sim2.rest))
for f in ['proj/cage_U20.glb','base_cage_T20.glb','proj/hands_pov_Q10.glb',
          'renders/T10b2_face.png']:
    try: print(f,hashlib.sha256(open(f,'rb').read()).hexdigest())
    except FileNotFoundError: print(f,'ausente')
