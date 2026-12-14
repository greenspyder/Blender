#!/usr/bin/env python3
"""Metrics v24 + folha MAIOR/legivel V30 V22(dose0,30) V23(dose0,30)
V23A(dose0,60) V24(dose0,30) V24A(dose0,60), celula 640x480,
fontes DejaVu Bold 24-30 (v23: 480x360, fonte padrao PIL).
DIAG SEM ROUPA; blow e cum SEM equivalente direto V30 declarado.
Banding ANTIGO/NORMALIZADO e rosy como v23."""
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import numpy as np
B = Path.home() / "workspace/scratch/fluido-v24-2026-12-14"
R, S = B / "renders", B / "sheets"; S.mkdir(exist_ok=True)
CLAUSULA = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
def load(p): return np.asarray(Image.open(p).convert("RGB")).astype(np.int16)
def metrics(a_path, b_path, roi=None):
    a, b = load(a_path), load(b_path)
    if roi:
        x0,x1,y0,y1 = roi; a,b = a[y0:y1,x0:x1], b[y0:y1,x0:x1]
    diff = np.abs(a-b).max(axis=2); tile, worst, wxy = 32, 0.0, (0,0)
    for y in range(0, diff.shape[0]-tile+1, tile):
        for x in range(0, diff.shape[1]-tile+1, tile):
            m = float(diff[y:y+tile,x:x+tile].mean())
            if m > worst: worst, wxy = m, (x,y)
    white = lambda im: float(((im>235).all(axis=2)).mean())
    lum_b = b.mean(axis=2)
    return {"changed_px_frac": round(float((diff>24).mean()),5),
            "max_local_tile32_mean": round(worst,2), "max_local_xy": wxy,
            "white_frac_a": round(white(a),5), "white_frac_b": round(white(b),5),
            "midtone_frac_b": round(float(((lum_b>180)&(lum_b<=235)).mean()),5),
            "lum_std_b": round(float(lum_b.std()),2)}
def frac(path, roi, kind):
    im = load(path).astype(float); x0,x1,y0,y1 = roi; c = im[y0:y1,x0:x1]
    r,g,b = c[...,0],c[...,1],c[...,2]
    if kind=="white": m=(c>235).all(axis=2)
    elif kind=="cream": m=(r>205)&(r-b>14)&(g-b>6)
    elif kind=="beige": m=(r>150)&(r<225)&(np.abs(r-g)<28)&(g-b>4)&(g-b<45)
    elif kind=="rosy": m=(r>160)&(r-b>22)&(g-b>8)&(r-g>3)
    elif kind=="warm": m=(c.mean(axis=2)>150)&(r-b>12)
    elif kind=="midtone":
        lum=c.mean(axis=2); m=(lum>180)&(lum<=235)
    return round(float(m.mean()),5)
def roi_stats(path, roi):
    im=load(path).astype(float); x0,x1,y0,y1=roi; c=im[y0:y1,x0:x1]; lum=c.mean(axis=2)
    return {"lum_mean":round(float(lum.mean()),1),"lum_p90":round(float(np.percentile(lum,90)),1),
            "lum_std":round(float(lum.std()),2),
            "rgb_mean":[round(float(c[...,i].mean()),1) for i in range(3)],
            "white_frac":round(float(((c>235).all(axis=2)).mean()),5),
            "midtone_frac":frac(path,roi,"midtone"),"cream_frac":frac(path,roi,"cream"),
            "beige_frac":frac(path,roi,"beige"),"rosy_frac":frac(path,roi,"rosy")}
def banding(path, roi):
    im=load(path).astype(float); x0,x1,y0,y1=roi; lum=im[y0:y1,x0:x1].mean(axis=2)
    mask = lum[:, :-1] > 150
    dx = np.abs(np.diff(lum, axis=1))[mask]
    if len(dx)==0: return {}
    step = float(((dx>=6)&(dx<=24)).mean()); nonflat = float((dx>=1).mean())
    return {"step_frac_6_24": round(step,5),
            "step_share_nonflat": round(step/max(nonflat,1e-9),5),
            "bright_frac": round(float(mask.mean()),5),
            "edge_frac_gt24": round(float((dx>24).mean()),5),
            "smooth_frac_1_5": round(float(((dx>=1)&(dx<6)).mean()),5),
            "flat_frac_0": round(float((dx<1).mean()),5),
            "unique_levels_bright": int(len(np.unique(np.round(lum[lum>150])))),
            "dx_p95": round(float(np.percentile(dx,95)),1)}
def linha_h(path, roi):
    im=load(path).astype(float); x0,x1,y0,y1=roi; lum=im[y0:y1,x0:x1].mean(axis=2)
    mask=lum[:-1,:]>150; dy=np.abs(np.diff(lum,axis=0)); d=dy[mask]
    rowmean=np.where(mask,dy,0).sum(axis=1)/np.maximum(mask.sum(axis=1),1)
    return {"dy_step_frac_6_24":round(float(((d>=6)&(d<=24)).mean()),5),
            "worst_row_dy_mean":round(float(rowmean.max()),2),
            "worst_row_y":int(rowmean.argmax())+y0}
