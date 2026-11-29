"""Blender 5.1. Abrir em background ou executar com o módulo bpy. Nunca sobrescreve a fonte."""
import argparse
from collections import Counter
from pathlib import Path
import re
import sys
import tempfile

import bpy
import bmesh
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

# Receita de autoria. As chaves são objetos existentes no arquivo de estúdio.
PARTS = {
    "_Body": "Corpo", "POPO": "Quadril", "Face_Eye": "Rosto", "Brow": "Sobrancelhas",
    "Neck": "Pescoco", "Kobeni_Eyes": "Olhos", "Sphere": "Cabelo",
    "EUNJI PANTIES.001": "Forro", "CALCAROSA": "Blusa", "HELLOKITTY": "Calca",
}
for number in range(1, 6):
    PARTS[f"BézierCurve.{number:03}"] = f"Mecha{number}"

SPINE = {"root.x": None, "spine_01.x": "root.x", "spine_02.x": "spine_01.x",
         "spine_03.x": "spine_02.x", "spine_04.x": "spine_03.x",
         "neck.x": "spine_04.x", "head.x": "neck.x"}
PARENTS = dict(SPINE)
for side in ("l", "r"):
    chains = [
        ("spine_04.x", [f"shoulder.{side}", f"c_arm_twist_offset.{side}", f"arm_stretch.{side}",
                        f"forearm_stretch.{side}", f"forearm_twist.{side}", f"hand.{side}"]),
        ("root.x", [f"thigh_twist.{side}", f"thigh_stretch.{side}", f"leg_stretch.{side}",
                    f"leg_twist.{side}", f"foot.{side}", f"toes_01.{side}"]),
    ]
    for parent, chain in chains:
        for child in chain:
            PARENTS[child] = parent
            parent = child

def safe(name):
    return re.sub(r"[^A-Za-z0-9_]+", "_", name).strip("_")

def coordinates(elements):
    out = np.empty(len(elements) * 3, dtype=np.float32)
    elements.foreach_get("co", out)
    return out.reshape(-1, 3)

def evaluated_points(obj):
    evaluated = obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
    points = coordinates(evaluated.data.vertices)
    matrix = np.array(evaluated.matrix_world)
    return points @ matrix[:3, :3].T + matrix[:3, 3]

def collect_bones(body, face, offset):
    bones = {}
    for arm in (body, face):
        for bone in arm.data.bones:
            if not bone.use_deform:
                continue
            pose = arm.pose.bones[bone.name]
            matrix = arm.matrix_world @ pose.matrix
            location = matrix.translation + offset
            frame = matrix.to_quaternion().to_matrix().to_4x4()
            frame.translation = location
            bones[bone.name] = (frame, max(.001, (arm.matrix_world @ pose.tail - arm.matrix_world @ pose.head).length))
    parents = {}
    for arm in (body, face):
        for bone in arm.data.bones:
            name = bone.name
            if name not in bones: continue
            if name in PARENTS:
                parents[name] = PARENTS[name]
                continue
            ancestor = bone.parent
            while ancestor and ancestor.name not in bones:
                ancestor = ancestor.parent
            if ancestor:
                parent = ancestor.name
            elif arm == face:
                parent = "head.x"
            elif name.startswith("Breast"):
                parent = "spine_04.x"
            elif any(finger in name.lower() for finger in ("thumb","index","pinky","middle","ring")):
                parent = "hand." + name[-1]
            elif "Toe" in name:
                parent = "foot." + name[-1].lower()
            else:
                parent = "root.x"
            parents[name] = parent
    return bones, parents

def make_rig(scene, body, face, offset):
    bones, parents = collect_bones(body, face, offset)
    rig = bpy.data.objects.new("ArmatureJogo", bpy.data.armatures.new("BUBUROSTO"))
    scene.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    for name, (frame, length) in bones.items():
        b = rig.data.edit_bones.new(safe(name))
        b.head, b.tail = Vector((0,0,0)), Vector((0,length,0))
        b.matrix = frame
        b.length = length
    for child, parent in parents.items():
        if parent: rig.data.edit_bones[safe(child)].parent = rig.data.edit_bones[safe(parent)]
    bpy.ops.object.mode_set(mode="OBJECT")
    return rig, bones

