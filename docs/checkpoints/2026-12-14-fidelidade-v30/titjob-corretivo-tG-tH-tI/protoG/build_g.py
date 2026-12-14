"""Proto G: peca (bolas redondas curtas, glande fronteira suave por COLOR_0)
+ morphs protoG_breast_a/b/c (volume provisorio variantes + cap areola/bico
geometria C1 + clivagem/polo inferior) + protoG_thigh (corretivo coxa/virilha).
Sobre F (cage com protoF_breast; render G usa protoF=0 e variante G=1).
Areola sem textura-alvo: cor por vertice sutil + relevo geometrico.
So copias scratch, sem integracao."""
from glblib import *
from harness import MW, pen_posed, maxlocal, Sim
import json, numpy as np, copy as _c
from scipy.spatial import cKDTree
from scipy.sparse import csr_matrix

def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def write_acc(js,binb,ai,arr):
    a=js['accessors'][ai]; bv=js['bufferViews'][a['bufferView']]
    off=bv.get('byteOffset',0)+a.get('byteOffset',0)
    raw=np.ascontiguousarray(arr,dtype=np.float32).tobytes()
    binb[off:off+len(raw)]=raw
    if arr.ndim>1: a['min']=arr.min(0).tolist(); a['max']=arr.max(0).tolist()
def smooth_normals(pos,idx):
    tris=idx.reshape(-1,3); n=np.zeros_like(pos)
    fn=np.cross(pos[tris[:,1]]-pos[tris[:,0]],pos[tris[:,2]]-pos[tris[:,0]])
    for k in range(3): np.add.at(n,tris[:,k],fn)
    ln=np.linalg.norm(n,axis=1,keepdims=True); ln[ln==0]=1
    return n/ln

