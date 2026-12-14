#!/usr/bin/env python3
"""02_diag_offline: quantifica a mancha circular escura na barriga nos
renders existentes e inspeciona o cage.glb (prims/materiais/atributos).
Sem Godot. Saidas: out/diag_offline.json, sheets/crop_antes.png"""
import json, struct
from pathlib import Path
from PIL import Image, ImageDraw
BASE = Path(__file__).resolve().parent.parent
SCR = Path.home() / "workspace/scratch"

def dark_stats(p, box):
    im = Image.open(p).convert("RGB"); w, h = im.size
    x0, y0, x1, y1 = [int(box[0]*w), int(box[1]*h), int(box[2]*w), int(box[3]*h)]
    crop = im.crop((x0, y0, x1, y1)); px = list(crop.getdata())
    lum = [0.299*r+0.587*g+0.114*b for r, g, b in px]
    skin = [l for l in lum if l > 120]
    med = sorted(skin)[len(skin)//2] if skin else 0
    dark = [(i % crop.width, i // crop.width) for i, l in enumerate(lum) if 60 < l < med-28]
    bbox = None
    if dark:
        xs = [d[0] for d in dark]; ys = [d[1] for d in dark]
        bbox = [min(xs), min(ys), max(xs), max(ys)]
    return {"size": [w, h], "box_px": [x0, y0, x1, y1], "lum_mediana_pele": round(med, 1),
            "lum_min": round(min(lum), 1), "px_escuros": len(dark), "bbox_escuros_no_crop": bbox}

# caixa da barriga frontal squeeze (camera frontal 0,0.60,1.95 fov35)
box_frontal = (0.38, 0.52, 0.62, 0.72)
renders = {
 "squeeze_v26_OFF_frontal (sem peca/maos dele, dose0)": SCR/"titjob-squeeze-v26-2026-12-14/renders/v26_OFF_frontal.png",
 "squeeze_v26_CONTACT_frontal": SCR/"titjob-squeeze-v26-2026-12-14/renders/v26_CONTACT_frontal.png",
 "squeeze_v26_SQUEEZE_frontal": SCR/"titjob-squeeze-v26-2026-12-14/renders/v26_SQUEEZE_frontal.png",
}
stats = {k: dark_stats(v, box_frontal) for k, v in renders.items() if v.exists()}

# GLB: prims da pele
def glb(p):
    d = Path(p).read_bytes(); ln = struct.unpack('<I', d[12:16])[0]
    return json.loads(d[20:20+ln])
g = glb(BASE/"proj/cage.glb")
pele = []
for i, m in enumerate(g["meshes"]):
    for j, pr in enumerate(m["primitives"]):
        mat = g["materials"][pr["material"]]
        if "skin" in (mat.get("name") or ""):
            pele.append({"mesh": i, "nome": m.get("name"), "prim": j,
                         "material": mat.get("name"),
                         "attrs": sorted(pr["attributes"].keys()),
                         "targets": (m.get("extras") or {}).get("targetNames"),
                         "baseColor": mat.get("pbrMetallicRoughness", {}).get("baseColorFactor"),
                         "tex": "baseColorTexture" in mat.get("pbrMetallicRoughness", {})})
diag = {
 "pergunta_lucas": "2026-12-14 13:45 BRT: circulo preto na frente da barriga na pose titjob",
 "candidato_visual": "mancha circular escura difusa no centro da barriga, abaixo das maos, nas frontais squeeze v25/v26 (folha_v26_parte3 frontal D1; parte2 maos)",
 "stats_barriga_frontal": stats,
 "pele_cage_glb": pele,
 "imagens_glb": [im.get("name") for im in g.get("images", [])],
 "conclusoes_offline": [
   "mancha presente no OFF (peca e maos dele ocultas, indent dose 0): nao e sombra da peca/maos dele nem AO do shader squeeze (dose0 => ao=0)",
   "pele body.011 prim unica skin.001 sem textura e sem COLOR_0 no cage: nao e textura/decal/vertex-color",
   "restam: sombreamento de geometria/normais (dent do umbigo/morph corr_torso_titjob), termo belly do shelf no shader (shelf_amount>0 mesmo no OFF), sombra da key (maos/braços dela, casaco body.010, seios), ou combinacao",
   "barriga v8 zD/zE: disco palido do patch umbigo eliminado; fenda menor/clara - objeto diferente da mancha escura do squeeze (bases diferentes, nao empilhar)",
   "unificado v10 titjob torso: sem mancha equivalente visivel (maos dela cobrem centro; base com sulco/COLOR_0)",
 ],
 "teste_decisivo_render": "DIAG rotulado mesma camera/pose: baseline x sem-sombra-key x shelf0 x morph_torso0 x sem-shader x ambiente-so x DIAG sem body.010",
}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/diag_offline.json").write_text(json.dumps(diag, indent=1, ensure_ascii=False)+"\n")

# crop antes grande
ims = []
for label, p in [("OFF frontal", renders["squeeze_v26_OFF_frontal (sem peca/maos dele, dose0)"]),
                 ("SQUEEZE frontal", renders["squeeze_v26_SQUEEZE_frontal"])]:
    im = Image.open(p).convert("RGB"); w, h = im.size
    crop = im.crop((int(w*.28), int(h*.40), int(w*.72), int(h*.80))).resize((528, 640))
    d = ImageDraw.Draw(crop); d.rectangle([0, 0, 528, 22], fill=(0, 0, 0))
    d.text((6, 5), label+" - crop barriga (antes, squeeze v26)", fill=(255, 255, 0))
    ims.append(crop)
sheet = Image.new("RGB", (528*2, 640), (20, 20, 20))
for i, im in enumerate(ims): sheet.paste(im, (i*528, 0))
(BASE/"sheets").mkdir(exist_ok=True)
sheet.save(BASE/"sheets/crop_antes.png")
print(json.dumps(stats, indent=1))
print("pele", pele)
