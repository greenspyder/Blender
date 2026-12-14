#!/usr/bin/env python3
"""05_folha saia v7: folhas sem roupa + complemento com saia V30 lado a lado
(sem equivalente direto declarado) + DIAG separado; max_local janela16
sem roupa v6a x v7a/v7b (corpo intocado = 0) e com saia."""
import os, json, hashlib
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
BASE = Path(__file__).resolve().parent.parent
R = BASE / "renders"
V30 = Path("/home/hatch/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main")
CLAUSE = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/"
          "enquadramento do vídeo ou declarar sem equivalente direto; print "
          "isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.")
def load(p): return np.asarray(Image.open(p).convert("RGB")).astype(np.float32)
def max_local(a, b, win=16):
    d = np.abs(a - b).max(axis=2) / 255.0; h, w = d.shape
    pad = np.pad(d, ((0, win), (0, win))); cs = pad.cumsum(0).cumsum(1)
    s = (cs[win:win + h, win:win + w] - cs[:h, win:win + w] - cs[win:win + h, :w] + cs[:h, :w]) / (win * win)
    i = np.argmax(s); return round(float(s.max()), 4), [int(i % w), int(i // w)]
metrics = {"clause": CLAUSE}
for pose in ["ride", "boner", "amazon", "base"]:
    metrics[pose] = {}
    for mode, views in [("semroupa", ["front", "side"]),
                        ("comroupa", ["hip_front", "hip_side", "hip_back34"])]:
        for view in views:
            e = {}
            for b in ["v7a", "v7b"]:
                pa, pb = R / f"v6a_{pose}_{mode}_{view}.png", R / f"{b}_{pose}_{mode}_{view}.png"
                if pa.exists() and pb.exists():
                    ml, arg = max_local(load(pa), load(pb))
                    e[f"v6a_x_{b}"] = dict(max_local=ml, arg=arg)
            metrics[pose][f"{mode}_{view}"] = e
    print(pose, "semroupa max_local",
          {v: metrics[pose][f"semroupa_{v}"] for v in ["front", "side"]})
(BASE / "out/metricas_render.json").write_text(json.dumps(metrics, indent=1, ensure_ascii=False) + "\n")

def cell(path, label, w=360, h=480):
    c = Image.new("RGB", (w, h + 34), (18, 18, 18)); d = ImageDraw.Draw(c)
    d.text((5, 4), label, fill=(255, 255, 0))
    d.text((5, 18), "SEM equiv. direto V30 salvo declarado", fill=(255, 160, 160))
    if path and os.path.exists(path):
        im = Image.open(path).convert("RGB"); im.thumbnail((w, h))
        c.paste(im, ((w - im.width) // 2, 34 + (h - im.height) // 2))
    else:
        d.text((10, 70), "SEM EQUIVALENTE / ausente", fill=(255, 120, 120))
    return c

def sheet(rows, out, title, w=360, h=480):
    cols = max(len(r) for r in rows)
    s = Image.new("RGB", (w * cols, 52 + (h + 34) * len(rows)), (0, 0, 0))
    d = ImageDraw.Draw(s)
    d.text((6, 4), title, fill=(255, 255, 255)); d.text((6, 26), CLAUSE, fill=(255, 255, 0))
    for i, row in enumerate(rows):
        for j, (p, l) in enumerate(row):
            s.paste(cell(p, l, w, h), (j * w, 52 + i * (h + 34)))
    os.makedirs(os.path.dirname(out), exist_ok=True); s.save(out)
    print(out, s.size, hashlib.sha256(open(out, "rb").read()).hexdigest())

v30map = {"ride": (str(V30 / "f_020.png"), "V30 f_020 lateral tras (sem equiv. ride exata)"),
          "boner": (str(V30 / "f_025.png"), "V30 f_025 lateral tras (sem equiv. boner exata)"),
          "amazon": (str(V30 / "f_077.png"), "V30 f_077 close tras (sem equiv. amazon exata)"),
          "base": (None, "V30 sem equivalente base")}
rows = []
for pose in ["ride", "boner", "amazon", "base"]:
    for view in ["front", "side"]:
        rows.append([(str(R / f"{v}_{pose}_semroupa_{view}.png"),
                      f"{pose} SEM ROUPA {v} {view}") for v in ["v6a", "v7a", "v7b"]])
sheet(rows, str(BASE / "folhas/folha_semroupa_v6a_v7.png"),
      "Saia v7 SEM ROUPA (hide dress_001*+panties_001*; nunca body_010*)")
rows = []
for pose in ["ride", "boner", "amazon", "base"]:
    for view in ["hip_front", "hip_side", "hip_back34"]:
        rows.append([(str(R / f"{v}_{pose}_comroupa_{view}.png"),
                      f"{pose} COM SAIA {v} {view}") for v in ["v6a", "v7a", "v7b"]] + [v30map[pose]])
sheet(rows, str(BASE / "folhas/folha_complemento_saia_v6a_v7_v30.png"),
      "Saia v7 complemento COM SAIA + V30 lado a lado (sem equivalente direto declarado)")
rows = [[(str(R / f"{v}_ride_diag_{view}.png"),
          f"DIAG ride {v} {view} (casaco body_010* oculto, so diag)")
         for v in ["v6a", "v7a", "v7b"]] + [v30map["ride"]]
        for view in ["hip_front", "hip_side"]]
sheet(rows, str(BASE / "folhas/folha_diag_saia_v7_v30.png"),
      "Saia v7 DIAG separado (body_010* oculto SO aqui; normativo nunca)")
print("folhas ok")
