#!/usr/bin/env python3
"""04_folha: folha DIAG variantes + folha V30 lado a lado + metricas
(px escuros barriga, max_local blocos 24x24 gate 0.30)."""
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
BASE = Path(__file__).resolve().parent
R = BASE / "renders"
VARIANTS = ["base", "com_sombra", "shelf0", "morph_torso0", "morphs0",
            "sem_shader", "sem_subdiv", "ambiente_so", "diag_sem_body010"]
CLAUSULA = ("Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento "
            "do video ou declarar sem equivalente direto; print isolado nao basta; "
            "portao max_local; Lucas/PC/S25 portao final.")

def font(sz=20):
    for p in ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"]:
        if Path(p).exists(): return ImageFont.truetype(p, sz)
    return ImageFont.load_default()

def tile(p, label, w=480, h=640):
    src = Image.open(p).convert("RGB")
    src.thumbnail((w, h))
    im = Image.new("RGB", (w, h), (35, 35, 40))
    im.paste(src, ((w-src.width)//2, (h-src.height)//2))
    d = ImageDraw.Draw(im); d.rectangle([0, h-30, w, h], fill=(0, 0, 0))
    d.text((8, h-25), label, fill=(255, 255, 0), font=font(19))
    return im

def sheet(rows, title, out):
    # rows: list of (row_label, [tiles])
    W = max(len(r[1]) for r in rows) * 480
    H = 90 + len(rows) * (640 + 34)
    s = Image.new("RGB", (W, H), (245, 245, 245)); d = ImageDraw.Draw(s)
    d.text((10, 8), title, fill=(0, 0, 0), font=font(26))
    d.text((10, 46), CLAUSULA, fill=(160, 0, 0), font=font(19))
    y = 90
    for label, tiles in rows:
        d.text((10, y+4), label, fill=(0, 0, 0), font=font(20)); y += 34
        for i, t in enumerate(tiles): s.paste(t, (i*480, y))
        y += 640
    s.save(out); print(out, s.size)

def dark_stats(p, box):
    im = Image.open(p).convert("RGB"); w, h = im.size
    crop = im.crop((int(box[0]*w), int(box[1]*h), int(box[2]*w), int(box[3]*h)))
    lum = [0.299*r+0.587*g+0.114*b for r, g, b in crop.getdata()]
    skin = sorted(l for l in lum if l > 120)
    med = skin[len(skin)//2] if skin else 0
    dark = sum(1 for l in lum if 60 < l < med-28)
    return {"lum_mediana_pele": round(med, 1), "lum_min": round(min(lum), 1), "px_escuros": dark}

def max_local(pa, pb, block=24):
    a = Image.open(pa).convert("L"); b = Image.open(pb).convert("L")
    w, h = a.size; pa_, pb_ = a.load(), b.load(); best = 0.0
    for y0 in range(0, h, block):
        for x0 in range(0, w, block):
            s = 0; n = 0
            for y in range(y0, min(y0+block, h), 2):
                for x in range(x0, min(x0+block, w), 2):
                    s += abs(pa_[x, y]-pb_[x, y]); n += 1
            best = max(best, s/n/255.0)
    return round(best, 4)

rows = []
for view in ["barriga", "frontal"]:
    tiles = [tile(R/f"diag_{v}_{view}.png", f"{v} {view}") for v in VARIANTS[:5]]
    rows.append((f"DIAG {view} 1/2 (hide dress+panties; body.010 visivel exceto diag_sem_body010)", tiles))
    tiles = [tile(R/f"diag_{v}_{view}.png", f"{v} {view}") for v in VARIANTS[5:]]
    rows.append((f"DIAG {view} 2/2", tiles))
rows.append(("perfil base x sem_sombra x shelf0 x sem_shader (V30 sem equivalente direto de perfil)",
             [tile(R/f"diag_{v}_perfil.png", f"{v} perfil") for v in ["base", "com_sombra", "shelf0", "sem_shader"]]))
sheet(rows, "CIRCULO PRETO BARRIGA TITJOB - DIAG variantes (sem roupa)", BASE/"sheets/folha_diag.png")

v30_80 = tile(BASE/"v30_f080.png", "V30 f_080 parcial")
v30_83 = tile(BASE/"v30_f083.png", "V30 f_083 parcial (umbigo nao visivel)")
rows2 = [
 ("titjob frontal base DIAG x V30 f_080/f_083 parcial forte (enquadramento do video e close torso, sem equivalente frontal inteiro)",
  [tile(R/"diag_base_frontal.png", "base frontal"), v30_80, v30_83]),
 ("titjob barriga zoom base x sem_sombra x shelf0 (V30 sem equivalente direto do zoom de barriga)",
  [tile(R/"diag_base_barriga.png", "base barriga"), tile(R/"diag_com_sombra_barriga.png", "com_sombra barriga"),
   tile(R/"diag_shelf0_barriga.png", "shelf0 barriga")]),
 ("titjob perfil base x V30 f_080 (sem equivalente direto de perfil)",
  [tile(R/"diag_base_perfil.png", "base perfil"), v30_80]),
]
sheet(rows2, "CIRCULO PRETO BARRIGA TITJOB - antes x V30 lado a lado", BASE/"sheets/folha_v30_lado_a_lado.png")

box_frontal = (0.43, 0.54, 0.57, 0.70)
box_barriga = (0.38, 0.40, 0.62, 0.72)
met = {"clausula": CLAUSULA, "gate_max_local": 0.30, "variantes": {}}
for v in VARIANTS:
    met["variantes"][v] = {
        "frontal": dark_stats(R/f"diag_{v}_frontal.png", box_frontal),
        "barriga": dark_stats(R/f"diag_{v}_barriga.png", box_barriga),
        "max_local_frontal_vs_base": max_local(R/"diag_base_frontal.png", R/f"diag_{v}_frontal.png"),
        "max_local_barriga_vs_base": max_local(R/"diag_base_barriga.png", R/f"diag_{v}_barriga.png"),
    }
(BASE/"out/metricas.json").write_text(json.dumps(met, indent=1, ensure_ascii=False)+"\n")
print(json.dumps(met, indent=1))
