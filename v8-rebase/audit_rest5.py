#!/usr/bin/env python3
"""Medida 5: compara o REPOUSO SKINNADO (LBS) f93589d vs 951a489.

A POSITION do GLB bind v3 mudou (outra pose de bind), mas os ossos de
repouso sao bit-identicos e os tris identicos: a pergunta e se o LBS de
repouso (o corpo que o jogo ve) e o mesmo. Compara analyze_rest dos dois
GLBs + deslocamento same-index no skinned rest + gates de raio no quadro
da pelve (o G1/G2 local nao transfere: o quadro local mudou).
"""
import sys
import numpy as np

sys.path.insert(0, "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure")
import measure_whole_mesh as mwm

HERE = "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure5-v8"

Rb, rest_b = mwm.analyze_rest(HERE + "/measure5-out/glb_f93589d.bin", "f93589d-piso")
print("== rest f93589d ok ==", flush=True)
Rf, rest_f = mwm.analyze_rest(HERE + "/DynamicInteraction/game/assets/hibana.glb", "951a489-bindv3")
print("== rest 951a489 ok ==", flush=True)

Vb = rest_b["body_pos"]
Vf = rest_f["body_pos"]
print("body_pos n: %d vs %d" % (len(Vb), len(Vf)), flush=True)
d = np.linalg.norm(Vf - Vb, axis=1) * 1000
print("skinned-rest same-index dist mm: med=%.4f p90=%.4f max=%.4f >1mm=%d >0.01mm=%d" % (
    float(np.median(d)), float(np.percentile(d, 90)), float(d.max()),
    int((d > 1).sum()), int((d > 0.01).sum())), flush=True)
for i in np.argsort(d)[-5:][::-1]:
    print("  v%d d=%.3f" % (i, d[i]), flush=True)

KEYS = ["hip_width_max_mm", "P1_region_L", "P1_region_R", "P1_silhouette_L", "P1_silhouette_R",
        "buttock_L_rear_width_mm", "buttock_R_rear_width_mm", "P2_centers_sep_mm",
        "buttock_cleft_mm", "buttock_cleft_z_mm", "buttock_plateau", "silhouette_plateau",
        "buttock_roundness_XY", "buttock_rearmost_z_mm",
        "waist_width_min_mm", "waist_over_hip", "shoulder_width_body_mm", "hip_over_shoulder",
        "P3_robust_width_over_sep", "P4_robust_height_over_width",
        "breast_L_width_mm", "breast_R_width_mm", "breast_center_sep_mm",
        "P5_face_over_shoulder", "P6_hair_over_shoulder", "P7_hair_over_face",
        "hair_width_mm", "height_body_mm", "height_with_hair_mm", "pelvis_height_mm",
        "thigh_L_width_mm", "thigh_R_width_mm", "rest_skin_identity_med_mm"]
print("%-32s %12s %12s %10s" % ("metrica", "f93589d", "951a489", "delta"), flush=True)
for k in KEYS:
    vb = Rb.get(k, float("nan"))
    vf = Rf.get(k, float("nan"))
    try:
        dl = vf - vb
        print("%-32s %12.3f %12.3f %+10.3f" % (k, vb, vf, dl), flush=True)
    except TypeError:
        print("%-32s %s vs %s" % (k, vb, vf), flush=True)
print("rest keys f93589d:", sorted(Rb.keys()), flush=True)

# --- gates de raio no quadro da pelve (skinned rest) ---
# quadro da pelve do rest dict: O_p, R_p (to_frame usa (pts-O) @ R)
Op_b, Rp_b = rest_b["O_p"], rest_b["R_p"]
Op_f, Rp_f = rest_f["O_p"], rest_f["R_p"]
Pb = mwm.to_frame(Vb, Op_b, Rp_b)
Pf = mwm.to_frame(Vf, Op_f, Rp_f)
# faixa do piso no quadro da pelve (verts >= 27161, so no 951a489; no f93589d idem)
for lbl, P in (("f93589d", Pb), ("951a489", Pf)):
    Vn = P[27161:]
    print("piso quadro-pelve %s: n=%d x=[%.1f, %.1f] y=[%.1f, %.1f] z=[%.1f, %.1f] mm" % (
        lbl, len(Vn), Vn[:, 0].min() * 1000, Vn[:, 0].max() * 1000,
        Vn[:, 1].min() * 1000, Vn[:, 1].max() * 1000,
        Vn[:, 2].min() * 1000, Vn[:, 2].max() * 1000), flush=True)


def ray_first_hit_z(V, ox, oy, oz=-1.0):
    """Raio de (ox,oy,oz) em +Z (quadro da pelve, metros). Reusa tris da pele."""
    return None  # tris carregados fora; substituido abaixo


# tris da pele (mesmos nos dois GLBs)
gb = mwm.GLB(HERE + "/measure5-out/glb_f93589d.bin")
prims = gb.mesh_prims()
bp = next(p for p in prims if p["mesh"] == "Plane.017" and p["mat"] == "skin.001")
# indices dos tris: re-ler do GLB
import struct  # noqa
T = None
for mesh in gb.gltf["meshes"]:
    if mesh.get("name") != "Plane.017":
        continue
    for prim in mesh["primitives"]:
        mat = gb.gltf["materials"][prim["material"]].get("name") if "material" in prim else None
        if mat == "skin.001":
            T = gb.read_accessor(prim["indices"]).astype(np.int64).reshape(-1, 3)
print("tris pele:", len(T), flush=True)


def ray_hit(V, T, ox, oy, oz=-1.0):
    o = np.array([ox, oy, oz])
    dd = np.array([0.0, 0.0, 1.0])
    v0 = V[T[:, 0]]
    v1 = V[T[:, 1]]
    v2 = V[T[:, 2]]
    e1 = v1 - v0
    e2 = v2 - v0
    p = np.cross(dd, e2)
    det = np.einsum("ij,ij->i", e1, p)
    ok = np.abs(det) > 1e-12
    inv = np.zeros(len(det))
    inv[ok] = 1.0 / det[ok]
    tv = o - v0
    u = np.einsum("ij,ij->i", tv, p) * inv
    q = np.cross(tv, e1)
    v = np.einsum("ij->i", q * dd) * inv
    t = np.einsum("ij,ij->i", e2, q) * inv
    hit = ok & (u >= -1e-9) & (u <= 1.0 + 1e-9) & (v >= -1e-9) & (u + v <= 1.0 + 1e-9) & (t > 0)
    if not hit.any():
        return None
    return float((oz + t[hit].min()) * 1000.0)


print("== G1' raio x=0 no quadro da pelve, y -320..+40 mm ==", flush=True)
for y_mm in range(-320, 41, 20):
    y = y_mm / 1000.0
    zb = ray_hit(Pb, T, 0.0, y)
    zf = ray_hit(Pf, T, 0.0, y)
    print("  y=%+d f93589d=%s 951a489=%s" % (y_mm,
          ("%.1f" % zb) if zb is not None else "MISS",
          ("%.1f" % zf) if zf is not None else "MISS"), flush=True)
print("audit_rest done", flush=True)
