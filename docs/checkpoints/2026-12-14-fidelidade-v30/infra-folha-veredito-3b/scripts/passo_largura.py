#!/usr/bin/env python3
"""02_largura: estratifica a calibracao infra3 por LARGURA visivel da pegada.

Re-renderiza SO a figura procedural (sem comparador, sem Godot) nos mesmos
32 jobs com ID, recomputa a pegada e exige foot_px == tentativas.json
original (determinismo conferido, nao assumido). largura = 2*EDTmax da
pegada (maior disco inscrito, convencao do brief; vies ~+1px vs 2*EDTmax-1,
registrado tambem). entregue/peak vem do original por chave. Retomavel por
tentativa (cache atomico), nice 19, 1 processo: nao compete render prioritario.
NAO fecha C2: n pequeno, IC largo; e estratificacao da amostra existente.
"""
import json, math, os, sys, time
from pathlib import Path
os.nice(19)
import numpy as np
from scipy.ndimage import distance_transform_edt
BASE = Path(__file__).resolve().parent.parent
ORIG = Path("/home/hatch/workspace/scratch/infra-folha-veredito-id-2026-12-14")
sys.path.insert(0, "/home/hatch/workspace/claude-sandbox/refcompare-r4/tools/refcompare/python_mirror")
import figure  # noqa: E402

def atomic(path, obj):
    tmp = path.with_name(f".{path.name}.tmp{os.getpid()}")
    tmp.write_text(json.dumps(obj, indent=1, ensure_ascii=False))
    os.replace(tmp, path)

def wilson(k, n):
    if n == 0: return [None, None]
    z, p = 1.96, k / n; den = 1 + z*z/n
    cen = (p + z*z/(2*n)) / den
    half = z * math.sqrt(p*(1-p)/n + z*z/(4*n*n)) / den
    return [round(max(0.0, cen-half), 3), round(min(1.0, cen+half), 3)]

def estrato(ts):
    k = sum(t["entregue"] for t in ts)
    return {"n": len(ts), "entregue": k,
            "taxa": round(k/len(ts), 3) if ts else None,
            "ic95_wilson": wilson(k, len(ts)),
            "peak_mediano": round(float(np.median([t["peak"] for t in ts])), 4) if ts else None}

orig = {t["chave"]: t for t in json.loads((ORIG / "frente/out/tentativas.json").read_text())}
parcial = BASE / "out/tentativas_largura.json"
feitas = {}
if parcial.exists():
    try: feitas = {t["chave"]: t for t in json.loads(parcial.read_text())}
    except Exception: feitas = {}
refs, t0 = {}, time.time()
jobs = [(v, lab, sx) for v in ("frente", "costas") for lab in (9, 4, 5, 11)
        for sx in (1.03, 1.06, 1.10, 1.16)]
for view, label, sx in jobs:
    chave = f"fig|{view}|{label}|{sx}|id"
    if chave in feitas: continue
    if view not in refs: refs[view] = figure.render(view)
    yr, ar, lab_r = refs[view]
    yc, ac, lab_c = figure.render(view, defects=[{"kind": "massa", "label": label,
                                                  "sx": sx, "sy": 1.0, "sz": 1.0}])
    foot = (lab_c != lab_r) | ((ac >= 0.5) != (ar >= 0.5))
    o = orig[chave]
    if int(foot.sum()) == 0 or o.get("invalida"):
        feitas[chave] = {"chave": chave, "invalida": True, "foot_px": int(foot.sum())}
    else:
        assert int(foot.sum()) == o["foot_px"], f"{chave}: foot {foot.sum()} != original {o['foot_px']}"
        edt_max = float(distance_transform_edt(foot).max())
        ys, xs = np.nonzero(foot)
        larg = 2 * edt_max
        feitas[chave] = {**{k: o[k] for k in ("chave", "view", "label", "sx", "cat",
                                              "foot_px", "d_vis", "entregue", "peak",
                                              "regiao_esperada")},
                         "edt_max": round(edt_max, 3), "largura": round(larg, 3),
                         "largura_menos1": round(larg - 1, 3),
                         "bbox_pegada": [int(xs.min()), int(ys.min()), int(xs.max())+1, int(ys.max())+1],
                         "comprimento_efetivo": round(o["foot_px"] / larg, 2),
                         "razao_d_vis_largura": round(o["d_vis"] / larg, 2)}
    atomic(parcial, list(feitas.values()))
    print(chave, feitas[chave].get("largura"), "entregue", feitas[chave].get("entregue"), flush=True)

tent = [t for t in feitas.values() if not t.get("invalida")]
FAIXAS_L = [(0, 2), (2, 3), (3, 4), (4, 6), (6, 999)]
def faixa(v, faixas): return next(f"{lo}-{hi if hi<999 else 'inf'}" for lo, hi in faixas if lo <= v < hi)
por_largura = {faixa(lo, FAIXAS_L): estrato([t for t in tent if faixa(t["largura"], FAIXAS_L) == faixa(lo, FAIXAS_L)])
               for lo, _ in FAIXAS_L}
por_cat_largura = {cat: {faixa(lo, FAIXAS_L): estrato([t for t in tent if t["cat"] == cat
                         and faixa(t["largura"], FAIXAS_L) == faixa(lo, FAIXAS_L)])
                         for lo, _ in FAIXAS_L} for cat in ("borda", "pele")}
# cruzado d_vis x largura: o ponto do achado infra3 (fita fina com d_vis grande)
cruzado = {}
for dlo, dhi in [(0, 8), (8, 13), (13, 999)]:
    for llo, lhi in [(0, 3), (3, 999)]:
        cruzado[f"d_vis {dlo}-{dhi if dhi<999 else 'inf'} x largura {llo}-{lhi if lhi<999 else 'inf'}"] = \
            estrato([t for t in tent if dlo <= t["d_vis"] < dhi and llo <= t["largura"] < lhi])
falhas = sorted((t for t in tent if not t["entregue"]), key=lambda t: t["largura"])
entregues = sorted((t for t in tent if t["entregue"]), key=lambda t: t["largura"])
out = {"desenho": "estratificacao pos-hoc da calibracao proporcional infra3 (32 jobs com ID, "
                  "28 validos) por largura=2*EDTmax da pegada; foot_px reconferido == original; "
                  "sem comparador/Godot; NAO fecha C2 (n/faixa << 20)",
       "duracao_s": round(time.time() - t0, 1), "validas": len(tent),
       "invalidas": len(feitas) - len(tent),
       "por_largura": por_largura,
       "por_largura_exata": {str(v): estrato([t for t in tent if t["largura"] == v])
                             for v in sorted({t["largura"] for t in tent})}, "por_categoria_x_largura": por_cat_largura,
       "cruzado_d_vis_x_largura": cruzado,
       "falhas_ordenadas_por_largura": [{k: t[k] for k in ("chave", "cat", "d_vis", "largura", "peak")} for t in falhas],
       "entregue_largura_min": entregues[0]["largura"] if entregues else None,
       "falha_largura_max": falhas[-1]["largura"] if falhas else None,
       "leitura": "preencher no RELATORIO a partir das tabelas; limiar de largura so com n>=20/faixa"}
atomic(BASE / "out/calibracao_largura.json", out)
atomic(parcial, list(feitas.values()))
print(json.dumps(out, indent=1, ensure_ascii=False))
