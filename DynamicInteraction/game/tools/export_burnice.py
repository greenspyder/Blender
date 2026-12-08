"""Export Burnice so Godot matches the Blender viewport.

The .blend opens in pose mode. Rigify constraints (stretch, IK, control
offsets) change DEF bone lengths relative to the edit-bone rest: lumbar
0.093 -> 0.146 m, shin 0.301 -> 0.242 m, hip width 0.149 -> 0.173 m,
breasts +46 mm. glTF exports the edit rest, which is what Godot was
showing. This bakes the evaluated viewport pose into the mesh and the
bone rest, then writes assets/burnice.glb.

Toon Shader-to-RGB materials have no glTF equivalent. An RGB node darker
than mid-grey is the shadow stop the exporter used to read (legs came
out 0.1, 0.1, 0.1). Those materials take the body skin colour instead.
"""
import json
import os
import struct
import bpy
from mathutils import Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
BLEND = os.environ.get("BURNICE_BLEND", os.path.join(ROOT, "blender-models", "burnice_base.blend"))
OUT = os.path.join(ROOT, "DynamicInteraction", "game", "assets", "burnice.glb")

RIG_MESHES = [
    "body.011", "body.002", "head.002", "jacket.001", "skirt", "shirt.002",
]
HAIR = ["hair.front.001", "hair.front.004", "hair.front.005", "hair.front.006", "decal.001"]
KEEP = set(RIG_MESHES + HAIR + ["rig.002", "hair_rig.001", "hair_rig.002", "hair_rig.003"])
SKIN = (1.0, 0.8754, 0.77, 1.0)
LENGTH_BONES = [
    "DEF-spine", "DEF-spine.001", "DEF-spine.002", "DEF-spine.003",
    "DEF-spine.004", "DEF-spine.005", "DEF-spine.006",
    "DEF-thigh.L", "DEF-shin.L", "DEF-breast.L",
]


def drop_clutter():
    needed = set(KEEP)
    changed = True
    while changed:
        changed = False
        for name in list(needed):
            obj = bpy.data.objects.get(name)
            if obj is None:
                continue
            if obj.parent and obj.parent.name not in needed:
                needed.add(obj.parent.name)
                changed = True
            for mod in obj.modifiers:
                target = getattr(mod, "object", None)
                if target is not None and target.name not in needed:
                    needed.add(target.name)
                    changed = True
    for obj in list(bpy.data.objects):
        if obj.name not in needed:
            bpy.data.objects.remove(obj, do_unlink=True)
    print("kept", len(needed))


def bone_report(rig, label):
    bpy.context.view_layer.update()
    parts = []
    for name in LENGTH_BONES:
        pb = rig.pose.bones[name]
        parts.append("%s=%.4f" % (name.split("DEF-")[-1], (pb.tail - pb.head).length))
    hip = (rig.matrix_world @ rig.pose.bones["DEF-thigh.L"].head
           - (rig.matrix_world @ rig.pose.bones["DEF-thigh.R"].head)).length
    pelvis = (rig.matrix_world @ rig.pose.bones["DEF-spine"].head).z
    print(label, " ".join(parts), "hip=%.4f" % hip, "pelvis_z=%.4f" % pelvis)


def body_slices(body, label):
    bpy.context.view_layer.update()
    deps = bpy.context.evaluated_depsgraph_get()
    ev = body.evaluated_get(deps)
    me = ev.to_mesh()
    mw = ev.matrix_world
    bands = {}
    for vert in me.vertices:
        world = mw @ vert.co
        bands.setdefault(round(world.z * 20) / 20.0, []).append(world)
    ev.to_mesh_clear()
    print("slices", label)
    for height in (0.50, 0.90, 1.00, 1.35, 1.40, 1.50):
        pts = bands.get(height, [])
        if not pts:
            print("  z=%.2f empty" % height)
            continue
        xs = [p.x for p in pts]
        ys = [p.y for p in pts]
        print("  z=%.2f n=%d w=%.3f d=%.3f" % (height, len(pts), max(xs) - min(xs), max(ys) - min(ys)))
    if bands:
        print("  z-range %.3f..%.3f" % (min(bands), max(bands)))


