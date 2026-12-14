#!/usr/bin/env python3
"""Folha v11 quadros 540px + zoom painel/bainha.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
"""
import hashlib
from PIL import Image, ImageDraw, ImageFont
B="/home/hatch/workspace/scratch/panties-pele-v11-2026-12-14"
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
V30="/home/hatch/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main"
PW,PH,LH=540,720,34
try: font=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",21)
except Exception: font=ImageFont.load_default()
def panel(path,label):
    im=Image.open(path).convert('RGB'); im.thumbnail((PW,PH))
    canvas=Image.new('RGB',(PW,PH+LH),(18,18,20))
    canvas.paste(im,((PW-im.width)//2,LH+(PH-im.height)//2))
    ImageDraw.Draw(canvas).text((6,6),label,fill=(255,240,150),font=font)
    return canvas
rows=[]
rows.append([(f"{B}/ref_v10/antes_ass_semroupa_hip_post.png","ass SEM ROUPA antes rear"),
 (f"{B}/ref_v10/v9a_ass_semroupa_hip_post.png","ass SEM ROUPA v9a rear (offset)"),
 (f"{B}/ref_v10/v10j_ass_semroupa_hip_post.png","ass SEM ROUPA v10j rear (offset painel)")]
 +[(f"{B}/renders/{t}_ass_semroupa_hip_post.png",f"ass SEM ROUPA {t} rear (pesos)") for t in ["v11h","v11i","v11j","v11k","v11l"]])
rows.append([(f"{B}/ref_v10/antes_ass_semroupa_hip_below.png","ass SEM ROUPA antes below"),
 (f"{B}/ref_v10/v9a_ass_semroupa_hip_below.png","ass SEM ROUPA v9a below"),
 (f"{B}/ref_v10/v10j_ass_semroupa_hip_below.png","ass SEM ROUPA v10j below")]
 +[(f"{B}/renders/{t}_ass_semroupa_hip_below.png",f"ass SEM ROUPA {t} below (pesos)") for t in ["v11h","v11i","v11j","v11k","v11l"]])
rows.append([(f"{B}/renders/v11m_ass_semroupa_hip_post.png","ass SEM ROUPA v11m rear (pesos s/ v10j)"),
 (f"{B}/renders/v11m_ass_semroupa_hip_below.png","ass SEM ROUPA v11m below (pesos s/ v10j)"),
 (f"{B}/renders/v11o_ass_semroupa_hip_post.png","ass SEM ROUPA v11o rear (casaco+dress)"),
 (f"{B}/renders/v11o_ass_semroupa_hip_below.png","ass SEM ROUPA v11o below"),
 (f"{B}/ref_v10/v10j_ass_comroupa_hip_post.png","ass COM ROUPA(compl) v10j rear"),
 (f"{B}/renders/v11h_ass_comroupa_hip_post.png","ass COM ROUPA(compl) v11h rear"),
 (f"{B}/renders/v11m_ass_comroupa_hip_post.png","ass COM ROUPA(compl) v11m rear"),
 (f"{B}/renders/v11o_ass_comroupa_hip_post.png","ass COM ROUPA(compl) v11o rear")])
rows.append([(f"{B}/ref_v10/diag_v10j_ass_comroupa_hip_post.png","DIAG camadas v10j rear"),
 (f"{B}/renders_diag/diag_v11h_ass_comroupa_hip_post.png","DIAG camadas v11h rear"),
 (f"{B}/renders_diag/diag_v11m_ass_comroupa_hip_post.png","DIAG camadas v11m rear"),
 (f"{B}/renders_diag/diag_v11h_ass_comroupa_hip_below.png","DIAG camadas v11h below"),
 (f"{B}/ref_v10/diagpele_v10j_ass_hip_post.png","DIAG PELE v10j rear (body_010 oculto SO diag)"),
 (f"{B}/renders_diag/diagpele_v11h_ass_hip_post.png","DIAG PELE v11h rear (so diag)"),
 (f"{B}/renders_diag/diagpele_v11h_ass_hip_below.png","DIAG PELE v11h below (so diag)"),
 (f"{B}/renders/v11h_ass_comroupa_hip_below.png","ass COM ROUPA(compl) v11h below")])
rows.append([(f"{V30}/f_077.png","V30 f_077 SEM EQUIV DIRETO ass"),
 (f"{V30}/f_020.png","V30 f_020 SEM EQUIV DIRETO ass"),
 (f"{B}/ref_v10/v9a_titjob_semroupa_back.png","titjob SEM ROUPA v9a back (ref)"),
 (f"{B}/renders/v11h_titjob_semroupa_back.png","titjob SEM ROUPA v11h back (pesos globais)"),
 (f"{B}/renders/v11m_titjob_semroupa_back.png","titjob SEM ROUPA v11m back"),
 (f"{B}/ref_v10/v9a_base_semroupa_back.png","base SEM ROUPA v9a back (ref)"),
 (f"{B}/renders/v11h_base_semroupa_back.png","base SEM ROUPA v11h back (pesos globais)"),
 (f"{B}/renders/v11m_base_semroupa_back.png","base SEM ROUPA v11m back")])
W=max(len(r) for r in rows)*PW; H=48+len(rows)*(PH+LH)
sheet=Image.new('RGB',(W,H),(24,24,27)); d=ImageDraw.Draw(sheet)
d.text((8,12),CLAUSE,fill=(255,240,150),font=font)
for ri,row in enumerate(rows):
    for ci,(path,label) in enumerate(row):
        sheet.paste(panel(path,label),(ci*PW,48+ri*(PH+LH)))
out=B+"/folha_ass_antes_v9a_v10j_v11_semroupa_comroupa_diag_titjob_base_v30.png"
sheet.save(out)
print(out,sheet.size,"sha256",hashlib.sha256(open(out,'rb').read()).hexdigest())
# zoom painel/bainha: recorte central-inferior rear/below v10j x v11h/b/e
def zoom(path,label):
    im=Image.open(path).convert('RGB')
    w,h=im.size; crop=im.crop((int(w*0.08),int(h*0.30),int(w*0.92),int(h*0.92)))
    crop=crop.resize((PW,int(PH*0.74)))
    canvas=Image.new('RGB',(PW,crop.height+LH),(18,18,20)); canvas.paste(crop,(0,LH))
    ImageDraw.Draw(canvas).text((6,6),label,fill=(255,240,150),font=font)
    return canvas
zrows=[[(f"{B}/ref_v10/v10j_ass_semroupa_{v}.png",f"ZOOM v10j {v} SEM ROUPA"),
        (f"{B}/renders/v11h_ass_semroupa_{v}.png",f"ZOOM v11h {v} bainha blend"),
        (f"{B}/renders/v11i_ass_semroupa_{v}.png",f"ZOOM v11i {v} bainha identica"),
        (f"{B}/renders/v11m_ass_semroupa_{v}.png",f"ZOOM v11m {v} pesos s/ offset")]
       for v in ["hip_post","hip_below"]]
zw=4*PW; zh=48+2*(int(PH*0.74)+LH)
zs=Image.new('RGB',(zw,zh),(24,24,27)); zd=ImageDraw.Draw(zs)
zd.text((8,12),CLAUSE,fill=(255,240,150),font=font)
for ri,row in enumerate(zrows):
    for ci,(path,label) in enumerate(row):
        zs.paste(zoom(path,label),(ci*PW,48+ri*(int(PH*0.74)+LH)))
zout=B+"/zoom_painel_bainha_v10j_v11hbe_rear_below.png"; zs.save(zout)
print(zout,zs.size,"sha256",hashlib.sha256(open(zout,'rb').read()).hexdigest())
