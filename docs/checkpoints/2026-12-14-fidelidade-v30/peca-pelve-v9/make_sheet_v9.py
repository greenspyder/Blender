#!/usr/bin/env python3
"""Folha v9 em PARTES legiveis (sem folha gigante): doses ass diag,
variantes ass/boner norm+diag, regressao amazon/ride, V30/sem equivalente.
Normativo hide dress_001*/panties_001*, body_010* mantido; DIAG rotulado."""
from PIL import Image, ImageDraw
import os, hashlib, json
ROOT=os.path.expanduser("~/workspace/scratch/peca-pelve-v9-2026-12-14")
OUT=f"{ROOT}/out_v9"; DOSES=f"{ROOT}/out_doses_ass"
V8=os.path.expanduser("~/workspace/scratch/peca-pelve-v8-2026-12-14/out_v8")
V30=os.path.expanduser("~/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main")
CW,CH,LAB=640,480,34
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
def end_mm(path,k=2):
    try:
        r=json.load(open(path))["rows"][k]
        return f"end{r['pseudo_distal_end_mm']:+.1f} {r['pseudo_distal_feature']}"
    except Exception:
        return "end?"
def cell(path,label,color=(255,255,255)):
    if not os.path.exists(path): return note(f"SEM PRINT\n{os.path.basename(path)}",label)
    im=Image.open(path).convert("RGB").resize((CW,CH))
    c=Image.new("RGB",(CW,CH+LAB),(20,20,24)); c.paste(im,(0,LAB))
    ImageDraw.Draw(c).text((8,10),label,fill=color); return c
def note(lines,title):
    c=Image.new("RGB",(CW,CH+LAB),(20,20,24)); d=ImageDraw.Draw(c)
    d.text((8,10),title,fill=(255,220,120)); d.text((8,70),lines,fill=(255,255,255)); return c
rows=[]
rows.append([note(CLAUSE,"CLAUSULA LITERAL (linha unica REPORT/manifesto)"),
 note("Hide normativo: dress_001* + panties_001*\nbody_010* MANTIDO (nunca oculto no\nnormativo). DIAG separado body_010*\noculto rotulado, nao normativo.","REGRAS"),
 note("Ass distal ocluso no print (hash close\nidentico v8 x curl70): quem distingue\ndose e a metrica pseudonormal no\nrotulo/REPORT. Oclusao nao e dentro.","ASS: PRINT x METRICA"),
 note("Nenhuma dose decidida nesta frente:\nass curl e boner +40/+55/+70 sao\nvariantes para Lucas julgar.\nHaste/pele dele escuras (regra Lucas).","SEM DECIDIR DOSE")])
# Doses ass diag k2 close
for group in [(40,55,70,85)]:
    rows.append([cell(f"{DOSES}/ass_v9curl{c}_diag_k2_close.png",
        f"DIAGNOSTICO ass curl{c} k2 close {end_mm(f'{DOSES}/ass_v9curl{c}_diag.json')} body_010* OCULTO",(255,180,120)) for c in group])
rows.append([cell(f"{DOSES}/ass_v9curl100_diag_k2_close.png",f"DIAGNOSTICO ass curl100 k2 {end_mm(f'{DOSES}/ass_v9curl100_diag.json')} body_010* OCULTO",(255,180,120)),
 cell(f"{DOSES}/ass_v9offN10_diag_k2_close.png",f"DIAGNOSTICO ass ancora n+10 k2 {end_mm(f'{DOSES}/ass_v9offN10_diag.json')} body_010* OCULTO",(255,180,120)),
 cell(f"{DOSES}/ass_v9offNm10_diag_k2_close.png",f"DIAGNOSTICO ass ancora n-10 k2 {end_mm(f'{DOSES}/ass_v9offNm10_diag.json')} body_010* OCULTO",(255,180,120)),
 cell(f"{DOSES}/ass_v9offE10_diag_k2_close.png",f"DIAGNOSTICO ass ancora e2+10 k2 {end_mm(f'{DOSES}/ass_v9offE10_diag.json')} body_010* OCULTO",(255,180,120))])
rows.append([cell(f"{DOSES}/ass_v9offEm10_diag_k2_close.png",f"DIAGNOSTICO ass ancora e2-10 k2 {end_mm(f'{DOSES}/ass_v9offEm10_diag.json')} body_010* OCULTO",(255,180,120)),
 cell(f"{DOSES}/ass_v9offE1p10_diag_k2_close.png",f"DIAGNOSTICO ass ancora e1+10 k2 {end_mm(f'{DOSES}/ass_v9offE1p10_diag.json')} body_010* OCULTO",(255,180,120)),
 cell(f"{DOSES}/ass_v9offE1m10_diag_k2_close.png",f"DIAGNOSTICO ass ancora e1-10 k2 {end_mm(f'{DOSES}/ass_v9offE1m10_diag.json')} body_010* OCULTO",(255,180,120)),
 cell(f"{V30}/f_001.png","V30 ato1 f_001 ass/cadeira (sem enquadramento exato)")])
