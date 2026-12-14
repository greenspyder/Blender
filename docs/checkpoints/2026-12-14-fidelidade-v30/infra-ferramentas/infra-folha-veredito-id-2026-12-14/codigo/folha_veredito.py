"""Folha padronizada + veredito estruturado v2 sobre o comparador real com ID.

Regras normativas embutidas (validadas no manifesto, não só escritas):
 - validação SEM ROUPA: hide só dress_001* + panties_001*; body_010* NUNCA oculto
   no normativo; DIAG é pacote separado/rotulado (diag=True não entra na folha
   normativa — build() recusa misturar).
 - V30 lado a lado na mesma pose/enquadramento: cada vista declara
   referencia.v30_frame (caminho) OU sem_equivalente_declarado=true com motivo;
   print isolado sem essa declaração é recusado.
 - portão max_local por par; Lucas/PC/S25 é o portão final (veredito nasce
   'pendente', sugestão automática nunca aprova sozinha).
 - folha legível: discrepância AO LADO do avanço — colunas REF|ANTES|DEPOIS,
   rodapé por célula (n visíveis, max_local, Δvol, resolvidas/novas vs antes)
   e recortes na mesma janela REF|ANTES|DEPOIS com tipo/região/peak antes→depois.
"""
import hashlib
import json
import os
import time
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HIDE_PERMITIDO = ("dress_001", "panties_001")
NUNCA_OCULTAR = ("body_010",)
COL = {"alta": (230, 40, 40), "media": (255, 150, 0), "baixa": (255, 230, 0), "limiar": (0, 200, 255)}
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FONT_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"


def _font(sz, bold=False):
    try:
        return ImageFont.truetype(FONT_B if bold else FONT, sz)
    except OSError:
        return ImageFont.load_default()