def apply_modifiers(obj):
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.mode_set(mode="OBJECT")
    guard = 0
    while obj.modifiers and guard < 16:
        guard += 1
        mod = obj.modifiers[0]
        if not mod.show_viewport:
            print(" drop hidden", obj.name, mod.name, mod.type)
            obj.modifiers.remove(mod)
            continue
        print(" apply", obj.name, mod.name, mod.type)
        try:
            bpy.ops.object.modifier_apply(modifier=mod.name)
        except RuntimeError as exc:
            print(" skip", obj.name, mod.name, exc)
            obj.modifiers.remove(mod)
    obj.select_set(False)


def promote_detail_uv(obj):
    """Godot samples TEXCOORD_0 / TEXCOORD_1 only.

    The painted sheet lives on UVMap.002 (glTF texCoord 2). Copy it onto
    the first layer so the albedo the viewport shows is the one Godot
    reads. The mesh shape is not touched.
    """
    layers = obj.data.uv_layers
    if not layers or "UVMap.002" not in [layer.name for layer in layers]:
        return
    src = layers["UVMap.002"]
    dst = layers[0]
    if src.name == dst.name:
        return
    count = min(len(src.data), len(dst.data))
    for i in range(count):
        dst.data[i].uv = src.data[i].uv.copy()
    print(" uv promote", obj.name, src.name, "->", dst.name, "loops", count)


def _linked_image(tree):
    if tree is None:
        return None, ""
    found = None
    uv_name = ""
    for node in tree.nodes:
        if node.type == "GROUP" and node.node_tree is not None:
            image, group_uv = _linked_image(node.node_tree)
            if found is None and image is not None:
                found = image
                uv_name = group_uv
        if node.type != "TEX_IMAGE" or node.image is None:
            continue
        if not any(socket.links for socket in node.outputs):
            continue
        found = node.image
        uv_name = ""
        if node.inputs.get("Vector") and node.inputs["Vector"].links:
            src = node.inputs["Vector"].links[0].from_node
            if src.type == "UVMAP":
                uv_name = src.uv_map
        # The body sheet wins over a mask or a screenshot sitting on the same tree.
        if node.image.name == "体.png":
            return node.image, uv_name
    return found, uv_name


def principled_from_toon(mat):
    tree = mat.node_tree
    if tree is None or not any(node.type == "SHADERTORGB" for node in tree.nodes):
        return
    rgb = next((node for node in tree.nodes if node.type == "RGB"), None)
    colour = SKIN
    raw = None
    if rgb is not None:
        raw = tuple(rgb.outputs[0].default_value)
    image, src_uv = _linked_image(tree)
    # A skin RGB at ~0.1 is the toon shadow stop (the legs used to export
    # black). A mouth or a cloth RGB that dark is the colour itself.
    if image is not None:
        colour = (1.0, 1.0, 1.0, 1.0)
    elif raw is not None and not (mat.name.startswith("skin") and sum(raw[:3]) / 3.0 <= 0.25):
        colour = raw
    elif raw is not None and sum(raw[:3]) / 3.0 > 0.25:
        colour = raw
    # Every exported mesh keeps its first UV layer under this name.
    # promote_detail_uv already copied UVMap.002 into it.
    uv_name = "UVMap" if image is not None else ""
    tree.nodes.clear()
    out = tree.nodes.new("ShaderNodeOutputMaterial")
    bsdf = tree.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Base Color"].default_value = colour
    bsdf.inputs["Roughness"].default_value = 0.6
    bsdf.inputs["Metallic"].default_value = 0.0
    tree.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    if image is not None:
        tex = tree.nodes.new("ShaderNodeTexImage")
        tex.image = image
        if uv_name:
            uv = tree.nodes.new("ShaderNodeUVMap")
            uv.uv_map = uv_name
            tree.links.new(uv.outputs["UV"], tex.inputs["Vector"])
        tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    mat.blend_method = "OPAQUE"
    print(
        " principled", mat.name,
        "rgb", tuple(round(c, 3) for c in colour[:3]),
        "tex", image.name if image else None,
        "src_uv", src_uv, "uv", uv_name,
    )


EYE_BAKE = os.path.join(os.path.dirname(__file__), "eye_bake.png")
FLAT_EYES = {
    # The procedural trees have no Principled BSDF, so glTF writes unlit
    # with no colour. These are the RGB nodes the source actually shows.
    "eye.white.002": (0.888, 0.959, 1.0, 1.0),
    "eyelashes.002": (0.022, 0.006, 0.016, 1.0),
}


