#!/usr/bin/env python3
"""Folhas H12 H11xH12 SEM ROUPA + comparador max_local. Clausula no relatorio/folha."""
import json, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
REND11 = os.path.join(ROOT, "helper-domo-h11-2026-12-14", "renders")
REND = os.path.join(HERE, "renders")
V30A = os.path.expanduser("~/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main/f_080.png")
V30B = os.path.expanduser("~/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main/f_083.png")
FONTB = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
CLAUSULA = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."

def path_of(v, pose, view, suffix="_semroupa.png"):
    d = REND if v.startswith("H12") else REND11
    return os.path.join(d, f"{v}_{pose}_{view}{suffix}")

def diff(a, b):
    ia = np.asarray(Image.open(a).convert("RGB")).astype(int)
    ib = np.asarray(Image.open(b).convert("RGB")).astype(int)
    d = np.abs(ia - ib).max(axis=2); ys, xs = np.where(d > 12)
    return {"max_local": int(d.max()), "px_diff_gt12": int((d > 12).sum()),
            "diff_bbox_xyxy": [int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())] if len(xs) else None}

comp = {}
# puras: titjob deve ser identico ao H11 (compensacao exata); base difere (arco)
for v, ref in (("H12C_mod_base_puro", "H11A_moderado_perfil"),
               ("H12D_forte_base_puro", "H11D_underside_arco"),
               ("H12A_mod_base_crease_cunha", "H11A_moderado_perfil"),
               ("H12B_forte_base_crease_cunha", "H11D_underside_arco")):
    for pose, view in [("base","chestfront"),("base","front"),("base","face"),
                       ("base","chestsidewide"),("titjob","front"),("titjob","chestfront"),
                       ("titjob","chesttq"),("titjob","chestsidewide"),("titjob","face")]:
        comp[f"{v}_vs_{ref}_{pose}_{view}"] = diff(path_of(v,pose,view), path_of(ref,pose,view))
for pose in ["base","titjob","blow","cum","amazon","ass","boner","ride"]:
    for view in ("front","chestfront"):
        comp[f"driver_vs_manual8_H12A_{pose}_{view}"] = diff(
            path_of("H12A_mod_base_crease_cunha",pose,view,"_driver_semroupa.png"),
            path_of("H12A_mod_base_crease_cunha",pose,view,"_manual8_semroupa.png"))
for view in ("chestfront","chestside"):
    comp[f"diagSemBody010_vs_H12A_titjob_{view}"] = diff(
        path_of("H12A_mod_base_crease_cunha","titjob",view,"_DIAGsemBody010.png"),
        path_of("H12A_mod_base_crease_cunha","titjob",view))
json.dump(comp, open(os.path.join(HERE,"comparador_max_local.json"),"w"), indent=1)
for k,v in comp.items(): print(k,v)