def sha256(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def _overlap(a, b, pad=2):
    return not (a[2] + pad < b[0] or b[2] + pad < a[0] or a[3] + pad < b[1] or b[3] + pad < a[1])


def validar_manifesto(man):
    erros = []
    if man.get("diag"):
        erros.append("pacote DIAG não entra na folha normativa (separado/rotulado)")
    if not man.get("sem_roupa"):
        erros.append("sem_roupa != true: validação do corpo é sempre sem roupa")
    for h in man.get("hide", []):
        base = h.rstrip("*")
        if any(base.startswith(n) for n in NUNCA_OCULTAR):
            erros.append(f"hide proibido no normativo: {h} (nunca body_010*)")
        elif not any(base.startswith(p) for p in HIDE_PERMITIDO):
            erros.append(f"hide fora do normativo dress_001*+panties_001*: {h}")
    for view, ref in man.get("referencia", {}).items():
        if not ref.get("v30_frame") and not ref.get("sem_equivalente_declarado"):
            erros.append(f"vista {view}: sem v30_frame nem sem_equivalente_declarado — print isolado não basta")
    for view in man.get("vistas", []):
        if view not in man.get("referencia", {}) and not man.get("sem_referencia_declarado", {}).get(view):
            erros.append(f"vista {view} sem referência e sem declaração de sem-equivalente")
    if erros:
        raise ValueError("manifesto recusado: " + "; ".join(erros))
    return True


def _read_rgb(p):
    return np.asarray(Image.open(p).convert("RGB"))


def _read_id(p):
    return np.asarray(Image.open(p)).astype(np.int64) if p else None


def build(man, out_dir, compare_fn):
    validar_manifesto(man)
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    ref, variants = man["referencia"], man["variantes"]
    vnames = list(variants)
    views = man["vistas"]
    top_k = int(man.get("top_k", 3))
    pares = {}
    for vn in vnames:
        for view in views:
            if view not in variants[vn]:
                continue
            cand = variants[vn][view]
            e = {"variante": vn, "vista": view, "imagem": cand["image"],
                 "imagem_sha256": sha256(cand["image"]),
                 "id_sha256": sha256(cand["id"]) if cand.get("id") else None}
            if view in ref:
                r = ref[view]
                id_pair = None
                if cand.get("id") and r.get("id"):
                    id_pair = (_read_id(cand["id"]), _read_id(r["id"]))
                e.update(compare_fn(_read_rgb(cand["image"]), _read_rgb(r["image"]), id_pair=id_pair))
                e["referencia_sha256"] = sha256(r["image"])
                e["v30_frame"] = r.get("v30_frame")
                e["sem_equivalente_declarado"] = bool(r.get("sem_equivalente_declarado"))
                if e["sem_equivalente_declarado"]:
                    e["aviso_v30"] = r.get("motivo_sem_equivalente", "sem equivalente direto no V30")
            else:
                e.update({"sem_referencia": True, "discrepancies": [], "global": {},
                          "aviso": "SEM EQUIVALENTE DIRETO NA REFERÊNCIA — não comparado",
                          "motivo": man.get("sem_referencia_declarado", {}).get(view, "")})
            pares[f"{vn}/{view}"] = e
    # avanço/regressão: última variante vs primeira, mesma vista
    regress = {}
    if len(vnames) >= 2:
        a, b = vnames[0], vnames[-1]
        for view in views:
            ea, eb = pares.get(f"{a}/{view}"), pares.get(f"{b}/{view}")
            if not ea or not eb or eb.get("sem_referencia"):
                continue
            va = [d for d in ea["discrepancies"] if d["visibilidade"] == "visivel"]
            vb = [d for d in eb["discrepancies"] if d["visibilidade"] == "visivel"]
            regress[view] = {
                "novas_em_" + b: [d["nome"] for d in vb if not any(_overlap(d["bbox"], x["bbox"]) for x in va)],
                "resolvidas_desde_" + a: [d["nome"] for d in va if not any(_overlap(d["bbox"], x["bbox"]) for x in vb)],
                "max_local_" + a: ea["global"]["max_local"], "max_local_" + b: eb["global"]["max_local"],
            }

    imgs = {k: _read_rgb(p["imagem"]) for k, p in pares.items()}
    refimgs = {v: _read_rgb(ref[v]["image"]) for v in views if v in ref}
    sizes = {im.shape[:2] for im in list(imgs.values()) + list(refimgs.values())}
    if len(sizes) != 1:
        raise ValueError(f"resoluções diferentes no pacote: {sizes} — escala não comparável")
    h, w = sizes.pop()
    scale = max(1, 256 // max(h, w))
    cw, ch = w * scale, h * scale
    LW, HH, FOOT, HEAD = 120, 30, 34, 64
    cols = ["REFERÊNCIA"] + [v.upper() for v in vnames]
    grid_w = LW + len(cols) * (cw + 6)
    grid_h = HEAD + HH + len(views) * (ch + FOOT + 6)
    # recortes: top_k da ÚLTIMA variante (avanço) + top da primeira se sumiu
    crops = []
    for view in views:
        eb = pares.get(f"{vnames[-1]}/{view}")
        if eb and not eb.get("sem_referencia"):
            for d in eb["discrepancies"][:top_k]:
                crops.append((view, d))
    CROP, ZOOM = 40, 2
    crop_w = 3 * CROP * ZOOM + 18
    per_row = max(1, grid_w // crop_w)
    crop_rows = (len(crops) + per_row - 1) // per_row if crops else 0
    crop_h = 30 + crop_rows * (CROP * ZOOM + 34) if crops else 30
    sheet = Image.new("RGB", (grid_w, grid_h + crop_h), (24, 24, 28))
    dr = ImageDraw.Draw(sheet)
    f13, f11, fb = _font(13), _font(11), _font(15, True)
    dr.text((8, 6), man.get("titulo", man["package_id"]), fill=(240, 240, 240), font=fb)
    dr.text((8, 28), f"SEM ROUPA · hide: {', '.join(man.get('hide', []))} · body_010 visível · ID semântico · "
                     f"max_local tau 0,04 · Lucas/PC/S25 = portão final",
            fill=(190, 200, 210), font=f11)
    dr.text((8, 44), man.get("subtitulo", ""), fill=(255, 220, 120), font=f11)
    for c, name in enumerate(cols):
        dr.text((LW + c * (cw + 6) + 4, HEAD + 6), name, fill=(240, 240, 240), font=fb)
    cell_scales = []
    for r, view in enumerate(views):
        y = HEAD + HH + r * (ch + FOOT + 6)
        dr.text((8, y + ch // 2 - 8), view, fill=(240, 240, 240), font=fb)
        for c in range(len(cols)):
            x = LW + c * (cw + 6)
            if c == 0:
                im, e = refimgs.get(view), None
            else:
                e = pares.get(f"{vnames[c - 1]}/{view}")
                im = imgs.get(f"{vnames[c - 1]}/{view}")
            if im is None:
                dr.rectangle([x, y, x + cw, y + ch], fill=(60, 60, 60))
                msg = "SEM EQUIVALENTE\nNA REFERÊNCIA" if c == 0 else "VISTA NÃO\nRENDERIZADA"
                dr.multiline_text((x + 10, y + ch // 2 - 16), msg, fill=(255, 220, 120), font=f13)
                if c > 0 and e is not None:
                    dr.text((x + 4, y + ch + 3), "não comparado (declarado)", fill=(255, 220, 120), font=f11)
                continue
            sheet.paste(Image.fromarray(np.kron(im, np.ones((scale, scale, 1), np.uint8))), (x, y))
            cell_scales.append(scale)
            if e is None:
                refv = ref.get(view, {})
                txt = "V30 lado a lado" if refv.get("v30_frame") else "sem equivalente V30 (declarado)"
                dr.text((x + 4, y + ch + 3), txt, fill=(255, 220, 120), font=f11)
                continue
            if e.get("sem_referencia"):
                dr.rectangle([x, y, x + cw - 1, y + ch - 1], outline=(255, 220, 120), width=3)
                dr.text((x + 4, y + ch + 3), "sem equivalente na referência", fill=(255, 220, 120), font=f11)
                continue
            for d in e["discrepancies"]:
                col = COL["limiar"] if d["visibilidade"] == "limiar" else COL[d["severidade_rotulo"]]
                x0, y0, x1, y1 = (v * scale for v in d["bbox"])
                dr.rectangle([x + x0 - 3, y + y0 - 3, x + x1 + 2, y + y1 + 2], outline=col, width=2)
                dr.text((x + x1 + 4, y + y0 - 4), d["nome"], fill=col, font=f11)
            nv = sum(1 for d in e["discrepancies"] if d["visibilidade"] == "visivel")
            g = e["global"]
            dr.text((x + 4, y + ch + 3),
                    f"{nv} visíveis · max_local {g['max_local']:.3f} · Δvol {g['volume_delta_pct']:+.2f}%",
                    fill=(200, 200, 200), font=f11)
            if c == len(cols) - 1 and view in regress:
                rg = regress[view]
                dr.text((x + 4, y + ch + 18),
                        f"avanço: resolvidas {rg['resolvidas_desde_' + vnames[0]]} · novas {rg['novas_em_' + vnames[-1]]}",
                        fill=(150, 230, 150), font=f11)
    y0 = grid_h + 4
    dr.text((8, y0), f"RECORTES ×{ZOOM} mesma janela: REF | {vnames[0].upper()} | {vnames[-1].upper()} "
                     f"(discrepância ao lado do avanço)", fill=(240, 240, 240), font=fb)
    crop_manifest = []
    for i, (view, d) in enumerate(crops):
        cx, cy = (int(round(v)) for v in d["centroid"])
        x0 = int(np.clip(cx - CROP // 2, 0, max(w - CROP, 0)))
        yy0 = int(np.clip(cy - CROP // 2, 0, max(h - CROP, 0)))
        trio = [refimgs[view], imgs[f"{vnames[0]}/{view}"], imgs[f"{vnames[-1]}/{view}"]]
        px = 8 + (i % per_row) * crop_w
        py = y0 + 26 + (i // per_row) * (CROP * ZOOM + 34)
        for j, im in enumerate(trio):
            win = im[yy0:yy0 + CROP, x0:x0 + CROP]
            sheet.paste(Image.fromarray(np.kron(win, np.ones((ZOOM, ZOOM, 1), np.uint8))),
                        (px + j * CROP * ZOOM, py))
        ea = pares[f"{vnames[0]}/{view}"]
        antes = [x for x in ea["discrepancies"] if _overlap(x["bbox"], d["bbox"])]
        peak_a = max((x["peak_max_local"] for x in antes), default=0.0)
        col = COL[d["severidade_rotulo"]]
        dr.text((px, py + CROP * ZOOM + 2),
                f"{view} {d['nome']} {d['tipo']} {d['regiao']} max_local vista {ea['global']['max_local']:.3f}→{pares[f'{vnames[-1]}/{view}']['global']['max_local']:.3f}",
                fill=col, font=f11)
        crop_manifest.append({"vista": view, "nome": d["nome"], "janela": [x0, yy0, x0 + CROP, yy0 + CROP],
                              "peak_antes": peak_a, "peak_depois": d["peak_max_local"]})
    sheet.save(out / "folha_demo.png" if man.get("folha_nome") is None else out / man["folha_nome"])

    rep = {"package_id": man["package_id"], "comparador": "refcompare-r4-python+id",
           "escala_celulas": sorted(set(cell_scales)), "vistas": views, "variantes": vnames,
           "sem_roupa": True, "hide": man.get("hide", []),
           "sem_referencia": [k for k, e in pares.items() if e.get("sem_referencia")],
           "pares": pares, "regressoes": regress, "recortes": crop_manifest}
    (out / "relatorio.json").write_text(json.dumps(rep, indent=1, ensure_ascii=False))
    md = [f"# Pacote {man['package_id']}", "", man.get("subtitulo", ""), "",
          "Olhe primeiro onde o comparador apontou (severidade). Rótulo só vale com passe de ID.", "",
          "| # | par | disc. | tipo | região | severidade | peak max_local | bbox |",
          "|---|-----|-------|------|--------|------------|----------------|------|"]
    allp = sorted(((d["severidade"], k, d) for k, e in pares.items() for d in e["discrepancies"]
                   if d["visibilidade"] == "visivel"), key=lambda t: -t[0])
    for i, (s, k, d) in enumerate(allp, 1):
        md.append(f"| {i} | {k} | {d['nome']} | {d['tipo']} | {d['regiao']} | "
                  f"{d['severidade_rotulo']} ({s:.3f}) | {d['peak_max_local']:.3f} | {d['bbox']} |")
    if rep["sem_referencia"]:
        md += ["", "**Sem equivalente direto na referência (não comparados):** " + ", ".join(rep["sem_referencia"])]
    if regress:
        md += ["", "## Avanço/regressão entre variantes"] + \
              [f"- {v}: {json.dumps(r, ensure_ascii=False)}" for v, r in regress.items()]
    (out / "relatorio.md").write_text("\n".join(md) + "\n")
    save_veredito(out / "veredito.json", draft_veredito(rep, man))
    return rep


# ---------------------------------------------------------------- veredito v2
SCHEMA = "veredito/2"


def draft_veredito(rep, man):
    views = {}
    for e in rep["pares"].values():
        vis = [d for d in e.get("discrepancies", []) if d["visibilidade"] == "visivel"]
        sug = ("sem_referencia" if e.get("sem_referencia")
               else "reprovar" if any(d["severidade_rotulo"] in ("alta", "media") for d in vis)
               else "revisar" if vis else "aprovar")
        views.setdefault(e["vista"], {})[e["variante"]] = {
            "status": "pendente", "sugestao_auto": sug,
            "discrepancias": [{"nome": d["nome"], "tipo": d["tipo"], "regiao": d["regiao"],
                               "peak_max_local": d["peak_max_local"], "bbox": d["bbox"],
                               "rotulo_vale": d.get("rotulo_vale", False)} for d in vis],
            "max_local": e.get("global", {}).get("max_local"),
            "gate_max_local": e.get("global", {}).get("gate_max_local"),
            "passe_id": e.get("global", {}).get("passe_id", False),
            "imagem_sha256": e["imagem_sha256"], "id_sha256": e.get("id_sha256"),
            "referencia_sha256": e.get("referencia_sha256"),
            "v30_frame": e.get("v30_frame"),
            "sem_equivalente_declarado": e.get("sem_equivalente_declarado", bool(e.get("sem_referencia"))),
            "notas": ""}
    return {"schema": SCHEMA, "package_id": rep["package_id"], "criado_em": time.time(),
            "autor": "pendente (Lucas/PC/S25 = portão final)", "comparador": rep["comparador"],
            "sem_roupa": True, "hide": man.get("hide", []), "vistas": views, "proxima_acao": ""}


def validate_veredito(v):
    assert v.get("schema") == SCHEMA, "schema"
    for k in ("package_id", "vistas", "proxima_acao", "autor", "comparador", "sem_roupa", "hide"):
        assert k in v, f"falta {k}"
    assert v["sem_roupa"] is True, "veredito normativo exige sem_roupa"
    for h in v["hide"]:
        assert not h.rstrip("*").startswith("body_010"), f"hide proibido {h}"
    for view, per in v["vistas"].items():
        for variant, e in per.items():
            assert e["status"] in ("aprovado", "reprovado", "pendente"), f"{view}/{variant} status"
            assert len(e["imagem_sha256"]) == 64
            if e["status"] == "reprovado":
                assert e["discrepancias"] or e["notas"], f"{view}/{variant} reprovado sem motivo"
            if e["status"] == "aprovado":
                assert e["passe_id"] or e["sem_equivalente_declarado"], \
                    f"{view}/{variant} aprovado sem passe de ID nem declaração"
    if any(e["status"] == "reprovado" for per in v["vistas"].values() for e in per.values()):
        assert v["proxima_acao"], "reprovação exige próxima ação"
    return True


def save_veredito(path, v):
    validate_veredito(v)
    path = Path(path)
    tmp = path.with_name(f".{path.name}.tmp{os.getpid()}")
    tmp.write_text(json.dumps(v, indent=1, ensure_ascii=False))
    os.replace(tmp, path)


def load_veredito(path):
    v = json.loads(Path(path).read_text())
    validate_veredito(v)
    return v


def to_review(prev, rep):
    """Próxima frente só revisa vista nova, não aprovada, ou hash (imagem/ID/ref) mudou."""
    out = []
    for e in rep["pares"].values():
        old = (prev or {}).get("vistas", {}).get(e["vista"], {}).get(e["variante"])
        if old is None:
            out.append((e["variante"], e["vista"], "sem veredito anterior"))
        elif (old["imagem_sha256"] != e["imagem_sha256"] or old.get("id_sha256") != e.get("id_sha256")
              or old.get("referencia_sha256") != e.get("referencia_sha256")):
            out.append((e["variante"], e["vista"], "imagem/ID/referência mudou desde o veredito"))
        elif old["status"] != "aprovado":
            out.append((e["variante"], e["vista"], f"veredito anterior: {old['status']}"))
    return out
