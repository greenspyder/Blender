#!/usr/bin/env python3
"""06_folha_fix: antes (diag base) x ajustes navel_fill, V30 lado a lado,
metricas px escuros + max_local (gate 0.30) + max_local metade superior
(frontal, regiao peito/H16 deve ficar ~0)."""
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
BASE = Path(__file__).resolve().parent
R = BASE / "renders"
FIX = ["fix_fill4", "fix_fill7", "fix_fill10", "fix_fill7_sembelly", "fix_sembelly", "fix_fill10_flat05", "fix_fill7_flat07", "fix_flat07"]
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
    return {"lum_mediana_pele": round(med, 1), "lum_min": round(min(lum), 1),
            "px_escuros": sum(1 for l in lum if 60 < l < med-28)}

def max_local(pa, pb, block=24, ymax_frac=1.0):
    a = Image.open(pa).convert("L"); b = Image.open(pb).convert("L")
    w, h = a.size; h = int(h*ymax_frac); pa_, pb_ = a.load(), b.load(); best = 0.0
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
    rows.append((f"antes x ajuste {view} (hide dress+panties, body.010 visivel)",
                 [tile(R/f"diag_base_{view}.png", f"ANTES base {view}")] +
                 [tile(R/f"{v}_{view}.png", f"{v} {view}") for v in FIX]))
rows.append(("perfil antes x fill7 x fill7_sembelly (V30 sem equivalente direto de perfil)",
             [tile(R/"diag_base_perfil.png", "ANTES perfil"),
              tile(R/"fix_fill7_perfil.png", "fix_fill7 perfil"),
              tile(R/"fix_fill7_sembelly_perfil.png", "fix_fill7_sembelly perfil")]))
rows.append(("V30 f_080/f_083 parcial forte (umbigo nao visivel no frame; sem equivalente do zoom barriga)",
             [tile(BASE/"v30_f080.png", "V30 f_080"), tile(BASE/"v30_f083.png", "V30 f_083"),
              tile(R/"diag_base_frontal.png", "ANTES frontal"),
              tile(R/"fix_fill7_flat07_frontal.png", "fix_fill7_flat07 frontal")]))
sheet(rows, "CIRCULO PRETO BARRIGA TITJOB - antes x ajuste navel_fill (sem roupa)",
      BASE/"sheets/folha_fix.png")

box_frontal = (0.43, 0.54, 0.57, 0.70)
box_barriga = (0.38, 0.40, 0.62, 0.72)
met = {"clausula": CLAUSULA, "gate_max_local": 0.30,
       "receita": "shader squeeze: navel_fill gauss centro (0,0.440) sigma x30/y38mm gate z20-60 y<0.50-0.56, disp z +fill; belly_scale escala termo belly -6mm do shelf; peito/H16 fora do gate (y>=0.56 disp do fill = 0)",
       "antes_base": {"frontal": dark_stats(R/"diag_base_frontal.png", box_frontal),
                      "barriga": dark_stats(R/"diag_base_barriga.png", box_barriga)},
       "variantes": {}}
for v in FIX:
    met["variantes"][v] = {
        "frontal": dark_stats(R/f"{v}_frontal.png", box_frontal),
        "barriga": dark_stats(R/f"{v}_barriga.png", box_barriga),
        "max_local_frontal_vs_antes": max_local(R/"diag_base_frontal.png", R/f"{v}_frontal.png"),
        "max_local_barriga_vs_antes": max_local(R/"diag_base_barriga.png", R/f"{v}_barriga.png"),
        "max_local_frontal_metade_superior_vs_antes": max_local(
            R/"diag_base_frontal.png", R/f"{v}_frontal.png", ymax_frac=0.5),
    }
(BASE/"out/metricas_fix.json").write_text(json.dumps(met, indent=1, ensure_ascii=False)+"\n")
print(json.dumps(met, indent=1))
