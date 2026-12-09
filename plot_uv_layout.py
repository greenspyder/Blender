"""Plot UV layout of body.011 (raw + evaluated, both UV layers) to PNGs."""
import bpy
from PIL import Image, ImageDraw

path = "/home/hatch/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/blender-models/hibana_base.blend"
bpy.ops.wm.open_mainfile(filepath=path)
body = bpy.data.objects.get("body.011")

def plot_uv(me, uv_name, out, W=1024, H=1024):
    uv_layer = me.uv_layers.get(uv_name)
    if uv_layer is None:
        print(f"no UV layer {uv_name}", flush=True)
        return
    data = uv_layer.data
    img = Image.new("RGB", (W, H), (10, 10, 10))
    dr = ImageDraw.Draw(img)
    # world bounds for color: use material index for color
    for poly in me.polygons:
        pts = []
        for li in poly.loop_indices:
            uv = data[li].uv
            x = (uv.x + 1.5) / 3.0 * W   # map U -1.5..1.5
            y = (1.0 - (uv.y + 1.0) / 2.0) * H  # map V -1..1
            pts.append((x, y))
        c = (200, 120, 120) if poly.material_index == 0 else (80, 80, 200)
        dr.polygon(pts, outline=c)
    # draw [0,1] box
    x0 = (0.0 + 1.5) / 3.0 * W; x1 = (1.0 + 1.5) / 3.0 * W
    y0 = (1.0 - (1.0 + 1.0) / 2.0) * H; y1 = (1.0 - (0.0 + 1.0) / 2.0) * H
    dr.rectangle([x0, y0, x1, y1], outline=(0, 255, 0), width=3)
    img.save(out)
    print(f"saved {out}", flush=True)

# raw mesh
plot_uv(body.data, "UVMap", "/tmp/uv_raw_uvmap.png")
plot_uv(body.data, "UVMap.001", "/tmp/uv_raw_uvmap001.png")
# evaluated mesh
deps = bpy.context.evaluated_depsgraph_get()
eval_body = body.evaluated_get(deps)
me = eval_body.to_mesh()
plot_uv(me, "UVMap", "/tmp/uv_eval_uvmap.png")
# stats: fraction of raw faces inside [0,1] for UVMap
for uv_name in ("UVMap", "UVMap.001"):
    uv_layer = body.data.uv_layers.get(uv_name)
    if uv_layer is None:
        continue
    tot = 0; inside = 0
    for poly in body.data.polygons:
        us, vs = [], []
        for li in poly.loop_indices:
            uv = uv_layer.data[li].uv
            us.append(uv.x); vs.append(uv.y)
        cu, cv = sum(us)/len(us), sum(vs)/len(vs)
        tot += 1
        if 0 <= cu <= 1 and 0 <= cv <= 1:
            inside += 1
    print(f"raw {uv_name}: faces {tot}, centroid inside [0,1]: {inside} ({100*inside/tot:.1f}%)", flush=True)
eval_body.to_mesh_clear()
print("DONE", flush=True)
