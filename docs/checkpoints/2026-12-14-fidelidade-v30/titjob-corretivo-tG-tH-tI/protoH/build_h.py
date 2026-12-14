"""Proto H sobre G: cap areola/bico legivel (textura desenhada c/ borda +
relevo protoH_cap), coxa protoH_thigh2 (encolhe mais, abre medial),
variante volume refinada protoH_breast_b2=(b+c)/2. Grip em search_h.py.
So copias scratch, sem integracao. Hide normativo dress_001*+panties_001*."""
from glblib import *
from harness import MW, pen_posed, maxlocal, Sim
import json, numpy as np, copy as _c
from scipy.sparse import csr_matrix
from PIL import Image

def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)

sim=Sim('proj/cage.glb'); c=sim.c
d=json.load(open('proj/dicts/depoisG11.json')); sm=c.skin_mats(d)
mw=dict(MW); mw['protoG_breast_b']=1.0; mw['protoG_thigh']=1.0
posed,_=sim.posed(d,mw); rest,idx=sim.rest,sim.idx
tris=idx.reshape(-1,3)
edges=np.unique(np.sort(np.vstack([tris[:,[0,1]],tris[:,[1,2]],tris[:,[2,0]]]),axis=1),axis=0)
A=csr_matrix((np.ones(len(edges)*2),(np.concatenate([edges[:,0],edges[:,1]]),
             np.concatenate([edges[:,1],edges[:,0]]))),shape=(len(rest),len(rest)))
deg=np.asarray(A.sum(1)).ravel(); deg[deg==0]=1
def graph_smooth(delta,iters,lam=0.5,mask_min=0.0003):
    delta=delta.copy()
    for _ in range(iters):
        avg=A@delta/deg[:,None]
        m=(np.linalg.norm(delta,axis=1)>mask_min)[:,None]
        delta=delta+lam*m*(avg-delta)
    return delta
restwin=ss(1.22,1.30,rest[:,1])*(1-ss(1.44,1.52,rest[:,1]))*(1-ss(0.13,0.17,np.abs(rest[:,0])))*ss(-0.01,0.04,rest[:,2])

# ---- cap H: relevo maior + sulco na base do bico (le no perfil e no frontal)
def cap_delta():
    delta=np.zeros_like(posed)
    for side in (1,-1):
        nip=np.array([side*0.033,0.712,0.246])
        dn=np.linalg.norm((posed-nip)*np.array([1.0,1.0,0.55]),axis=1)
        out=np.array([side*0.30,-0.05,1.0]); out/=np.linalg.norm(out)
        prof_a=np.where(dn<0.027,0.5+0.5*np.cos(np.pi*np.clip(dn/0.027,0,1)),0.0)
        prof_n=np.where(dn<0.0125,0.5+0.5*np.cos(np.pi*np.clip(dn/0.0125,0,1)),0.0)
        groove=np.exp(-((dn-0.0145)/0.0035)**2)          # vale na base do bico
        rim=np.exp(-((dn-0.026)/0.003)**2)               # leve borda da areola
        h=0.0045*prof_a+0.0080*prof_n-0.0022*groove+0.0012*rim
        w=restwin*ss(0.10,0.16,posed[:,2])
        delta+=(h*w)[:,None]*out[None,:]
    return graph_smooth(delta,2,0.3,mask_min=0.00015)

# ---- coxa H2: encolhe secao extra (proximal>joelho), abre medial, sulco
def thigh2_delta():
    delta=np.zeros_like(posed)
    for side in (1,-1):
        hip=np.array([side*0.094,0.425,0.005]); knee=np.array([side*0.279,0.326,0.404])
        axis=knee-hip; L=np.linalg.norm(axis); u=axis/L
        rel=posed-hip; t=(rel@u)/L
        proj=hip+np.outer(np.clip(t,0,1)*L,u); radial=posed-proj
        r=np.linalg.norm(radial,axis=1)
        win=(ss(-0.05,0.08,t)*(1-ss(0.92,1.05,t))*(1-ss(0.13,0.17,r))
             *(1-ss(0.98,1.06,rest[:,1]))*ss(0.55,0.68,rest[:,1])
             *(np.sign(rest[:,0])==side))
        shrink=(0.16-0.10*np.clip(t,0,1))*win     # extra 16% prox -> 6% joelho (sobre G)
        delta+=-radial*shrink[:,None]
        medial=np.exp(-((np.abs(posed[:,0])-0.055)/0.045)**2)*(1-ss(0.35,0.6,t))*win*ss(0.02,0.10,posed[:,2])
        delta[:,0]+=side*0.006*medial
        a=np.array([side*0.030,0.462,0.085]); b=np.array([side*0.175,0.398,0.150])
        ab=b-a; tt=np.clip(((posed-a)@ab)/(ab@ab),0,1)
        dseg=np.linalg.norm(posed-(a+np.outer(tt,ab)),axis=1)
        crease=np.exp(-(dseg/0.025)**2)*win*ss(0.0,0.06,posed[:,2])
        delta[:,2]+=-0.004*crease; delta[:,1]+=-0.002*crease
    return graph_smooth(delta,36,0.5,mask_min=0.0003)

cap=cap_delta(); thigh2=thigh2_delta()
print('cap max mm',round(float(np.linalg.norm(cap,axis=1).max()*1000),1),
      'thigh2 max mm',round(float(np.linalg.norm(thigh2,axis=1).max()*1000),1),
      'thigh2 verts>2mm',int((np.linalg.norm(thigh2,axis=1)>0.002).sum()))
