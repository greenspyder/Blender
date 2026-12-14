"""Maos dele POV: extrai mao+antebraco da malha masculina existente
(male.glb do projeto, somente leitura; copia scratch), fecha grip por
rotacao geometrica dos dedos ao redor das bases (eixo de espalhamento),
material escuro, e posiciona cupando a lateral-inferior dos peitos com
antebraco vindo da camera (POV). Saida estatica proj/hands_pov.glb em
coordenadas de mundo da cena titjob. Sem malha procedural nova: a
geometria e a da mao masculina; so pose/posicao mudam."""
from glblib import *
import numpy as np, json, sys

MALE='/home/hatch/workspace/rose-1.4.10/phase-2-2/male-clean/DynamicInteraction/game/assets/male.glb'
# parametros ajustaveis por argv json
P=dict(curl=1.15, thumb_curl=0.55, scale=1.06,
       palm_x=0.132, palm_y=0.672, palm_z=0.236,
       finger_dir=[-0.45,0.72,-0.45], palm_normal=[-0.72,-0.12,-0.62],
       forearm_len=0.17)
if len(sys.argv)>1: P.update(json.loads(sys.argv[1]))
print('params',P)

c=Cage(MALE)
prim=None
for ni,name,pi,pr,m in c.meshes():
    if name=='body.008' and pi==0: prim=pr
pos,idx,j,w=c.prim_arrays(prim)
nrm=acc_data(c.js,c.bin,prim['attributes']['NORMAL']).astype(float)
dom=j[np.arange(len(pos)),np.argmax(w,axis=1)]
dom_name=np.array([c.joint_names[d] for d in dom])

def wsum(pred):
    mask=np.array([pred(n) for n in c.joint_names])
    return (w*mask[j]).sum(1)

def rot_axis(v,axis,ang):
    axis=axis/np.linalg.norm(axis)
    return v*np.cos(ang)+np.cross(axis,v)*np.sin(ang)+axis*np.dot(axis,v)*(1-np.cos(ang))

def extract(side):
    s=side  # 'L' mesh x+, 'R' x-
    hw=wsum(lambda n: n.endswith('.'+s) and n.startswith(('DEF-hand','DEF-f_','DEF-thumb','DEF-palm')))
    fw=wsum(lambda n: n in (f'DEF-forearm.{s}',f'DEF-forearm.{s}.001'))
    wrist=pos[dom_name==f'DEF-hand.{s}'].mean(0)
    # antebraco: so ate forearm_len do pulso (stub POV, sem cotovelo)
    keep=(hw>0.45)|((fw>0.45)&(np.linalg.norm(pos-wrist,axis=1)<P['forearm_len']))
    # frame local da malha em bind
    mid_tip=pos[dom_name==f'DEF-f_middle.03.{s}'].mean(0)
    idx_tip=pos[dom_name==f'DEF-f_index.03.{s}'].mean(0)
    pky_tip=pos[dom_name==f'DEF-f_pinky.03.{s}'].mean(0)
    thb_tip=pos[dom_name==f'DEF-thumb.03.{s}'].mean(0)
    e_f=mid_tip-wrist; e_f/=np.linalg.norm(e_f)
    e_s=idx_tip-pky_tip; e_s-=e_f*np.dot(e_s,e_f); e_s/=np.linalg.norm(e_s)
    e_p=np.cross(e_f,e_s)
    if np.dot(thb_tip-wrist,e_p)<0: e_s=-e_s; e_p=-e_p  # palma p/ lado do polegar, det+
    print(side,'wrist',np.round(wrist,3),'e_f',np.round(e_f,2),'e_s',np.round(e_s,2),'e_p',np.round(e_p,2),
          'thumb_off',np.round([np.dot(thb_tip-wrist,e) for e in (e_f,e_s,e_p)],3))
    p=pos.copy(); n=nrm.copy()
    # fecha grip: cada dedo gira ao redor da base, angulo cresce p/ ponta
    for fn,curl in [('f_index',0.95),('f_middle',1.05),('f_ring',1.12),('f_pinky',1.25)]:
        base=pos[dom_name==f'DEF-{fn}.01.{s}'].mean(0)
        fw_=wsum(lambda nm,fn=fn: nm.startswith(f'DEF-{fn}.') and nm.endswith('.'+s))
        sel=fw_>0.25
        t=np.clip(((p[sel]-base)@e_f)/0.085,0,1)
        ang=-curl*P['curl']*(t**1.3)   # sinal: ponta p/ lado da palma (e_p)
        # testa sinal com a ponta: queremos deslocamento +e_p
        test=rot_axis(mid_tip-base,e_s,-0.5)
        if np.dot(test-(mid_tip-base),e_p)<0: ang=-ang
        rel=p[sel]-base
        p[sel]=base+np.array([rot_axis(r,e_s,a) for r,a in zip(rel,ang)])
        n[sel]=np.array([rot_axis(r,e_s,a) for r,a in zip(n[sel],ang)])
    # polegar: oposicao, gira p/ palma/medial
    base=pos[dom_name==f'DEF-thumb.01.{s}'].mean(0)
    fw_=wsum(lambda nm: nm.startswith('DEF-thumb.') and nm.endswith('.'+s))
    sel=fw_>0.25
    t=np.clip(np.linalg.norm(p[sel]-base,axis=1)/0.075,0,1)
    axis=np.cross(e_f,e_p); axis/=np.linalg.norm(axis)
    ang=P['thumb_curl']*(t**1.2)
    test=rot_axis(thb_tip-base,axis,0.5)
    if np.dot(test-(thb_tip-base),e_p)<0: ang=-ang
    rel=p[sel]-base
    p[sel]=base+np.array([rot_axis(r,axis,a) for r,a in zip(rel,ang)])
    n[sel]=np.array([rot_axis(r,axis,a) for r,a in zip(n[sel],ang)])
    # tris inteiros dentro do keep
    tris=idx.reshape(-1,3); tkeep=keep[tris].all(1); tris=tris[tkeep]
    used=np.unique(tris); remap={v:i for i,v in enumerate(used)}
    tris=np.array([[remap[v] for v in t] for t in tris])
    return p[used],n[used],tris,wrist,(e_f,e_s,e_p)

