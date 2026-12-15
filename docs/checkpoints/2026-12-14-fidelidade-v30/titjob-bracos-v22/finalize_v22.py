"""Finalize v22: orientacao/rotacao mao dorso p/ camera sobre
BE/BF/BG v21 como opcoes rotuladas separadas BH/BI/BJ, controles
AY/AZ/BA BB/BC/BD BE/BF/BG reproduzidos (dicts hash-identicos
v21). Dose sonda (logs/sonda_v22*.txt): back_delta+0,20 (L) +
back_r0,65 (R, era 0,45) — dedos p/ tras, direcao mais vertical
L/R, palma=1 fixo (NAO mais largura palma). Sem presumir
Q31/comb/saddleW. Interface maos22 sem DONE+hash+folha =
maos21 rotulada, sem empilhar formaA/B. max_local sem/com morph,
disp peito H16 vs taper A e vs controle BE/BF/BG, contato por
dedo, palma-so/dorso bbox/absz, agrupamento, palma x peca,
angulo direcao dedos."""
from sonda_v17 import build17, KR, KL
from sonda_v19 import SIMS, BASES
from sonda_v20 import params20, mw, CTRL
from sonda_v20b import SIMS_D
from sonda_v21 import SIMS_P, mw21, measure21
from sonda_v22 import build22, extra22
from sonda_v15 import MW
from harness import Sim as SimH
import json, hashlib, numpy as np
from scipy.spatial import cKDTree
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
DOSE = {'palma': 1.0, 'juntaY': 0.02, 'dzr': -0.005,
        'back_delta': 0.20, 'back_r': 0.65}
def sha(p): return hashlib.sha256(open(p, 'rb').read()).hexdigest()
VAR = [('AY','AY',0,'AY controle v21 prop massa fan1,75+roll/tilt'),
 ('AZ','AZ',0,'AZ controle v21 comb massa backL0,30 fan1,75+roll/tilt'),
 ('BA','BA',0,'BA controle v21 comb massa backL0,45 fan1,75+roll/tilt'),
 ('BB','AY',1,'BB controle v21 AY+dedos fonte+juntaY0,01'),
 ('BC','AZ',1,'BC controle v21 AZ+dedos fonte+juntaY0,01'),
 ('BD','BA',1,'BD controle v21 BA+dedos fonte+juntaY0,01'),
 ('BE','AY',2,'BE controle v21 BB+palma/dorso+empilhada'),
 ('BF','AZ',2,'BF controle v21 BC+palma/dorso+empilhada'),
 ('BG','BA',2,'BG controle v21 BD+palma/dorso+empilhada'),
 ('BH','AY',3,'BH BE+orientacao back+0,20/back_r0,65 dorso camera (opcao rotulada)'),
 ('BI','AZ',3,'BI BF+orientacao back+0,20/back_r0,65 dorso camera (opcao rotulada)'),
 ('BJ','BA',3,'BJ BG+orientacao back+0,20/back_r0,65 dorso camera (opcao rotulada)')]