def portable_image(image, cache, directory):
    if image.name in cache:
        return cache[image.name]
    # A configuração Standard mantém a transferência sRGB da textura de cor.
    size = tuple(image.size)
    copy = image.copy()
    if max(size) > 1024:
        factor = 1024 / max(size)
        copy.scale(*(max(1, round(x * factor)) for x in size))
    scene = bpy.data.scenes.new("Conversao_sRGB")
    scene.view_settings.view_transform = "Standard"
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_depth = "8"
    scene.render.image_settings.color_mode = "RGBA"
    file = Path(directory) / (safe(image.name) + ".png")
    copy.save_render(str(file), scene=scene)
    converted = bpy.data.images.load(str(file))
    converted.pack()
    converted.filepath = "//" + file.name
    cache[image.name] = converted
    bpy.data.images.remove(copy)
    bpy.data.scenes.remove(scene)
    return converted

def principled(source, images, cache, image_cache, directory):
    if source.name in cache:
        return cache[source.name]
    mat = bpy.data.materials.new("BUBU_" + safe(source.name))
    mat.use_nodes = True
    default = mat.node_tree.nodes.get("Principled BSDF")
    authored = next((n for n in source.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
    color = authored.inputs["Base Color"].default_value if authored else source.diffuse_color
    default.inputs["Base Color"].default_value = color
    if authored:
        default.inputs["Roughness"].default_value = authored.inputs["Roughness"].default_value
        default.inputs["Metallic"].default_value = authored.inputs["Metallic"].default_value
    image_name = images.get(source.name)
    if image_name:
        image = bpy.data.images.get(image_name)
        if not image or not image.has_data and not image.packed_file and not Path(bpy.path.abspath(image.filepath)).is_file():
            if source.name in ("原神脸", "Avatar_Girl_Sword_Funingna_Mat_Face"):
                # Camada de cor já conectada ao shader facial do original.
                image = bpy.data.images["Avatar_Girl_Pole_Chevreuse_Tex_Face_Diffuse.png"]
            else:
                image = None
        if image:
            if not image.packed_file: image.pack()
            tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
            tex.image = portable_image(image, image_cache, directory)
            mat.node_tree.links.new(tex.outputs["Color"], default.inputs["Base Color"])
            if source.name in ("elaina_eyes.001", "Avatar_Girl_Sword_Funingna_Mat_Face"):
                mat.node_tree.links.new(tex.outputs["Alpha"], default.inputs["Alpha"])
    cache[source.name] = mat
    return mat

def prepare(source, blend_path, glb_path, textures):
    if source.resolve() in (blend_path.resolve(), glb_path.resolve()):
        raise ValueError("Escolha caminhos de saída distintos do original.")
    bpy.ops.wm.open_mainfile(filepath=str(source), use_scripts=False)
    for name in ("kobeni_eyes.png", "Avatar_Girl_Sword_Furina_Tex_Face_Diffuse.png"):
        if textures and (textures / name).is_file():
            image = bpy.data.images[name]
            image.filepath = str((textures / name).resolve())
            image.reload()
            image.pack()
    originals = {name:bpy.data.objects[name] for name in PARTS}
    body, face = bpy.data.objects["rig"], bpy.data.objects["Head_Funingna"]
    for obj in originals.values():
        for mod in obj.modifiers:
            # Preserve o skin de autoria e a identidade dos vértices e morphs.
            if mod.type != "ARMATURE": mod.show_viewport = False
        if obj.type == "MESH" and obj.data.shape_keys and obj.data.shape_keys.animation_data:
            # Congele o valor avaliado pelos drivers e conserve todos os alvos.
            keys = obj.data.shape_keys
            values = [k.value for k in keys.key_blocks]
            keys.animation_data_clear()
            for k,value in zip(keys.key_blocks,values): k.value = value
    bpy.context.view_layer.update()
    baseline = evaluated_points(originals["_Body"])
    root = body.matrix_world @ body.pose.bones["root.x"].head
    offset = Vector((-root.x, -root.y, -float(baseline[:,2].min())))
    # Inicialmente as duas cenas compartilham a view layer de autoria só durante a leitura.
    scene = bpy.context.scene
    rig, bones = make_rig(scene, body, face, offset)
    meshes = []
    body_weights = []
    surface = None
    nearest = None
    mats = {}
    converted = {}
    temporary = tempfile.TemporaryDirectory()
    images = {"CanB":"genshin_body_R18.png.002", "原神脸":"Avatar_Girl_Sword_Furina_Tex_Face_Diffuse.png",
              "Avatar_Girl_Sword_Funingna_Mat_Face":"Avatar_Girl_Sword_Furina_Tex_Face_Diffuse.png",
              "elaina_eyes.001":"kobeni_eyes.png", "Neck":"Avatar_Girl_Sword_Furina_Tex_Body_Diffuse.png",
              "Material":"texture", "Material.001":"Untitled.001","eunjis underwear":"2K_fabric_basecolor.jpg",
              "eunjis underwear lace":"Lace texute trans hq.png"}
    stats = Counter()
    for name, label in PARTS.items():
        original = originals[name]
        is_curve = original.type == "CURVE"
        if is_curve:
            evaluated = original.evaluated_get(bpy.context.evaluated_depsgraph_get())
            data = bpy.data.meshes.new_from_object(evaluated)
            base = np.array([tuple(original.matrix_world @ v.co) for v in data.vertices])
        else:
            data = original.data.copy()
            base = evaluated_points(original)
        obj = bpy.data.objects.new(label, data)
        scene.collection.objects.link(obj)
        keys = original.data.shape_keys if not is_curve else None
        deltas = {}
        if keys:
            obj.shape_key_clear()
            for key in list(keys.key_blocks)[1:]:
                value = key.value
                step = 1.0 if value+1.0 <= key.slider_max else -1.0
                key.value = value+step
                bpy.context.view_layer.update()
                actual = key.value-value
                if abs(actual) < 1e-5:raise ValueError("Intervalo do morph: "+key.name)
                deltas[key.name] = ((evaluated_points(original)-base)/actual, value, key.slider_min, key.slider_max)
                key.value = value
                bpy.context.view_layer.update()
        points = base + np.array(offset)
        if label in ("Blusa","Calca"):
            # Medidas nas peças de prova do estúdio. A sola, a pelve e o pescoço dão a altura.
            upper = label == "Blusa"
            low = root.z + .008 if upper else -offset.z + .024
            high = (body.matrix_world @ body.pose.bones["neck.x"].head).z if upper else root.z + .018
            lo, hi = base.min(axis=0), base.max(axis=0)
            width, depth = (.30,.224) if upper else (.375,.255)
            sizes = np.array([width,depth,high-low])
            points = ((base-lo)/(hi-lo) - [0.5,0.5,0])*sizes + [0,.022 if upper else .032,low+offset.z]
            for i, point in enumerate(points):
                hit, normal, _, dist = surface.find_nearest(Vector(point))
                if dist < .045 and (Vector(point)-hit).dot(normal)<.005:
                    points[i] = hit + normal*.007
        data.vertices.foreach_set("co", np.asarray(points,dtype=np.float32).ravel())
        data.update()
        if keys:
            obj.shape_key_add(name="Basis")
            for morph,(delta,value,minimum,maximum) in deltas.items():
                key = obj.shape_key_add(name=morph,from_mix=False)
                key.data.foreach_set("co",np.asarray(points+delta,dtype=np.float32).ravel())
                key.slider_min, key.slider_max = min(minimum-value,0.), max(maximum-value,0.01)
                key.value = 0.
        slots = [s.material for s in original.material_slots]
        # Remover slots sem faces evita importar contornos de modificadores desativados.
        indices = [poly.material_index for poly in data.polygons]
        used = sorted(set(indices))
        data.materials.clear()
        for idx in used:
            if slots and slots[idx]:
                data.materials.append(principled(slots[idx],images,mats,converted,temporary.name))
        for poly, previous in zip(data.polygons,indices):
            poly.material_index=used.index(previous)
        # Mesh.copy conserva índices de grupos. Atribuir exclusivamente os grupos finais.
        obj.vertex_groups.clear()
        if not is_curve and len(data.vertices):
            originals_groups = [g.name for g in original.vertex_groups]
        for i,vertex in enumerate(data.vertices):
            weights = {}
            if is_curve or label=="Cabelo":
                weights = {"head.x":1.}
            else:
                for group in original.data.vertices[i].groups:
                    n = originals_groups[group.group]
                    if n=="Bip001 Neck":n="neck.x"
                    if n in bones and group.weight>1e-7:weights[n]=group.weight
            if label=="Calca":
                unsuitable = [n for n in weights if n.lower().startswith(("c_thumb","thumb","hand","forearm","arm","c_pinky","pinky","c_index","index"))]
                if unsuitable:
                    _, vid, _ = nearest.find(Vector(points[i]))
                    redistributed = sum(weights.pop(n) for n in unsuitable)
                    for n,w in body_weights[vid].items():
                        weights[n] = weights.get(n,0.) + redistributed*w
                    stats["pesos_mao_corrigidos_na_calca"]+=1
            total = sum(weights.values())
            if total<=0:raise ValueError(f"Sem peso deformador: {name} [{i}]")
            weights={n:w/total for n,w in weights.items()}
            if len(weights)>8: stats["vertices_com_mais_de_oito_influencias"]+=1
            for n,w in weights.items():
                group=obj.vertex_groups.get(safe(n)) or obj.vertex_groups.new(name=safe(n))
                group.add([i],w,"REPLACE")
            if name=="_Body": body_weights.append(weights)
        if name=="_Body":
            vertices=[Vector(p) for p in points]
            surface=BVHTree.FromPolygons(vertices,[list(poly.vertices) for poly in data.polygons])
            nearest=KDTree(len(vertices))
            for i,p in enumerate(vertices):nearest.insert(p,i)
            nearest.balance()
        obj.parent=rig
        modifier=obj.modifiers.new("Skin","ARMATURE")
        modifier.object=rig
        meshes.append(obj)
    # Derivada do top de alça existente. A borda inferior fica abaixo do busto.
    upper = next(part for part in meshes if part.name == "Blusa")
    bra = upper.copy()
    bra.data = upper.data.copy()
    bra.name = "Sutia"
    model = bmesh.new()
    model.from_mesh(bra.data)
    bmesh.ops.bisect_plane(model, geom=[*model.verts,*model.edges,*model.faces],
                           plane_co=(0,0,1.115), plane_no=(0,0,1), clear_inner=True, dist=1e-6)
    for v in model.verts:
        v.co.x *= .992
        v.co.y = .02+(v.co.y-.02)*.992
    model.to_mesh(bra.data)
    model.free()
    scene.collection.objects.link(bra)
    meshes.append(bra)
    target = bpy.data.scenes.new("BUBUROSTO_Jogo")
    for obj in [rig,*meshes]:target.collection.objects.link(obj)
    blend_path.parent.mkdir(parents=True,exist_ok=True)
    glb_path.parent.mkdir(parents=True,exist_ok=True)
    bpy.data.libraries.write(str(blend_path),{target},compress=True,path_remap="NONE")
    bpy.context.window.scene=target
    bpy.ops.object.select_all(action="SELECT")
    bpy.context.view_layer.objects.active=rig
    bpy.ops.export_scene.gltf(filepath=str(glb_path),export_format="GLB",use_selection=True,use_active_scene=True,export_animations=False,
                              export_skins=True,export_influence_nb=8,export_morph=True,export_morph_normal=False,
                              export_try_sparse_sk=True,export_try_omit_sparse_sk=False,export_yup=True)
    # Grave a derivada como projeto Blender normal, com workspace editável.
    bpy.ops.wm.open_mainfile(filepath=str(blend_path), use_scripts=False)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(blend_path), compress=True)
    temporary.cleanup()
    print("BUBUROSTO",len(bones),"ossos",len(meshes),"malhas",dict(stats),"origem",list(offset))

if __name__ == "__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("source",type=Path)
    parser.add_argument("blend",type=Path)
    parser.add_argument("glb",type=Path)
    parser.add_argument("--textures",type=Path,help="Diretório de imagens externas originais, se disponível.")
    args=parser.parse_args(sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:])
    prepare(args.source.resolve(),args.blend.resolve(),args.glb.resolve(),args.textures)
