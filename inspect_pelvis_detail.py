"""Dump skin.001 node tree generically + body.011 UV layout (pelvis region)."""
import bpy

path = "/home/hatch/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/blender-models/hibana_base.blend"
bpy.ops.wm.open_mainfile(filepath=path)

def fmt(v):
    try:
        if hasattr(v, "__len__") and not isinstance(v, str):
            return "(" + ", ".join(f"{x:.4f}" for x in v) + ")"
        if isinstance(v, float):
            return f"{v:.4f}"
        return str(v)
    except Exception:
        return "?"

skin = bpy.data.materials.get("skin.001")
print("=== skin.001 nodes ===", flush=True)
for n in skin.node_tree.nodes:
    print(f"NODE {n.name!r} type={n.type}", flush=True)
    for inp in n.inputs:
        if inp.is_linked:
            continue
        if inp.type == "SHADER":
            continue
        print(f"    in {inp.name}={fmt(inp.default_value)}", flush=True)
    if n.type == "VALTORGB":
        for e in n.color_ramp.elements:
            print(f"    ramp pos={e.position:.4f} color={fmt(e.color)}", flush=True)
    if n.type == "TEX_GRADIENT":
        print(f"    gradient_type={n.gradient_type}", flush=True)
    if n.type == "MIX_RGB":
        print(f"    blend_type={n.blend_type} use_clamp={n.use_clamp}", flush=True)
    if n.type == "ATTRIBUTE":
        print(f"    attribute_name={n.attribute_name!r}", flush=True)
    if n.type == "UV_MAP":
        print(f"    uv_map={n.uv_map!r}", flush=True)

print("=== LINKS ===", flush=True)
for l in skin.node_tree.links:
    print(f"  {l.from_node.name}.{l.from_socket.name} -> {l.to_node.name}.{l.to_socket.name}", flush=True)

print("=== body.011 ===", flush=True)
body = bpy.data.objects.get("body.011")
print("uv_layers:", [uv.name for uv in body.data.uv_layers], flush=True)
print("vertex_colors:", [vc.name for vc in body.data.vertex_colors], flush=True)
print("materials:", [s.material.name if s.material else None for s in body.material_slots], flush=True)
print("verts:", len(body.data.vertices), "polys:", len(body.data.polygons), flush=True)
for uv in body.data.uv_layers:
    print(f"  UV {uv.name!r} active={uv.active} active_render={uv.active_render}", flush=True)

deps = bpy.context.evaluated_depsgraph_get()
eval_body = body.evaluated_get(deps)
me = eval_body.to_mesh()
uv_layer = me.uv_layers.active.data if me.uv_layers.active else None
print("=== pelvis verts in UV ===", flush=True)
if uv_layer:
    us, vs = [], []
    count = 0
    for poly in me.polygons:
        for li in poly.loop_indices:
            v = me.vertices[me.loops[li].vertex_index]
            co = body.matrix_world @ v.co
            if 0.93 < co.z < 1.12 and abs(co.x) < 0.16:
                uv = uv_layer[li].uv
                us.append(uv.x); vs.append(uv.y)
                count += 1
    if us:
        print(f"  pelvis-band loops: {count}  U {min(us):.4f}..{max(us):.4f}  V {min(vs):.4f}..{max(vs):.4f}", flush=True)
    else:
        print("  no pelvis-band loops found", flush=True)
    allu = [d.uv.x for d in uv_layer]; allv = [d.uv.y for d in uv_layer]
    print(f"  all UV: U {min(allu):.4f}..{max(allu):.4f}  V {min(allv):.4f}..{max(allv):.4f}", flush=True)
eval_body.to_mesh_clear()
print("DONE", flush=True)