simt = SimH('proj/cage_O20_taper.glb')
dA = json.load(open('proj/dicts/depois_bracosOPAv12.json'))
posed_ref, _ = simt.posed(dA, MW)
breast_ref = (np.abs(simt.rest[:,0])<0.17)&(simt.rest[:,1]>1.05)&(simt.rest[:,1]<1.45)
rest_ref = simt.rest[breast_ref]; posed_ref = posed_ref[breast_ref]
rows=[]; posed_by_var={}
for v,base,nivel,desc in VAR:
    sims=[SIMS,SIMS_D,SIMS_P,SIMS_P][nivel]
    simx=sims[BASES[CTRL[base]][0]]
    if nivel==3:
        d,_p=build22(base,{'back_delta':DOSE['back_delta'],'back_r':DOSE['back_r']})
        junta=DOSE['juntaY']
    else:
        junta=[0.0,0.01,DOSE['juntaY']][nivel]
        kl=(KL[0],KL[1]-junta,KL[2])
        kr=(KR[0],KR[1]+junta,KR[2]+(DOSE['dzr'] if nivel==2 else 0))
        d=build17(params20(base),kl=kl,kr=kr,back_r=0.45)
    path=f'proj/dicts/depois_bracosOP{v}v22.json'
    json.dump(d,open(path,'w'))
    w=mw(1.0,1.0) if nivel==0 else mw(1.0,0.5) if nivel==1 else mw21(DOSE['palma'])
    posed,_=simx.posed(d,w); posed_by_var[v]=posed
    breast=(np.abs(simx.rest[:,0])<0.17)&(simx.rest[:,1]>1.05)&(simx.rest[:,1]<1.45)
    dd,ii=cKDTree(rest_ref).query(simx.rest[breast]); ok=dd<1e-6
    delta=np.linalg.norm(posed[breast][ok]-posed_ref[ii[ok]],axis=1)
    disp={'n':int(ok.sum()),'max_mm':round(float(delta.max()*1000),3),
          'mean_mm':round(float(delta.mean()*1000),3)}
    r0=measure21(simx,d,w); pe=r0['palma_so']; ex=extra22(simx,d)
    r={'opcao':v,'base':BASES[CTRL[base]][0]+['','_dedos','_dedos_palma','_dedos_palma'][nivel],
     'descricao':desc,'clausula':CLAUSE,'fshort':1.0,
     'fvol':1.0 if nivel==0 else 0.5,
     'palma':DOSE['palma'] if nivel>=2 else 0.0,'juntaY':junta,
     'back_delta':DOSE['back_delta'] if nivel==3 else 0.0,
     'back_r':DOSE['back_r'] if nivel==3 else 0.45,
     'maxlocal_arm_hand':r0['arm'],'maxlocal_arm_hand_morph':r0['arm_morph'],
     'maxlocal_global':r0['glob'],'breast_disp_vs_taper_A':disp,
     'finger_contact_1_9mm':r0['contato'],
     'finger_contact_por_dedo':r0['per'],
     'finger_dentro_0_8mm':r0['dentro'],'dorso':r0['dorso'],'palma_so':pe,
     'uniao_bbox_xy_mm':r0['uniao'],'agrupamento':r0['agr'],
     'direcao_dedos':ex,
     'palma_x_peca':{'min_mm':r0['palma_peca'][0],
       'verts_menor_2mm':r0['palma_peca'][1],'verts_menor_5mm':r0['palma_peca'][2]},
     'dict_sha256':sha(path)}
    rows.append(r)
    print(v,desc,'| braco',r0['arm'],'armMorph',r0['arm_morph'],'glob',r0['glob'],
      '| peito disp',disp['max_mm'],'| contato',r0['contato'],'dentro',r0['dentro'],r0['per'],
      '| palmaBboxL',pe['L']['bbox'],'R',pe['R']['bbox'],
      'palmaAbszL/R',pe['L']['absz'],pe['R']['absz'],
      'dorsoAbszL/R',r0['dorso']['L']['absz'],r0['dorso']['R']['absz'],
      'uniao',r0['uniao'],'dirDegL/R',ex['L']['dir_deg_vert'],ex['R']['dir_deg_vert'],
      'palmaXpeca',r0['palma_peca'],'dict',r['dict_sha256'],flush=True)
for nv,cv in [('BH','BE'),('BI','BF'),('BJ','BG')]:
    simx=SIMS_P[BASES[CTRL[[b for v,b,_n,_d in VAR if v==nv][0]]][0]]
    breast=(np.abs(simx.rest[:,0])<0.17)&(simx.rest[:,1]>1.05)&(simx.rest[:,1]<1.45)
    dlt=np.linalg.norm(posed_by_var[nv][breast]-posed_by_var[cv][breast],axis=1)
    for r in rows:
        if r['opcao']==nv: r['breast_disp_vs_controle_mm']=round(float(dlt.max()*1000),6)
    print(nv,'disp peito vs',cv,'max mm',round(float(dlt.max()*1000),6))
json.dump({'variantes':rows,'dose':DOSE,
 'glb_massa_prop_sha256':sha('proj/cage_fundido_prop_massa.glb'),
 'glb_massa_comb_sha256':sha('proj/cage_fundido_comb_massa.glb'),
 'glb_dedos_prop_sha256':sha('proj/cage_fundido_prop_massa_dedos.glb'),
 'glb_dedos_comb_sha256':sha('proj/cage_fundido_comb_massa_dedos.glb'),
 'glb_palma_prop_sha256':sha('proj/cage_fundido_prop_massa_dedos_palma.glb'),
 'glb_palma_comb_sha256':sha('proj/cage_fundido_comb_massa_dedos_palma.glb')},
 open('metrics_v22.json','w'),indent=1,ensure_ascii=False)
print('metrics_v22.json',sha('metrics_v22.json'))
