"""Embrulho v2: comparador REAL refcompare-r4 (python_mirror) + passe de ID semântico.

Corrige as fricções medidas em RELATORIO_VERIFICACAO.md §C:
 1. colisão de módulo `compare`  -> carga por importlib com nome único
    (o `from figure import` interno exige o dir. do espelho no sys.path; declarado).
 2. chave `volume_delta_pct` exigida pela folha e ausente da interface
    -> `global` completo e sempre presente (volume_delta_pct, ew_max=max_local,
       resíduo de alinhamento, regiões, segmentos de silhueta).
 3. (nova, lida no código da folha) `centroid` exigido pelos recortes e ausente
    no embrulho v1 -> emitido; bbox em convenção [x0,y0,x1,y1) (fim exclusivo).

Com passe de ID (id_pair=(cand_id, ref_id), uint8 0..12, taxonomia figure.LABELS):
alfa vem do ID (ID>0) e os rótulos alimentam region_stats/classify do núcleo —
é isso que faz o `tipo` valer (massa_maior/menor/deslocada, farpa, dobra, vinco)
em vez de tudo ler "sombreamento". Sem ID: alfa derivado do fundo e rótulo
único 12 ("outros") — modo degradado, declarado em global["passe_id"]=False;
rótulo nesse modo NÃO vale como diagnóstico.

Portão: max_local = ew_max (janela 5x5 do núcleo); visível sse peak > TAU_VIS
(0,04, pré-declarado no núcleo). Severidade = peak (não inventar outra escala).
"""
import importlib.util
import sys

import numpy as np

_MIRROR = "/home/hatch/workspace/claude-sandbox/refcompare-r4/tools/refcompare/python_mirror"
if _MIRROR not in sys.path:
    sys.path.insert(0, _MIRROR)  # só para o `from figure import LABELS, PAIRS` do núcleo
_spec = importlib.util.spec_from_file_location("refcompare_core_py_v2", f"{_MIRROR}/compare.py")
rc = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(rc)

LABELS = {0: "fundo", 1: "cabeca", 2: "cabelo", 3: "peito_E", 4: "peito_D", 5: "barriga",
          6: "nadega_E", 7: "nadega_D", 8: "coxa_E", 9: "coxa_D", 10: "braco_E",
          11: "braco_D", 12: "outros"}
TAU_VIS = float(rc.TAU_VIS)

# primitiva do manequim sintético -> rótulo semântico. O defeito injetado herda o
# rótulo da primitiva hospedeira (na malha real o calombo é a MESMA malha/ID;
# ID próprio do defeito resolveria o rótulo trivialmente — evidência descartada
# no ACCEPTANCE.md, registro 3).
PRIM_PARA_ROTULO = {
    "cabeca": 1, "tronco": 5, "quadril": 12, "ombros": 12, "pescoco": 12,
    "braco_d": 11, "antebraco_d": 11, "braco_e": 10, "antebraco_e": 10,
    "coxa_d": 9, "coxa_e": 8, "canela_d": 12, "canela_e": 12,
}


def id_semantico(idpass, nomes, hospedeiro=None):
    """idpass do manequim (id por primitiva) -> passe semântico 0..12."""
    out = np.zeros(idpass.shape, dtype=np.int64)
    for i, nome in nomes.items():
        if i == 0:
            continue
        if nome.startswith("defeito"):
            if hospedeiro is None:
                raise ValueError("defeito sem hospedeiro declarado: ID próprio invalida o rótulo")
            rot = PRIM_PARA_ROTULO[hospedeiro]
        else:
            rot = PRIM_PARA_ROTULO[nome]
        out[idpass == i] = rot
    return out


def _ya(rgb, id_sem=None):
    img = rgb.astype(np.float64) / 255.0
    if id_sem is not None:
        alpha = (id_sem > 0).astype(np.float64)
    else:
        bg = img[0, 0]
        alpha = np.clip(np.abs(img - bg).max(axis=2) / 0.08, 0.0, 1.0)
    y = (0.299 * img[..., 0] + 0.587 * img[..., 1] + 0.114 * img[..., 2]) * alpha
    return y, alpha


def compare_id(candidate, reference, id_pair=None):
    """Interface do pacote: fn(cand_rgb, ref_rgb, id_pair=(cand_id, ref_id)|None)."""
    if id_pair is not None:
        lab_c = np.asarray(id_pair[0]).astype(np.int64)
        lab_r = np.asarray(id_pair[1]).astype(np.int64)
        for lab in (lab_c, lab_r):
            if lab.shape != candidate.shape[:2]:
                raise ValueError(f"passe de ID {lab.shape} != imagem {candidate.shape[:2]}")
            if lab.min() < 0 or lab.max() > 12:
                raise ValueError(f"rótulo fora de 0..12: {lab.min()}..{lab.max()}")
    else:
        lab_c = lab_r = None
    yr, ar = _ya(reference, lab_r)
    yc, ac = _ya(candidate, lab_c)
    if lab_r is None:
        lab_r = np.where(ar >= 0.5, 12, 0).astype(np.int64)
        lab_c = np.where(ac >= 0.5, 12, 0).astype(np.int64)
    out = rc.analyze_view(yr, ar, lab_r, yc, ac, lab_c)
    discs = []
    for i, b in enumerate(sorted(out["blobs"], key=lambda b: -b["peak"])):
        peak = float(b["peak"])
        x0, y0, x1, y1 = (int(v) for v in b["bbox"])  # núcleo: inclusivo
        yy, xx = np.nonzero(b["mask"])
        discs.append({
            "nome": f"D{i + 1}",
            "bbox": [x0, y0, x1 + 1, y1 + 1],  # folha: fim exclusivo
            "centroid": [float(xx.mean()), float(yy.mean())],
            "tipo": str(b["type"]),
            "tipo_conf": round(float(b["type_conf"]), 3),
            "porque": str(b["why"]),
            "regiao": LABELS.get(int(b["region"]), str(b["region"])),
            "severidade": peak,
            "severidade_rotulo": "alta" if peak >= 0.15 else "media" if peak >= 0.08 else "baixa",
            "visibilidade": "visivel" if peak > TAU_VIS else "limiar",
            "peak_max_local": peak,
            "area_px": int(b["area"]),
            "diametro_px": float(max(x1 - x0, y1 - y0) + 1),
            "rotulo_vale": id_pair is not None,
        })
    vol_r = float((ar >= 0.5).sum())
    vol_c = float((ac >= 0.5).sum())
    return {
        "discrepancies": discs,
        "global": {
            "volume_delta_pct": 100.0 * (vol_c - vol_r) / max(vol_r, 1.0),
            "deslocamento_px": [0.0, 0.0],
            "ew_max": float(out["ew_max"]),
            "max_local": float(out["ew_max"]),
            "tau_vis": TAU_VIS,
            "gate_max_local": "passa" if float(out["ew_max"]) <= TAU_VIS else "discrepancia_visivel",
            "align_residual_px": round(float(out["align"]["residual_px"]), 4),
            "regioes": out["regions"],
            "segmentos_silhueta": out["segments"],
            "fora_do_quadro_px": int(out["fora_do_quadro"]["px"]),
            "passe_id": id_pair is not None,
            "comparador": "refcompare-r4-python+id" if id_pair is not None else "refcompare-r4-python-sem-id",
        },
    }