BOCA=(280,680,300,560); PONTA=(380,570,430,720); CONTA=(400,550,590,720)
TRONCO=(400,860,0,430); BARRIGA=(520,780,210,430); MANGA=(700,810,60,360)
VARS=("v22","v23","v23a","v24","v24a")
out={"_clausula": CLAUSULA}
for t in (7,10,13):
    out[f"blow_t{t}_v23_v24_boca"]=metrics(R/f"v23_blow_t{t}.00_frontal.png",R/f"v24_blow_t{t}.00_frontal.png",BOCA)
    out[f"blow_t{t}_v24_v24a_boca"]=metrics(R/f"v24_blow_t{t}.00_frontal.png",R/f"v24a_blow_t{t}.00_frontal.png",BOCA)
    out[f"blow_t{t}_v23a_v24a_boca"]=metrics(R/f"v23a_blow_t{t}.00_frontal.png",R/f"v24a_blow_t{t}.00_frontal.png",BOCA)
    out[f"blow_t{t}_v22_v24_boca"]=metrics(R/f"v22_blow_t{t}.00_frontal.png",R/f"v24_blow_t{t}.00_frontal.png",BOCA)
for roi_name,roi in (("ponta",PONTA),("conta",CONTA)):
    out[f"blow_t10_v23_v24_{roi_name}"]=metrics(R/"v23_blow_t10.00_frontal.png",R/"v24_blow_t10.00_frontal.png",roi)
    out[f"blow_t10_v24_v24a_{roi_name}"]=metrics(R/"v24_blow_t10.00_frontal.png",R/"v24a_blow_t10.00_frontal.png",roi)
    out[f"blow_t10_v23a_v24a_{roi_name}"]=metrics(R/"v23a_blow_t10.00_frontal.png",R/"v24a_blow_t10.00_frontal.png",roi)
for t in (6,13):
    for roi_name,roi in (("tronco",TRONCO),("barriga",BARRIGA)):
        out[f"cum_t{t}_v23_v24_{roi_name}"]=metrics(R/f"v23_cum_t{t}.00_close.png",R/f"v24_cum_t{t}.00_close.png",roi)
        out[f"cum_t{t}_v24_v24a_{roi_name}"]=metrics(R/f"v24_cum_t{t}.00_close.png",R/f"v24a_cum_t{t}.00_close.png",roi)
        out[f"cum_t{t}_v22_v24_{roi_name}"]=metrics(R/f"v22_cum_t{t}.00_close.png",R/f"v24_cum_t{t}.00_close.png",roi)
out["cum_stage_t13_v23_v24"]=metrics(R/"v23_cum_t13.00_stage.png",R/"v24_cum_t13.00_stage.png")
out["cum_stage_t13_v22_v24"]=metrics(R/"v22_cum_t13.00_stage.png",R/"v24_cum_t13.00_stage.png")
out["blow_stage_t13_v23_v24"]=metrics(R/"v23_blow_t13.00_stage.png",R/"v24_blow_t13.00_stage.png")
for d in (-20,0,20):
    out[f"depth_d{d:+d}_boca"]=roi_stats(R/f"v24_blow_t10.00_frontal_d{d:+d}.png",BOCA)
out["depth_m20_0_boca"]=metrics(R/"v24_blow_t10.00_frontal_d-20.png",R/"v24_blow_t10.00_frontal_d+0.png",BOCA)
out["depth_0_p20_boca"]=metrics(R/"v24_blow_t10.00_frontal_d+0.png",R/"v24_blow_t10.00_frontal_d+20.png",BOCA)
for roi_name,roi in (("boca",BOCA),("ponta",PONTA),("conta",CONTA)):
    for kind in ("white","cream","beige","rosy","warm","midtone"):
        out[f"{kind}_{roi_name}_t10"]={k:frac(R/f"{k}_blow_t10.00_frontal.png",roi,kind) for k in VARS}
    out[f"banding_{roi_name}_t10"]={k:banding(R/f"{k}_blow_t10.00_frontal.png",roi) for k in VARS}
    out[f"linha_h_{roi_name}_t10"]={k:linha_h(R/f"{k}_blow_t10.00_frontal.png",roi) for k in VARS}
    out[f"stats_{roi_name}_t10"]={k:roi_stats(R/f"{k}_blow_t10.00_frontal.png",roi) for k in VARS}