def place(p,n,wrist,frame,side_sign):
    e_f,e_s,e_p=frame
    # frame desejado (mundo): dedo sobe/tras/medial, palma p/ dentro
    d_f=np.array(P['finger_dir'],float); d_f[0]*=side_sign; d_f/=np.linalg.norm(d_f)
    d_p=np.array(P['palm_normal'],float); d_p[0]*=side_sign
    d_p-=d_f*np.dot(d_p,d_f); d_p/=np.linalg.norm(d_p)
    d_s=np.cross(d_f,d_p)  # completa base (e_s local -> d_s se handedness bater)
    # local coords -> mundo: v = a e_f + b e_s + c e_p ; mapa e_f->d_f, e_p->d_p, e_s->cross(d_p,d_f) p/ manter mao
    d_s=np.cross(d_p,d_f)
    L=np.stack([e_f,e_s,e_p],axis=1); D=np.stack([d_f,d_s,d_p],axis=1)
    R=D@L.T
    if np.linalg.det(R)<0: print('WARN det<0 espelho',side_sign)
    palm=np.array([side_sign*P['palm_x'],P['palm_y'],P['palm_z']])
    origin=palm-d_f*0.055*P['scale']   # pulso atras/abaixo do centro da palma
    pw=(R@(p-wrist).T).T*P['scale']+origin
    nw=(R@n.T).T; nw/=np.linalg.norm(nw,axis=1,keepdims=True)
    return pw,nw

allp=[]; alln=[]; alli=[]; off=0
for side,sign in [('L',1),('R',-1)]:
    p,n,tris,wrist,frame=extract(side)
    pw,nw=place(p,n,wrist,frame,sign)
    print(side,'verts',len(pw),'tris',len(tris),'bbox',np.round(pw.min(0),3),np.round(pw.max(0),3))
    allp.append(pw); alln.append(nw); alli.append(tris+off); off+=len(pw)
Pp=np.vstack(allp); Nn=np.vstack(alln); Ii=np.vstack(alli).reshape(-1)

js={'asset':{'version':'2.0','generator':'titjob-protoI hands_pov'},
    'scene':0,'scenes':[{'nodes':[0]}],
    'nodes':[{'name':'hands_pov_dele','mesh':0}],
    'meshes':[{'name':'hands_pov','primitives':[{}]}],
    'materials':[{'name':'skin_dele_escura','doubleSided':True,
                  'pbrMetallicRoughness':{'baseColorFactor':[0.145,0.072,0.042,1.0],
                                          'metallicFactor':0.0,'roughnessFactor':0.55}}],
    'accessors':[],'bufferViews':[],'buffers':[{'byteLength':0}]}
binb=bytearray()
ai_p=append_accessor(js,binb,Pp.astype(np.float32),'VEC3')
ai_n=append_accessor(js,binb,Nn.astype(np.float32),'VEC3')
ai_i=append_accessor(js,binb,Ii.astype(np.uint32),'SCALAR')
js['meshes'][0]['primitives'][0]={'attributes':{'POSITION':ai_p,'NORMAL':ai_n},
                                  'indices':ai_i,'material':0}
save_glb('proj/hands_pov.glb',js,binb)
print('saved proj/hands_pov.glb verts',len(Pp),'tris',len(Ii)//3)
np.savez('hands_pov.npz',pos=Pp,idx=Ii)
