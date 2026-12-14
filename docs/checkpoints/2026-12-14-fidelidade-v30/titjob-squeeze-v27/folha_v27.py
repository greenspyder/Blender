#!/usr/bin/env python3
"""v27 folha V30 f080/f083 x v26 antes x v27 depois. Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."""
from PIL import Image, ImageDraw
from pathlib import Path
import numpy as np, json
B=Path(__file__).parent; R=B/"renders"; V=B/"renders_v26ref"
panels=[
 ("V30 f083 equiv PARCIAL (maos dela, sem squeeze dele; perfil sem equiv direto)", B/"v30_f083.png"),
 ("V30 f080 equiv PARCIAL close torso", B/"v30_f080.png"),
 ("ANTES v26 SQUEEZE D1 close", V/"v26_SQUEEZE_close.png"),
 ("DEPOIS v27 SQUEEZE D1 close canal sup+cap oval", R/"v27_SQUEEZE_close.png"),
 ("v27 SQUEEZE D0.75 close (dose NAO decidida)", R/"v27_SQUEEZE_D075_close.png"),
 ("v27 SQUEEZE D0 close sem indent", R/"v27_SQUEEZE_D0_close.png"),
 ("ANTES v26 maos D1 (caroco dela residual)", V/"v26_SQUEEZE_maos.png"),
 ("DEPOIS v27 maos D1", R/"v27_SQUEEZE_maos.png"),
 ("ANTES v26 areola D1 disco palido", V/"v26_SQUEEZE_areola.png"),
 ("DEPOIS v27 areola D1 oval spot", R/"v27_SQUEEZE_areola.png"),
 ("v27 areola D0.75", R/"v27_SQUEEZE_D075_areola.png"),
 ("v27 frontal D1", R/"v27_SQUEEZE_frontal.png"),
 ("v27 OFF close", R/"v27_OFF_close.png"),
 ("v27 CONTACT D0.35 close", R/"v27_CONTACT_close.png"),
 ("v27 CICLO f0 baixo D1 margem recuperada", R/"v27_CICLO_f0_baixo_close.png"),
 ("v27 CICLO f05 alto D0.55", R/"v27_CICLO_f05_alto_close.png"),
 ("v27 DIAG perfil_mao D1 casaco nao escondido sem equiv V30", R/"v27_SQUEEZE_perfil_mao.png"),
 ("v27 DIAG perfil_lado D1 sem equiv V30", R/"v27_SQUEEZE_perfil_lado.png"),
 ("v27 DIAG perfil_close D1", R/"v27_SQUEEZE_perfil_close.png"),
 ("v27 rosto D1", R/"v27_SQUEEZE_rosto.png"),
]
COLS=2; W,H,LAB=760,900,34
rows=(len(panels)+COLS-1)//COLS
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
sheet=Image.new("RGB",(W*COLS,(H+LAB)*rows+LAB),(20,20,22)); d=ImageDraw.Draw(sheet); d.text((16,8),CLAUSE,fill=(255,255,0))
for i,(lab,path) in enumerate(panels):
    x,y=(i%COLS)*W,(i//COLS)*(H+LAB)+LAB
    im=Image.open(path).convert("RGB"); im.thumbnail((W,H))
    sheet.paste(im,(x+(W-im.width)//2,y+LAB+(H-im.height)//2)); d.text((x+8,y+8),lab,fill=(255,255,255))
out=B/"folha_v27_V30f080f083_v25antes_v27depois_grade.png"; sheet.save(out); print(out,sheet.size)
ph=H+LAB
for i in range(0,rows,2):
    part=sheet.crop((0,0 if i==0 else i*ph+LAB,W*COLS,min((i+2)*ph+LAB,sheet.height)))
    part.save(B/f"folha_v27_parte{i//2+1}.png"); print(f"parte{i//2+1}",part.size)
def pixdiff(pa,pb):
    a=np.asarray(Image.open(pa).convert("RGB"),dtype=float); b=np.asarray(Image.open(pb).convert("RGB"),dtype=float)
    dd=np.abs(a-b); return {"mean_abs_diff":round(float(dd.mean()),4),"pixels_diff_gt10_pct":round(float((dd.max(axis=2)>10).mean()*100),4)}
res={"close_v26D1_vs_v27D1":pixdiff(V/"v26_SQUEEZE_close.png",R/"v27_SQUEEZE_close.png"),
 "areola_v26D1_vs_v27D1":pixdiff(V/"v26_SQUEEZE_areola.png",R/"v27_SQUEEZE_areola.png"),
 "close_D0_vs_D075":pixdiff(R/"v27_SQUEEZE_D0_close.png",R/"v27_SQUEEZE_D075_close.png"),
 "close_D0_vs_D1":pixdiff(R/"v27_SQUEEZE_D0_close.png",R/"v27_SQUEEZE_close.png")}
(B/"out").mkdir(exist_ok=True); (B/"out/pixdiff_v27.json").write_text(json.dumps(res,indent=1))
print(json.dumps(res,indent=1))
