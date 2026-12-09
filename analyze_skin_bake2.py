"""Find dark regions in the baked skin texture with a proper threshold,
map their UV centers to body parts."""
import bpy
from PIL import Image
import numpy as np
from scipy import ndimage

img = Image.open("/tmp/skin_bake_test.png").convert("RGB")
a = np.asarray(img, dtype=float)
H, W, _ = a.shape
lum = a.mean(axis=2)
skin_mask = lum > 20
print(f"skin lum: mean {lum[skin_mask].mean():.1f} median {np.median(lum[skin_mask]):.1f} "
      f"p5 {np.percentile(lum[skin_mask],5):.1f} p1 {np.percentile(lum[skin_mask],1):.1f}", flush=True)
for thr in (150, 120, 100):
    dark = skin_mask & (lum < thr)
    lab, n = ndimage.label(dark)
    sizes = ndimage.sum_labels(dark, lab, range(1, n+1))
    big = [(i+1, int(s)) for i, s in enumerate(sizes) if s >= 20]
    print(f"thr {thr}: dark px {int(dark.sum())}, clusters>=20px: {len(big)}", flush=True)
    for idx, s in sorted(big, key=lambda t: -t[1])[:10]:
        ys, xs = np.where(lab == idx)
        u = (xs.mean() + 0.5) / W
        v = 1.0 - (ys.mean() + 0.5) / H
        print(f"   cluster {idx}: {s}px bbox x{xs.min()}-{xs.max()} y{ys.min()}-{ys.max()} "
              f"UV=({u:.4f},{v:.4f}) meanlum {lum[ys,xs].mean():.1f}", flush=True)

# map UV -> body part
path = "/home/hatch/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/blender-models/hibana_base.blend"
bpy.ops.wm.open_mainfile(filepath=path)
body = bpy.data.objects.get("body.011")
deps = bpy.context.evaluated_depsgraph_get()
eval_body = body.evaluated_get(deps)
me = eval_body.to_mesh()
uv_layer = me.uv_layers.active.data
skin_mat_idx = next(i for i, s in enumerate(body.material_slots) if s.material and s.material.name == "skin.001")
# precompute face centroids (UV + world)
faces = []
for poly in me.polygons:
    if poly.material_index != skin_mat_idx:
        continue
    us, vs = [], []
    for li in poly.loop_indices:
        uv = uv_layer[li].uv
        us.append(uv.x); vs.append(uv.y)
    cu, cv = sum(us)/len(us), sum(vs)/len(vs)
    faces.append((cu, cv, body.matrix_world @ poly.center))
print(f"skin faces cached: {len(faces)}", flush=True)

def nearest_face(u, v):
    best = None; bestd = 1e9
    for cu, cv, co in faces:
        d = (cu-u)**2 + (cv-v)**2
        if d < bestd:
            bestd = d; best = co
    return best, bestd ** 0.5

dark = skin_mask & (lum < 120)
lab, n = ndimage.label(dark)
sizes = ndimage.sum_labels(dark, lab, range(1, n+1))
for idx, s in sorted([(i+1, int(s)) for i, s in enumerate(sizes) if s >= 20], key=lambda t: -t[1])[:10]:
    ys, xs = np.where(lab == idx)
    u = (xs.mean() + 0.5) / W
    v = 1.0 - (ys.mean() + 0.5) / H
    co, d = nearest_face(u, v)
    print(f"UV=({u:.4f},{v:.4f}) -> world=({co.x:.3f},{co.y:.3f},{co.z:.3f}) dist={d:.4f}", flush=True)
eval_body.to_mesh_clear()
print("DONE", flush=True)
