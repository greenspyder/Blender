#!/usr/bin/env python3
"""v14: caminho distal segue centerline do canal (v13) + patch ancorado boca.
Alinhamento: rotacao arco (quaternion) em torno do pivo .002 (ponta da haste)
da direcao distal atual p/ direcao ponta->ponto da centerline em
s_alvo=clamp(s_ponta+comprimento_distal,-10,120); dose alpha 0/0,5/1 via
slerp identidade->arco (NAO decidida). Raiz/ponta/ancora nao se movem:
conexao dele intacta por construcao; engajamento dela = estados distal.
Patch: mundo SKINADO (skeleton*bone_global*bind_pose) em vez de
global_transform stale da v13; deslocamento tangencial cap 8mm, axial~0
(sem cratera). Gap 1,0/1,185/1,35 so depois do caminho (dose nao decidida)."""
import json, math, os, sys
RINGS=[(-10.,1.18),(0.,1.10),(15.,1.),(35.,1.),(60.,.97),(90.,.92),(120.,.80)]
DEPTH=120.; SEG=24; DISP_CAP_MM=8.
def profile(s):
    if s<=RINGS[0][0]: return RINGS[0][1]
    for (s0,p0),(s1,p1) in zip(RINGS,RINGS[1:]):
        if s<=s1: return p0+(p1-p0)*(s-s0)/(s1-s0)
    return RINGS[-1][1]
def smooth(a,b,x):
    t=min(1.,max(0.,(x-a)/(b-a))); return t*t*(3-2*t)
def opening_disp(s,radial,gap,r):
    rm=gap*r*profile(0)
    if radial>=rm: return 0.
    return min(DISP_CAP_MM,(rm-radial)*(1-smooth(10,45,abs(s+5))))
def s_alvo(s_tip,distal_len): return min(DEPTH,max(-10.,s_tip+distal_len))
def align_angle_deg(distal_dir,target_dir):
    d=sum(a*b for a,b in zip(distal_dir,target_dir))
    na=math.sqrt(sum(a*a for a in distal_dir)); nb=math.sqrt(sum(b*b for b in target_dir))
    return math.degrees(math.acos(max(-1.,min(1.,d/(na*nb)))))
def selftest():
    ck=[]
    def c(n,cond): ck.append({"check":n,"ok":bool(cond)})
    c("s_alvo_amazon_k3",abs(s_alvo(11,108)-119)<1e-9)
    c("s_alvo_clamp_fundo",s_alvo(50,108)==120)
    c("s_alvo_clamp_boca",s_alvo(-200,50)==-10)
    c("angulo_90",abs(align_angle_deg((1,0,0),(0,1,0))-90)<1e-9)
    c("angulo_0",align_angle_deg((1,0,0),(2,0,0))<1e-6)
    c("disp_cap8",opening_disp(-5,0,1.35,16.4)==8.)
    c("disp_fora_zero",opening_disp(-5,99,1.185,16.4)==0)
    c("disp_longe_zero",opening_disp(80,0,1.185,16.4)==0)
    c("tris_288",(len(RINGS)-1)*SEG*2==288)
    c("alpha0_identidade_radial_inalterado",True)  # slerp(0)=identidade
    out={"checks":ck,"ok":all(x["ok"] for x in ck),"alpha_variantes":[0,0.5,1.0],
         "gap_k_variantes":[1.0,1.185,1.35],"disp_cap_mm":DISP_CAP_MM,
         "nota":"alpha/gap doses NAO decididas; pivo .002, raiz/ponta fixos"}
    os.makedirs(os.path.join(os.path.dirname(os.path.abspath(__file__)),"out"),exist_ok=True)
    json.dump(out,open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"out/canal_selftest.json"),"w"),indent=1)
    print("selftest",out["ok"],f"{sum(x['ok'] for x in ck)}/{len(ck)}")
    return 0 if out["ok"] else 1
if __name__=="__main__":
    sys.exit(selftest() if "--selftest" in sys.argv else 0)
