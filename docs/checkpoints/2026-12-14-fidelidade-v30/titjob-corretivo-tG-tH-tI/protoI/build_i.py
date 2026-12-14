"""Proto I sobre H: squeeze deliberado lateral (indentacao onde a palma dele
cuppa + bulge medial/frontal com preservacao de volume), coxa protoI_thigh3,
cap com gradiente macio (menos adesivo). Maos dele POV em build_hands_i.py,
grip dela na haste em search_i.py. So copias scratch, sem integracao.
Hide normativo dress_001*+panties_001* nos renders."""
from glblib import *
from harness import MW, pen_posed, maxlocal, Sim
import json, numpy as np, copy as _c
from scipy.sparse import csr_matrix
from PIL import Image

def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)

sim=Sim('proj/cage.glb'); c=sim.c
d=json.load(open('proj/dicts/depoisH6c.json')); sm=c.skin_mats(d)
mw=dict(MW); mw.update({'protoH_breast_b2':1.0,'protoG_thigh':1.0,
                        'protoH_cap':1.0,'protoH_thigh2':1.0})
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
restwin=ss(1.20,1.30,rest[:,1])*(1-ss(1.44,1.54,rest[:,1]))*(1-ss(0.14,0.18,np.abs(rest[:,0])))*ss(-0.01,0.04,rest[:,2])

# ---- squeeze I: palma lateral-inferior empurra p/ dentro/cima; volume
# deslocado incha medial/frontal (cleavage aperta, frente sobe) em vez de sumir.
def squeeze_delta():
    delta=np.zeros_like(posed)
    for side in (1,-1):
        contact=np.array([side*0.112,0.672,0.198])   # centro da palma dele
        dc=np.linalg.norm((posed-contact)*np.array([0.85,1.0,0.9]),axis=1)
        press=np.exp(-(dc/0.052)**2)*restwin
        delta[:,0]+=-side*0.011*press                # indentacao lateral 11mm
        delta[:,1]+=0.005*press                      # lift do cupping
        delta[:,2]+=-0.003*press                     # achata a lateral
        bulge_c=np.array([side*0.038,0.718,0.232])   # medial/frontal incha
        db=np.linalg.norm((posed-bulge_c)*np.array([1.0,1.0,0.7]),axis=1)
        bulge=np.exp(-(db/0.048)**2)*restwin*ss(0.14,0.20,posed[:,2])
        delta[:,2]+=0.0065*bulge
        delta[:,0]+=-side*0.004*bulge                # cleavage fecha
        delta[:,1]+=0.0025*bulge
        under=np.exp(-((posed[:,1]-0.628)/0.030)**2)*np.exp(-((np.abs(posed[:,0])-0.062)/0.045)**2)*restwin
        delta[:,1]+=0.004*under                      # dobra inferior sobe (sustentado)
    return graph_smooth(delta,10,0.4,mask_min=0.00012)

# ---- coxa I3: encolhe mais a secao (prox>joelho), abre medial, sem rasgar
def thigh3_delta():
    delta=np.zeros_like(posed)
    for side in (1,-1):
        hip=np.array([side*0.094,0.425,0.005]); knee=np.array([side*0.279,0.326,0.404])
        axis=knee-hip; L=np.linalg.norm(axis); u=axis/L
        rel=posed-hip; t=(rel@u)/L
        proj=hip+np.outer(np.clip(t,0,1)*L,u); radial=posed-proj
        r=np.linalg.norm(radial,axis=1)
        win=(ss(-0.05,0.08,t)*(1-ss(0.90,1.05,t))*(1-ss(0.12,0.16,r))
             *(1-ss(0.98,1.06,rest[:,1]))*ss(0.55,0.68,rest[:,1])
             *(np.sign(rest[:,0])==side))
        shrink=(0.10-0.06*np.clip(t,0,1))*win       # extra 10% prox -> 4% joelho (sobre G+H)
        delta+=-radial*shrink[:,None]
        medial=np.exp(-((np.abs(posed[:,0])-0.052)/0.042)**2)*(1-ss(0.35,0.6,t))*win*ss(0.02,0.10,posed[:,2])
        delta[:,0]+=side*0.004*medial
        a=np.array([side*0.030,0.462,0.085]); b=np.array([side*0.175,0.398,0.150])
        ab=b-a; tt=np.clip(((posed-a)@ab)/(ab@ab),0,1)
        dseg=np.linalg.norm(posed-(a+np.outer(tt,ab)),axis=1)
        crease=np.exp(-(dseg/0.025)**2)*win*ss(0.0,0.06,posed[:,2])
        delta[:,2]+=-0.003*crease
    return graph_smooth(delta,36,0.5,mask_min=0.0003)

