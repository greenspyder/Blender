#!/usr/bin/env python3
import json, hashlib
import numpy as np
from PIL import Image, ImageDraw
from pathlib import Path
ROOT=Path(__file__).parent; R=ROOT/"renders"; S=ROOT/"sheets"; S.mkdir(exist_ok=True)
HR=ROOT.parent/"rosto-varianteH-2026-12-14"/"renders"
IR=ROOT.parent/"rosto-varianteI-2026-12-14"/"renders"
FR=ROOT.parent/"rosto-varianteF-2026-12-13"/"renders"
V30=Path("/home/hatch/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main/f_040.png")
POSES=["base","ride","blow","amazon","ass","boner","cum","titjob"]
LBL={"E12":"E12","H75S":"H75S mod dose0","J40M":"J40M dose0,40+bochecha","J60M":"J60M dose0,60+bochecha",
     "J80M":"J80M dose0,80+bochecha","I75S":"I75S dose1,0 cheia",
     "H75SF":"H75SF forte dose0","J40F":"J40F dose0,40+bochecha","J60F":"J60F dose0,60+bochecha",
     "J80F":"J80F dose0,80+bochecha","I75SF":"I75SF dose1,0 cheia"}
MOD=["H75S","J40M","J60M","J80M","I75S"]
FORTE=["H75SF","J40F","J60F","J80F","I75SF"]
ALL=MOD+FORTE
def img(v,p,view="frontal"):
    base = R if v.startswith("J") else (IR if v.startswith("I") else (HR if v.startswith("H") else FR))
    return Image.open(base/f"{v}_{p}_{view}.png")
def cell(im,label,w=300):
    im=im.convert("RGB").resize((w,w)); out=Image.new("RGB",(w,w+28),(20,20,22))
    out.paste(im,(0,28)); ImageDraw.Draw(out).text((6,7),label,fill=(255,255,255)); return out
def sheet(rows,path,w=300):
    cols=max(len(r) for r in rows)
    out=Image.new("RGB",(cols*w,len(rows)*(w+28)),(20,20,22))
    for i,row in enumerate(rows):
        for j,c in enumerate(row): out.paste(c,(j*w,i*(w+28)))
    out.save(path); print(path.name,out.size,hashlib.sha256(path.read_bytes()).hexdigest())
# 1 frontal 8 poses dose 0/0,4/0,6/0,8/1,0 moderada+forte
sheet([[cell(img(v,p),f"{p} {LBL[v]}",240) for v in ALL] for p in POSES],
      S/"folha_J_frontal_8poses.png",240)
# 2 vistas frontal/3-4/perfil 8 poses (J60M/J60F vs extremos)
rows=[]
for p in POSES:
    row=[]
    for v in ["H75S","J60M","I75S","H75SF","J60F","I75SF"]:
        for view in ["frontal","tresquartos","perfil"]:
            row.append(cell(img(v,p,view),f"{p} {LBL[v]} {view}",200))
    rows.append(row)
sheet(rows,S/"folha_vistas_J60_8poses.png",200)
# 3 perfil 8 poses todas as doses (diagonal bochecha)
sheet([[cell(img(v,p,"perfil"),f"{p} perfil {LBL[v]}",240) for v in ALL] for p in POSES],
      S/"folha_J_perfil_8poses.png",240)
# 4 zoom nariz frontal+perfil base/cum/blow/titjob, todas as doses
def zoom(v,p,view):
    im=img(v,p,view).convert("RGB")
    box=(300,220,500,440) if view=="frontal" else (400,170,700,470)
    return im.crop(box).resize((300,330))
rows=[]
for p in ["base","cum","blow","titjob"]:
    for view in ["frontal","perfil"]:
        rows.append([cell(zoom(v,p,view),f"{p} {view} zoom nariz {LBL[v]}",240) for v in ALL])
sheet(rows,S/"folha_zoom_nariz_J.png",240)
# 5 blow vs V30 f040 (unico close facial V30; boca oclusa, sem equiv direto)
v30=Image.open(V30); crop=v30.crop((int(v30.width*.32),int(v30.height*.24),
                                    int(v30.width*.67),int(v30.height*.86)))