def _principled(mat, colour):
    tree = mat.node_tree
    tree.nodes.clear()
    out = tree.nodes.new("ShaderNodeOutputMaterial")
    bsdf = tree.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Base Color"].default_value = colour
    bsdf.inputs["Roughness"].default_value = 0.45
    bsdf.inputs["Metallic"].default_value = 0.0
    tree.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    mat.blend_method = "OPAQUE"
    return bsdf


def restore_eyes():
    """Put the authored iris back on eyes.012.

    The source iris is a procedural gradient the glTF exporter cannot
    carry (it came out as an unlit material with no colour — the flat red
    mark). Round 2 authored eye_bake (512, concentric discs) and shifted
    the eye island by +0.5/+0.5 so it sits in [0,1]. The pose bake dropped
    that step. The shift is only the loops of eyes.012; other slots on the
    same mesh keep their UVs.
    """
    mat = bpy.data.materials.get("eyes.012")
    if mat is None or mat.node_tree is None:
        print("eyes.012 missing")
        return
    uv_name = ""
    shifted = 0
    for obj in bpy.data.objects:
        if obj.type != "MESH" or obj.data is None:
            continue
        index = -1
        for slot_i, slot in enumerate(obj.material_slots):
            if slot.material == mat:
                index = slot_i
                break
        if index < 0 or not obj.data.uv_layers:
            continue
        layer = obj.data.uv_layers.active or obj.data.uv_layers[0]
        uv_name = layer.name
        for poly in obj.data.polygons:
            if poly.material_index != index:
                continue
            for loop in poly.loop_indices:
                layer.data[loop].uv = layer.data[loop].uv + Vector((0.5, 0.5))
                shifted += 1
    bsdf = _principled(mat, (1.0, 1.0, 1.0, 1.0))
    image = bpy.data.images.load(EYE_BAKE)
    image.name = "eye_bake"
    image.colorspace_settings.name = "sRGB"
    tree = mat.node_tree
    tex = tree.nodes.new("ShaderNodeTexImage")
    tex.image = image
    if uv_name:
        uv = tree.nodes.new("ShaderNodeUVMap")
        uv.uv_map = uv_name
        tree.links.new(uv.outputs["UV"], tex.inputs["Vector"])
    tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    print("iris", image.name, image.size[:], "uv", uv_name, "loops", shifted)
    for name, colour in FLAT_EYES.items():
        other = bpy.data.materials.get(name)
        if other is None or other.node_tree is None:
            continue
        _principled(other, colour)
        print("flat eye", name, colour)


def reparent_like_shipped_model(rig):
    """Godot requires DEF-upper_arm under chest and DEF-thigh under pelvis.

    Rigify parents those DEF bones to ORG controls. The shipped GLB
    reparents them onto the DEF spine. Head and tail stay where the
    viewport pose put them; only the parent pointer changes.
    """
    path = os.path.join(os.path.dirname(__file__), "burnice_bone_parents.json")
    parents = json.load(open(path))
    bones = rig.data.edit_bones
    missing = 0
    for name, parent_name in parents.items():
        bone = bones.get(name)
        if bone is None:
            missing += 1
            continue
        bone.use_connect = False
        if not parent_name:
            bone.parent = None
            continue
        parent = bones.get(parent_name)
        if parent is None:
            missing += 1
            continue
        bone.parent = parent
    print("reparented", len(parents), "missing", missing)


def snap_near_unit_scales(path):
    """Godot rejects a rest basis whose scale differs from 1 by ~1e-5."""
    data = bytearray(open(path, "rb").read())
    jlen, jtype = struct.unpack_from("<II", data, 12)
    js = json.loads(data[20:20 + jlen])
    snapped = 0
    for node in js["nodes"]:
        scale = node.get("scale")
        if not scale:
            continue
        if all(abs(axis - 1.0) < 1e-3 for axis in scale):
            del node["scale"]
            snapped += 1
        else:
            print(" keep scale", node.get("name"), scale)
    new_json = json.dumps(js, separators=(",", ":")).encode()
    while len(new_json) % 4:
        new_json += b" "
    bin_off = 20 + jlen
    while bin_off % 4:
        bin_off += 1
    rest = bytes(data[bin_off:])
    out = bytearray()
    out += data[:8]
    out += struct.pack("<I", 0)
    out += struct.pack("<II", len(new_json), jtype)
    out += new_json
    out += rest
    struct.pack_into("<I", out, 8, len(out))
    open(path, "wb").write(out)
    print("snapped scales", snapped, "bytes", len(out))