# ---------------- PECA G (de penis_orig) ----------------
js,binb=load_glb('penis_orig.glb')
# material unico branco: cor real vai em COLOR_0 (gradiente suave, sem split)
js['materials'][0]['pbrMetallicRoughness']['baseColorFactor']=[1,1,1,1]
js['materials'][0]['pbrMetallicRoughness']['roughnessFactor']=0.42
pr0=js['meshes'][0]['primitives'][0]
p0=acc_data(js,binb,pr0['attributes']['POSITION']).astype(np.float64)
new0=p0.copy()
wb=1-ss(1.085,1.150,p0[:,1])                      # peso bolas/base
# bolas REDONDAS CURTAS: comprime y p/ o pescoco (1.115) a 48%, largura quase
# mantida (-12% x, -4% z) => razao largura/altura sobe; desce so 6mm
new0[:,0]=-0.025+(p0[:,0]+0.025)*(1-0.24*wb)
new0[:,2]=0.158+(p0[:,2]-0.158)*(1-0.04*wb)
y_comp=1.115+(p0[:,1]-1.115)*0.58
new0[:,1]=p0[:,1]*(1-wb)+(y_comp-0.006)*wb
# dois lobos: sulco central (x~-0.025) empurra z p/ tras na parte baixa
sulco_c=np.exp(-((p0[:,0]+0.025)/0.010)**2)*wb*ss(1.13,1.06,p0[:,1])
new0[:,2]-=0.007*sulco_c
new0[:,0]+=np.sign(p0[:,0]+0.025)*0.0025*np.exp(-((np.abs(p0[:,0]+0.025)-0.018)/0.012)**2)*wb
# separacao base: pinca radial no pescoco y~1.128
axis_xz=np.array([-0.017,0.182])
groove=np.exp(-((p0[:,1]-1.128)/0.014)**2)
new0[:,0]=axis_xz[0]+(new0[:,0]-axis_xz[0])*(1-0.18*groove)
new0[:,2]=axis_xz[1]+(new0[:,2]-axis_xz[1])*(1-0.18*groove)
# glande: coroa 1.15, cupula achatada, sulco sob coroa (como F, levemente menor)
prof=np.interp(p0[:,1],[1.185,1.21,1.228,1.238,1.248,1.256],[1.0,1.04,1.15,1.10,0.94,0.74])
ctr=np.array([-0.013,0.205])
new0[:,0]=ctr[0]+(new0[:,0]-ctr[0])*prof
new0[:,2]=ctr[1]+(new0[:,2]-ctr[1])*prof
sulco=np.exp(-((p0[:,1]-1.222)/0.007)**2)
new0[:,0]=ctr[0]+(new0[:,0]-ctr[0])*(1-0.07*sulco)
new0[:,2]=ctr[1]+(new0[:,2]-ctr[1])*(1-0.07*sulco)
new0[:,1]=new0[:,1]+0.016*ss(1.225,1.256,p0[:,1])**2-0.009*ss(1.248,1.256,p0[:,1])
write_acc(js,binb,pr0['attributes']['POSITION'],new0)
idx0=acc_data(js,binb,pr0['indices']).reshape(-1).astype(np.int64)
write_acc(js,binb,pr0['attributes']['NORMAL'],smooth_normals(new0,idx0))
# Fronteira suave: UV custom (u=theta, v=altura) + textura gradiente ondulada.
# (COLOR_0 na peca foi ignorado pelo import Godot no teste G1: peca branca.)
theta=np.arctan2(new0[:,2]-ctr[1],new0[:,0]-ctr[0])
uv=np.stack([(theta+np.pi)/(2*np.pi),np.clip((new0[:,1]-1.03)/0.25,0,1)],axis=1)
pr0['attributes']['TEXCOORD_0']=append_accessor(js,binb,uv.astype(np.float32),'VEC2')
from PIL import Image
W=256; yy,xx=np.mgrid[0:W,0:W]; uu=xx/W; vv=yy/W  # v amostrado = linha/W (glTF v=0 topo)
th=uu*2*np.pi-np.pi
lim_v=(1.224+0.0030*np.sin(2*th+0.7)-0.0035*np.maximum(0,np.sin(th))-1.03)/0.25
y_tex=vv*0.25+1.03
w_g=ss(lim_v-0.028,lim_v+0.028,vv)
shaft=np.array([0.150,0.064,0.033]); glans=np.array([0.48,0.15,0.12])
img=shaft[None,None,:]*(1-w_g[...,None])+glans[None,None,:]*w_g[...,None]
wb_tex=1-ss(1.085,1.150,y_tex)
img=img*(1+0.18*wb_tex[...,None]*np.array([1.0,0.7,0.5])[None,None,:])
Image.fromarray((np.clip(img,0,1)**(1/2.2)*255).astype(np.uint8)).save('penis_gradient.png')
png=open('penis_gradient.png','rb').read()
while len(binb)%4: binb.append(0)
off=len(binb); binb.extend(png)
js['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(png)})
js.setdefault('images',[]).append({'bufferView':len(js['bufferViews'])-1,'mimeType':'image/png','name':'penis_gradient'})
js.setdefault('samplers',[]).append({'magFilter':9729,'minFilter':9987,'wrapS':10497,'wrapT':33071})
js.setdefault('textures',[]).append({'sampler':len(js['samplers'])-1,'source':len(js['images'])-1})
js['materials'][0]['pbrMetallicRoughness']['baseColorTexture']={'index':len(js['textures'])-1}
# prim1 casca posterior removida (como F); sem split de material
del js['meshes'][0]['primitives'][1]
save_glb('proj/penis_hibana.glb',js,binb)
for label,path in [('F_ref','../titjob-protoF-2026-12-14/proj/penis_hibana.glb'),('G','proj/penis_hibana.glb')]:
    pen=pen_posed(path); allp=np.vstack(pen); balls=allp[allp[:,1]<0.62]
    print(label,'posed y',round(float(allp[:,1].min()),3),round(float(allp[:,1].max()),3),
          'balls ymin',round(float(balls[:,1].min()),3),'largura',round(float(balls[:,0].max()-balls[:,0].min()),3),
          'profund',round(float(balls[:,2].max()-balls[:,2].min()),3),
          'altura<0.62',round(float(0.62-balls[:,1].min()),3))

# ---------------- MORPHS G (sobre cage F) ----------------
sim=Sim('proj/cage.glb'); c=sim.c
d=json.load(open('proj/dicts/depoisF6.json')); sm=c.skin_mats(d)
mw_f=dict(MW); mw_f['protoF_breast']=1.0
posed_f,_=sim.posed(d,mw_f)          # F completo
posed_e,_=sim.posed(d,MW)            # sem protoF (base p/ delta G)
rest,idx=sim.rest,sim.idx
tris=idx.reshape(-1,3)
edges=np.unique(np.sort(np.vstack([tris[:,[0,1]],tris[:,[1,2]],tris[:,[2,0]]]),axis=1),axis=0)
A=csr_matrix((np.ones(len(edges)*2),(np.concatenate([edges[:,0],edges[:,1]]),np.concatenate([edges[:,1],edges[:,0]]))),shape=(len(rest),len(rest)))
deg=np.asarray(A.sum(1)).ravel(); deg[deg==0]=1
def graph_smooth(delta,iters,lam=0.5,mask_min=0.0004):
    delta=delta.copy()
    for _ in range(iters):
        avg=A@delta/deg[:,None]
        m=(np.linalg.norm(delta,axis=1)>mask_min)[:,None]
        delta=delta+lam*m*(avg-delta)
    return delta
pen=pen_posed('proj/penis_hibana.glb'); penall=np.vstack(pen); pentree=cKDTree(penall)
def anti_clip(base,delta,min_mm=0.0012):
    new=base+delta; dist,ii=pentree.query(new)
    bad=(np.linalg.norm(delta,axis=1)>0.0008)&(dist<min_mm)
    if bad.any():
        away=new[bad]-penall[ii[bad]]; n=np.linalg.norm(away,axis=1,keepdims=True); n[n==0]=1
        new[bad]=penall[ii[bad]]+away/n*min_mm; delta=new-base
    return delta

f_delta=np.load('deltas_f.npz')['breast']   # delta posed do protoF_breast
restwin=ss(1.22,1.30,rest[:,1])*(1-ss(1.44,1.52,rest[:,1]))*(1-ss(0.13,0.17,np.abs(rest[:,0])))*ss(-0.01,0.04,rest[:,2])

def breast_shaping():
    """Clivagem + polo inferior redondo + slope superior (anti-prateleira)."""
    delta=np.zeros_like(posed_f)
    for side in (1,-1):
        # polo inferior: frente+baixo
        cen=np.array([side*0.060,0.655,0.195])
        dd=np.linalg.norm((posed_f-cen)*np.array([1.0,1.2,1.0]),axis=1)
        w=np.exp(-(dd/0.072)**2)*restwin*(np.sign(rest[:,0])==side)
        delta[:,2]+=0.009*w; delta[:,1]+=-0.006*w; delta[:,0]+=side*0.003*w
        # slope superior: recua (mata a prateleira)
        cen2=np.array([side*0.055,0.795,0.185])
        dd2=np.linalg.norm((posed_f-cen2)*np.array([1.0,1.3,1.0]),axis=1)
        w2=np.exp(-(dd2/0.065)**2)*restwin*(np.sign(rest[:,0])==side)
        delta[:,2]+=-0.007*w2; delta[:,1]+=0.002*w2
        # parede medial p/ fora: canal de clivagem p/ a haste
        wm=np.exp(-((posed_f[:,0]-side*0.020)/0.026)**2)*np.exp(-((posed_f[:,1]-0.715)/0.085)**2) \
           *ss(0.14,0.19,posed_f[:,2])*restwin*(np.sign(rest[:,0])==side)
        delta[:,0]+=side*0.007*wm; delta[:,2]+=-0.003*wm
    return graph_smooth(delta,24,0.5)

def cap_delta(scale=1.0):
    """Cap areola+bico: relevo geometrico C1 (coseno, derivada 0 na borda/centro)."""
    delta=np.zeros_like(posed_f)
    for side in (1,-1):
        nip=np.array([side*0.033,0.712,0.238])
        dn=np.linalg.norm((posed_f-nip)*np.array([1.0,1.0,0.55]),axis=1)
        out=np.array([side*0.28,-0.04,1.0]); out/=np.linalg.norm(out)
        r_a=0.024; h_a=0.0035*scale
        prof_a=np.where(dn<r_a,0.5+0.5*np.cos(np.pi*np.clip(dn/r_a,0,1)),0.0)
        r_n=0.0105; h_n=0.0090*scale
        prof_n=np.where(dn<r_n,0.5+0.5*np.cos(np.pi*np.clip(dn/r_n,0,1)),0.0)
        w=restwin*ss(0.10,0.16,posed_f[:,2])
        delta+=(h_a*prof_a+h_n*prof_n)[:,None]*out[None,:]*w[:,None]
    return graph_smooth(delta,3,0.35,mask_min=0.0002)

shape=breast_shaping()
variants={}
for name,vol,cap_s in [('a',1.0,1.0),('b',1.45,1.1),('c',1.9,1.2)]:
    delta=f_delta*vol+shape*(1.0+0.25*(vol-1.0))+cap_delta(cap_s)
    delta=anti_clip(posed_e,delta)
    variants[name]=delta
    p=posed_e+delta
    dist,_=pentree.query(p); out=[]
    for side in (1,-1):
        s=(np.sign(rest[:,0])==side)&(rest[:,1]>1.24)&(rest[:,1]<1.48)&(p[:,1]>0.60)&(p[:,1]<0.82)&(p[:,2]>0.15)
        q=p[s]
        out.append(f"s{side}:gap{dist[s].min()*1000:.1f}mm frontz{q[:,2].max():.3f} xmax{np.abs(q[:,0]).max():.3f}")
    print(f'breast_{name} vol{vol}', ' | '.join(out), maxlocal(rest,p,idx))

def thigh_delta():
    """Corretivo coxa/virilha: encolhe secao ao redor do eixo femur (proximal>
    joelho), abre medial, sulco inguinal. Topologia/morph, nao repintura."""
    delta=np.zeros_like(posed_f)
    for side in (1,-1):
        hip=np.array([side*0.094,0.425,0.005]); knee=np.array([side*0.279,0.326,0.404])
        axis=knee-hip; L=np.linalg.norm(axis); u=axis/L
        rel=posed_f-hip; t=(rel@u)/L
        proj=hip+np.outer(np.clip(t,0,1)*L,u); radial=posed_f-proj
        r=np.linalg.norm(radial,axis=1)
        win=(ss(-0.05,0.08,t)*(1-ss(0.92,1.05,t))*(1-ss(0.13,0.17,r))
             *(1-ss(0.98,1.06,rest[:,1]))*ss(0.55,0.68,rest[:,1])
             *(np.sign(rest[:,0])==side))
        shrink=(0.20-0.13*np.clip(t,0,1))*win          # 15% proximal -> 5% joelho
        delta+=-radial*shrink[:,None]
        # medial abre: verts internos proximais p/ fora (gap entre coxas)
        medial=np.exp(-((np.abs(posed_f[:,0])-0.055)/0.045)**2)*(1-ss(0.35,0.6,t))*win*ss(0.02,0.10,posed_f[:,2])
        delta[:,0]+=side*0.005*medial
        # sulco inguinal: vale ao longo do segmento virilha->lateral
        a=np.array([side*0.030,0.462,0.085]); b=np.array([side*0.175,0.398,0.150])
        ab=b-a; tt=np.clip(((posed_f-a)@ab)/(ab@ab),0,1)
        dseg=np.linalg.norm(posed_f-(a+np.outer(tt,ab)),axis=1)
        crease=np.exp(-(dseg/0.027)**2)*win*ss(0.0,0.06,posed_f[:,2])
        delta[:,2]+=-0.005*crease; delta[:,1]+=-0.002*crease
    return graph_smooth(delta,36,0.5,mask_min=0.0003)

thigh=thigh_delta()
p_thigh=posed_f+thigh
for label,p in [('F',posed_f),('F+thigh',p_thigh)]:
    m=(rest[:,1]>0.62)&(rest[:,1]<1.02)
    print(label,'thighband posed x',np.round([p[m,0].min(),p[m,0].max()],3),
          'inner gap@prox', end=' ')
    prox=m&(posed_f[:,1]>0.36)&(posed_f[:,1]<0.48)&(posed_f[:,2]>0.05)
    print(round(float(p[prox&(rest[:,0]>0),0].min()-p[prox&(rest[:,0]<0),0].max()),3),
          maxlocal(rest,p,idx))
print('thigh delta max mm',round(float(np.linalg.norm(thigh,axis=1).max()*1000),1),
      'verts>2mm',int((np.linalg.norm(thigh,axis=1)>0.002).sum()))

np.savez('deltas_g.npz',breast_a=variants['a'],breast_b=variants['b'],breast_c=variants['c'],thigh=thigh)

# grava morphs + COLOR_0 areola sutil (sem textura) no cage
c2=Cage('proj/cage.glb')
for ni,name,pi,prim,m in c2.meshes():
    if name!='body.011': continue
    for mname,delta in [('protoG_breast_a',variants['a']),('protoG_breast_b',variants['b']),
                        ('protoG_breast_c',variants['c']),('protoG_thigh',thigh)]:
        delta_rest=c2.delta_to_rest(prim,sm,delta)
        ai=append_accessor(c2.js,c2.bin,delta_rest.astype(np.float32),'VEC3')
        ni_=append_accessor(c2.js,c2.bin,np.zeros_like(delta_rest,dtype=np.float32),'VEC3')
        prim.setdefault('targets',[]).append({'POSITION':ai,'NORMAL':ni_})
        m.setdefault('extras',{}).setdefault('targetNames',[]).append(mname)
        print(mname,'rest max mm',round(float(np.linalg.norm(delta_rest,axis=1).max()*1000),1))
    print('targets',m['extras']['targetNames'])
    # COLOR_0: pele em tudo, areola/bico gradiente suave de baixo contraste
    skin=np.array([0.704060971736908,0.46724700927734375,0.30644598603248596])
    col=np.tile(skin,(len(rest),1))
    for side in (1,-1):
        nip=np.array([side*0.033,0.712,0.238])
        dn=np.linalg.norm((posed_f-nip)*np.array([1.0,1.0,0.55]),axis=1)
        w=restwin*ss(0.10,0.16,posed_f[:,2])
        areola=np.array([0.72,0.39,0.37]); nipc=np.array([0.65,0.28,0.32])
        wa=(1-ss(0.010,0.022,dn))*w
        col=col*(1-wa[:,None])+areola[None,:]*wa[:,None]
        wn=(1-ss(0.004,0.010,dn))*w
        col=col*(1-wn[:,None])+nipc[None,:]*wn[:,None]
    rgba=np.concatenate([np.clip(col,0,1)**(1/2.2),np.ones((len(col),1))],axis=1)  # vcol sRGB (linear escurecia no Godot)
    prim['attributes']['COLOR_0']=append_accessor(c2.js,c2.bin,rgba.astype(np.float32),'VEC4')
    # material clonado sem textura (o skin.001 original fica p/ outras malhas)
    mat=_c.deepcopy(c2.js['materials'][5]); mat['name']='skin.001_G_vcol'
    mat['pbrMetallicRoughness'].pop('baseColorTexture',None)
    mat['pbrMetallicRoughness']['baseColorFactor']=[1,1,1,1]
    c2.js['materials'].append(mat); prim['material']=len(c2.js['materials'])-1
    print('areola vcol + material',prim['material'],mat['name'])
save_glb('proj/cage.glb',c2.js,c2.bin)
print('saved cage G + penis G')
