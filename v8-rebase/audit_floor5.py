#!/usr/bin/env python3
"""Corpo Redondo — agente medida 4: auditoria INDEPENDENTE do piso de vale
(commit f93589d, "Close central buttock cleft with valley floor in GLB").

Instrumento proprio (nao reutiliza audit_tear_v7.py): ray casting
Moller-Trumbore vetorizado em numpy sobre a prim da pele (Plane.017 /
skin.001), no quadro local do GLB, a partir de -Z em direcao a +Z.

Gates a confirmar (relatorio do agente do piso, CORPO_REDONDO_TEAR_REPORT.md):
  G1. raio x=0, y 0,68-0,96: HIT em todos (28/28), z -50,8 -> -40,6 mm.
  G2. raio x=+-15 mm, y 700-940: HIT em todos.
  G3. vertices antigos nao movidos: max 0,0000 mm.
  G4. novos verts/tris: 263 / 504; aresta max dos tris novos 33,8 mm.
  G5. equador 249,5 / traseira -115,9 / frente +100,4 / razao 1,295.
  G6. buffers[0].byteLength >= extensao maxima dos bufferViews (bug do
      build_floor.py corrigido pelo agente do piso).
  G7. perineo 0,00 mm (faixa |x|<20, y 0,60-0,70).
Uso: python3 audit_floor4.py
Requer: measure5-out/glb_f93589d.bin (piso, HEAD anterior) + GLB do HEAD
(951a489, bind v3 reconstruido) + measure5-out/glb_29fe74f.bin (v7, ref).
Pergunta: o rebuild bind v3 preservou o piso e os verts antigos?
"""
import json
import os
import sys

import numpy as np

sys.path.insert(0, "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure")
import measure_whole_mesh as mwm  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
GLB_BASE = os.path.join(HERE, "measure5-out/glb_f93589d.bin")  # piso, HEAD anterior
GLB_V7 = os.path.join(HERE, "measure5-out/glb_29fe74f.bin")    # v7, sem piso (ref G1/G2)
GLB_FLOOR = os.path.join(HERE, "DynamicInteraction/game/assets/hibana.glb")


def skin_prim(glb):
    for mi, mesh in enumerate(glb.gltf["meshes"]):
        if mesh.get("name") != "Plane.017":
            continue
        for prim in mesh["primitives"]:
            mat = glb.gltf["materials"][prim["material"]].get("name") if "material" in prim else None
            if mat == "skin.001":
                V = glb.read_accessor(prim["attributes"]["POSITION"]).astype(float)
                T = glb.read_accessor(prim["indices"]).astype(np.int64).reshape(-1, 3)
                return V, T
    raise ValueError("prim da pele nao achada")


def ray_first_hit(V, T, ox, oy, oz=-1.0):
    """Raio de (ox,oy,oz) na direcao +Z. Retorna z do 1o hit em metros ou None.
    Moller-Trumbore vetorizado sobre todos os triangulos."""
    o = np.array([ox, oy, oz])
    d = np.array([0.0, 0.0, 1.0])
    v0 = V[T[:, 0]]
    v1 = V[T[:, 1]]
    v2 = V[T[:, 2]]
    e1 = v1 - v0
    e2 = v2 - v0
    p = np.cross(d, e2)
    det = np.einsum("ij,ij->i", e1, p)
    ok = np.abs(det) > 1e-12
    inv = np.zeros(len(det))
    inv[ok] = 1.0 / det[ok]
    tv = o - v0
    u = np.einsum("ij,ij->i", tv, p) * inv
    q = np.cross(tv, e1)
    v = np.einsum("ij->i", q * d) * inv
    t = np.einsum("ij,ij->i", e2, q) * inv
    hit = ok & (u >= -1e-9) & (u <= 1.0 + 1e-9) & (v >= -1e-9) & (u + v <= 1.0 + 1e-9) & (t > 0)
    if not hit.any():
        return None
    return float((oz + t[hit].min()) * 1000.0)