def stage(message):
    print(message, flush=True)


def main():
    stage("start")
    if os.path.abspath(bpy.data.filepath) != os.path.abspath(BLEND):
        stage("open " + BLEND)
        bpy.ops.wm.open_mainfile(filepath=BLEND)
    drop_clutter()
    stage("clutter dropped")
    rig = bpy.data.objects["rig.002"]
    body = bpy.data.objects["body.011"]
    rig.data.pose_position = "POSE"
    bpy.context.view_layer.update()
    bone_report(rig, "viewport")
    body_slices(body, "viewport")

    # Freeze evaluated viewport meshes (mirror + armature pose + viewport subsurf).
    for name in HAIR + RIG_MESHES:
        apply_modifiers(bpy.data.objects[name])

    # Edit-bone rest must become the evaluated pose. Assigning pose matrices
    # after muting constraints does not preserve stretch (hip width jumped
    # 0.173 -> 0.587). Head/tail of the constrained pose are the positions
    # the mesh was frozen against.
    heads = {pb.name: pb.head.copy() for pb in rig.pose.bones}
    tails = {pb.name: pb.tail.copy() for pb in rig.pose.bones}
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="POSE")
    for pb in rig.pose.bones:
        for constraint in pb.constraints:
            constraint.mute = True
    bpy.ops.pose.select_all(action="SELECT")
    bpy.ops.pose.transforms_clear()
    bpy.ops.object.mode_set(mode="EDIT")
    for edit in rig.data.edit_bones:
        edit.use_connect = False
    for name, head in heads.items():
        edit = rig.data.edit_bones[name]
        edit.head = head
        edit.tail = tails[name]
    reparent_like_shipped_model(rig)
    stage("reparented")
    bpy.ops.object.mode_set(mode="OBJECT")
    rig.data.pose_position = "POSE"
    bone_report(rig, "rest")

    # Hair objects inherit the hair-rig scale (1.0205). Bake it into the
    # vertices so Godot does not draw the hair 2% off the head.
    for name in HAIR:
        obj = bpy.data.objects[name]
        bpy.ops.object.select_all(action="DESELECT")
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)

    # Re-bind frozen meshes. At the new rest the skin is identity.
    for name in RIG_MESHES:
        obj = bpy.data.objects[name]
        mod = obj.modifiers.new("Armature", "ARMATURE")
        mod.object = rig
        mod.use_vertex_groups = True
    for name in HAIR:
        obj = bpy.data.objects[name]
        for group in list(obj.vertex_groups):
            obj.vertex_groups.remove(group)
        group = obj.vertex_groups.new(name="DEF-spine.006")
        group.add(list(range(len(obj.data.vertices))), 1.0, "REPLACE")
        mod = obj.modifiers.new("Armature", "ARMATURE")
        mod.object = rig
        mod.use_vertex_groups = True

    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bone_report(rig, "scaled")
    body_slices(body, "baked")
    stage("baked")
    # Workbench renders need libEGL, which this headless host does not
    # ship. Slice numbers above are the shape check. The comparison
    # images were already captured from the same bake.

    seen = set()
    for name in RIG_MESHES + HAIR:
        obj = bpy.data.objects[name]
        promote_detail_uv(obj)
        for slot in obj.material_slots:
            if slot.material and slot.material.name not in seen:
                seen.add(slot.material.name)
                principled_from_toon(slot.material)
    restore_eyes()

    rig.name = "ArmatureBurnice"
    for name in HAIR + RIG_MESHES + ["ArmatureBurnice"]:
        obj = bpy.data.objects[name]
        obj.select_set(True)
    bpy.context.view_layer.objects.active = rig
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=OUT,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_animations=False,
        export_skins=True,
        export_morph=False,
        export_lights=False,
        export_cameras=False,
        export_texcoords=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
    )
    snap_near_unit_scales(OUT)
    stage("exported")
    print("exported", OUT, os.path.getsize(OUT))


if __name__ == "__main__":
    main()