rows=[[cell(img(v,"blow"),f"blow {LBL[v]}",220) for v in ALL]+[cell(crop,"V30 blow f_040 boca oclusa",220)],
      [cell(img(v,"blow","tresquartos"),f"blow 3/4 {LBL[v]}",220) for v in ALL]+[cell(v30,"V30 f_040 quadro inteiro",220)],
      [cell(img(v,"blow","perfil"),f"blow perfil {LBL[v]}",220) for v in ALL]+[cell(crop,"V30 f_040 (sem equiv perfil)",220)]]
sheet(rows,S/"folha_blow_J_vs_V30_f040.png",220)

# ---- metricas de imagem (mesmas caixas da I) ----
def cyan(im):
    a=np.asarray(im.convert("RGB")).astype(int)
    m=(a[:,:,2]>150)&(a[:,:,1]>120)&(a[:,:,0]<120)&(a[:,:,2]-a[:,:,0]>60)
    ys,xs=np.where(m)
    return {"px":int(m.sum()),
            "bbox":[int(xs.min()),int(ys.min()),int(xs.max()),int(ys.max())] if m.sum() else None}
def chest_white(im):
    a=np.asarray(im.convert("RGB")).astype(float)[560:790,260:540]
    lum=a.mean(axis=2); sat=a.max(axis=2)-a.min(axis=2)
    return {"frac_lum_gt240":round(float((lum>240).mean()),4),
            "frac_lum_gt235_sat_lt25":round(float(((lum>235)&(sat<25)).mean()),4),
            "lum_media":round(float(lum.mean()),1)}
def nose_shadow(im):
    a=np.asarray(im.convert("RGB")).astype(float); lum=a.mean(axis=2)
    nose=lum[270:340,350:450]
    return {"nariz_frontal_lum_media":round(float(nose.mean()),1),
            "nariz_frontal_lum_p5":round(float(np.percentile(nose,5)),1),
            "nariz_frontal_lum_p10":round(float(np.percentile(nose,10)),1)}
def perfil_triangle(im):
    a=np.asarray(im.convert("RGB")).astype(float); lum=a.mean(axis=2)
    tri=lum[290:390,430:545]
    skin=tri[tri>110]
    return {"perfil_tri_lum_media_pele":round(float(skin.mean()),1) if len(skin) else None,
            "perfil_tri_lum_p5_pele":round(float(np.percentile(skin,5)),1) if len(skin) else None,
            "perfil_tri_px_pele":int(len(skin))}
out={}
for p in POSES:
    out[p]={"E12_ciano":cyan(img("E12",p)),"E12_peito":chest_white(img("E12",p))}
    for v in ALL:
        out[p][v]={"ciano":cyan(img(v,p)),"peito":chest_white(img(v,p)),
                   "sombra":nose_shadow(img(v,p)),
                   "perfil_tri":perfil_triangle(img(v,p,"perfil"))}
(ROOT/"diff_imagem_J.json").write_text(json.dumps(out,indent=1))
for p in POSES:
    e=out[p]["E12_ciano"]["px"]
    print(p,"ciano vs E12",{v:f"{100*(out[p][v]['ciano']['px']-e)/e:+.1f}%" for v in ALL})
for p in ["base","cum","titjob"]:
    print(p,"peito frac>240",{v:out[p][v]["peito"]["frac_lum_gt240"] for v in ALL},
          "E12",out[p]["E12_peito"]["frac_lum_gt240"])
    print(p,"nariz frontal p5/media",{v:(out[p][v]["sombra"]["nariz_frontal_lum_p5"],
          out[p][v]["sombra"]["nariz_frontal_lum_media"]) for v in ALL})
    print(p,"perfil triangulo p5/media pele",{v:(out[p][v]["perfil_tri"]["perfil_tri_lum_p5_pele"],
          out[p][v]["perfil_tri"]["perfil_tri_lum_media_pele"]) for v in ALL})
