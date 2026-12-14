#!/usr/bin/env python3
"""Variante J: dose intermediaria da I (0,40/0,60/0,80) + diagonal bochecha.

Defeito I dose cheia (0,90 normal / 0,80 cor): nariz frontal quase
invisivel, sobretudo HF forte; diagonal de sombreamento da bochecha no
perfil cum restou fora da mascara I (|x|<=16mm).

Diagnostico J (H75S/H75SF, repouso): bochecha lateral |x|30-60mm,
y1,64-1,66 tem ny media -0,29..-0,42 (min -0,55) e COLOR_0 lum
0,94-0,97 -- normais p/ baixo fora da mascara I = diagonal do perfil.

J = camada so normais + vertex color em skin.face.003.vc, ZERO geometria:
 - nariz: mascara I identica, dose d escala wn=0,90*d e lift=0,80*d,
   d em {0,40; 0,60; 0,80} sobre H75S (moderada t=0,55) e H75SF
   (forte t=1,0). H=dose 0 e I75S/I75SF=dose 1,0 sao os extremos ja
   renderizados p/ comparacao; dose/base = decisao do Lucas.
 - bochecha (todas as J, mascara separada dose baixa): |x| entra
   18->28mm, sai 52->68mm; banda y1,642-1,658 feather 4mm (zero
   y<=1,638 e y>=1,662); z>55mm feather. Normais mistura 0,45*w p/
   proxy achatado; cor lift 0,35*w so onde lum<0,97.
 - peso ZERO medido: labio/filtrum (|x|<=18mm qualquer y na bochecha;
   y<=1,6435 no nariz), olho (y>=1,663 nas duas mascaras).
"""
import json, hashlib, importlib.util
import numpy as np
from pathlib import Path

ROOT = Path(__file__).parent
HROOT = ROOT.parent / "rosto-varianteH-2026-12-14"
IROOT = ROOT.parent / "rosto-varianteI-2026-12-14"
GROOT = ROOT.parent / "rosto-varianteG-2026-12-13"
FROOT = ROOT.parent / "rosto-varianteF-2026-12-13"
spec = importlib.util.spec_from_file_location("bg", GROOT / "build_varianteG.py")
bg = importlib.util.module_from_spec(spec); spec.loader.exec_module(bg)
smooth, band = bg.smooth, bg.band

VARIANTS = {  # nome J -> (base H, dose I, contraparte I dose cheia)
    "J40M": ("H75S", 0.40, "I75S"), "J60M": ("H75S", 0.60, "I75S"),
    "J80M": ("H75S", 0.80, "I75S"),
    "J40F": ("H75SF", 0.40, "I75SF"), "J60F": ("H75SF", 0.60, "I75SF"),
    "J80F": ("H75SF", 0.80, "I75SF"),
}

def nose_mask(pos):  # identica a I
    x, y, z = pos[:, 0], pos[:, 1], pos[:, 2]
    w = (1 - smooth(0.009, 0.016, np.abs(x))) \
        * band(y, 1.6465, 1.660, 0.003) \
        * smooth(0.100, 0.110, z)
    return np.clip(w, 0, 1)

def cheek_mask(pos):  # extensao lateral separada, dose baixa
    x, y, z = pos[:, 0], pos[:, 1], pos[:, 2]
    w = smooth(0.018, 0.028, np.abs(x)) \
        * (1 - smooth(0.052, 0.068, np.abs(x))) \
        * band(y, 1.642, 1.658, 0.004) \
        * smooth(0.055, 0.075, z)
    return np.clip(w, 0, 1)

def j_layer(pos, nrm, col, dose):
    x, y, z = pos[:, 0], pos[:, 1], pos[:, 2]
    wn_mask, wc_mask = nose_mask(pos), cheek_mask(pos)
    d = np.stack([x / 0.072, (y - 1.678) / 0.098 * 0.04, (z - 0.028) / 0.098], axis=1)
    d /= np.maximum(np.linalg.norm(d, axis=1, keepdims=True), 1e-9)
    # normais: nariz dose*d, bochecha dose baixa fixa; mascaras disjuntas em x
    wn = np.maximum(0.90 * dose * wn_mask, 0.45 * wc_mask)[:, None]
    nrm2 = nrm * (1 - wn) + d * wn
    nrm2 /= np.maximum(np.linalg.norm(nrm2, axis=1, keepdims=True), 1e-9)
    lum = col[:, :3].mean(axis=1)
    dark = 1 - smooth(0.94, 0.97, lum)
    lift = np.maximum(0.80 * dose * wn_mask, 0.35 * wc_mask) * dark
    target = np.array([1.0, 0.985, 0.98])
    col2 = col.copy()
    col2[:, :3] = col[:, :3] * (1 - lift[:, None]) + target * lift[:, None]
    def zmax(w, m): return float(w[m].max()) if m.any() else 0.0
    info = {
        "dose_I": dose,
        "nariz_verts_w_gt01": int((wn_mask > 0.1).sum()),
        "bochecha_verts_w_gt01": int((wc_mask > 0.1).sum()),
        "bochecha_verts_w_gt05": int((wc_mask > 0.5).sum()),
        "bochecha_w_max": round(float(wc_mask.max()), 3),
        "w_max_labio_filtrum_nariz_y_le_16435": zmax(wn_mask, y <= 1.6435),
        "w_max_labio_filtrum_bochecha_absx_le_18mm": zmax(wc_mask, np.abs(x) <= 0.018),
        "w_max_olho_nariz_y_ge_1663": zmax(wn_mask, y >= 1.663),
        "w_max_olho_bochecha_y_ge_1663": zmax(wc_mask, y >= 1.663),
    }
    return nrm2, col2, info

