#!/usr/bin/env python3
"""Folhas v24 domos helper. SEM ROUPA DE VERDADE (hide dress_001*+panties_001*
normativo; body_010* casaco excecao Lucas + body_009* sapatos excecao rotulada).
V30 SEM equivalente direto; f077/f020 aprox.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."""
import json
import numpy as np
from PIL import Image, ImageDraw, ImageFont
FONT=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',12)
FONT_H=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',11)
from pathlib import Path
B=Path(__file__).resolve().parent; R=B/'renders'
V30=Path.home()/"workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main"
RULE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
COLS=[("v22b controle","v22b"),("v23 controle campo","v23"),
      ("pa v24 domos","pa"),("pb v24 domos+recolhe folha","pb")]
ROWS=[(p,v) for p in ("base","ass","ride","amazon") for v in ("rear","profile")]
W,H=420,560
def sheet(cols,rows,out,head2,zoom_rear=False):
    im=Image.new('RGB',(W*len(cols),H*len(rows)+100),(20,20,22)); dr=ImageDraw.Draw(im)
    dr.text((10,8),RULE,fill=(255,255,120),font=FONT_H)
    dr.text((10,28),head2,fill=(255,255,120),font=FONT_H)
    dr.text((10,48),"V30 SEM equivalente direto nestas vistas (f077 ass/f020 ride aprox) | dose PSD v7 INALTERADA Q26 aberta | amazon rear oclusa NAO conta | controles renders reutilizados v23 | luz fill atras camera declarada",fill=(255,200,120),font=FONT_H)
    for ri,(pose,view) in enumerate(rows):
        for ci,(label,code) in enumerate(cols):
            f=R/f"{code}_{pose}_{view}.png"; x,y=ci*W,80+ri*H
            if f.exists():
                t=Image.open(f).convert('RGB')
                if zoom_rear and view=="rear":
                    tw,th=t.size; t=t.crop((int(tw*0.18),int(th*0.28),int(tw*0.82),int(th*0.72)))
                t.thumbnail((W,H-26)); im.paste(t,(x+(W-t.width)//2,y+26))
            else: dr.text((x+6,y+60),"AUSENTE",fill=(255,80,80),font=FONT)
            dr.text((x+6,y+6),f"{pose} {view} afastado | {label}",fill=(255,255,255),font=FONT)
    (B/'sheets').mkdir(exist_ok=True); im.save(B/'sheets'/out); print(out,im.size)
sheet(COLS,ROWS,"folha_principal_v24_domos.png",
 "V24 PIVOT domos helper L/R geometria propria DEF-domo rigido pelve60/ass40 rim coxa | pa domos pb domos+recolhe folha prim0/1/2 | SEM ROUPA body_010*(casaco excecao Lucas)+dress_001*+panties_001*+body_009*(sapatos excecao rotulada) OCULTOS | afastado tras+perfil scratch")
sheet([COLS[0],COLS[1],COLS[3]],ROWS,"folha_manha_v22b_v23_v24.png",
 "MANHA v22b x v23 x v24(pb domos+recolhe) SEM ROUPA afastado tras+perfil V30 sem equivalente direto amazon rear oclusa nao conta")
sheet(COLS,[("base","rear"),("ass","rear"),("ride","rear"),("ride","profile"),("ass","profile"),("amazon","profile")],
 "zoom_v24_perfil_tras.png","ZOOM tras recorte central ampliado + perfil v22b|v23|pa domos|pb domos+recolhe",zoom_rear=True)
im2=Image.new('RGB',(W*2,H+80),(20,20,22)); dr2=ImageDraw.Draw(im2)
dr2.text((10,8),RULE,fill=(255,255,120),font=FONT_H)
dr2.text((10,28),"V30 SEM equivalente direto tras/perfil sem roupa: f077 ass aprox / f020 ride aprox (uniforme, outra familia/enquadramento)",fill=(255,200,120),font=FONT_H)
for ci,(fn,label) in enumerate([("f_077.png","V30 f077 ass aprox"),("f_020.png","V30 f020 ride aprox")]):
    f=V30/fn; x=ci*W
    if f.exists():
        t=Image.open(f).convert('RGB'); t.thumbnail((W,H-26)); im2.paste(t,(x+(W-t.width)//2,86))
    else: dr2.text((x+6,120),"AUSENTE",fill=(255,80,80),font=FONT)
    dr2.text((x+6,66),label,fill=(255,255,255),font=FONT)
im2.save(B/'sheets/folha_v30_aprox_v24.png'); print(im2.size)
audit={}
for f in sorted(R.glob("*.png")):
    a=np.asarray(Image.open(f).convert('RGB')).astype(int)
    bg=np.array([41,41,46]); m=np.abs(a-bg).sum(2)>30
    audit[f.name]={"borda_top":int(m[0].sum()),"borda_bot":int(m[-1].sum()),
      "borda_L":int(m[:,0].sum()),"borda_R":int(m[:,-1].sum()),"frac_nao_fundo":round(float(m.mean()),4)}
for pose in ("base","ass","ride","amazon"):
    for view in ("rear","profile"):
        for ref in ("v22b","v23"):
            base=R/f"{ref}_{pose}_{view}.png"
            if not base.exists(): continue
            a0=np.asarray(Image.open(base).convert('RGB')).astype(float)
            for code in ("pa","pb"):
                f=R/f"{code}_{pose}_{view}.png"
                if f.exists():
                    a=np.asarray(Image.open(f).convert('RGB')).astype(float)
                    audit[f.name][f"diff_media_vs_{ref}"]=round(float(np.abs(a-a0).mean()),3)
                    audit[f.name][f"frac_pixels_diff>8_vs_{ref}"]=round(float((np.abs(a-a0).max(2)>8).mean()),4)
(B/'out/metricas_render.json').write_text(json.dumps(audit,indent=1)+"\n")
print(json.dumps({k:v for k,v in audit.items() if k.startswith(('pa_','pb_'))},indent=1))