sq=squeeze_delta(); th3=thigh3_delta()
print('squeeze max mm',round(float(np.linalg.norm(sq,axis=1).max()*1000),1),
      'thigh3 max mm',round(float(np.linalg.norm(th3,axis=1).max()*1000),1),
      'thigh3 verts>2mm',int((np.linalg.norm(th3,axis=1)>0.002).sum()))
for label,p in [('H b2',posed),('I b2+sq+th3',posed+sq+th3)]:
    print(label,'frontz',round(float(p[(np.abs(rest[:,0])<0.12)&(rest[:,1]>1.24)&(rest[:,1]<1.48),2].max()),3),
          'latx',round(float(np.abs(p[(rest[:,1]>1.24)&(rest[:,1]<1.48),0]).max()),3),
          maxlocal(rest,p,idx))

# ---- textura cap I: gradiente radial largo, sem anel duro, menos saturado
# UV bico medido no H: (0.0585,0.7157) e (0.9415,0.7157); 1u~1000mm, 1v~668mm
W=1024; yy,xx=np.mgrid[0:W,0:W].astype(float)
skin=np.array([0.851,0.705,0.581]); img=np.tile(skin,(W,W,1))
for cu in (0.0585,0.9415):
    dx=(xx/W-cu)*1000.0; dy=(yy/W-0.7157)*668.0
    r=np.sqrt(dx**2+dy**2)
    # areola: alpha sobe devagar do raio 21 ate o centro (feather ~9mm)
    wa=0.82*(1-ss(12.0,21.5,r))
    areola=np.array([0.920,0.640,0.615])*(1-0.05*ss(0,21,r))[...,None]
    img=img*(1-wa[...,None])+areola*wa[...,None]
    # bico: gradiente proprio, centro um pouco mais fundo, borda dissolvida
    wn=0.92*(1-ss(4.5,9.5,r))
    nipc=np.array([0.895,0.525,0.535])*(1-0.10*(1-ss(0,9.5,r)))[...,None]
    img=img*(1-wn[...,None])+nipc*wn[...,None]
    # sombra macia inferior + highlight difuso superior (sem rim desenhado)
    sh=np.exp(-(((dx-1.0)/7.0)**2+((dy-6.5)/4.5)**2))*(1-ss(8,14,r))
    img=np.clip(img-0.05*sh[...,None],0,1)
    hl=np.exp(-(((dx+3.0)/4.2)**2+((dy+3.8)/3.2)**2))
    img=np.clip(img+0.09*hl[...,None]*np.array([1.0,0.88,0.88])[None,None,:],0,1)
    # mottling sutil de baixa frequencia p/ nao ler adesivo chapado
    mot=0.012*np.sin(dx*0.55+dy*0.31)*np.sin(dy*0.47-dx*0.22)*(1-ss(14,22,r))
    img=np.clip(img+mot[...,None],0,1)
Image.fromarray((np.clip(img,0,1)*255).astype(np.uint8)).save('skin_areola_I.png')
print('textura skin_areola_I.png gravada')

# ---- grava morphs + troca textura (COLOR_0 branco e CLAMP ja vem do H)
c2=Cage('proj/cage.glb')
for ni,name,pi,prim,m in c2.meshes():
    if name!='body.011': continue
    names=m['extras']['targetNames']
    for mname,delta_rest in [('protoI_squeeze',c2.delta_to_rest(prim,sm,sq)),
                             ('protoI_thigh3',c2.delta_to_rest(prim,sm,th3))]:
        if mname in names: print('ja existe',mname); continue
        ai=append_accessor(c2.js,c2.bin,delta_rest.astype(np.float32),'VEC3')
        ni_=append_accessor(c2.js,c2.bin,np.zeros_like(delta_rest,dtype=np.float32),'VEC3')
        prim.setdefault('targets',[]).append({'POSITION':ai,'NORMAL':ni_})
        names.append(mname)
        print(mname,'rest max mm',round(float(np.linalg.norm(delta_rest,axis=1).max()*1000),1))
    print('targets',names)
    mat=c2.js['materials'][prim['material']]; mat['name']='skin.001_I_areola'
    tex=c2.js['textures'][mat['pbrMetallicRoughness']['baseColorTexture']['index']]
    samp=c2.js['samplers'][tex['sampler']]
    samp.update({'wrapS':33071,'wrapT':33071})   # CLAMP obrigatorio (UV u>1)
    png=open('skin_areola_I.png','rb').read()
    while len(c2.bin)%4: c2.bin.append(0)
    off=len(c2.bin); c2.bin.extend(png)
    c2.js['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(png)})
    im=c2.js['images'][tex['source']]; im['bufferView']=len(c2.js['bufferViews'])-1
    im['name']='skin_areola_I'
    print('material',prim['material'],mat['name'],'sampler',samp)
save_glb('proj/cage.glb',c2.js,c2.bin)
np.savez('deltas_i.npz',squeeze=sq,thigh3=th3)
print('saved cage I')
