"""Sample the baked texture at specific anatomical points (anus, vagina, controls)
and compare luminance. Also dump the un-suffixed ColorRamp and RGB node values.
"""
import bpy
from PIL import Image
import numpy as np
import math

img = Image.open("/tmp/skin_bake_test.png").convert("RGB")
a = np.asarray(img, dtype=float)
H, W, _ = a.shape
lum = a.mean(axis=2)

def sample_uv(u, v):
    # wrap into [0,1)
    u = u % 1.0
    v = v % 1.0
    x = min(int(u * W), W - 1)
    y = min(int((1.0 - v) * H), H - 1)
    return lum[y, x], a[y, x]

path = "/home/hatch/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/blender-models/hibana_base.blend"
bpy.ops.wm.open_mainfile(filepath=path)
body = bpy.data.objects.get("body.011")
deps = bpy.context.evaluated_depsgraph_get()
eval_body = body.evaluated_get(deps)
me = eval_body.to_mesh()
uv_layer = me.uv_layers.active.data
skin_mat_idx = next(i for i, s in enumerate(body.material_slots) if s.material and s.material.name == "skin.001")

# cache faces: world center, UV centroid
faces = []
for poly in me.polygons:
    if poly.material_index != skin_mat_idx:
        continue
    us, vs = [], []
    for li in poly.loop_indices:
        uv = uv_layer[li].uv
        us.append(uv.x); vs.append(uv.y)
    faces.append((body.matrix_world @ poly.center, sum(us)/len(us), sum(vs)/len(vs)))

def nearest(target):
    best = None; bestd = 1e9
    for co, u, v in faces:
        d = (co.x-target[0])**2 + (co.y-target[1])**2 + (co.z-target[2])**2
        if d < bestd:
            bestd = d; best = (co, u, v)
    return best

# anatomical targets (world, Blender coords: z up). Pelvis ~z 0.95-1.05.
# From earlier measurements: pelvis rest head (0, 0.0543, 1.0839); vaginal stand-in (0,0.959,-0.036) in other frame.
# Use evaluated mesh frame-2 coords: rear center low pelvis = anus area; front center = vagina area.
targets = {
    "anus_rear_center": (0.0, -0.13, 1.00),
    "vagina_front_center": (0.0, 0.03, 0.97),
    "buttock_L": (-0.09, -0.12, 1.05),
    "buttock_R": (0.09, -0.12, 1.05),
    "thigh_L": (-0.10, 0.0, 0.80),
    "belly": (0.0, 0.10, 1.20),
    "chest_center": (0.0, 0.10, 1.44),
}
print("=== baked texture luminance at anatomical points ===", flush=True)
for name, t in targets.items():
    co, u, v = nearest(t)
    l, rgb = sample_uv(u, v)
    print(f"  {name}: target{t} nearest world=({co.x:.3f},{co.y:.3f},{co.z:.3f}) "
          f"UV=({u:.3f},{v:.3f}) lum={l:.1f} rgb=({rgb[0]:.0f},{rgb[1]:.0f},{rgb[2]:.0f})", flush=True)

# dump un-suffixed ColorRamp + RGB node + ColorRamp.002/007 elements
skin = bpy.data.materials.get("skin.001")
for n in skin.node_tree.nodes:
    if n.type == "RGB":
        print(f"RGB node {n.name!r}: color={tuple(round(c,3) for c in n.outputs[0].default_value)}", flush=True)
    if n.type == "VALTORGB" and n.name in ("ColorRamp", "ColorRamp.002", "ColorRamp.007"):
        els = [(round(e.position,4), tuple(round(c,3) for c in e.color)) for e in n.color_ramp.elements]
        print(f"{n.name}: {els}", flush=True)
eval_body.to_mesh_clear()
print("DONE", flush=True)
