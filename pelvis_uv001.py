"""Where is UVMap.001 (0,0) on the body? Measure UVMap.001 at pelvis faces.
Also dump the Factor inputs (linked or not) of the Mix nodes in skin.001.
"""
import bpy
from collections import Counter

path = "/home/hatch/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/blender-models/hibana_base.blend"
bpy.ops.wm.open_mainfile(filepath=path)
body = bpy.data.objects.get("body.011")
deps = bpy.context.evaluated_depsgraph_get()
eval_body = body.evaluated_get(deps)
me = eval_body.to_mesh()
uv0 = me.uv_layers.get("UVMap").data
uv1 = me.uv_layers.get("UVMap.001").data
skin_mat_idx = next(i for i, s in enumerate(body.material_slots) if s.material and s.material.name == "skin.001")

# UVMap.001 stats for pelvis band faces
us1, vs1 = [], []
us0, vs0 = [], []
for poly in me.polygons:
    if poly.material_index != skin_mat_idx:
        continue
    co = body.matrix_world @ poly.center
    if 0.90 < co.z < 1.15 and abs(co.x) < 0.20:
        for li in poly.loop_indices:
            us1.append(uv1[li].uv.x); vs1.append(uv1[li].uv.y)
            us0.append(uv0[li].uv.x); vs0.append(uv0[li].uv.y)
print(f"pelvis faces UVMap.001: U {min(us1):.3f}..{max(us1):.3f} V {min(vs1):.3f}..{max(vs1):.3f}", flush=True)
print(f"pelvis faces UVMap:     U {min(us0):.3f}..{max(us0):.3f} V {min(vs0):.3f}..{max(vs0):.3f}", flush=True)
# distance from UVMap.001 origin for pelvis faces (spherical gradient center)
import math
dists = [math.hypot(u, v) for u, v in zip(us1, vs1)]
dists.sort()
print(f"pelvis UVMap.001 dist from origin: min {dists[0]:.3f} p10 {dists[len(dists)//10]:.3f} "
      f"median {dists[len(dists)//2]:.3f} p90 {dists[int(len(dists)*0.9)]:.3f}", flush=True)
# where on the body is UVMap.001 near (0,0)? find faces with dist < 0.3
near = []
for poly in me.polygons:
    if poly.material_index != skin_mat_idx:
        continue
    for li in poly.loop_indices:
        u = uv1[li].uv.x; v = uv1[li].uv.y
        if math.hypot(u, v) < 0.3:
            near.append(body.matrix_world @ poly.center)
            break
if near:
    xs = [c.x for c in near]; ys = [c.y for c in near]; zs = [c.z for c in near]
    print(f"faces with UVMap.001 dist<0.3: {len(near)}  x {min(xs):.2f}..{max(xs):.2f} "
          f"y {min(ys):.2f}..{max(ys):.2f} z {min(zs):.2f}..{max(zs):.2f}", flush=True)
else:
    print("no faces with UVMap.001 dist<0.3", flush=True)

# Mix node Factors in skin.001
skin = bpy.data.materials.get("skin.001")
print("=== Mix nodes: Factor source ===", flush=True)
for n in skin.node_tree.nodes:
    if n.type == "MIX":
        fac = n.inputs["Factor"]
        src = "default %.3f" % fac.default_value if not fac.is_linked else "LINKED"
        print(f"  {n.name}: Factor {src}", flush=True)
        if fac.is_linked:
            for l in skin.node_tree.links:
                if l.to_node == n and l.to_socket == fac:
                    print(f"    <- {l.from_node.name}.{l.from_socket.name}", flush=True)
# what feeds Material Output Surface?
for l in skin.node_tree.links:
    if l.to_node.type == "OUTPUT_MATERIAL":
        print(f"Output Surface <- {l.from_node.name}.{l.from_socket.name}", flush=True)
eval_body.to_mesh_clear()
print("DONE", flush=True)
