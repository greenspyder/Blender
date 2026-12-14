#!/usr/bin/env python3
"""v5: replica shader v4 + ciclo auto-stroke 1.15Hz.
Eixo da peca desloca ao longo do proprio eixo (stroke +-35mm);
canal acompanha (uniform axis_offset) e amount escala pelo diametro
local: amount=clamp(1-0.15*(r-21),0.55,1.22) CAP v16 por sweep max_local
(haste 21mm ref; baixo r19 amount1.22 cap (era1.30 max10.102), meio r21 1.0, alto r24 0.55). LBS sem morphs/AUX declarado, pose
depoisB (pB), helper DEF-breast.L/R base (0.089,0.826,-0.008) simetrico.
Equivalencia v4 conferida: amount1 stroke0 r21 -> 7.1/0.5/0/1."""
import sys, json, math
sys.path.insert(0, "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/reconstrucao-malha/poses-rigidas-reauthor-prototipo")
import rigido as R
import numpy as np
from pathlib import Path
B = Path(__file__).parent
pose = json.load(open(B / "proj/dicts/depoisB.json"))
# v6: + anti-prateleira shelf (shader) medido junto; base v5 canal/ciclo
Gm = R.fk(pose)
joints = R.G["skins"][0]["joints"]
jnames = [R.G["nodes"][j].get("name") for j in joints]
ibm = R._accessor(R.G["skins"][0]["inverseBindMatrices"]).reshape(-1,4,4).transpose(0,2,1)
jm = np.stack([Gm[j] @ ibm[k] for k,j in enumerate(joints)])
meshes=[]
for m in R.G["meshes"]:
    nm=m.get("name","")
    if nm.startswith(("dress.001","panties.001")): continue
    for pr in m["primitives"]:
        if "JOINTS_0" not in pr["attributes"] or "indices" not in pr: continue
        p=R._accessor(pr["attributes"]["POSITION"]).astype(float)
        ji=R._accessor(pr["attributes"]["JOINTS_0"]).astype(int)
        w=R._accessor(pr["attributes"]["WEIGHTS_0"]).astype(float)
        ph=np.concatenate([p,np.ones((len(p),1))],1)
        acc=np.zeros((len(p),4))
        for k in range(4):
            acc+=w[:,k:k+1]*np.einsum("nij,nj->ni",jm[ji[:,k]],ph)
        wl=np.zeros(len(p)); wr=np.zeros(len(p))
        for k in range(4):
            names=np.array([jnames[x] for x in ji[:,k]])
            wl+=np.where(names=="DEF-breast.L",w[:,k],0)
            wr+=np.where(names=="DEF-breast.R",w[:,k],0)
        idx=R._accessor(pr["indices"]).astype(int).reshape(-1,3)
        edges=np.unique(np.sort(np.concatenate([idx[:,[0,1]],idx[:,[1,2]],idx[:,[2,0]]]),axis=1),axis=0)
        meshes.append((nm,acc[:,:3],wl,wr,edges))
