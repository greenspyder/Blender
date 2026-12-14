"""STUB do comparador — NÃO é o comparador validado do projeto.

O comparador real não foi fornecido ao sandbox. Este stub implementa a MESMA INTERFACE
(docs/FORMATS.md §4) e as regras declaradas, para que folha, calibração e veredito possam
ser construídos e medidos. Para usar o real: apontar `comparator` no manifesto do pacote
para "modulo:funcao" do comparador validado (ver compare/adapter.py).

Regras implementadas (como descritas):
  * erro por pixel = max |Δ| entre canais / 255; `max_local` = média em janela 5×5;
  * visibilidade pré-registrada: pico ≥ 0,05 visível; 0,04–0,05 limiar; < 0,04 sem penalidade;
  * diferença de silhueta/volume (máscara de primeiro plano vs. fundo estimado nos cantos);
  * alinhamento subpixel (correlação de fase; compensa |deslocamento| entre 0,1 e 3 px);
  * supressão de secundário: região fraca (< 50 % do pico) a ≤ 6 px de uma forte vira
    `secundaria_de`, mas CONTINUA no relatório (não apaga defeito real).
Melhoria incremental proposta (opcional, medida em tests/calibrate_compare.py):
  * `id_pair=(id_cand, id_ref)`: com passe de ID do motor, região interna cujo ID muda
    é rotulada "volume_interno" em vez de "sombreamento".
"""
from __future__ import annotations

import numpy as np
import cv2

NAME, VERSION = "comparator_stub", "1.0"
VIS, LIMIAR = 0.05, 0.04


def _fg_mask(img):
    corners = np.concatenate([img[:4, :4].reshape(-1, 3), img[:4, -4:].reshape(-1, 3),
                              img[-4:, :4].reshape(-1, 3), img[-4:, -4:].reshape(-1, 3)])
    bg = np.median(corners, axis=0)
    return (np.abs(img.astype(np.int16) - bg.astype(np.int16)).max(axis=2) > 10)


def _align(cand, ref):
    a = cv2.cvtColor(ref, cv2.COLOR_RGB2GRAY).astype(np.float32)
    b = cv2.cvtColor(cand, cv2.COLOR_RGB2GRAY).astype(np.float32)
    if np.array_equal(a, b):
        return cand, (0.0, 0.0)
    win = cv2.createHanningWindow(a.shape[::-1], cv2.CV_32F)
    (dx, dy), _ = cv2.phaseCorrelate(a, b, win)
    if 0.1 <= max(abs(dx), abs(dy)) <= 3.0:
        M = np.float32([[1, 0, -dx], [0, 1, -dy]])
        cand = cv2.warpAffine(cand, M, cand.shape[1::-1], flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
        return cand, (float(dx), float(dy))
    return cand, (0.0, 0.0)


def compare(candidate: np.ndarray, reference: np.ndarray, id_pair=None, align: bool = True) -> dict:
    """candidate/reference: RGB uint8 do mesmo tamanho, mesma câmera/pose.
    Retorna {"discrepancies": [...ordenadas por severidade...], "global": {...}}."""
    assert candidate.shape == reference.shape, "par precisa estar alinhado em tamanho"
    shift = (0.0, 0.0)
    if align:
        candidate, shift = _align(candidate, reference)
    diff = np.abs(candidate.astype(np.int16) - reference.astype(np.int16)).max(axis=2).astype(np.float32) / 255.0
    local = cv2.blur(diff, (5, 5), borderType=cv2.BORDER_CONSTANT)
    fg_c, fg_r = _fg_mask(candidate), _fg_mask(reference)
    xor = fg_c ^ fg_r
    area_r = max(int(fg_r.sum()), 1)
    vol = (int(fg_c.sum()) - area_r) / area_r * 100.0
    mask = (local >= LIMIAR).astype(np.uint8)
    n, lab, st, cen = cv2.connectedComponentsWithStats(mask, connectivity=8)
    regs = []
    for i in range(1, n):
        m = lab == i
        peak = float(local[m].max())
        x, y, w, h, area = (int(v) for v in st[i])
        strong = int((diff[m] >= 0.1).sum())
        xor_frac = float(xor[m].mean())
        if xor_frac > 0.2:
            kind = "silhueta"
            direction = "expansao" if (fg_c & ~fg_r)[m].sum() >= (fg_r & ~fg_c)[m].sum() else "retracao"
        else:
            kind, direction = "sombreamento", ""
            if id_pair is not None and (id_pair[0][m] != id_pair[1][m]).mean() > 0.2:
                kind = "volume_interno"
        sev = peak * float(np.sqrt(max(strong, 1)))
        regs.append({"bbox": [x, y, x + w, y + h], "centroid": [float(cen[i][0]), float(cen[i][1])],
                     "area_px": int(area), "diametro_px": int(max(w, h)), "pixels_fortes": strong,
                     "peak_max_local": round(peak, 4), "visibilidade": "visivel" if peak >= VIS else "limiar",
                     "tipo": kind, "direcao": direction, "severidade": round(sev, 4)})
    regs.sort(key=lambda r: (-r["severidade"], r["bbox"]))
    for j, r in enumerate(regs):                        # supressão de secundário sem apagar
        for k in range(j):
            a = regs[k]
            if r["peak_max_local"] < 0.5 * a["peak_max_local"] and _bbox_dist(r["bbox"], a["bbox"]) <= 6:
                r["secundaria_de"] = k; break
    order = sorted(range(len(regs)), key=lambda j: ("secundaria_de" in regs[j], j))
    regs = [regs[j] for j in order]
    remap = {old: new for new, old in enumerate(order)}
    for j, r in enumerate(regs):
        r["nome"] = f"D{j+1}"
        r["severidade_rotulo"] = "alta" if r["severidade"] >= 1.0 else ("media" if r["severidade"] >= 0.3 else "baixa")
        if "secundaria_de" in r:
            r["secundaria_de"] = f"D{remap[r['secundaria_de']]+1}"
    return {"discrepancies": regs,
            "global": {"volume_delta_pct": round(vol, 3), "deslocamento_px": [round(shift[0], 3), round(shift[1], 3)],
                       "silhueta_px_diferentes": int(xor.sum()), "comparador": f"{NAME}/{VERSION}"}}


def _bbox_dist(a, b):
    dx = max(0, max(a[0], b[0]) - min(a[2], b[2])); dy = max(0, max(a[1], b[1]) - min(a[3], b[3]))
    return max(dx, dy)
