#!/usr/bin/env python3
"""v26 folha V30 f080/f083 x v25 antes x v26 depois. Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."""
from PIL import Image, ImageDraw
from pathlib import Path
import numpy as np, json
B=Path(__file__).parent; R=B/"renders"; V=B/"renders_v25ref"
panels=[
 ("V30 f083 equiv PARCIAL (maos dela, sem squeeze dele; perfil sem equiv direto)", B/"v30_f083.png"),
 ("V30 f080 equiv PARCIAL close torso", B/"v30_f080.png"),
 ("ANTES v25 SQUEEZE D1 close", V/"v25_SQUEEZE_close.png"),
 ("DEPOIS v26 SQUEEZE D1 close canal sup+cap oval", R/"v26_SQUEEZE_close.png"),
 ("v26 SQUEEZE D0.75 close (dose NAO decidida)", R/"v26_SQUEEZE_D075_close.png"),
 ("v26 SQUEEZE D0 close sem indent", R/"v26_SQUEEZE_D0_close.png"),
 ("ANTES v25 maos D1 (caroco dela residual)", V/"v25_SQUEEZE_maos.png"),
 ("DEPOIS v26 maos D1", R/"v26_SQUEEZE_maos.png"),
 ("ANTES v25 areola D1 disco palido", V/"v25_SQUEEZE_areola.png"),
 ("DEPOIS v26 areola D1 oval spot", R/"v26_SQUEEZE_areola.png"),
 ("v26 areola D0.75", R/"v26_SQUEEZE_D075_areola.png"),
 ("v26 frontal D1", R/"v26_SQUEEZE_frontal.png"),
 ("v26 OFF close", R/"v26_OFF_close.png"),
 ("v26 CONTACT D0.35 close", R/"v26_CONTACT_close.png"),
 ("v26 CICLO f0 baixo D1 margem recuperada", R/"v26_CICLO_f0_baixo_close.png"),
 ("v26 CICLO f05 alto D0.55", R/"v26_CICLO_f05_alto_close.png"),
 ("v26 DIAG perfil_mao D1 casaco nao escondido sem equiv V30", R/"v26_SQUEEZE_perfil_mao.png"),
 ("v26 DIAG perfil_lado D1 sem equiv V30", R/"v26_SQUEEZE_perfil_lado.png"),
 ("v26 DIAG perfil_close D1", R/"v26_SQUEEZE_perfil_close.png"),
 ("v26 rosto D1", R/"v26_SQUEEZE_rosto.png"),
]
COLS=2; W,H,LAB=760,900,34
rows=(len(panels)+COLS-1)//COLS
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
sheet=Image.new("RGB",(W*COLS,(H+LAB)*rows+LAB),(20,20,22)); d=ImageDraw.Draw(sheet); d.text((16,8),CLAUSE,fill=(255,255,0))
for i,(lab,path) in enumerate(panels):
    x,y=(i%COLS)*W,(i//COLS)*(H+LAB)+LAB
    im=Image.open(path).convert("RGB"); im.thumbnail((W,H))
    sheet.paste(im,(x+(W-im.width)//2,y+LAB+(H-im.height)//2)); d.text((x+8,y+8),lab,fill=(255,255,255))
out=B/"folha_v26_V30f080f083_v25antes_v26depois_grade.png"; sheet.save(out); print(out,sheet.size)
ph=H+LAB
for i in range(0,rows,2):
    part=sheet.crop((0,0 if i==0 else i*ph+LAB,W*COLS,min((i+2)*ph+LAB,sheet.height)))
    part.save(B/f"folha_v26_parte{i//2+1}.png"); print(f"parte{i//2+1}",part.size)
def pixdiff(pa,pb):
    a=np.asarray(Image.open(pa).convert("RGB"),dtype=float); b=np.asarray(Image.open(pb).convert("RGB"),dtype=float)
    dd=np.abs(a-b); return {"mean_abs_diff":round(float(dd.mean()),4),"pixels_diff_gt10_pct":round(float((dd.max(axis=2)>10).mean()*100),4)}
res={"close_v25D1_vs_v26D1":pixdiff(V/"v25_SQUEEZE_close.png",R/"v26_SQUEEZE_close.png"),
 "areola_v25D1_vs_v26D1":pixdiff(V/"v25_SQUEEZE_areola.png",R/"v26_SQUEEZE_areola.png"),
 "close_D0_vs_D075":pixdiff(R/"v26_SQUEEZE_D0_close.png",R/"v26_SQUEEZE_D075_close.png"),
 "close_D0_vs_D1":pixdiff(R/"v26_SQUEEZE_D0_close.png",R/"v26_SQUEEZE_close.png")}
(B/"out").mkdir(exist_ok=True); (B/"out/pixdiff_v26.json").write_text(json.dumps(res,indent=1))
print(json.dumps(res,indent=1))