def region_stats(pos, nrm, col, m):
    lum = col[m, :3].mean(axis=1)
    return {"n_verts": int(m.sum()),
            "ny_media": round(float(nrm[m, 1].mean()), 3),
            "ny_min": round(float(nrm[m, 1].min()), 3),
            "col_lum_media": round(float(lum.mean()), 3),
            "col_lum_min": round(float(lum.min()), 3)}

def build(name, base, dose):
    g, binb = bg.load(HROOT / f"proj/variante{base}.glb")
    info = sb = sa = cb = ca = None
    for mesh in g['meshes']:
        if mesh['name'] != 'head.002':
            continue
        for prim in mesh['primitives']:
            if g['materials'][prim['material']]['name'] != 'skin.face.003.vc':
                continue
            pos, _ = bg.acc_view(g, binb, prim['attributes']['POSITION'])
            pos = pos.astype(np.float64)
            nrm, _ = bg.acc_view(g, binb, prim['attributes']['NORMAL'])
            nrm = nrm.astype(np.float64)
            col, _ = bg.acc_view(g, binb, prim['attributes']['COLOR_0'])
            col = col.astype(np.float64)
            x, y, z = pos[:, 0], pos[:, 1], pos[:, 2]
            m_nose = (np.abs(x) < 0.012) & (y > 1.646) & (y < 1.660) & (z > 0.105)
            m_cheek = (np.abs(x) > 0.028) & (np.abs(x) < 0.052) \
                & (y > 1.642) & (y < 1.658) & (z > 0.070)
            sb, cb = region_stats(pos, nrm, col, m_nose), region_stats(pos, nrm, col, m_cheek)
            nrm2, col2, info = j_layer(pos, nrm, col, dose)
            sa, ca = region_stats(pos, nrm2, col2, m_nose), region_stats(pos, nrm2, col2, m_cheek)
            bg.write_acc(g, binb, prim['attributes']['NORMAL'], nrm2)
            bg.write_acc(g, binb, prim['attributes']['COLOR_0'], col2)
    sha = bg.save(g, binb, ROOT / f"proj/variante{name}.glb")
    return g, binb, sha, info, sb, sa, cb, ca

if __name__ == '__main__':
    allm = {}
    for name, (base, dose, icp) in VARIANTS.items():
        gb, binbb = bg.load(HROOT / f"proj/variante{base}.glb")
        gi, binbi = bg.load(IROOT / f"proj/variante{icp}.glb")
        g, binb, sha, info, sb, sa, cb, ca = build(name, base, dose)
        m = {"sha256": sha, "base_H": base, "dose_I": dose, "contraparte_I": icp,
             "sha256_base_H": hashlib.sha256(
                 (HROOT / f"proj/variante{base}.glb").read_bytes()).hexdigest(),
             "sha256_contraparte_I": hashlib.sha256(
                 (IROOT / f"proj/variante{icp}.glb").read_bytes()).hexdigest(),
             "proporcoes": bg.proportions(g, binb), "mascara": info,
             "underside_antes_H": sb, "underside_depois_J": sa,
             "bochecha_antes_H": cb, "bochecha_depois_J": ca,
             "max_local_vs_baseH": {}, "max_local_vs_I": {}}
        for mat in ['skin.face.003', 'skin.lips', 'mouth', 'eyes.002', 'skin.face.004']:
            for key, (gr, br) in [("max_local_vs_baseH", (gb, binbb)),
                                  ("max_local_vs_I", (gi, binbi))]:
                ref, _ = bg.prim_pos(gr, br, 'head.002', mat)
                r = bg.edge_ratios(g, binb, 'head.002', mat, ref)
                m[key][mat] = [round(float(r.max()), 3),
                               round(float(np.percentile(r, 99)), 3)]
        allm[name] = m
        print(name, base, "dose", dose, sha[:12],
              "olho", m["proporcoes"]["altura_olhos_mm"],
              "labio", m["proporcoes"]["altura_labios_mm"],
              "maxH", m["max_local_vs_baseH"]["skin.face.003"],
              "maxI", m["max_local_vs_I"]["skin.face.003"],
              "ny_nariz", sb["ny_media"], "->", sa["ny_media"],
              "ny_bochecha", cb["ny_media"], "->", ca["ny_media"],
              "col_bochecha", cb["col_lum_media"], "->", ca["col_lum_media"],
              "w0", info["w_max_labio_filtrum_nariz_y_le_16435"],
              info["w_max_labio_filtrum_bochecha_absx_le_18mm"],
              info["w_max_olho_nariz_y_ge_1663"],
              info["w_max_olho_bochecha_y_ge_1663"],
              "verts_bochecha", info["bochecha_verts_w_gt01"])
    (ROOT / "metricas_J.json").write_text(json.dumps(allm, indent=1, ensure_ascii=False))
    print("metricas_J.json ok")
