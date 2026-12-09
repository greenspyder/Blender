"""Which materials do the pelvis faces use? Dump node trees of pelvis materials."""
import bpy
from collections import Counter

path = "/home/hatch/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/blender-models/hibana_base.blend"
bpy.ops.wm.open_mainfile(filepath=path)
body = bpy.data.objects.get("body.011")
deps = bpy.context.evaluated_depsgraph_get()
eval_body = body.evaluated_get(deps)
me = eval_body.to_mesh()

# pelvis band: world z 0.90..1.15, and also a tighter rear band (y<0) for anus
cnt = Counter()
cnt_rear = Counter()
for poly in me.polygons:
    co = body.matrix_world @ poly.center
    if 0.90 < co.z < 1.15 and abs(co.x) < 0.20:
        m = body.material_slots[poly.material_index].material
        cnt[m.name if m else None] += 1
        if co.y < -0.02:
            cnt_rear[m.name if m else None] += 1
print("pelvis band materials:", dict(cnt), flush=True)
print("pelvis REAR band materials:", dict(cnt_rear), flush=True)

# all materials on body.011 with face counts
cnt_all = Counter()
for poly in me.polygons:
    m = body.material_slots[poly.material_index].material
    cnt_all[m.name if m else None] += 1
print("top materials by faces:", cnt_all.most_common(12), flush=True)

# dump node trees of the pelvis materials (excluding skin.001 which we know)
for name in list(cnt.keys()) + list(cnt_rear.keys()):
    if name is None or name == "skin.001":
        continue
    m = bpy.data.materials.get(name)
    if m is None or not m.use_nodes:
        print(f"MAT {name}: no nodes", flush=True)
        continue
    print(f"=== MAT {name} ===", flush=True)
    for n in m.node_tree.nodes:
        print(f"  NODE {n.name!r} type={n.type}", flush=True)
        if n.type == "VALTORGB":
            for e in n.color_ramp.elements:
                print(f"    ramp pos={e.position:.4f} color=({e.color[0]:.3f},{e.color[1]:.3f},{e.color[2]:.3f})", flush=True)
        if n.type == "TEX_GRADIENT":
            print(f"    gradient_type={n.gradient_type}", flush=True)
        if n.type == "TEX_IMAGE":
            img = getattr(n, "image", None)
            print(f"    image={img.name if img else None}", flush=True)
    for l in m.node_tree.links:
        print(f"  LINK {l.from_node.name}.{l.from_socket.name} -> {l.to_node.name}.{l.to_socket.name}", flush=True)
eval_body.to_mesh_clear()
print("DONE", flush=True)
