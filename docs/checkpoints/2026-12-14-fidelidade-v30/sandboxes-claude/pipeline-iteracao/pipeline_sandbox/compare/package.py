#!/usr/bin/env python3
"""Gerador do pacote de comparação: folha (grade vista × variante + recortes ampliados),
relatório do comparador ordenado por severidade (JSON + Markdown) e rascunho de veredito.

Uso: python -m compare.package manifesto.json saida/
Manifesto (docs/FORMATS.md §4):
  {"package_id": "...", "comparator": "compare.comparator_stub:compare", "usar_id": false,
   "vistas": ["frente", ...]            # opcional: ordem das linhas
   "referencia": {"frente": {"image": "...png", "id": "...id.png"}, ...},
   "variantes": {"antes": {"frente": {...}, ...}, "depois": {...}}, "top_k": 5}
"""
from __future__ import annotations

import json, sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from compare import adapter, verdict  # noqa: E402

FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FONT_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
COL = {"alta": (230, 40, 40), "media": (255, 150, 0), "baixa": (255, 230, 0), "limiar": (0, 200, 255)}
CROP, ZOOM = 32, 4


def _font(sz, bold=False):
    try:
        return ImageFont.truetype(FONT_B if bold else FONT, sz)
    except OSError:
        return ImageFont.load_default()


def _overlap(a, b, pad=2):
    return not (a[2] + pad < b[0] or b[2] + pad < a[0] or a[3] + pad < b[1] or b[3] + pad < a[1])