def main():
    gb = mwm.GLB(GLB_BASE)
    gv = mwm.GLB(GLB_V7)
    gf = mwm.GLB(GLB_FLOOR)
    Vb, Tb = skin_prim(gb)
    Vv, Tv = skin_prim(gv)
    Vf, Tf = skin_prim(gf)
    print("pele f93589d: verts=%d tris=%d" % (len(Vb), len(Tb)))
    print("pele v7     : verts=%d tris=%d" % (len(Vv), len(Tv)))
    print("pele 951a489: verts=%d tris=%d (novos vs f93589d: %d verts / %d tris)"
          % (len(Vf), len(Tf), len(Vf) - len(Vb), len(Tf) - len(Tb)))
    # G3: vertices antigos (mesmos indices) nao movidos (f93589d -> 951a489)
    n_old = min(len(Vb), len(Vf))
    d_old = np.linalg.norm(Vf[:n_old] - Vb[:n_old], axis=1) * 1000
    print("G3 verts antigos (f93589d->951a489): max=%.4f mm; >1mm: %d; >0.01mm: %d"
          % (d_old.max(), int((d_old > 1).sum()), int((d_old > 0.01).sum())))
    top = np.argsort(d_old)[-8:][::-1]
    for i in top:
        print("   top desloc: v%d %.3f mm pos_f93589d=%s pos_951a489=%s"
              % (i, d_old[i],
                 np.array2string(Vb[i] * 1000, precision=1),
                 np.array2string(Vf[i] * 1000, precision=1)))
    # G4: arestas dos tris novos (indices >= n_old) — 0 se mesma contagem
    new_tri = Tf[(Tf >= n_old).any(axis=1)]
    print("G4 tris novos com vertice novo: %d" % len(new_tri))
    if len(new_tri):
        e = []
        for a, b in ((0, 1), (1, 2), (2, 0)):
            e.append(np.linalg.norm(Vf[new_tri[:, a]] - Vf[new_tri[:, b]], axis=1) * 1000)
        e = np.concatenate(e)
        print("G4 arestas tris novos: max=%.1f mm p99=%.1f med=%.1f" % (e.max(), np.percentile(e, 99), np.median(e)))
    else:
        print("G4 sem tris novos (mesma contagem de verts/tris que f93589d)")
    # G6: byteLength do buffer
    buf_len = gf.gltf["buffers"][0]["byteLength"]
    max_ext = 0
    for bv in gf.gltf["bufferViews"]:
        max_ext = max(max_ext, bv.get("byteOffset", 0) + bv["byteLength"])
    print("G6 buffers[0].byteLength=%d max_extent_bufferViews=%d ok=%s"
          % (buf_len, max_ext, buf_len >= max_ext))
    # G1/G2: raios (v7 = ref sem piso; f93589d = com piso; 951a489 = rebuild)
    print("== G1 raio x=0 (v7 vs f93589d vs 951a489), z do 1o hit em mm ==")
    misses_v = misses_b = misses_f = 0
    zs_f = []
    for y_mm in range(680, 970, 10):
        y = y_mm / 1000.0
        zv = ray_first_hit(Vv, Tv, 0.0, y)
        zb = ray_first_hit(Vb, Tb, 0.0, y)
        zf = ray_first_hit(Vf, Tf, 0.0, y)
        if zv is None:
            misses_v += 1
        if zb is None:
            misses_b += 1
        if zf is None:
            misses_f += 1
        else:
            zs_f.append(zf)
        print("  y=%d v7=%s f93589d=%s 951a489=%s" % (y_mm,
              ("%.1f" % zv) if zv is not None else "MISS",
              ("%.1f" % zb) if zb is not None else "MISS",
              ("%.1f" % zf) if zf is not None else "MISS"))
    print("G1 v7 MISS %d/29; f93589d MISS %d/29; 951a489 MISS %d/29; 951a489 z: %.1f -> %.1f mm"
          % (misses_v, misses_b, misses_f, min(zs_f), max(zs_f)) if zs_f else "G1 951a489 sem hits!")
    print("== G2 raio x=+-15 mm, y 700-940 ==")
    for x_mm in (-15, 15):
        m_v = m_b = m_f = 0
        zf_list = []
        for y_mm in range(700, 950, 20):
            y = y_mm / 1000.0
            if ray_first_hit(Vv, Tv, x_mm / 1000.0, y) is None:
                m_v += 1
            if ray_first_hit(Vb, Tb, x_mm / 1000.0, y) is None:
                m_b += 1
            zf = ray_first_hit(Vf, Tf, x_mm / 1000.0, y)
            if zf is None:
                m_f += 1
            else:
                zf_list.append(zf)
        print("  x=%+d: v7 MISS %d/13; f93589d MISS %d/13; 951a489 MISS %d/13; 951a489 z %.1f -> %.1f"
              % (x_mm, m_v, m_b, m_f, min(zf_list), max(zf_list)) if zf_list else "  x=%+d sem hits" % x_mm)
    # G5: equador / traseira / frente / razao
    for label, V in (("v7", Vv), ("f93589d", Vb), ("951a489", Vf)):
        sel_eq = (V[:, 1] >= 0.85) & (V[:, 1] < 0.90)
        eq = float(np.abs(V[sel_eq][:, 0]).max() * 1000)
        sel_th = (V[:, 1] >= 0.70) & (V[:, 1] < 0.75)
        th = float(np.abs(V[sel_th][:, 0]).max() * 1000)
        rear = float(V[sel_eq][:, 2].min() * 1000)
        front = float(V[sel_eq][:, 2].max() * 1000)
        print("G5 %s: equador=%.1f coxa=%.1f razao=%.3f traseira=%.1f frente=%.1f"
              % (label, eq, th, eq / th, rear, front))
    # G7: perineo (f93589d -> 951a489)
    sel_p = (np.abs(Vb[:, 0]) < 0.020) & (Vb[:, 1] >= 0.60) & (Vb[:, 1] < 0.70)
    print("G7 perineo (|x|<20, y 0,60-0,70, %d verts): desloc. max=%.4f mm"
          % (int(sel_p.sum()), d_old[sel_p].max() if sel_p.any() else 0))
    # onde esta o piso: faixa de y/x/z dos verts novos (>=27161 se existirem)
    if len(Vf) > 27161:
        Vn = Vf[27161:]
        print("piso verts [27161:]: n=%d x=[%.1f, %.1f] y=[%.0f, %.0f] z=[%.1f, %.1f] mm"
              % (len(Vn), Vn[:, 0].min() * 1000, Vn[:, 0].max() * 1000,
                 Vn[:, 1].min() * 1000, Vn[:, 1].max() * 1000,
                 Vn[:, 2].min() * 1000, Vn[:, 2].max() * 1000))
    else:
        print("piso: GLB 951a489 tem %d verts (sem faixa >=27161)" % len(Vf))


if __name__ == "__main__":
    main()