out["banding_barriga_cum_t13"]={k:banding(R/f"{k}_cum_t13.00_close.png",BARRIGA) for k in VARS}
out["white_manga_cum_t13"]={k:frac(R/f"{k}_cum_t13.00_close.png",MANGA,"white") for k in VARS}
out["barriga_cum_t13"]={k:roi_stats(R/f"{k}_cum_t13.00_close.png",BARRIGA) for k in VARS}
out["tronco_cum_t13"]={k:roi_stats(R/f"{k}_cum_t13.00_close.png",TRONCO) for k in VARS}
out["poca_stage_cum_t13"]={k:roi_stats(R/f"{k}_cum_t13.00_stage.png",(430,640,400,560)) for k in VARS}
(S/"metrics_v24.json").write_text(json.dumps(out,indent=1,ensure_ascii=False))
print(json.dumps(out,indent=1,ensure_ascii=False))
COLS=["V30-SEM-EQUIV","V22-dose0.30","V23-dose0.30","V23A-dose0.60","V24-dose0.30","V24A-dose0.60"]
def row_imgs(kind, t, cam):
    imgs=[R/"v30_ato3_oral_fluido_t57.5.png" if (kind=="blow" and t==10) else None]
    for v in VARS:
        p=R/f"{v}_{kind}_t{t}.00_{cam}.png"
        imgs.append(p if p.exists() else None)
    return imgs
rows=[
 ("DIAG SEM ROUPA blow t10 frontal fdist0.66 | V30 ato3 t57.5 SEM EQUIVALENTE DIRETO (so ref) V22 V23 V23A V24 V24A",
  row_imgs("blow",10,"frontal"), None),
 ("blow t7 frontal SEM EQUIV V30 | V22 V23 V23A V24 V24A",
  row_imgs("blow",7,"frontal"), None),
 ("blow t13 frontal SEM EQUIV V30 | V22 V23 V23A V24 V24A",
  row_imgs("blow",13,"frontal"), None),
 ("CROP AMPLIADO boca/raiz blow t10 (280,300)-(680,560) NEAREST | V22 V23 V23A V24 V24A (residuo branco boca)",
  [None]+row_imgs("blow",10,"frontal")[1:], (280,300,680,560)),
 ("CROP AMPLIADO filete/conta/bojo blow t10 (380,430)-(570,720) NEAREST | V22 V23 V23A V24 V24A",
  [None]+row_imgs("blow",10,"frontal")[1:], (380,430,570,720)),
 ("blow t10 frontal DEPTH V24 piece_depth -20mm | 0 | +20mm nas 3 ultimas colunas (canal segue)",
  [None,None,None,R/"v24_blow_t10.00_frontal_d-20.png",R/"v24_blow_t10.00_frontal_d+0.png",
   R/"v24_blow_t10.00_frontal_d+20.png"], None),
 ("cum t6 close SEM EQUIVALENTE DIRETO V30 | V22 V23 V23A V24 V24A",
  row_imgs("cum",6,"close"), None),
 ("cum t13 close SEM EQUIV V30 | V22 V23 V23A V24 V24A (bake v12b mantido, streaks desacopladas)",
  row_imgs("cum",13,"close"), None),
 ("CROP AMPLIADO barriga/streaks cum t13 (520,210)-(780,430) NEAREST | V22 V23 V23A V24 V24A",
  [None]+row_imgs("cum",13,"close")[1:], (520,210,780,430)),
 ("cum t13 stage poca SEM EQUIV V30 | V22 V23 V23A V24 V24A",
  row_imgs("cum",13,"stage"), None),
 ("blow t13 stage SEM EQUIV V30 | V22 V23 V23A V24 V24A",
  row_imgs("blow",13,"stage"), None),
]
TW,TH=640,480
FB=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",27)
FL=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",25)
FC=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",24)
sheet=Image.new("RGB",(TW*6,46+(TH+36)*len(rows)),(18,18,22))
d=ImageDraw.Draw(sheet)
d.text((10,8),CLAUSULA,font=FB,fill=(255,255,255))
for ri,(label,imgs,crop) in enumerate(rows):
    y=46+ri*(TH+36); d.text((10,y+5),label,font=FL,fill=(255,220,120))
    for ci,p in enumerate(imgs):
        if p is None or not Path(p).exists(): continue
        im=Image.open(p).convert("RGB")
        if crop:
            im=im.crop(crop).resize((TW,TH),Image.NEAREST)
        else:
            im=im.resize((TW,TH),Image.LANCZOS)
        sheet.paste(im,(ci*TW,y+36))
        tag=["d-20mm","d0","d+20mm"][ci-3] if ri==5 else COLS[ci]
        tw=d.textlength(tag,font=FC)
        d.rectangle([ci*TW+6,y+42,ci*TW+18+tw,y+42+32],fill=(0,0,0))
        d.text((ci*TW+12,y+45),tag,font=FC,fill=(120,255,160))
sheet.save(S/"folha_fluido_v24_v22_v23_v23a_v24_v24a_v30.png")
print("sheet",sheet.size)
