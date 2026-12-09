"""Test: Cycles DIFFUSE bake (with lighting) of a plain Diffuse BSDF skin material.
Does the cleft (anus/vagina) come out darker than the buttock?
Usage: blender -b -noaudio --python bake_diffuse_test.py -- <size> <out_png>
"""
import bpy
import sys

argv = sys.argv[sys.argv.index("--") + 1:]
SIZE = int(argv[0]) if len(argv) > 0 else 1024
OUT = argv[1] if len(argv) > 1 else "/tmp/diffuse_bake_test.png"

path = "/home/hatch/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/blender-models/hibana_base.blend"
bpy.ops.wm.open_mainfile(filepath=path)
keep = {"body.011", "rig.002"}
for o in list(bpy.data.objects):
    if o.name not in keep:
        bpy.data.objects.remove(o, do_unlink=True)
body = bpy.data.objects.get("body.011")

# plain Diffuse BSDF material with the skin RGB color
mat = bpy.data.materials.new("skin_diffuse_test")
mat.use_nodes = True
nt = mat.node_tree
bsdf = nt.nodes["Principled BSDF"] if "Principled BSDF" in nt.nodes else None
# clear and rebuild
for n in list(nt.nodes):
    nt.nodes.remove(n)
out = nt.nodes.new("ShaderNodeOutputMaterial")
diff = nt.nodes.new("ShaderNodeBsdfDiffuse")
diff.inputs["Color"].default_value = (0.704, 0.467, 0.306, 1.0)
diff.inputs["Roughness"].default_value = 0.9
nt.links.new(diff.outputs["BSDF"], out.inputs["Surface"])
body.material_slots[0].material = mat

# lights: sun from front-top + soft fill
sun = bpy.data.lights.new("sun", type="SUN")
sun.energy = 3.0
sun_obj = bpy.data.objects.new("sun", sun)
sun_obj.rotation_euler = (0.6, 0.0, 0.0)
bpy.context.scene.collection.objects.link(sun_obj)
# world ambient
world = bpy.data.worlds.new("w")
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.15, 0.15, 0.15, 1.0)
world.node_tree.nodes["Background"].inputs[1].default_value = 0.6
bpy.context.scene.world = world

img = bpy.data.images.new("diff_bake", width=SIZE, height=SIZE, alpha=False)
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
print("BAKING DIFFUSE...", flush=True)
bpy.ops.object.bake(type="DIFFUSE", pass_filter={"DIRECT", "INDIRECT", "COLOR"})
img.save_render(OUT)
print("BAKE_OK", OUT, flush=True)
