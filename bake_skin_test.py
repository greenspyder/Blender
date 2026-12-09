"""Test bake: copy skin.001, bypass ShaderToRGB with constant, bake EMIT via Cycles.

Usage: blender -b -noaudio --python bake_skin_test.py -- <size> <out_png>
Does NOT save the .blend (in-memory only). Keeps only body.011 + rig.002 to save memory.
"""
import bpy
import sys

argv = sys.argv[sys.argv.index("--") + 1:]
SIZE = int(argv[0]) if len(argv) > 0 else 1024
OUT = argv[1] if len(argv) > 1 else "/tmp/skin_bake_test.png"

path = "/home/hatch/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/blender-models/hibana_base.blend"
bpy.ops.wm.open_mainfile(filepath=path)

# --- slim the scene: keep body.011 + rig.002 only ---
keep = {"body.011", "rig.002"}
for o in list(bpy.data.objects):
    if o.name not in keep:
        bpy.data.objects.remove(o, do_unlink=True)
body = bpy.data.objects.get("body.011")
print("kept body:", body is not None, "verts:", len(body.data.vertices), flush=True)

# --- copy the skin material and bypass ShaderToRGB ---
orig = bpy.data.materials.get("skin.001")
mat = orig.copy()
mat.name = "skin.001_bake"
body.material_slots[0].material = mat
nt = mat.node_tree
shader_to_rgb = None
for n in nt.nodes:
    if n.type == "SHADERTORGB":
        shader_to_rgb = n
        break
print("ShaderToRGB found:", shader_to_rgb is not None, flush=True)
# RGB constant = Diffuse BSDF color (0.8 gray)
rgb = nt.nodes.new("ShaderNodeRGB")
rgb.outputs[0].default_value = (0.8, 0.8, 0.8, 1.0)
# rewire consumers of ShaderToRGB.Color -> RGB
for link in list(nt.links):
    if link.from_node == shader_to_rgb and link.from_socket.name == "Color":
        nt.links.new(rgb.outputs[0], link.to_socket)
nt.nodes.remove(shader_to_rgb)
# final output -> Emission (so Cycles bakes the exact final color)
out = None
for n in nt.nodes:
    if n.type == "OUTPUT_MATERIAL":
        out = n
        break
emit = nt.nodes.new("ShaderNodeEmission")
emit.inputs["Strength"].default_value = 1.0
surf_in = out.inputs["Surface"]
# find what feeds Surface
for link in list(nt.links):
    if link.to_node == out and link.to_socket.name == "Surface":
        nt.links.new(link.from_node.outputs[link.from_socket.name], emit.inputs["Color"])
        nt.links.remove(link)
nt.links.new(emit.outputs["Emission"], surf_in)

# --- bake target image ---
img = bpy.data.images.new("skin_bake", width=SIZE, height=SIZE, alpha=False)
img.filepath = OUT
tex = nt.nodes.new("ShaderNodeTexImage")
tex.image = img
tex.select = True
nt.nodes.active = tex

# --- Cycles bake EMIT ---
scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
scene.cycles.samples = 1
scene.cycles.use_denoising = False
scene.render.bake.use_clear = True
scene.render.bake.margin = 8
scene.render.bake.use_selected_to_active = False
bpy.context.view_layer.objects.active = body
body.select_set(True)
print("BAKING...", flush=True)
bpy.ops.object.bake(type="EMIT")
img.save_render(OUT)
print("BAKE_OK", OUT, flush=True)