def panel(path,w,h):
    im = Image.open(path).convert("RGB"); im.thumbnail((w,h))
    out = Image.new("RGB",(w,h),(40,40,45))
    out.paste(im,((w-im.width)//2,(h-im.height)//2)); return out

VARIANTS = ["H11A_moderado_perfil","H12C_mod_base_puro","H12A_mod_base_crease_cunha",
            "H11D_underside_arco","H12D_forte_base_puro","H12B_forte_base_crease_cunha"]
LABELS = {"H11A_moderado_perfil":"H11A mod (fonte)","H12C_mod_base_puro":"H12C mod base puro",
          "H12A_mod_base_crease_cunha":"H12A mod base+crease/cunha",
          "H11D_underside_arco":"H11D underside (fonte)","H12D_forte_base_puro":"H12D forte base puro",
          "H12B_forte_base_crease_cunha":"H12B forte base+crease/cunha"}
ROWS = [("base","chestfront"),("base","chesttq"),("base","chestsidewide"),
        ("titjob","front"),("titjob","chesttq"),("titjob","chestsidewide"),("titjob","face")]
pw,ph,lh = 340,453,22
W = pw*len(VARIANTS)+84; H = 104+len(ROWS)*(ph+lh)+(ph//2+76)
img = Image.new("RGB",(W,H),(245,245,245)); dr = ImageDraw.Draw(img)
ft = ImageFont.truetype(FONTB,21); fb = ImageFont.truetype(FONTB,13); fn = ImageFont.truetype(FONT,14)
dr.text((10,8),"H12 arco H11A/D na base/rest (bake+compensacao morph) + crease/cunha - SEM ROUPA hide dress_001*/panties_001*, nunca body_010* - scratch",font=ft,fill="black")
dr.text((10,36),CLAUSULA,font=fn,fill=(60,60,60))
dr.text((10,58),"H11A | H12C puro (titjob identico H11A) | H12A crease/cunha | H11D | H12D puro | H12B crease/cunha (forca nao decidida)",font=fn,fill=(60,60,60))
dr.text((10,78),"V30 f_080/f_083: SEM equivalente direto pleno (close de baixo c/ maos/peca, pele morena x clara) - familia frontal titjob apenas; base/perfil/face sem equivalente",font=fn,fill=(60,60,60))
y=104
for pose,view in ROWS:
    for ci,v in enumerate(VARIANTS):
        x=4+ci*(pw+4)
        img.paste(panel(path_of(v,pose,view),pw,ph),(x,y))
        dr.text((x+5,y+4),f"{pose} {view}",font=fb,fill="yellow",stroke_width=2,stroke_fill="black")
        dr.text((x+5,y+20),LABELS[v],font=fb,fill="yellow",stroke_width=2,stroke_fill="black")
    y+=ph+lh
dr.text((10,y+4),"V30 f_080 | f_083 | crops peito titjob front H11A/H12A/H11D/H12B (crop declarado) - SEM equivalente direto: close de baixo, maos/peca ausentes no jogo, pele clara x morena",font=fb,fill="black")
y+=28
for ci,(p,lab) in enumerate([(V30A,"V30 f_080"),(V30B,"V30 f_083")]):
    img.paste(panel(p,pw,ph//2),(4+ci*(pw+4),y))
    dr.text((9+ci*(pw+4),y+4),lab,font=fb,fill="yellow",stroke_width=2,stroke_fill="black")
for ci,v in enumerate(["H11A_moderado_perfil","H12A_mod_base_crease_cunha",
                       "H11D_underside_arco","H12B_forte_base_crease_cunha"],start=2):
    crop = Image.open(path_of(v,"titjob","front")).convert("RGB").crop((110,270,610,540))
    crop.thumbnail((pw,ph//2)); cell = Image.new("RGB",(pw,ph//2),(40,40,45))
    cell.paste(crop,((pw-crop.width)//2,(ph//2-crop.height)//2))
    img.paste(cell,(4+ci*(pw+4),y))
    dr.text((9+ci*(pw+4),y+4),LABELS[v],font=fb,fill="yellow",stroke_width=2,stroke_fill="black")
os.makedirs(os.path.join(HERE,"sheets"),exist_ok=True)
out=os.path.join(HERE,"sheets","folha_h12_h11x12_base_titjob_v30.png"); img.save(out); print(out,img.size)

# folha driver 8 poses H12A
poses=["base","titjob","blow","cum","amazon","ass","boner","ride"]
dw,dh=340,453
img2=Image.new("RGB",(dw*4+20,70+8*(dh+22)),(245,245,245)); d2=ImageDraw.Draw(img2)
d2.text((10,8),"Driver breast.* (gate simetria+banda) vs manual - H12A, 8 poses, SEM ROUPA (base bake presente nas 8)",font=ft,fill="black")
d2.text((10,36),CLAUSULA,font=fn,fill=(60,60,60))
y=70
for pose in poses:
    for ci,(view,suf,lab) in enumerate([("front","_driver_semroupa.png","driver front"),
                                        ("front","_manual8_semroupa.png","manual front"),
                                        ("chestfront","_driver_semroupa.png","driver chestfront"),
                                        ("chestfront","_manual8_semroupa.png","manual chestfront")]):
        x=4+ci*(dw+4)
        img2.paste(panel(path_of("H12A_mod_base_crease_cunha",pose,view,suf),dw,dh),(x,y))
        d2.text((x+5,y+4),f"{pose} {lab}",font=fb,fill="yellow",stroke_width=2,stroke_fill="black")
    y+=dh+22
out2=os.path.join(HERE,"sheets","folha_h12_driver_8poses.png"); img2.save(out2); print(out2,img2.size)

# zoom base cap/perfil + titjob crease/cunha + DIAG
cols=[("H11A_moderado_perfil","base","chestfront","_semroupa.png"),
      ("H12C_mod_base_puro","base","chestfront","_semroupa.png"),
      ("H12A_mod_base_crease_cunha","base","chestfront","_semroupa.png"),
      ("H12B_forte_base_crease_cunha","base","chestfront","_semroupa.png"),
      ("H11A_moderado_perfil","base","chestsidewide","_semroupa.png"),
      ("H12A_mod_base_crease_cunha","base","chestsidewide","_semroupa.png"),
      ("H11D_underside_arco","base","chestsidewide","_semroupa.png"),
      ("H12B_forte_base_crease_cunha","base","chestsidewide","_semroupa.png"),
      ("H11A_moderado_perfil","titjob","chesttq","_semroupa.png"),
      ("H12A_mod_base_crease_cunha","titjob","chesttq","_semroupa.png"),
      ("H11D_underside_arco","titjob","chesttq","_semroupa.png"),
      ("H12B_forte_base_crease_cunha","titjob","chesttq","_semroupa.png"),
      ("H12A_mod_base_crease_cunha","titjob","chestside","_semroupa.png"),
      ("H12A_mod_base_crease_cunha","titjob","chestside","_DIAGsemBody010.png"),
      ("H12A_mod_base_crease_cunha","base","chesttq","_semroupa.png"),
      ("H12B_forte_base_crease_cunha","base","chesttq","_semroupa.png")]
zw,zh=430,573
zimg=Image.new("RGB",(zw*4+20,zh*4+60),(245,245,245)); dz=ImageDraw.Draw(zimg)
dz.text((10,8),"Zoom base cap/arco perfil H11xH12, titjob 3/4 crease/cunha, DIAG sem body_010 (diag rotulado, nao normativo)",font=fb,fill="black")
for i,(v,pose,view,suf) in enumerate(cols):
    x,yy=4+(i%4)*(zw+4),40+(i//4)*(zh+4)
    zimg.paste(panel(path_of(v,pose,view,suf),zw,zh),(x,yy))
    dz.text((x+5,yy+4),f"{v} {pose} {view} {suf}",font=fb,fill="yellow",stroke_width=2,stroke_fill="black")
out3=os.path.join(HERE,"sheets","zoom_h12_base_crease_cunha.png"); zimg.save(out3); print(out3,zimg.size)
