"""Analyze baked skin texture: find dark spots, map their UV to body parts.
Also: what fraction of skin.001 faces have UV centroid inside [0,1]?
"""
import bpy
from PIL import Image
import numpy as np

img = Image.open("/tmp/skin_bake_test.png").convert("RGB")
a = np.asarray(img, dtype=float)
H, W, _ = a.shape
lum = a.mean(axis=2)
# skin pixels: not black (bake clear = black)
skin_mask = lum > 20
print(f"image {W}x{H} skin pixels: {skin_mask.sum()} ({100*skin_mask.mean():.1f}%)", flush=True)
# dark spots within skin: luminance much lower than local skin tone
dark = skin_mask & (lum < 80)
print(f"dark pixels (<80): {dark.sum()}", flush=True)
# cluster dark pixels by connected components (simple flood via scipy if available)
try:
    from scipy import ndimage
    lab, n = ndimage.label(dark)
    print(f"dark clusters: {n}", flush=True)
    for i in range(1, n + 1):
        ys, xs = np.where(lab == i)
        if len(xs) < 5:
            continue
        # UV: image x -> u, image y -> v (Blender bake: v is flipped? image row 0 = top = v=1)
        u = (xs.mean() + 0.5) / W
        v = 1.0 - (ys.mean() + 0.5) / H
        print(f"  cluster {i}: {len(xs)} px, bbox x {xs.min()}-{xs.max()} y {ys.min()}-{ys.max()}, "
              f"center UV=({u:.4f}, {v:.4f}), mean lum {lum[ys, xs].mean():.1f}", flush=True)
except ImportError:
    print("scipy not available; listing dark pixel bbox only", flush=True)
    ys, xs = np.where(dark)
    print(f"  dark bbox x {xs.min()}-{xs.max()} y {ys.min()}-{ys.max()}", flush=True)

# --- map UV clusters to body parts in Blender ---
path = "/home/hatch/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/blender-models/hibana_base.blend"
bpy.ops.wm.open_mainfile(filepath=path)
body = bpy.data.objects.get("body.011")
deps = bpy.context.evaluated_depsgraph_get()
eval_body = body.evaluated_get(deps)
me = eval_body.to_mesh()
uv_layer = me.uv_layers.active.data
print("=== skin faces UV coverage ===", flush=True)
tot = 0; inside = 0; outside = 0
skin_mat_idx = None
for i, s in enumerate(body.material_slots):
    if s.material and s.material.name == "skin.001":
        skin_mat_idx = i
for poly in me.polygons:
    if poly.material_index != skin_mat_idx:
        continue
    tot += 1
    us, vs = [], []
    for li in poly.loop_indices:
        uv = uv_layer[li].uv
        us.append(uv.x); vs.append(uv.y)
    cu, cv = sum(us)/len(us), sum(vs)/len(vs)
    if -0.001 <= cu <= 1.001 and -0.001 <= cv <= 1.001:
        inside += 1
    else:
        outside += 1
print(f"skin faces: {tot}, centroid inside [0,1]: {inside}, outside: {outside}", flush=True)

# for a given UV, find nearest face centroid and its world position
def nearest_face(u, v):
    best = None; bestd = 1e9
    for poly in me.polygons:
        if poly.material_index != skin_mat_idx:
            continue
        us, vs = [], []
        for li in poly.loop_indices:
            uv = uv_layer[li].uv
            us.append(uv.x); vs.append(uv.y)
        cu, cv = sum(us)/len(us), sum(vs)/len(vs)
        d = (cu-u)**2 + (cv-v)**2
        if d < bestd:
            bestd = d; best = poly
    if best is None:
        return None
    co = body.matrix_world @ best.center
    return best, co, bestd**0.5

print("=== dark spot UV -> body part ===", flush=True)
# re-read clusters from the image analysis by re-running label
from scipy import ndimage
lab, n = ndimage.label(dark)
for i in range(1, n + 1):
    ys, xs = np.where(lab == i)
    if len(xs) < 5:
        continue
    u = (xs.mean() + 0.5) / W
    v = 1.0 - (ys.mean() + 0.5) / H
    res = nearest_face(u, v)
    if res:
        poly, co, d = res
        print(f"  UV=({u:.4f},{v:.4f}) -> nearest face world=({co.x:.3f},{co.y:.3f},{co.z:.3f}) dist={d:.4f}", flush=True)
eval_body.to_mesh_clear()
print("DONE", flush=True)