for label,p in [('G b',posed),('H b+cap+thigh2',posed+cap+thigh2)]:
    m=(rest[:,1]>0.62)&(rest[:,1]<1.02)
    prox=m&(posed[:,1]>0.36)&(posed[:,1]<0.48)&(posed[:,2]>0.05)
    print(label,'thigh x',np.round([p[m,0].min(),p[m,0].max()],3),
          'inner gap@prox',round(float(p[prox&(rest[:,0]>0),0].min()-p[prox&(rest[:,0]<0),0].max()),3),
          'frontz',round(float(p[(np.abs(rest[:,0])<0.12)&(rest[:,1]>1.24)&(rest[:,1]<1.48),2].max()),3),
          maxlocal(rest,p,idx))

# ---- textura areola desenhada: pele plana + disco c/ borda, bico c/ rim+highlight
# UV bico medido: (0.0585,0.7157) e (0.9415,0.7157); 1u~1000mm, 1v~668mm
W=1024; yy,xx=np.mgrid[0:W,0:W].astype(float)
skin=np.array([0.851,0.705,0.581])
img=np.tile(skin,(W,W,1))
for cu in (0.0585,0.9415):
    dx=(xx/W-cu)*1000.0; dy=(yy/W-0.7157)*668.0   # mm no plano do peito (y p/ baixo)
    r=np.sqrt(dx**2+dy**2)
    # areola r26: fill rosa c/ gradiente radial, borda definida (feather 1.5mm)
    wa=1-ss(24.5,26.0,r)
    areola=np.array([0.945,0.565,0.575])*(1-0.10*ss(0,26,r))[...,None]
    img=img*(1-wa[...,None])+areola*wa[...,None]
    ring=np.exp(-((r-25.2)/1.1)**2)               # anel de borda desenhado
    img=img*(1-0.55*ring[...,None])+np.array([0.80,0.38,0.44])[None,None,:]*(0.55*ring[...,None])
    # bico r11.5: mais saturado, rim escuro na base, highlight sup-esq
    wn=1-ss(10.0,11.5,r)
    nipc=np.array([0.90,0.42,0.46])*(1-0.12*ss(0,11.5,r))[...,None]
    img=img*(1-wn[...,None])+nipc*wn[...,None]
    rim=np.exp(-((r-11.0)/0.9)**2)
    img=img*(1-0.5*rim[...,None])+np.array([0.72,0.30,0.36])[None,None,:]*(0.5*rim[...,None])
    hl=np.exp(-(((dx+3.5)/3.2)**2+((dy+4.0)/2.6)**2))
    img=np.clip(img+0.16*hl[...,None]*np.array([1.0,0.85,0.85])[None,None,:],0,1)
Image.fromarray((np.clip(img,0,1)*255).astype(np.uint8)).save('skin_areola_H.png')
print('textura skin_areola_H.png gravada')

# ---- grava morphs + material textura (COLOR_0 branco p/ nao multiplicar)
c2=Cage('proj/cage.glb')
for ni,name,pi,prim,m in c2.meshes():
    if name!='body.011': continue
    names=m['extras']['targetNames']
    tb=acc_data(c2.js,c2.bin,prim['targets'][names.index('protoG_breast_b')]['POSITION']).astype(float)
    tc=acc_data(c2.js,c2.bin,prim['targets'][names.index('protoG_breast_c')]['POSITION']).astype(float)
    b2_rest=(tb+tc)/2.0
    for mname,delta_rest in [('protoH_cap',c2.delta_to_rest(prim,sm,cap)),
                             ('protoH_thigh2',c2.delta_to_rest(prim,sm,thigh2)),
                             ('protoH_breast_b2',b2_rest)]:
        ai=append_accessor(c2.js,c2.bin,delta_rest.astype(np.float32),'VEC3')
        ni_=append_accessor(c2.js,c2.bin,np.zeros_like(delta_rest,dtype=np.float32),'VEC3')
        prim.setdefault('targets',[]).append({'POSITION':ai,'NORMAL':ni_})
        names.append(mname)
        print(mname,'rest max mm',round(float(np.linalg.norm(delta_rest,axis=1).max()*1000),1))
    print('targets',names)
    # COLOR_0 branco
    rgba=np.ones((len(rest),4),dtype=np.float32)
    prim['attributes']['COLOR_0']=append_accessor(c2.js,c2.bin,rgba,'VEC4')
    # material clonado do G + textura areola H embutida
    mat=_c.deepcopy(c2.js['materials'][prim['material']]); mat['name']='skin.001_H_areola'
    png=open('skin_areola_H.png','rb').read()
    while len(c2.bin)%4: c2.bin.append(0)
    off=len(c2.bin); c2.bin.extend(png)
    c2.js['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(png)})
    c2.js.setdefault('images',[]).append({'bufferView':len(c2.js['bufferViews'])-1,
                                          'mimeType':'image/png','name':'skin_areola_H'})
    c2.js.setdefault('samplers',[]).append({'magFilter':9729,'minFilter':9987,'wrapS':10497,'wrapT':10497})
    c2.js.setdefault('textures',[]).append({'sampler':len(c2.js['samplers'])-1,
                                            'source':len(c2.js['images'])-1})
    mat['pbrMetallicRoughness']['baseColorTexture']={'index':len(c2.js['textures'])-1}
    mat['pbrMetallicRoughness']['baseColorFactor']=[1,1,1,1]
    c2.js['materials'].append(mat); prim['material']=len(c2.js['materials'])-1
    print('material',prim['material'],mat['name'])
save_glb('proj/cage.glb',c2.js,c2.bin)
np.savez('deltas_h.npz',cap=cap,thigh2=thigh2)
print('saved cage H')