def build(man: dict, out_dir) -> dict:
    out = Path(out_dir); out.mkdir(parents=True, exist_ok=True)
    fn = adapter.load(man.get("comparator", "compare.comparator_stub:compare"))
    ref, variants = man["referencia"], man["variantes"]
    vnames = list(variants)
    views = man.get("vistas") or sorted({v for var in variants.values() for v in var} | set(ref))
    top_k = int(man.get("top_k", 5))
    pares = {}
    for vn in vnames:
        for view in views:
            if view not in variants[vn]:
                continue
            cand = variants[vn][view]
            e = {"variante": vn, "vista": view, "imagem": cand["image"], "imagem_sha256": adapter.sha256(cand["image"])}
            if view in ref:
                r = adapter.run(fn, cand, ref[view], use_id=man.get("usar_id", False))
                e.update(r); e["referencia_sha256"] = adapter.sha256(ref[view]["image"])
            else:
                e.update(sem_referencia=True, discrepancies=[],
                         aviso="SEM EQUIVALENTE DIRETO NA REFERÊNCIA — não comparado")
            pares[f"{vn}/{view}"] = e
    # regressões: o que aparece na última variante e não na primeira (mesma vista)
    regress = {}
    if len(vnames) >= 2:
        a, b = vnames[0], vnames[-1]
        for view in views:
            ea, eb = pares.get(f"{a}/{view}"), pares.get(f"{b}/{view}")
            if not ea or not eb or eb.get("sem_referencia"):
                continue
            va = [d for d in ea["discrepancies"] if d["visibilidade"] == "visivel"]
            vb = [d for d in eb["discrepancies"] if d["visibilidade"] == "visivel"]
            regress[view] = {"novas_em_" + b: [d["nome"] for d in vb if not any(_overlap(d["bbox"], x["bbox"]) for x in va)],
                             "resolvidas_desde_" + a: [d["nome"] for d in va if not any(_overlap(d["bbox"], x["bbox"]) for x in vb)]}

    # ---------------- folha
    imgs = {k: adapter.read_rgb(p["imagem"]) for k, p in pares.items()}
    refimgs = {v: adapter.read_rgb(ref[v]["image"]) for v in views if v in ref}
    sizes = {im.shape[:2] for im in list(imgs.values()) + list(refimgs.values())}
    if len(sizes) != 1:
        raise ValueError(f"resoluções diferentes no pacote: {sizes} — escala não seria comparável")
    h, w = sizes.pop()
    scale = max(1, 256 // max(h, w))                       # fator inteiro único para todas as células
    cw, ch = w * scale, h * scale
    LW, HH, FOOT = 130, 34, 22
    cols = ["REFERÊNCIA"] + [v.upper() for v in vnames]
    grid_w = LW + len(cols) * (cw + 6)
    grid_h = HH + len(views) * (ch + FOOT + 6)
    crops = []
    for k, e in pares.items():
        for rank, d in enumerate(e["discrepancies"][:top_k]):
            crops.append((k, rank, d))
    per_row = max(1, grid_w // (3 * CROP * ZOOM + 24))
    crop_rows = (len(crops) + per_row - 1) // per_row
    crop_h = 30 + crop_rows * (CROP * ZOOM + 30)
    sheet = Image.new("RGB", (grid_w, grid_h + crop_h), (24, 24, 28))
    dr = ImageDraw.Draw(sheet)
    f14, f12, fb = _font(14), _font(11), _font(15, True)
    for c, name in enumerate(cols):
        dr.text((LW + c * (cw + 6) + 4, 8), name, fill=(240, 240, 240), font=fb)
    cell_scales = []
    for r, view in enumerate(views):
        y = HH + r * (ch + FOOT + 6)
        dr.text((8, y + ch // 2 - 8), view, fill=(240, 240, 240), font=fb)
        for c in range(len(cols)):
            x = LW + c * (cw + 6)
            if c == 0:
                im = refimgs.get(view); e = None
            else:
                e = pares.get(f"{vnames[c-1]}/{view}"); im = imgs.get(f"{vnames[c-1]}/{view}")
            if im is None:
                dr.rectangle([x, y, x + cw, y + ch], fill=(60, 60, 60))
                for t in range(-ch, cw, 14):
                    dr.line([x + max(t, 0), y + max(-t, 0), x + min(t + ch, cw), y + min(ch, cw - t)], fill=(90, 90, 90))
                msg = "SEM EQUIVALENTE\nNA REFERÊNCIA" if c == 0 else "VISTA NÃO\nRENDERIZADA"
                dr.multiline_text((x + 10, y + ch // 2 - 16), msg, fill=(255, 220, 120), font=f14)
                continue
            sheet.paste(Image.fromarray(np.kron(im, np.ones((scale, scale, 1), np.uint8))), (x, y))
            cell_scales.append(scale)
            if e is not None:
                if e.get("sem_referencia"):
                    dr.rectangle([x, y, x + cw - 1, y + ch - 1], outline=(255, 220, 120), width=3)
                    dr.text((x + 4, y + ch + 3), "sem equivalente na referência", fill=(255, 220, 120), font=f12)
                    continue
                for rank, d in enumerate(e["discrepancies"]):
                    col = COL["limiar"] if d["visibilidade"] == "limiar" else COL[d["severidade_rotulo"]]
                    x0, y0, x1, y1 = (v * scale for v in d["bbox"])
                    dr.rectangle([x + x0 - 3, y + y0 - 3, x + x1 + 2, y + y1 + 2], outline=col, width=2)
                    dr.text((x + x1 + 4, y + y0 - 4), d["nome"], fill=col, font=f12)
                nv = sum(1 for d in e["discrepancies"] if d["visibilidade"] == "visivel")
                dr.text((x + 4, y + ch + 3), f"{nv} visíveis · Δvol {e['global']['volume_delta_pct']:+.2f}%",
                        fill=(200, 200, 200), font=f12)
    # recortes ampliados (mesma janela em referência / variante / |Δ|)
    y0 = grid_h + 4
    dr.text((8, y0), f"RECORTES ×{ZOOM} — top {top_k} por vista, em ordem de severidade (ref | variante | |Δ|×4)",
            fill=(240, 240, 240), font=fb)
    crop_manifest = []
    for i, (k, rank, d) in enumerate(crops):
        e = pares[k]; view = e["vista"]
        cx, cy = (int(round(v)) for v in d["centroid"])
        x0 = int(np.clip(cx - CROP // 2, 0, w - CROP)); yy0 = int(np.clip(cy - CROP // 2, 0, h - CROP))
        a = refimgs[view][yy0:yy0 + CROP, x0:x0 + CROP]; b = imgs[k][yy0:yy0 + CROP, x0:x0 + CROP]
        g = np.clip(np.abs(a.astype(np.int16) - b.astype(np.int16)).max(axis=2) * 4, 0, 255).astype(np.uint8)
        df = np.stack([g, g, g], axis=2)                    # |Δ| máx. entre canais ×4, em cinza
        px = 8 + (i % per_row) * (3 * CROP * ZOOM + 24); py = y0 + 26 + (i // per_row) * (CROP * ZOOM + 30)
        for j, t in enumerate((a, b, df)):
            sheet.paste(Image.fromarray(np.kron(t, np.ones((ZOOM, ZOOM, 1), np.uint8))), (px + j * CROP * ZOOM, py))
        col = COL["limiar"] if d["visibilidade"] == "limiar" else COL[d["severidade_rotulo"]]
        dr.text((px, py + CROP * ZOOM + 2), f"{k} {d['nome']} {d['tipo']} {d['severidade_rotulo']} pico {d['peak_max_local']:.3f}",
                fill=col, font=f12)
        crop_manifest.append({"par": k, "nome": d["nome"], "janela": [x0, yy0, x0 + CROP, yy0 + CROP]})
    sheet.save(out / "folha.png")

    # ---------------- relatório
    rep = {"package_id": man["package_id"], "comparador": man.get("comparator", "compare.comparator_stub:compare"),
           "escala_celulas": sorted(set(cell_scales)), "vistas": views, "variantes": vnames,
           "sem_referencia": [k for k, e in pares.items() if e.get("sem_referencia")],
           "pares": pares, "regressoes": regress, "recortes": crop_manifest}
    (out / "relatorio.json").write_text(json.dumps(rep, indent=1, ensure_ascii=False))
    md = [f"# Pacote {man['package_id']}", "",
          "Olhe primeiro onde o comparador apontou (ordem: severidade).", ""]
    allp = sorted(((d["severidade"], k, d) for k, e in pares.items() for d in e["discrepancies"]
                   if d["visibilidade"] == "visivel"), key=lambda t: -t[0])
    md.append("| # | par | disc. | tipo | severidade | pico | diâm. px | bbox |")
    md.append("|---|-----|-------|------|------------|------|----------|------|")
    for i, (s, k, d) in enumerate(allp, 1):
        md.append(f"| {i} | {k} | {d['nome']} | {d['tipo']} {d.get('direcao','')} | {d['severidade_rotulo']} ({s:.2f}) | "
                  f"{d['peak_max_local']:.3f} | {d['diametro_px']} | {d['bbox']} |")
    if rep["sem_referencia"]:
        md += ["", "**Sem equivalente direto na referência (não comparados):** " + ", ".join(rep["sem_referencia"])]
    if regress:
        md += ["", "## Regressões entre variantes"] + [f"- {v}: {json.dumps(r, ensure_ascii=False)}" for v, r in regress.items()]
    (out / "relatorio.md").write_text("\n".join(md) + "\n")
    verdict.save(out / "veredito.json", {**verdict.draft(rep)})
    return rep


if __name__ == "__main__":
    build(json.loads(Path(sys.argv[1]).read_text()), sys.argv[2])