# Variantes ass normativo + diag ciclo
rows.append([cell(f"{OUT}/ass_v9ass{c}_k2_close.png",f"ass curl{c} k2 close normativo {end_mm(f'{OUT}/ass_v9ass{c}.json')}") for c in (55,70,85)]+
 [cell(f"{OUT}/ass_v9ass70_k2_full.png","ass curl70 k2 WIDE normativo")])
rows.append([cell(f"{DOSES}/ass_v9curl85_diag_k{k}_close.png",f"DIAGNOSTICO ass curl85 k{k} close {end_mm(f'{DOSES}/ass_v9curl85_diag.json',k)} body_010* OCULTO",(255,180,120)) for k in range(4)])
# Boner variantes
rows.append([cell(f"{OUT}/boner_v9boner{c}_k2_close.png",f"boner curl+{c} k2 close normativo {end_mm(f'{OUT}/boner_v9boner{c}.json')}") for c in (40,55,70)]+
 [cell(f"{OUT}/boner_v9boner55_k2_full.png","boner curl+55 k2 WIDE normativo")])
rows.append([cell(f"{OUT}/boner_v9boner40_diag_k2_close.png",f"DIAGNOSTICO boner +40 k2 {end_mm(f'{OUT}/boner_v9boner40_diag.json')} body_010* OCULTO",(255,180,120)),
 cell(f"{OUT}/boner_v9boner55_diag_k2_close.png",f"DIAGNOSTICO boner +55 k2 {end_mm(f'{OUT}/boner_v9boner55_diag.json')} body_010* OCULTO",(255,180,120)),
 cell(f"{OUT}/boner_v9boner70_diag_k2_close.png",f"DIAGNOSTICO boner +70 k2 {end_mm(f'{OUT}/boner_v9boner70_diag.json')} body_010* OCULTO",(255,180,120)),
 note("Sem equivalente direto V30 neste\nenquadramento (declarado).\nLucas julga +40/+55/+70: dobra x\nglande parcial x oclusao.","V30 boner / variantes")])
rows.append([cell(f"{OUT}/boner_v9boner40_k2_full.png","boner +40 k2 WIDE normativo"),
 cell(f"{OUT}/boner_v9boner70_k2_full.png","boner +70 k2 WIDE normativo"),
 cell(f"{OUT}/boner_v9boner40_diag_k2_full.png","DIAGNOSTICO boner +40 k2 WIDE body_010* OCULTO",(255,180,120)),
 cell(f"{OUT}/boner_v9boner70_diag_k2_full.png","DIAGNOSTICO boner +70 k2 WIDE body_010* OCULTO",(255,180,120))])
# Regressao amazon/ride + V30 ride
rows.append([cell(f"{OUT}/amazon_v9_k1_close.png","amazon A v9 k1 close (regressao)"),
 cell(f"{OUT}/amazon_v9B_k1_close.png","amazon B budget1,02 k1 close"),
 cell(f"{OUT}/amazon_v9C_k1_close.png","amazon C cap fundo100 k1 close"),
 note("Pareto amazon idem v7/v8; Lucas\njulga A/B/C. Sem equivalente\ndireto V30 neste enquadramento.","AMAZON / V30")])
rows.append([cell(f"{OUT}/amazon_v9_k3_close.png","amazon A v9 k3 close"),
 cell(f"{OUT}/amazon_v9B_k3_close.png","amazon B k3 close"),
 cell(f"{OUT}/amazon_v9C_k3_close.png","amazon C k3 close"),
 cell(f"{OUT}/ride_v9_k1_close.png","ride v9 k1 close normativo (regressao)")])
rows.append([cell(f"{V30}/f_018.png","V30 ato2 f_018 ride"),
 cell(f"{OUT}/ride_v9_k1_full.png","jogo ride v9 k1 WIDE (familia igual, mais aberto)"),
 cell(f"{OUT}/ride_v9_diag_k1_close.png","DIAGNOSTICO ride v9 k1 body_010* OCULTO",(255,180,120)),
 note("amazon/boner: sem equivalente\ndireto V30 (declarado). ass: V30\nf_001 sem enquadramento exato.\nTitjob ausente nesta linhagem.","V30 / titjob")])
W=CW*4
def save(part,path):
    sh=Image.new("RGB",(W,(CH+LAB)*len(part)),(0,0,0))
    for r,row in enumerate(part):
        for c,im in enumerate(row): sh.paste(im,(c*CW,r*(CH+LAB)))
    sh.save(path); print("sheet",sh.size,path); print("sha256",hashlib.sha256(open(path,'rb').read()).hexdigest())
for i in range(0,len(rows),4): save(rows[i:i+4],f"{OUT}/folha_parte{i//4+1}.png")
print("partes",(len(rows)+3)//4,"linhas",len(rows))
