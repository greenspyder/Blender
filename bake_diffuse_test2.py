"""Test 2: Cycles DIFFUSE bake (DIRECT+COLOR only, no indirect) using the scene's
own Sun + World. Does the cleft darken?
Usage: blender -b -noaudio --python bake_diffuse_test2.py -- <size> <out_png>
"""
import bpy
import sys

argv = sys.argv[sys.argv.index("--") + 1:]
SIZE = int(argv[0]) if len(argv) > 0 else 1024
OUT = argv[1] if len(argv) > 1 else "/tmp/diffuse_bake_test2.png"

path = "/home/hatch/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/blender-models/hibana_base.blend"
bpy.ops.wm.open_mainfile(filepath=path)
keep = {"body.011", "rig.002"}
for o in list(bpy.data.objects):
    if o.name not in keep:
        if o.type == "LIGHT":
            print(f"keeping light {o.name} rot={tuple(round(v,2) for v in o.rotation_euler)} energy={o.data.energy}", flush=True)
            continue
        bpy.data.objects.remove(o, do_unlink=True)
body = bpy.data.objects.get("body.011")
# dump world background
w = bpy.context.scene.world
if w and w.use_nodes:
    bg = w.node_tree.nodes.get("Background")
    print("world bg color:", tuple(round(c,3) for c in bg.inputs[0].default_value), "strength:", bg.inputs[1].default_value, flush=True)

mat = bpy.data.materials.new("skin_diffuse_test2")
mat.use_nodes = True
nt = mat.node_tree
for n in list(nt.nodes):
    nt.nodes.remove(n)
out = nt.nodes.new("ShaderNodeOutputMaterial")
diff = nt.nodes.new("ShaderNodeBsdfDiffuse")
diff.inputs["Color"].default_value = (0.704, 0.467, 0.306, 1.0)
diff.inputs["Roughness"].default_value = 0.9
nt.links.new(diff.outputs["BSDF"], out.inputs["Surface"])
body.material_slots[0].material = mat

img = bpy.data.images.new("diff_bake2", width=SIZE, height=SIZE, alpha=False)
img.filepath = OUT
tex = nt.nodes.new("ShaderNodeTexImage")
tex.image = img
tex.select = True
nt.nodes.active = tex

scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
scene.cycles.samples = 16
scene.cycles.use_denoising = False
scene.render.bake.use_clear = True
scene.render.bake.margin = 8
bpy.context.view_layer.objects.active = body
body.select_set(True)
print("BAKING DIFFUSE DIRECT...", flush=True)
bpy.ops.object.bake(type="DIFFUSE", pass_filter={"DIRECT", "COLOR"})
img.save_render(OUT)
print("BAKE_OK", OUT, flush=True)