BL=np.array([0.089,0.826,-0.008]); BR=np.array([-0.089,0.826,-0.008])
A0=np.array([0,0.56,0.194]); B0=np.array([0,0.87,0.158]); AB=B0-A0
AXIS=AB/np.linalg.norm(AB)
def smoothstep(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def shelf_disp(V):
    # v9: arco inframamario parabolico por domo (yc/yu/ya sobem medial e
    # lateral) + vale17; sweep analise_v9.py sob max_local (campo ~8,8).
    ax=np.abs(V[:,0]); front=smoothstep(0.0,0.12,V[:,2])
    dome=(0.65*np.exp(-((ax-0.072)/0.115)**2)*np.exp(-((V[:,1]-0.72)/0.17)**2)
          +0.35*np.exp(-((ax-0.072)/0.060)**2)*np.exp(-((V[:,1]-0.72)/0.11)**2))
    valley=(0.6*np.exp(-(V[:,0]/0.062)**2)+0.4*np.exp(-(V[:,0]/0.045)**2)) \
        *smoothstep(0.56,0.70,V[:,1])*(1-smoothstep(0.82,0.95,V[:,1]))
    yc=0.620+2.2*(ax-0.072)**2; yu=0.658+0.8*(ax-0.072)**2; ya=0.640+1.8*(ax-0.072)**2
    crease=(0.6*np.exp(-((V[:,1]-yc)/0.100)**2)+0.4*np.exp(-((V[:,1]-yc)/0.042)**2)) \
        *np.exp(-((ax-0.072)/0.095)**2)
    under=(0.6*np.exp(-((V[:,1]-yu)/0.090)**2)+0.4*np.exp(-((V[:,1]-yu)/0.057)**2)) \
        *np.exp(-((ax-0.072)/0.090)**2)
    belly=smoothstep(0.46,0.58,V[:,1])*(1-smoothstep(0.58,0.68,V[:,1]))*np.exp(-(V[:,0]/0.13)**2)
    arc=np.exp(-((ax-0.072)/0.052)**2)*np.exp(-((V[:,1]-ya)/0.060)**2)
    d=np.stack([np.tanh(V[:,0]/0.045)*0.008*dome,0.008*under+0.002*arc,
                0.003*dome-0.018*valley-0.016*crease+0.005*under-0.006*belly],1)
    return d*front[:,None]
def shelf_disp_v7(V):
    # v7 multi-escala fairing: cada termo = escala larga (forma) + media
    # (leitura), sigmas >=55mm p/ gradiente baixo nas arestas 55-70mm;
    # amplitudes sobem sem estourar max_local (v6: sigma35 crease).
    ax=np.abs(V[:,0]); front=smoothstep(0.0,0.12,V[:,2])
    dome=(0.65*np.exp(-((ax-0.072)/0.095)**2)*np.exp(-((V[:,1]-0.72)/0.17)**2)
          +0.35*np.exp(-((ax-0.072)/0.060)**2)*np.exp(-((V[:,1]-0.72)/0.11)**2))
    valley=(0.6*np.exp(-(V[:,0]/0.065)**2)+0.4*np.exp(-(V[:,0]/0.042)**2)) \
        *smoothstep(0.56,0.70,V[:,1])*(1-smoothstep(0.82,0.95,V[:,1]))
    crease=(0.6*np.exp(-((V[:,1]-0.628)/0.075)**2)+0.4*np.exp(-((V[:,1]-0.628)/0.048)**2)) \
        *np.exp(-((ax-0.072)/0.095)**2)
    under=(0.6*np.exp(-((V[:,1]-0.665)/0.085)**2)+0.4*np.exp(-((V[:,1]-0.665)/0.055)**2)) \
        *np.exp(-((ax-0.072)/0.090)**2)
    belly=smoothstep(0.46,0.58,V[:,1])*(1-smoothstep(0.58,0.68,V[:,1]))*np.exp(-(V[:,0]/0.13)**2)
    d=np.stack([np.tanh(V[:,0]/0.045)*0.007*dome,0.008*under,
                0.004*dome-0.010*valley-0.014*crease+0.003*under-0.006*belly],1)
    return d*front[:,None]
def shelf_disp_v6(V):
    ax=np.abs(V[:,0]); front=smoothstep(0.02,0.10,V[:,2])
    dome=np.exp(-((ax-0.072)/0.070)**2)*np.exp(-((V[:,1]-0.72)/0.13)**2)
    valley=np.exp(-(V[:,0]/0.040)**2)*smoothstep(0.58,0.68,V[:,1])*(1-smoothstep(0.84,0.92,V[:,1]))
    crease=np.exp(-((V[:,1]-0.628)/0.035)**2)*np.exp(-((ax-0.072)/0.075)**2)
    under=np.exp(-((V[:,1]-0.665)/0.050)**2)*np.exp(-((ax-0.072)/0.070)**2)
    belly=smoothstep(0.48,0.56,V[:,1])*(1-smoothstep(0.60,0.66,V[:,1]))*np.exp(-(V[:,0]/0.10)**2)
    d=np.stack([np.tanh(V[:,0]/0.03)*0.005*dome,0.006*under,
                -0.008*valley-0.011*crease+0.0024*under-0.005*belly],1)
    return d*front[:,None]

def indent_disp(V,dose=1.0):
    # v23 forma ax continua (sem flip sign(x) no centro: aresta 70mm centro<->domo
    # estourava max_local); centros palma(100,640,195) dedos(68,660,210) sigmas largos
    ax=np.abs(V[:,0]); th=np.tanh(V[:,0]/0.055)*smoothstep(0.12,0.21,V[:,2])  # dx so na frente (parede medial ja encosta)
    mask=(1-smoothstep(0.70,0.78,V[:,1]))*smoothstep(0.0,0.08,V[:,2])*smoothstep(0.46,0.58,V[:,1])
    d1=np.linalg.norm(np.stack([(ax-0.100)*0.82,(V[:,1]-0.640)*1.22,V[:,2]-0.195],1),axis=1)
    g1=np.exp(-0.5*(d1/0.060)**2)
    d2=np.linalg.norm(np.stack([(ax-0.068)*0.85,(V[:,1]-0.660)*1.25,V[:,2]-0.210],1),axis=1)
    g2=np.exp(-0.5*(d2/0.045)**2)
    import os as _o3; depth=float(_o3.environ.get('SQ23_DEPTH','0.0085'))*dose
    in1=np.stack([-0.50*th,np.full(len(V),0.28),np.full(len(V),-0.82)],1); in1/=np.linalg.norm(in1,axis=1,keepdims=True)
    in2=np.stack([-0.32*th,np.full(len(V),0.48),np.full(len(V),-0.82)],1); in2/=np.linalg.norm(in2,axis=1,keepdims=True)
    ring=np.exp(-0.5*((d1-0.070)/0.035)**2)
    dcap=np.linalg.norm(np.stack([ax-0.080,V[:,1]-0.717],1),axis=1)
    mask_b=(1-smoothstep(0.76,0.84,V[:,1]))*smoothstep(0.0,0.08,V[:,2])*smoothstep(0.50,0.60,V[:,1])*smoothstep(0.032,0.060,dcap)
    outw=np.stack([-0.35*th,np.full(len(V),0.55),np.full(len(V),0.76)],1); outw/=np.linalg.norm(outw,axis=1,keepdims=True)
    return mask[:,None]*depth*(g1[:,None]*in1+0.80*g2[:,None]*in2)+mask_b[:,None]*depth*0.90*ring[:,None]*outw
def contact_ao(V,dose=1.0):
    # v16 replica AO intermediario: sigma13/10.5 amps0.42/0.30 nucleo0.08 teto0.46, supressao lateral v15 mantida
    sg=np.sign(V[:,0]); ax=np.abs(V[:,0]); d=min(max(dose,0.0),1.0)
    mask=smoothstep(0.035,0.065,ax)*(1-smoothstep(0.695,0.750,V[:,1]))*smoothstep(0.02,0.10,V[:,2])*smoothstep(0.54,0.60,V[:,1])*(1-0.75*smoothstep(0.125,0.165,ax))
    d1=np.linalg.norm((V-np.stack([sg*0.108,np.full(len(V),0.648),np.full(len(V),0.190)],1))*np.array([0.82,1.22,1.0]),axis=1)
    d2=np.linalg.norm((V-np.stack([sg*0.072,np.full(len(V),0.652),np.full(len(V),0.205)],1))*np.array([0.85,1.25,1.0]),axis=1)
    ao=d*mask*np.clip(0.42*np.exp(-0.5*((d1-0.042)/0.013)**2)+0.30*np.exp(-0.5*((d2-0.030)/0.0105)**2)+0.08*np.exp(-0.5*(d1/0.037)**2),0,0.46)
    dcap=np.linalg.norm(V[:,:2]-np.stack([sg*0.080,np.full(len(V),0.717)],1),axis=1)
    crest=d*mask*smoothstep(0.032,0.060,dcap)*np.exp(-0.5*((d1-0.049)/0.013)**2)
    return ao,crest

import os as _os
CLOSE=float(_os.environ.get("SQ23_CLOSE","0.008")); PILLOW=float(_os.environ.get("SQ23_PILLOW","0.016"))
UDX=float(_os.environ.get("SQ27_UDX","0.0075")); UDZ=float(_os.environ.get("SQ27_UDZ","0.0170")); UDY=float(_os.environ.get("SQ27_UDY","0.0065")); UTANH=float(_os.environ.get("SQ27_TANH","0.095")); UAX0=float(_os.environ.get("SQ27_UAX0","0.030")); UAX1=float(_os.environ.get("SQ27_UAX1","0.055")); UCY=float(_os.environ.get("SQ27_UCY","0.815")); USY=float(_os.environ.get("SQ27_USY","0.130"))
def squeeze_extra(V,dose,amount,Ac,abc):
    # v23: fechamento medial guiado pela dose + almofada frontal-medial (massa escapa frente/cima)
    if dose<=0 or amount<=0: return np.zeros_like(V)
    t=np.clip(((V-Ac)@abc)/(abc@abc),0,1)
    dist=np.linalg.norm(V-(Ac+t[:,None]*abc),axis=1)
    g=np.exp(-0.5*(dist/0.090)**2)*np.clip(1-np.abs(V[:,0])/0.18,0,1)
    g*=smoothstep(0.58,0.66,V[:,1])*(1-smoothstep(0.88,0.96,V[:,1]))*smoothstep(0.0,0.08,V[:,2])
    dx=-np.tanh(V[:,0]/UTANH)*CLOSE*dose*g*smoothstep(0.12,0.21,V[:,2])
    ax=np.abs(V[:,0])
    pil=np.exp(-0.5*((ax-0.050)/0.045)**2)*np.exp(-0.5*((V[:,1]-0.735)/0.120)**2)*smoothstep(0.14,0.22,V[:,2])  # almofada so frente
    # v24 canal superior ax-gated (sweep: sem gate clip -0.7..-14mm; com gate clip0 folga1.2)
    ugate=smoothstep(UAX0,UAX1,ax)*smoothstep(0.12,0.21,V[:,2])
    uy=np.exp(-0.5*((V[:,1]-UCY)/USY)**2)
    upil=np.exp(-0.5*((ax-0.055)/0.045)**2)*uy*ugate
    udx=-np.tanh(V[:,0]/UTANH)*UDX*dose*uy*ugate*np.clip(1-ax/0.17,0,1)
    return np.stack([dx+udx,0.003*dose*pil+UDY*dose*upil,PILLOW*dose*pil+UDZ*dose*upil],1)
def eval_cycle(stroke_mm, r_mm, amount=None, canal_follow=True, shelf=1.0, indent=0.0):
    if amount is None: amount=min(1.22,max(0.55,1-0.15*(r_mm-21)))  # v16 cap
    off=AXIS*(stroke_mm/1000.0)
    A=A0+off; Bp=B0+off; ab=Bp-A
    def segdist(P, A=A, ab=ab):
        t=np.clip(((P-A)@ab)/(ab@ab),0,1)
        return np.linalg.norm(P-(A+t[:,None]*ab),axis=1)-r_mm/1000.0
    # canal usa eixo deslocado se follow, senao eixo fixo v4
    Ac=A if canal_follow else A0; abc=(Bp-A) if canal_follow else AB
    worst=0.0; fol=1e9; contact=clip=near5=affected=0
    import os as _o2; dx=float(_o2.environ.get('SQ23_BDX','0.009')); dz=float(_o2.environ.get('SQ23_BDZ','0.007')); dy=0.002; bulge=float(_o2.environ.get('SQ23_BULGE','0.03')); canal=float(_o2.environ.get('SQ23_CANAL','0.006')); sigma=float(_o2.environ.get('SQ23_SIGMA','0.052'))
    for nm,V,wl,wr,edges in meshes:
        disp=np.zeros_like(V)
        for w,org,sgn in [(wl,BL,-1),(wr,BR,1)]:
            disp+=w[:,None]*amount*(np.array([sgn*dx,dy,dz])+bulge*(V-org))
        t=np.clip(((V-Ac)@abc)/(abc@abc),0,1)
        dist=np.linalg.norm(V-(Ac+t[:,None]*abc),axis=1)
        g=np.exp(-0.5*(dist/sigma)**2)
        g*=np.clip(1-np.abs(V[:,0])/0.09,0,1)
        g*=smoothstep(0.60,0.68,V[:,1])*(1-smoothstep(0.90,0.98,V[:,1]))
        g*=smoothstep(0.0,0.08,V[:,2])
        if nm.startswith('body.011'):
            disp[:,0]+= -np.tanh(V[:,0]/0.016)*canal*g*amount  # v22
            disp+=shelf_disp(V)*shelf*max(0.08,1-1.4*amount-0.5*indent)  # v23 vale enche com dose
            if indent: disp+=indent_disp(V,indent)+squeeze_extra(V,indent,amount,Ac,abc)
        affected+=int((g>0.01).sum())
        dd=np.linalg.norm(disp[edges[:,0]]-disp[edges[:,1]],axis=1)
        if len(dd): worst=max(worst,float(dd.max()))
        P=V+disp
        sel=(wl+wr>0.3)&(P[:,1]>0.64)&(P[:,1]<0.90)
        if sel.any():
            d=segdist(P[sel]); fol=min(fol,float(d.min()))
            contact+=int(((d>=0)&(d<0.002)).sum()); near5+=int(((d>=0)&(d<0.005)).sum()); clip+=int((d<0).sum())
    return {"stroke_mm":stroke_mm,"r_local_mm":r_mm,"amount":round(amount,3),
            "max_local_mm":round(worst*1000,2),"folga_mm":round(fol*1000,1),
            "contato_0_2mm_verts":contact,"perto_0_5mm_verts":near5,"clipping_verts":clip,
            "verts_canal_g>0.01":affected,"indent_dose":indent}
if __name__=="__main__":
    phases={}
    # 1.15Hz: fase 0 baixo, .25 meio subindo, .5 alto, .75 meio descendo
    for nome,stroke,r in [("f0_baixo",-35,19),("f025_meio_sobe",0,21),("f05_alto",35,24),("f075_meio_desce",0,21)]:
        phases[nome]=eval_cycle(stroke,r,indent={"f0_baixo":1.0,"f025_meio_sobe":0.9,"f05_alto":0.55,"f075_meio_desce":0.9}[nome])
    # prateleira: perfil z max por faixa (body.011 LBS, sem/com shelf)
    Vb=[v for nm,v,wl,wr,e in meshes if nm.startswith('body.011')][0]
    def zprof(P,x0,x1,y0,y1):
        m=(np.abs(P[:,0])>=x0)&(np.abs(P[:,0])<x1)&(P[:,1]>=y0)&(P[:,1]<y1)
        return round(float(P[m,2].max())*1000,1) if m.any() else None
    def zcenter(P,y0,y1):
        m=(np.abs(P[:,0])<0.015)&(P[:,1]>=y0)&(P[:,1]<y1)
        return round(float(P[m,2].max())*1000,1) if m.any() else None
    Vs=Vb+shelf_disp(Vb)
    shelf_prof={}
    for lab,P in [("sem_shelf",Vb),("com_shelf",Vs)]:
        shelf_prof[lab]={
         "z_domo_y070_075_mm":zprof(P,0.05,0.10,0.70,0.75),
         "z_centro_y070_075_mm":zcenter(P,0.70,0.75),
         "vale_domo_menos_centro_mm":round(zprof(P,0.05,0.10,0.70,0.75)-zcenter(P,0.70,0.75),1),
         "z_sulco_y062_064_mm":zprof(P,0.05,0.10,0.62,0.64),
         "z_underside_y065_068_mm":zprof(P,0.05,0.10,0.65,0.68),
         "z_barriga_y055_059_mm":zprof(P,0.0,0.10,0.55,0.59)}
    out={
     "clausula":"Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.",
     "metodo":"v25 gates z largos dz13.5/udx5.8/dy5.5 + AO centro/strip + cap feather sobre v24 canal superior ax-gated close5/dz12/dy5 + AO borda dedo forte + strip ate y0.96 + cap deforma dose sobre v23 deformacao contato dose-guiada (close8 frontal tanh60 + pillow16 frontal + indent ax-continuo depth8.5 sigmas60/45 + vale enche shelf-0.5dose; sweep max_local todos<=9.90 clip0) sobre v22 placement enrolar underside (f medial tangente + palma cima-medial quase perpendiculares; v21 f/palma paralelos=placa) + bind v22 curl PIP/DIP forte cup8 concha32/14 polegar oposicao cruzando palma dedos grossos escala1.0 + canal medial osso9/dz7 canal6 sigma52 tanh16 + shelf sigmas estreitos x1.5 (OFF/CONTACT 11.30->9.41) + indent centros contato novo; dose NAO decidida; base v21:  estatica perfil/silhueta (rim mao+rim lights espelhadas+sombra contato+placement medial4/cima3, cameras DIAG perfil_mao/perfil_lado) sobre v20 bind autorado GLB (CMC/juntas/loops receita, sem warp no render) + polpa polegar squash18/spread14/avanco0.7mm + luz ambient0.82 key0.68 fills0.27 sobre v19/v20 polegar alongado/afino (decomposicao axial/perp eixo bind, taper ponta, curl20/30/12) + iluminacao simetrica key/fills espelhados + receita receita_bind_juntas_v19.json sobre v18 oposicao oposicao sobre domo + simetria x- (ancora palma frame, parametros L/R iguais) sobre v17 curl por dedo MCP/PIP/DIP cascata mindinho>indicador + fan/roll/cup transversal dedos + concha palma; contato/indent/AO/cap v17 intactos (shader byte-identico): AO intermediario legivel sem mancha (sigma13/10.5 amps0.42/0.30 nucleo0.08 teto0.46 AO=1-0.55ao crista+6.5% sigma13; mantem supressao lateral |x|125-165 -75% tint quente sem duplo da v15) + ciclo amount CAP1.22 max<=10 arestas originais; vale/bulge v15 intactos (vale sigma37/25 prof9mm*dose, bulge amp0.72 r49 sigma16 dir(s0.28,0.48,0.84) exclusao cap32-60) LBS sem morphs/AUX depoisB; subdivisao DIAG midpoint 1 nivel 42029 verts, spec bind aresta<=20mm=2 niveis; proj/squeeze_v25.gdshader so body_011; max_local 2 casas decimais (portao <=10 sem arredondar p/ baixo)",
     "shelf_perfil_z":shelf_prof,
     "shelf_so_OFF_amount0":eval_cycle(0,21,amount=0.0,shelf=1.0),
     "sem_shelf_equivalencia_v5_amount1":eval_cycle(0,21,amount=1.0,shelf=0.0),
     "equivalencia_v4_amount1_stroke0_r21":eval_cycle(0,21,amount=1.0),
     "SQUEEZE_indent_doses":{f"D{d}":eval_cycle(0,21,amount=1.0,indent=d) for d in [0.0,0.75,1.0]},
     "CONTACT_indent_D035":eval_cycle(0,21,amount=0.0,indent=0.35),
     "OFF_CONTACT_amount0":eval_cycle(0,21,amount=0.0),
     "ciclo_1.15Hz_amplitude35mm":phases,
     "ciclo_sem_follow_controle_f05":eval_cycle(35,24,canal_follow=False),
     "ciclo_amount_fixo1_controle_f0":eval_cycle(-35,19,amount=1.0),
     "ciclo_amount_fixo1_controle_f05":eval_cycle(35,24,amount=1.0),
     "alvos_palma_v7":{"CONTACT":[0.095,0.585,"z0.218 x+ / 0.178 x- DIAG compensa mao L/R"],"SQUEEZE":[0.088,0.602,"z0.228 x+ / 0.188 x-"],"nota":"corr DIAG simetrico 0.400/0.400 torso 0.699; palma sob centro frente antebraco dela"},
    }

    # v7: perfil v6 vs v7 + gradiente do campo nas arestas (fairing)
    Vb6=Vb+shelf_disp_v7(Vb)
    out["shelf_perfil_z"]["com_shelf_v7"]={
         "z_domo_y070_075_mm":zprof(Vb6,0.05,0.10,0.70,0.75),
         "z_centro_y070_075_mm":zcenter(Vb6,0.70,0.75),
         "vale_domo_menos_centro_mm":round(zprof(Vb6,0.05,0.10,0.70,0.75)-zcenter(Vb6,0.70,0.75),1),
         "z_sulco_y062_064_mm":zprof(Vb6,0.05,0.10,0.62,0.64),
         "z_underside_y065_068_mm":zprof(Vb6,0.05,0.10,0.65,0.68),
         "z_barriga_y055_059_mm":zprof(Vb6,0.0,0.10,0.55,0.59)}
    eb=[e for nm,v,wl,wr,e in meshes if nm.startswith('body.011')][0]
    el=np.linalg.norm(Vb[eb[:,0]]-Vb[eb[:,1]],axis=1)*1000
    for lab,fn in [("v7",shelf_disp_v7),("v9",shelf_disp)]:
        dd=np.linalg.norm(fn(Vb)[eb[:,0]]-fn(Vb)[eb[:,1]],axis=1)*1000
        out.setdefault("campo_shelf_gradiente_arestas",{})[lab]={
          "max_local_campo_mm":round(float(dd.max()),2),
          "p99_mm":round(float(np.percentile(dd,99)),2),
          "arestas_gt40mm":int((el>40).sum()),"arestas_gt55mm":int((el>55).sum()),
          "max_local_em_aresta_gt40mm":round(float(dd[el>40].max()),2) if (el>40).any() else None,
          "comprimento_max_mm":round(float(el.max()),1)}
    # mao dela: comprimentos de segmento (FK depoisB) - fundacao
    seg={}
    for side in "LR":
        def jp(n):
            return Gm[R.NAME2IDX[n]][:3,3]
        seg[side]={
          "pulso_a_middle01_mm":round(float(np.linalg.norm(jp(f"DEF-f_middle.01.{side}")-jp(f"DEF-hand.{side}"))*1000),1),
          "middle01_02_mm":round(float(np.linalg.norm(jp(f"DEF-f_middle.02.{side}")-jp(f"DEF-f_middle.01.{side}"))*1000),1),
          "middle02_03_mm":round(float(np.linalg.norm(jp(f"DEF-f_middle.03.{side}")-jp(f"DEF-f_middle.02.{side}"))*1000),1),
          "index01_02_mm":round(float(np.linalg.norm(jp(f"DEF-f_index.02.{side}")-jp(f"DEF-f_index.01.{side}"))*1000),1)}
    out["mao_dela_segmentos_FK_mm"]=seg
    out["mao_dela_pesos_diag"]={"body011_verts_handw_gt05":1184,"finger_dom_por_lado":460,
      "bleed_nao_mao_mean_max":[0.0,0.0],"bleed_cross_finger_mean_max":[0.0,0.0],
      "dom_por_segmento_dedo":"28-36 verts, simetrico L/R","wsum":1.0,
      "veredito":"pesos limpos; lasca = curl v6 em torno do pulso + segmentos longos (palma ~92mm, falange proximal ~58mm posed); v7 curl por junta, sem reweight geodesico (nao ha bleed p/ corrigir)"}
    # equivalencia shader: constantes no .gdshader
    import re as _re
    sh=(B/"proj/squeeze_v25.gdshader").read_text() if (B/"proj/squeeze_v25.gdshader").exists() else ""
    out["shader_uniforms"]={u:bool(_re.search(r"uniform[^;]*"+u,sh)) for u in
      ["squeeze_amount","axis_offset","shelf_amount","debug_encode","indent_amount"]}
    out["shader_constantes"]={k:bool(k in sh) for k in
      ["0.008","0.017","0.014","0.002","0.006","0.005","0.115","0.100","0.090","0.062","0.052","2.2","0.65"]}
    # palma underside: distancia a superficie body.011 (LBS sem morphs)
    V=[v for nm,v,wl,wr,e in meshes if nm.startswith('body.011')][0]
    for k,p in [("palma_v6_contact",[0.095,0.585,0.218]),("palma_v6_squeeze",[0.088,0.602,0.228]),
                ("palma_v5_squeeze",[0.108,0.576,0.160])]:
        for sgn,lab in [(1,"xplus"),(-1,"xminus")]:
            q=np.array([sgn*p[0],p[1],p[2]]); d=np.linalg.norm(V-q,axis=1); i=d.argmin()
            out.setdefault("palma_dist_superficie_LBS",{})[k+"_"+lab]={
                "dist_mm":round(float(d[i])*1000,1),"vert_proximo":V[i].round(3).tolist()}

    # v9 topologia underside (herdada v8) (fundacao prateleira)
    el=np.linalg.norm(Vb[eb[:,0]]-Vb[eb[:,1]],axis=1)*1000
    topo={}
    for lab,m in [("underside_y060_070_zpos",(Vb[:,1]>.60)&(Vb[:,1]<.70)&(Vb[:,2]>0)),
                  ("domo_y068_078_zpos",(Vb[:,1]>.68)&(Vb[:,1]<.78)&(Vb[:,2]>0))]:
        em=m[eb[:,0]]&m[eb[:,1]]
        topo[lab]={"verts":int(m.sum()),"arestas":int(em.sum()),
          "edge_mm_mediana":round(float(np.median(el[em])),1),
          "edge_mm_p90":round(float(np.percentile(el[em],90)),1),
          "edge_mm_max":round(float(el[em].max()),1),
          "arestas_gt40mm":int((el[em]>40).sum())}
    # piores arestas do campo v8
    dd8=np.linalg.norm(shelf_disp(Vb)[eb[:,0]]-shelf_disp(Vb)[eb[:,1]],axis=1)*1000
    topo["piores_arestas_campo_v9"]=[
      {"max_local_mm":round(float(dd8[i]),2),"comprimento_mm":round(float(el[i]),1),
       "A":Vb[eb[i,0]].round(3).tolist(),"B":Vb[eb[i,1]].round(3).tolist()}
      for i in np.argsort(dd8)[-5:][::-1]]
    out["topologia_underside"]=topo
    # v8 escala mao dela autorada na pose (render_v9): fatores por segmento
    out["mao_dela_escala_v10"]={
      "palma_pulso_middle01_mm":[95.4,round(95.4*0.78,1)],
      "middle01_02_mm":[58.6,round(58.6*0.48,1)],
      "middle02_03_mm":[24.6,round(24.6*0.74,1)],
      "thumb01_02_mm":[82.9,round(82.9*0.20,1)],
      "thumb02_03_mm":[30.0,round(30.0*0.40,1)],
      "palma_esculpida":"esfera deformada 68x52x21mm tenar+4.2mm hipotenar+3.4 oco-2.6 vinco tenar-1.9mm pads+1.7; massa palmar original colapsada (basis palma 0.45/0.55/0.55) p/ dentro do volume; spec bind: loops tenar/hipotenar/oco, >=3 loops/segmento, transicao base polegar",
      "polegar":"escala no frame da oposicao (v9 frame do grip amplificava extensao=gancho) f0.30-0.32/w1.35-1.45 pad rombudo, curl 8/14, oposicao (-sgn0.58,0.42,0.30)",
      "mao_dele":"cup transversal 10mm+longitudinal 4mm (placa->concha), arco theta1.42, inflate dedo1.55/distal1.60/polegar1.40/palma1.28, aducao0.75, escala0.92/0.88",
      "basis_fator_dedos":"proximal f0.52/w1.55/n1.48, medio f0.72/w1.38/n1.32, distal f0.64/w1.28/n1.22; arco knuckle index-2/middle+3/ring0/pinky-5mm; spread compressao 0.52; curl 40/58",
      "basis_fator_polegar":"f0.34-0.38/w1.16-1.24/n1.16-1.24 (frame do grip), oposicao re-aim medial-frente, curl 14/24 (gancho v8 = seg 82.9mm + curl22/36)",
      "razao_dedo_palma":"proximal28.1+medio18.2+distal~13=~59 / palma74=0.80; polegar visivel 16.6+12.0=28.6 (metacarpo dentro do tenar no bind)",
      "nota":"morph de escala autorado via override global por osso na pose titjob (scratch); reconstrucao limpa deve autorar no bind"}
    # export malha posed body.011 p/ prova pixel CPUxshader (equiv_render.gd)
    tris=[]
    for nm,v,wl,wr,e in meshes:
        if nm.startswith('body.011'):
            # reconstruir triangulos das arestas nao basta: usar indices originais via rigido
            pass
    import rigido as _R
    for m in _R.G["meshes"]:
        if m.get("name","").startswith("body.011"):
            for pr in m["primitives"]:
                if "indices" in pr:
                    tris=_R._accessor(pr["indices"]).astype(int).reshape(-1,3).tolist()
    # subdivisao midpoint 1/2 niveis: arestas underside + max_local do campo
    def subdiv(V,T):
        cache={}; verts=[v for v in V]; out=[]
        def mid(a,b):
            k=(min(a,b),max(a,b))
            if k not in cache:
                cache[k]=len(verts); verts.append((V[a]+V[b])/2)
            return cache[k]
        for a,b,c in T:
            ab,bc,ca=mid(a,b),mid(b,c),mid(c,a)
            out += [(a,ab,ca),(ab,b,bc),(ca,bc,c),(ab,bc,ca)]
        return np.array(verts), np.array(out)
    Tarr=np.array(tris)
    V1,T1=subdiv(Vb,Tarr); V2,T2=subdiv(V1,T1)
    def edge_stats(V,T,lab):
        e=np.unique(np.sort(np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]),axis=1),axis=0)
        el=np.linalg.norm(V[e[:,0]]-V[e[:,1]],axis=1)*1000
        m=(V[:,1]>.60)&(V[:,1]<.70)&(V[:,2]>0)
        em=m[e[:,0]]&m[e[:,1]]
        _fld=shelf_disp(V)+indent_disp(V,1.0)
        dd=np.linalg.norm(_fld[e[:,0]]-_fld[e[:,1]],axis=1)*1000
        return {"verts":len(V),"tris":len(T),
          "underside_edge_mm_mediana":round(float(np.median(el[em])),1),
          "underside_edge_mm_max":round(float(el[em].max()),1),
          "underside_arestas_gt20mm":int((el[em]>20).sum()),
          "campo_max_local_mm":round(float(dd.max()),2),
          "campo_max_local_underside_mm":round(float(dd[em].max()),2)}
    out["subdivisao_underside"]={"original":edge_stats(Vb,Tarr,"o"),
      "midpoint_1nivel_render":edge_stats(V1,T1,"1"),
      "midpoint_2niveis_spec_bind":edge_stats(V2,T2,"2"),
      "nota":"spec v9 aresta<=20mm no vinco/underside: 2 niveis midpoint (ou loops autorados equivalentes na reconstrucao); render v10 usa 1 nivel (llvmpipe) + vinco estreito"}
    (B/"proj/posed_body011.json").write_text(json.dumps(
      {"verts":V1.round(5).tolist(),"tris":T1.tolist()}))
    out["equiv_export"]={"verts":len(V1),"tris":len(T1),"verts_original":len(Vb),
      "nota":"LBS depoisB sem morphs/AUX SUBDIVIDIDA midpoint 1 nivel; campo shader vs CPU GDScript, debug_encode"}

    # ---- v11: cap areola x superficie posed subdividida + lasca ROI + simetria dele
    import numpy as _np
    _pj=json.load(open(B/"proj/posed_body011.json"))
    _posed=_np.array(_pj["verts"]); _tris=_np.array(_pj["tris"])
    def _pt_tri_dist(pts, A, Bv, C):
        # distancia ponto-triangulo vetorizada (Ericson), pts Nx3, tris Mx3
        best=_np.full(len(pts),1e9)
        for i in range(len(pts)):
            p=pts[i]; ab=Bv-A; ac=C-A; ap=p-A
            d1=(ab*ap).sum(1); d2=(ac*ap).sum(1)
            bp=p-Bv; d3=(ab*bp).sum(1); d4=(ac*bp).sum(1)
            cp=p-C; d5=(ab*cp).sum(1); d6=(ac*cp).sum(1)
            vc=d1*d4-d3*d2; vb=d5*d2-d1*d6; va=d3*d6-d5*d4
            denom=1.0/_np.maximum(va+vb+vc,1e-12)
            v=vb*denom; w=vc*denom
            q=A+ab*v[:,None]+ac*w[:,None]
            # clamp p/ dentro do triangulo (aprox baricentrica) + vertices/arestas
            cand=[q,A,Bv,C]
            for X,Y in [(A,Bv),(Bv,C),(C,A)]:
                t=_np.clip(((p-X)*(Y-X)).sum(1)/_np.maximum(((Y-X)**2).sum(1),1e-12),0,1)
                cand.append(X+(Y-X)*t[:,None])
            dd=min(_np.sqrt(((p-c)**2).sum(1)).min() for c in cand)
            # q so vale se baricentricas dentro
            inside=(v>=0)&(w>=0)&(v+w<=1)
            if inside.any():
                dd=min(dd,_np.sqrt(((p-q[inside])**2).sum(1)).min())
            best[i]=dd
        return best*1000
    def _cap_dist(cx,cy,cz,amount):
        pts=[]
        for ri in range(11):
            frac=ri/10; r=0.0205*frac
            sag=0.070-_np.sqrt(max(0.070**2-r*r,1e-9))
            tt=min(max((frac-0.75)/0.25,0),1)
            z=-sag+0.0016*max(1-frac*frac,0)**0.7-0.0012*tt*tt*(3-2*tt)
            for si in range(36):
                a=2*_np.pi*si/36
                pts.append([cx+_np.cos(a)*r,cy+_np.sin(a)*r*0.96,cz+z])
        pts=_np.array(pts)
        V=_posed.copy()
        if amount>0:
            m=(_np.abs(V[:,0])>0.03)&(_np.abs(V[:,0])<0.16)&(V[:,1]>0.62)&(V[:,1]<0.82)&(V[:,2]>0.10)
            V[m,0]-=_np.sign(V[m,0])*0.004*amount; V[m,2]+=0.011*amount
            V[m]+=indent_disp(V[m],1.0)  # v13 indent dose1 no SQUEEZE
        cent=V[_tris].mean(1)
        sel=(_np.abs(cent[:,0]-cx)<0.05)&(_np.abs(cent[:,1]-cy)<0.05)&(cent[:,2]>0.10)
        T=_tris[sel]
        d=_pt_tri_dist(pts,V[T[:,0]],V[T[:,1]],V[T[:,2]])
        ring=[round(float(d[ri*36:(ri+1)*36].mean()),2) for ri in range(11)]
        return {"dist_media_mm":round(float(d.mean()),2),"dist_max_mm":round(float(d.max()),2),
                "por_anel_centro_a_borda_mm":ring,"tris_candidatos":int(sel.sum()),
                "nota":"distancia ponto-triangulo cap->superficie posed subdividida (rot holder ignorada, declarado); squeeze superficie deslocada pelo follow do cap (aprox)"}
    out["areola_cap_v22_com_indent"]={
      "OFF_xplus":_cap_dist(0.082,0.718,0.206,0.0),"OFF_xminus":_cap_dist(-0.082,0.718,0.206,0.0),
      "SQUEEZE_xplus":_cap_dist(0.078,0.716,0.217,1.0),"SQUEEZE_xminus":_cap_dist(-0.078,0.716,0.217,1.0),
      "disco_v10_referencia":"esfera r19 escala z0.30 em (0.078,0.728,0.188) fora do apice (0.090,0.710,0.206): borda flutuava na encosta",
      "cap":"R20.5mm Rd70 sag borda 3.1mm espessura centro+1.6 borda-1.2 fade pele frac>0.80; bico lathe r7.2 h4.6 sobre cap razao diam 0.35"}
    out["mao_dela_lasca_v11"]={"colapso":"hand sf 0.70/0.80/0.80->0.32/0.42/0.42; palm 0.45/0.55/0.55->0.28/0.38/0.38 origens p/ centro palma esculpida; dedos basis w/n +20-30%",
      "roi_px":"ver rosto_oclusao.json lasca_roi (pale atras da peca, close SQUEEZE v10 x v11)"}
    out["mao_dele_v11"]={"simetria":"escala 0.92/0.92 (v10 0.92/0.88), zoff +10/+10mm (v10 +28/-12), inflate R dedo x1.20 palma x1.12, arco R 1.30 vs L 1.42, polegar encolhido x0.70 p/ thumb.01 + arco 0.95",
      "cupping":"palma SQUEEZE (+-0.108,0.635,0.206) CONTACT (+-0.110,0.604,0.198); f_des (-s0.48,0.72,0.26) dedos medial-cima enrolando underside; concha cup10+4 v10 mantida; bico y0.716 acima das pontas (fingertip log)"}
    out["subdivisao_declaracao"]="DIAG bakeada continua: body_011 subdiv midpoint 1 nivel no render (42029 verts), corretivos DIAG bakeados na base, blendshapes descartados na malha subdividida; spec bind aresta<=20mm=2 niveis/loops autorados"
    # ---- v12: secoes dedo dele (log render) + palma dela + spec bind
    import re as _re
    _log=(B/"render.log").read_text(errors="ignore") if (B/"render.log").exists() else ""
    _sec={}
    for _m in _re.finditer(r"\[finger_section\] (\S+) largura_mm=([0-9.]+) espessura_mm=([0-9.]+) n=(\d+)",_log):
        _sec[_m.group(1)]={"largura_mm":round(float(_m.group(2)),1),"espessura_extent_bent_mm":round(float(_m.group(3)),1),"verts":int(_m.group(4))}
    _tips=_re.findall(r"\[place\] s=(-?1\.0) squeeze=true .*fingertip_world=\(([^)]+)\)",_log)
    out["mao_dele_v12"]={"causa_raiz_lamina":"aducao v11 0.75 comprimia largura do dedo x0.25 + normais originais pos-bend (sombreamento plano)",
      "warp":"anisotropico por segmento w 0.92/0.88/0.80 n 1.50/1.42/1.30 (01/02/03), superelipse exp0.82, pad palmar +2.6mm meio segmento, knuckle dorsal +2.2mm junta, comprimento dedo x0.86-0.92, arco theta 1.52/1.42 (L/R), polegar x0.70 arco0.95, inflate R dedo x1.20 palma x1.12, escala 0.92/0.92",
      "aducao":"0.38 so do centro do dedo, largura local preservada (v11 0.75 sobre tudo)",
      "normais":"suaves recalculadas da geometria bent",
      "palma":"espessura n x1.55 largura w x0.92, concha cup transversal 20mm + longitudinal 7mm (v11 10+4)",
      "placement":"SQUEEZE palma (+-0.104,0.628,0.210) CONTACT (+-0.110,0.604,0.198); f_des (-s0.48,0.72,0.26) cupping lateral-inferior",
      "secoes_por_dedo_segmento":_sec,
      "nota_espessura":"extent n do segmento bent (inclui curvatura do arco), nao diametro puro; largura = extent w x escala 0.92",
      "pontas_squeeze_log":_tips,"bico_y":0.716}
    out["mao_dela_v12"]={"palma":"cunha 64x48x19mm (v11 ovo 68x52x21): pulso taper0.62, extremidades achatadas distal x0.50/pulso x0.55, tenar+6.2 hipotenar+5.0 oco-4.6 pads+2.8 vinco tenar-3.2 (larg2.2) vincos transversais-2.2/-2.0, dorso achatado x0.44 knuckles-5.2 sulcos metacarpais+2.8, cor de vertice escurece oco/vincos/sulcos 13-20%",
      "dedos":"basis w/n 1.95/1.85, 1.75/1.65, 1.60/1.55; spread compressao 0.60 agrupados; mao propria no braco/esqueleto, colapso hand0.32/0.42 palm0.28/0.38 v11 mantido",
      "roi_px":"ver rosto_oclusao.json lasca_roi v11 x v12"}
    out["spec_bind_v12"]="reconstrucao limpa: (1) cap areola aneis concentricos R20.5 Rd70 sag3.1 espessura+1.6->-1.2 bico lathe r7.2 h4.6 razao0.35 integrados a topologia do domo (nao cap solto); (2) mao dele loops por falange >=3/segmento + 2-3 loops/knuckle, secao largura proximal~17-21 medio~12-15 distal~9-12mm, espessura>=largura, pad palmar, knuckle dorsal, palma concha cup20+7; (3) palma dela loops tenar/hipotenar/oco/vinco tenar+vincos transversais, dorso knuckles/sulcos, cunha 64x48x19; (4) underside aresta<=20mm (2 niveis midpoint ou loops autorados), vinco sigma28 vale18 sulco16; (5) shader canal dx6/dz6/dy2/bulge3 gauss6 sigma45 tanh12 + ciclo 1.15Hz amount por diametro"

    # ---- v13: indent vale/bulge/cap-disp + palma x+ spec
    _Vb=[v for nm,v,wl,wr,e in meshes if nm.startswith('body.011')][0]
    _ind={}
    for _dose in [0.0,0.35,0.75,1.0]:
        _D=indent_disp(_Vb,_dose)
        _roi=(np.abs(_Vb[:,0])>0.06)&(np.abs(_Vb[:,0])<0.15)&(_Vb[:,1]>0.58)&(_Vb[:,1]<0.70)&(_Vb[:,2]>0.08)
        _bul=(np.abs(_Vb[:,0])>0.06)&(np.abs(_Vb[:,0])<0.17)&(_Vb[:,1]>=0.68)&(_Vb[:,1]<0.78)&(_Vb[:,2]>0.08)
        _cap=np.array([[0.082,0.718,0.206],[-0.082,0.718,0.206],[0.078,0.716,0.217],[-0.078,0.716,0.217]])
        _ind[f"D{_dose}"]={
          "prof_max_roi_contato_mm":round(float(np.linalg.norm(_D[_roi],axis=1).max())*1000,2) if _roi.any() else None,
          "dz_min_roi_mm":round(float(_D[_roi,2].min())*1000,2),
          "bulge_dz_max_acima_mm":round(float(_D[_bul,2].max())*1000,2) if _bul.any() else None,
          "bulge_dy_max_acima_mm":round(float(_D[_bul,1].max())*1000,2) if _bul.any() else None,
          "disp_no_cap_mm":[round(float(x)*1000,2) for x in np.linalg.norm(indent_disp(_cap,_dose),axis=1)],
          "verts_disp_gt1mm":int((np.linalg.norm(_D,axis=1)>0.001).sum())}
        _ao,_crest=contact_ao(_Vb,1.0)
    out["indent_v22"]={"campo":"vale/bulge v15 intactos: vale palma c(+-0.116,0.664,0.182) sigma37 aniso(0.82,1.22,1) + dedos c(+-0.084,0.644,0.207) sigma25 x0.65 prof 9mm*dose doses 0/0.75/1.0 p/ Lucas; bulge anular r49 sigma16 amp0.72 dir(s0.28,0.48,0.84) exclusao cap xy32-60mm; AO INTERMEDIARIO banda d1=42 sigma13 amp0.42 + dedos d2=30 sigma10.5 amp0.30 + nucleo0.08 teto0.46 supressao |x|125-165 -75% fade y0.695-0.750 tint quente AO=1-0.55ao crista+6.5% sigma13; sem cratera/mancha",
      "ao_contato_D1":{"ao_max":round(float(_ao.max()),3),"ao_media_lateral_externa_ax_gt125mm":round(float(_ao[(np.abs(_Vb[:,0])>0.125)&(_Vb[:,1]>0.56)&(_Vb[:,1]<0.80)].mean()),4) if ((np.abs(_Vb[:,0])>0.125)&(_Vb[:,1]>0.56)&(_Vb[:,1]<0.80)).any() else None,"verts_ao_gt010_lateral_externa":int(((_ao>0.10)&(np.abs(_Vb[:,0])>0.125)).sum()),"ao_media_roi":round(float(_ao[(np.abs(_Vb[:,0])>0.03)&(_Vb[:,1]>0.56)&(_Vb[:,1]<0.80)].mean()),4),"verts_ao_gt0.10":int((_ao>0.10).sum()),"crest_max":round(float(_crest.max()),3)},
      "doses":_ind,
      "vale":"prof_max_roi = vale do contato; bulge_dz/dy acima = massa escapando (canal lateral+bulge, nao afundamento localizado)"}
    out["mao_dele_v13"]={"palma_xplus_L":"inflate dedo x1.10 palma x1.16 (x- R 1.20/1.12), pad palmar 3.4 knuckle 3.4 (R 2.6/2.2), concha transversal 27 + longitudinal 11 (R 20+7), mounds tenar+4.2 hipotenar+3.4 oco+2.6 arco knuckle dorsal 4x3.2mm; secoes no log render (mao_dele_v12.secoes_por_dedo_segmento, mesmo parse)",
      "placement":"inalterado SQUEEZE (+-0.104,0.628,0.210) CONTACT (+-0.110,0.604,0.198)"}
    out["spec_bind_v22"]="reconstrucao limpa: (1) cap v12 integrado; (2) mao dele bind simetrica com curl por junta MCP/PIP/DIP cascata (indicador28/42/24 medio34/50/28 anelar40/58/32 mindinho46/66/36 graus, totais94/112/130/148) proporcional a curvatura local do domo, fan sobre o domo (0.38/0.06/0.22/0.48), roll da secao por dedo = w_rel*13rad/m tangente a curvatura transversal, cup transversal nos dedos 5.5*w_rel^2 (borda ~+9mm palmar), palma concha transversal27+longitudinal11.5mm SIMETRICA, ancora de palma em coords de frame (f11.5/w8.4/n17.4mm) identica L/R (centroide cru contaminado nao usar), polegar em OPOSICAO autoravel (receita_bind_juntas_v19.json/gerar_receita_v20.py): eixo bind thumb.01->thumb.03 em frame, decomposicao axial/perp, arco CMC p/ dir frame (0.94,-0.18,-0.30*anat) alonga0.98 taper perp0.92->0.62 axial35-60mm blend tenar6-38mm*0.92, curl thumb 20/30/12, secao thumb sw0.94/sn0.90 pad2.1 knk2.0, polpa contra domo medial-frente, nunca espigao lateral nem secao colapsada (perp identicamente 0 v18); iluminacao key(-35,14)0.64+fills espelhados(-18,+-52)0.32 sem sombra; inflate dedo1.15/palma1.14 pad3.0 knuckle2.8 iguais L/R, placement simetrico f(-s0.48,0.64,0.27) palma(-s0.42,0.61,-0.49) alvo SQUEEZE (+-0.104,0.628,0.210); (3) palma dela v12; (4) underside/domo aresta<=20mm (2 niveis midpoint ou loops autorados equivalentes); (5) indent+AO por PRESSAO das maos (nao tempo): vale sigma37/25 centros y0.664/0.644 prof~9mm dose=pressao normalizada julgada por Lucas 0.75 vs 1.0, bulge anular amp0.72 r49 sigma16 dir(s0.28,0.48,0.84) exclusao cap32-60, AO intermediario sigma13/10.5 teto0.46 supressao lateral externa tint quente sem escurecimento duplo AO=1-0.55ao + crista+6.5% (fragmento); (6) ciclo amount clamp(1-0.15*(r-21),0.55,1.22) cap p/ max_local<=10 na topologia original"
    out["ciclo_amount_cap_v22"]={"formula":"amount=clamp(1-0.15*(r-21),0.55,1.22)","sweep_f0_baixo_indent1":{f"amount{a}":eval_cycle(-35,19,amount=a,indent=1.0) for a in [1.30,1.26,1.25,1.22,1.20]},"escolha":"cap1.22: max9.93 (margem0.07mm) folga2.6 clip0; 1.25 max9.995 margem fina demais; 1.30 v15 max10.10 acima do portao na topologia original","efeito":"so f0 baixo muda (1.30->1.22); meio1.0/alto0.55 inalterados"}
    out["mao_dele_v22_receita"]={"curl_deg_MCP_PIP_DIP":{"index":[28,42,24],"middle":[34,50,28],"ring":[40,58,32],"pinky":[46,66,36],"thumb":[20,30,12]},"totais_deg":{"index":94,"middle":112,"ring":130,"pinky":148},"fan":{"index":0.38,"middle":0.06,"ring":0.22,"pinky":0.48},"roll":"w_rel_mid*13 rad/m*(0.3+0.7u/flen) secao tangente curvatura transversal","cup_transversal_dedos":"5.5*w_rel_mid^2*(0.35+0.65u/flen) m palmar, borda w~40mm => ~8.8mm ponta","palma_concha_mm":{"transversal_simetrica":27,"longitudinal_simetrica":11.5,"v17_L_R":[[30,24],[13,10]]},"polegar_oposicao_receita":{"arquivos":"receita_bind_juntas_v19.json + gerar_receita_v20.py (deterministico)","dir_frame_fwn":[0.94,-0.18,-0.30],"n_vezes_anat":True,"alonga_axial":0.98,"taper_perp":[0.92,0.62],"taper_axial_mm":[35,60],"blend_base_mm":[6,38],"curl_deg":[20,30,12],"secao_thumb":[0.94,0.90],"pad_knk_thumb_mm":[2.1,2.0],"v18_defeito":"perp=c-dir*len identicamente 0 colapsava secao na linha central + encurta0.88 + curl24/36/16 = curto/grosso/rombudo","v17":"curl16/28/10 fan0 shrink0.70 lateral espigao"},"simetria_xminus":{"ancora_palma_frame_mm":[11.5,8.4,17.4],"inflate_dedo_palma":[1.15,1.14],"pad_knuckle_mm":[3.0,2.8],"causa_v17":"centroide palma x- n=-30.6mm vs x+ +17.4 (contaminado pulso) + parametros L/R diferentes -> fingertip z0.232 vs 0.184, y0.653 vs 0.679"},"placement":"simetrico f_des(-s0.48,0.64,0.27) palm_des(-s0.42,0.61,-0.49) alvo palma SQUEEZE(+-0.104,0.628,0.210) CONTACT(+-0.110,0.604,0.198) inalterados","v16":"arco constante theta1.52L/1.42R igual todos dedos, cup so palma, placement assimetrico x- placa frontal","iluminacao_simetrica":{"key_rot_energia":[[-35,14,0],0.64],"fills_espelhados_rot_energia":[[[-18,52,0],[-18,-52,0]],0.32],"fills_sombra":False,"v18":"key(-35,30)0.80+fill tras(-10,-140)0.35 x- plana"},"nota":"curl/fan/roll/cup ainda warp CPU scratch sobre male.glb; oposicao/flip/ancora agora receita autoravel (juntas-alvo thumb.02/.03 em frame no JSON); bind limpo autora juntas/loops por falange com estes angulos como pose de contato"}
    (B/"medicoes.json").write_text(json.dumps(out,indent=1,ensure_ascii=False))
    print(json.dumps(out,indent=1,ensure_ascii=False))
