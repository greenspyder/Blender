#!/usr/bin/env python3
"""Medida 5: diagnostico leve f93589d vs 951a489 (memoria limitada: sem
matriz pairwise; KDTree ou chunks pequenos)."""
import sys
import numpy as np

sys.path.insert(0, "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure")
import measure_whole_mesh as mwm

HERE = "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure5-v8"
gb = mwm.GLB(HERE + "/measure5-out/glb_f93589d.bin")
gf = mwm.GLB(HERE + "/DynamicInteraction/game/assets/hibana.glb")
for lbl, g in (("f93589d", gb), ("951a489", gf)):
    print(lbl, "buffers:", [(b.get("byteLength"), b.get("uri", "-")[:30]) for b in g.gltf["buffers"]], flush=True)
    print(lbl, "bufferViews:", len(g.gltf["bufferViews"]), "bv.buffers:", sorted(set(bv.get("buffer", 0) for bv in g.gltf["bufferViews"])), flush=True)
    print(lbl, "meshes:", len(g.gltf["meshes"]), "nodes:", len(g.gltf["nodes"]),
          "skins:", len(g.gltf.get("skins", [])), "accessors:", len(g.gltf["accessors"]), flush=True)
    print(lbl, "images:", len(g.gltf.get("images", [])), "materials:", len(g.gltf.get("materials", [])), flush=True)

rb, rf = gb.rest_globals(), gf.rest_globals()
print("bones f93589d:", len(rb), "951a489:", len(rf), "same names:", set(rb) == set(rf), flush=True)
d = sorted(((float(np.linalg.norm(rb[n][:3, 3] - rf[n][:3, 3]) * 1000), n) for n in rb if n in rf), reverse=True)
print("rest bone pos diff: med=%.3f p90=%.3f max=%.3f" % (float(np.median([v for v, _ in d])), float(np.percentile([v for v, _ in d], 90)), d[0][0]), flush=True)
for v, n in d[:10]:
    print("  %.2f %s" % (v, n), flush=True)
del rb, rf


def skin_prim(glb):
    for mesh in glb.gltf["meshes"]:
        if mesh.get("name") != "Plane.017":
            continue
        for prim in mesh["primitives"]:
            mat = glb.gltf["materials"][prim["material"]].get("name") if "material" in prim else None
            if mat == "skin.001":
                return (glb.read_accessor(prim["attributes"]["POSITION"]).astype(np.float32),
                        glb.read_accessor(prim["indices"]).astype(np.int64).reshape(-1, 3))
    raise ValueError("prim nao achada")


Vb, Tb = skin_prim(gb)
Vf, Tf = skin_prim(gf)
print("bbox f93589d min", (Vb.min(0) * 1000).round(1), "max", (Vb.max(0) * 1000).round(1), flush=True)
print("bbox 951a489 min", (Vf.min(0) * 1000).round(1), "max", (Vf.max(0) * 1000).round(1), flush=True)
print("tris identical:", bool(np.array_equal(Tb, Tf)), flush=True)
didx = np.linalg.norm((Vf - Vb).astype(np.float64), axis=1) * 1000
print("same-index dist mm: med=%.2f p90=%.2f max=%.2f >1mm=%d >10mm=%d" % (
    float(np.median(didx)), float(np.percentile(didx, 90)), float(didx.max()),
    int((didx > 1).sum()), int((didx > 10).sum())), flush=True)
# dominant bone of the most-displaced verts
joints, ibm = gf.skin_data()
prims = gf.mesh_prims()
bp = next(p for p in prims if p["mesh"] == "Plane.017" and p["mat"] == "skin.001")
dom = mwm.dominant_bone(bp["weights"], bp["joints"])
jn = np.array(joints)
for i in np.argsort(didx)[-8:][::-1]:
    print("  v%d d=%.1f dom=%s" % (i, didx[i], jn[dom[i]]), flush=True)
del didx
# NN cloud test, KDTree (memoria leve)
try:
    from scipy.spatial import cKDTree
    tree = cKDTree(Vb.astype(np.float64))
    rng = np.random.default_rng(0)
    idx = rng.choice(len(Vf), 2000, replace=False)
    dd, _ = tree.query(Vf[idx].astype(np.float64), k=1)
    dd = dd * 1000
    print("NN new->old mm: med=%.3f p90=%.3f max=%.3f frac>1mm=%.3f frac>10mm=%.3f" % (
        float(np.median(dd)), float(np.percentile(dd, 90)), float(dd.max()),
        float((dd > 1).mean()), float((dd > 10).mean())), flush=True)
except ImportError:
    print("scipy indisponivel; NN nao feito", flush=True)
print("diag done", flush=True)
