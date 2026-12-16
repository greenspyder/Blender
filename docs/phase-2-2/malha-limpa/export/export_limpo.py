#!/usr/bin/env python3
"""Export limpo v0 da Hibana a partir de hibana_base.blend (somente leitura).

Uso:
  blender -b hibana_base.blend --python export_limpo.py -- \
      --out hibana_limpa.glb \
      --reference <hibana.glb atual, sha 799d8380...> \
      [--validacao validacao.json]

Decisoes medidas (2026-12-15, ver RELATORIO.md):
- Malha: forma autorada por objeto, medida contra as posicoes reais dos
  vertices do GLB atual (min/max dos accessors dele estao obsoletos) e
  contra o viewport da fonte: body.010/body.011/dress.001 avaliados com
  rig.002 em pose_position=REST; body.006/body.009/hair.front.004/005/
  head.002/003 avaliados na pose kat.001 frame 2 (proporcoes da cabeca/
  cabelo/sapatos/colarinha vivem na pose: escala do osso head ~1.9 +
  Lattice; em REST a cabeca tem metade da largura). Modificadores de
  viewport aplicados deterministicamente (Mirror/Subdiv nivel viewport --
  cabelo nivel 2, nao o 3 de render: tris do GLB atual conferem --/
  Lattice/Solidify; Armature identidade no REST, deformando na pose).
  Sem COLOR_0, sem corretivos, sem patch H16: forma fonte pura.
- Juntas/rest: o GLB atual tem juntas na pose kat.001 frame 2 (posicoes
  conferidas <1e-6 m contra a fonte) com a conversao de eixo do exportador
  historico; os dicts de pose do jogo assumem esse rest. Reconstruir a
  conversao por decomposicao polar difere ate 9,9 graus nos helpers com
  shear (pelvis/breast, escala nao-uniforme dos pais). Por isso nome, ordem,
  hierarquia, TRS local e inverse binds das 927 juntas sao herdados do GLB
  de referencia (validado contra a pose da fonte neste script), e so a
  malha/materiais/pesos vem limpos da fonte. Sem --reference, usa
  decomposicao polar da pose frame 2 (desvio registrado).
- Pesos: grupos da fonte que sao ossos do rig.002, top-4, renormalizados.
  Grupos nao-osso ('1', 'butt.l', 'flat'...) descartados como no exportador.
  Cabelo frontal nao tem peso de osso do rig (rig proprio hair_rig.001,
  fora das 927 juntas): pesos transferidos do vertice mais proximo da
  head.002 avaliada (mesmo regime spine.005/.006 do GLB atual).
- Materiais: ShaderToRGB/rampas nao exportam para glTF e bake de textura e
  inviavel (Eevee nao baka; Cycles nao suporta ShaderToRGB; UVs fora de
  [0,1] e degeneradas no cabelo; eye.webp vazia). Cor plana medida do
  primeiro no RGB de cada material usado -- o mesmo valor que o GLB atual
  carrega em baseColorFactor. Roughness 0.72/metallic 0/doubleSided como
  no GLB atual. Olhos/cilios/boca/dentes/lingua/labios sao prims proprias.
- Ausentes na fonte base (nao inventados, nao copiados do GLB velho):
  hair.back.001, panties.001, morphs de roupa (body.010/panties).
"""
import argparse
import hashlib
import json
import math
import os
import struct
import sys

import bpy
from mathutils import Vector
from mathutils.kdtree import KDTree

OBJECTS = [
    "body.006", "body.009", "body.010", "body.011", "dress.001",
    "hair.front.004", "hair.front.005", "head.002", "head.003",
]
# forma autorada na pose kat.001 frame 2 (medido, ver docstring)
POSE_OBJECTS = {"body.006", "body.009", "hair.front.004", "hair.front.005",
                "head.002", "head.003"}
RIG = "rig.002"
POSE_FRAME = 2  # kat.001 frame 2 = rest historico das juntas


def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    p = argparse.ArgumentParser()
    p.add_argument("--out", required=True)
    p.add_argument("--reference", default=None)
    p.add_argument("--validacao", default=None)
    return p.parse_args(argv)


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def read_glb(path):
    data = open(path, "rb").read()
    assert data[:4] == b"glTF", "referencia nao e GLB"
    ln = struct.unpack("<I", data[12:16])[0]
    gltf = json.loads(data[20:20 + ln])
    off = 20 + ln
    bln = struct.unpack("<I", data[off:off + 4])[0]
    return gltf, data[off + 8:off + 8 + bln]


def accessor_data(gltf, buf, idx):
    a = gltf["accessors"][idx]
    bv = gltf["bufferViews"][a["bufferView"]]
    comp = {5126: "f", 5123: "H", 5125: "I", 5121: "B"}[a["componentType"]]
    ncomp = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}[a["type"]]
    start = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    fmt = "<" + comp * (a["count"] * ncomp)
    flat = struct.unpack_from(fmt, buf, start)
    return [flat[i:i + ncomp] for i in range(0, len(flat), ncomp)]


def mat_from_trs(t, q, s):
    x, y, z, w = q
    r = [
        [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
        [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
        [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)],
    ]
    m = [[r[i][j] * s[j] for j in range(3)] + [t[i]] for i in range(3)]
    m.append([0.0, 0.0, 0.0, 1.0])
    return m


def mat_mul(a, b):
    return [[sum(a[i][k] * b[k][j] for k in range(4)) for j in range(4)]
            for i in range(4)]


def quat_from_mat3(r):
    tr = r[0][0] + r[1][1] + r[2][2]
    if tr > 0:
        s = math.sqrt(tr + 1.0) * 2
        w, x, y, z = 0.25 * s, (r[2][1] - r[1][2]) / s, (r[0][2] - r[2][0]) / s, (r[1][0] - r[0][1]) / s
    elif r[0][0] > r[1][1] and r[0][0] > r[2][2]:
        s = math.sqrt(1.0 + r[0][0] - r[1][1] - r[2][2]) * 2
        w, x, y, z = (r[2][1] - r[1][2]) / s, 0.25 * s, (r[0][1] + r[1][0]) / s, (r[0][2] + r[2][0]) / s
    elif r[1][1] > r[2][2]:
        s = math.sqrt(1.0 + r[1][1] - r[0][0] - r[2][2]) * 2
        w, x, y, z = (r[0][2] - r[2][0]) / s, (r[0][1] + r[1][0]) / s, 0.25 * s, (r[1][2] + r[2][1]) / s
    else:
        s = math.sqrt(1.0 + r[2][2] - r[0][0] - r[1][1]) * 2
        w, x, y, z = (r[1][0] - r[0][1]) / s, (r[0][2] + r[2][0]) / s, (r[1][2] + r[2][1]) / s, 0.25 * s
    n = math.sqrt(w * w + x * x + y * y + z * z)
    return [x / n, y / n, z / n, w / n]


def blender_to_gltf(v):
    return (v[0], v[2], -v[1])


# ---------------------------------------------------------------- juntas
def joints_from_reference(ref_path, rig):
    gltf, buf = read_glb(ref_path)
    skin = gltf["skins"][0]
    joint_nodes = skin["joints"]
    names = [gltf["nodes"][j]["name"] for j in joint_nodes]
    bone_names = {b.name for b in rig.data.bones}
    assert set(names) == bone_names, (
        f"juntas referencia != ossos fonte: {set(names) ^ bone_names}")
    assert len(names) == 927
    index = {n: i for i, n in enumerate(names)}
    node_to_name = {j: names[i] for i, j in enumerate(joint_nodes)}
    joints = []
    for i, node_idx in enumerate(joint_nodes):
        node = gltf["nodes"][node_idx]
        children = [index[node_to_name[c]] for c in node.get("children", [])
                    if c in node_to_name]
        joints.append({
            "name": names[i],
            "translation": node.get("translation", [0.0, 0.0, 0.0]),
            "rotation": node.get("rotation", [0.0, 0.0, 0.0, 1.0]),
            "scale": [1.0, 1.0, 1.0],
            "children": children,
        })
    ibm = accessor_data(gltf, buf, skin["inverseBindMatrices"])
    return names, joints, [list(m) for m in ibm]


def joints_from_pose(rig):
    """Fallback sem referencia: polar da pose frame 2 @ Rx(-90)."""
    names = [b.name for b in rig.data.bones]
    index = {n: i for i, n in enumerate(names)}
    globals_g = {}
    for b in rig.data.bones:
        pb = rig.pose.bones[b.name]
        g = rig.matrix_world @ pb.matrix
        # polar via quaternion da decomposicao (aproximacao documentada)
        loc, quat, _scale = g.decompose()
        r_blender = quat.to_matrix()
        # converte eixos e aplica correcao de osso Rx(-90) em espaco glTF
        rows = [[r_blender[i][j] for j in range(3)] for i in range(3)]
        c = [[1, 0, 0], [0, 0, 1], [0, -1, 0]]
        def mm(a, bb):
            return [[sum(a[i][k] * bb[k][j] for k in range(3)) for j in range(3)]
                    for i in range(3)]
        ct = [[c[j][i] for j in range(3)] for i in range(3)]
        r = mm(mm(c, rows), ct)
        r = mm(r, c)  # K = Rx(-90) = C
        m = [row[:] + [blender_to_gltf(loc)[i]] for i, row in enumerate(r)]
        m.append([0, 0, 0, 1])
        globals_g[b.name] = m
    joints = []
    for b in rig.data.bones:
        g = globals_g[b.name]
        if b.parent:
            pg = globals_g[b.parent.name]
            # inversa de rigida
            inv = [[pg[j][i] for j in range(3)] +
                   [-sum(pg[k][i] * pg[k][3] for k in range(3))] for i in range(3)]
            inv.append([0, 0, 0, 1])
            local = mat_mul(inv, g)
        else:
            local = g
        joints.append({
            "name": b.name,
            "translation": [local[i][3] for i in range(3)],
            "rotation": quat_from_mat3([row[:3] for row in local[:3]]),
            "scale": [1.0, 1.0, 1.0],
            "children": [index[ch.name] for ch in b.children],
        })
    ibm = []
    for n in names:
        g = globals_g[n]
        inv = [[g[j][i] for j in range(3)] +
               [-sum(g[k][i] * g[k][3] for k in range(3))] for i in range(3)]
        ibm.append([inv[j][i] for i in range(4) for j in range(3)] +
                   [0.0, 0.0, 0.0, 1.0])
        # coluna-major completo:
        full = inv + [[0.0, 0.0, 0.0, 1.0]]
        ibm[-1] = [full[j][i] for i in range(4) for j in range(4)]
    return names, joints, ibm


def joint_globals(joints):
    parents = {}
    for i, j in enumerate(joints):
        for c in j["children"]:
            parents[c] = i
    globals_g = [None] * len(joints)

    def compute(i):
        if globals_g[i] is not None:
            return globals_g[i]
        local = mat_from_trs(joints[i]["translation"], joints[i]["rotation"],
                             joints[i]["scale"])
        p = parents.get(i)
        globals_g[i] = mat_mul(compute(p), local) if p is not None else local
        return globals_g[i]

    for i in range(len(joints)):
        compute(i)
    return globals_g, parents


# ---------------------------------------------------------------- malha
def material_color(mat):
    """Cor plana medida: primeiro no RGB do grafo (valor do GLB atual)."""
    if mat is None or not mat.use_nodes:
        return [0.8, 0.8, 0.8, 1.0], "sem nodes: diffuse padrao"
    for node in mat.node_tree.nodes:
        if node.type == "RGB":
            c = node.outputs[0].default_value
            return [c[0], c[1], c[2], c[3]], f"no RGB '{node.name}'"
    return list(mat.diffuse_color), "diffuse_color (sem no RGB)"


def evaluated_object(name):
    ob = bpy.data.objects[name]
    # modificadores como no viewport da fonte (show_viewport=False fora:
    # Smooth/Mask/subdiv extra do dress); subdiv no nivel de viewport
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    eo = ob.evaluated_get(dg)
    em = eo.to_mesh()
    em.calc_loop_triangles()
    em.calc_normals_split()
    return ob, eo, em


def vertex_weights(ob, em, joint_index):
    """Top-4 pesos de osso renormalizados por vertice avaliado."""
    group_names = [g.name for g in ob.vertex_groups]
    out = []
    for v in em.vertices:
        cand = [(g.weight, joint_index[group_names[g.group]])
                for g in v.groups
                if group_names[g.group] in joint_index and g.weight > 0.0]
        cand.sort(reverse=True)
        cand = cand[:4]
        total = sum(w for w, _ in cand)
        if total <= 0.0:
            out.append(None)
        else:
            joints = [j for _, j in cand] + [0] * (4 - len(cand))
            weights = [w / total for w, _ in cand] + [0.0] * (4 - len(cand))
            out.append((joints, weights))
    return out


def build_mesh(name, joint_index, materials, material_index, head_transfer):
    ob, eo, em = evaluated_object(name)
    mw = eo.matrix_world
    normal_mat = mw.to_3x3().inverted().transposed()
    positions = [blender_to_gltf(mw @ v.co) for v in em.vertices]
    weights = vertex_weights(ob, em, joint_index)
    sem_peso = sum(1 for w in weights if w is None)
    if sem_peso:
        assert head_transfer is not None, f"{name}: vertices sem peso e sem transferencia"
        kd, head_weights = head_transfer
        for i, w in enumerate(weights):
            if w is None:
                _co, idx, _dist = kd.find(mw @ em.vertices[i].co)
                weights[i] = head_weights[idx]
    uv_layers = [em.uv_layers[i].data for i in range(min(2, len(em.uv_layers)))]
    # prims por material usado, na ordem dos slots
    tris_by_slot = {}
    for tri in em.loop_triangles:
        tris_by_slot.setdefault(tri.material_index, []).append(tri)
    prims = []
    for slot in sorted(tris_by_slot):
        mat = em.materials[slot] if slot < len(em.materials) else None
        mat_name = mat.name if mat else "sem_material"
        if mat_name not in material_index:
            color, fonte = material_color(mat)
            material_index[mat_name] = len(materials)
            materials.append({
                "name": mat_name,
                "doubleSided": True,
                "pbrMetallicRoughness": {
                    "baseColorFactor": color,
                    "metallicFactor": 0.0,
                    "roughnessFactor": 0.72,
                },
                "extensions": {"KHR_materials_specular": {"specularFactor": 0.8}},
                "_fonte_cor": fonte,
            })
        dedup = {}
        verts = []  # (pos, normal, uv0, uv1, joints, weights)
        indices = []
        for tri in tris_by_slot[slot]:
            for loop_idx in tri.loops:
                loop = em.loops[loop_idx]
                vi = loop.vertex_index
                n = normal_mat @ loop.normal
                n.normalize()
                normal = blender_to_gltf(n)
                uv0 = tuple(uv_layers[0][loop_idx].uv) if uv_layers else (0.0, 0.0)
                uv1 = tuple(uv_layers[1][loop_idx].uv) if len(uv_layers) > 1 else uv0
                key = (vi, tuple(round(x, 6) for x in normal),
                       tuple(round(x, 6) for x in uv0),
                       tuple(round(x, 6) for x in uv1))
                idx = dedup.get(key)
                if idx is None:
                    idx = len(verts)
                    dedup[key] = idx
                    j, w = weights[vi]
                    verts.append((positions[vi], normal, uv0, uv1, j, w))
                indices.append(idx)
        prims.append({"material": material_index[mat_name],
                      "material_name": mat_name,
                      "verts": verts, "indices": indices})
    info = {
        "objeto": name,
        "verts_avaliados": len(em.vertices),
        "tris": len(em.loop_triangles),
        "vertices_sem_peso_osso": sem_peso,
        "aabb_min": [min(p[i] for p in positions) for i in range(3)],
        "aabb_max": [max(p[i] for p in positions) for i in range(3)],
        "prims": [{"material": p["material_name"], "verts": len(p["verts"]),
                   "tris": len(p["indices"]) // 3} for p in prims],
    }
    eo.to_mesh_clear()
    return prims, info


# ---------------------------------------------------------------- GLB
class BufferBuilder:
    def __init__(self):
        self.data = bytearray()
        self.views = []
        self.accessors = []

    def add(self, flat, comp_type, acc_type, minmax=False):
        fmt = {5126: "f", 5123: "H", 5125: "I"}[comp_type]
        raw = struct.pack("<" + fmt * len(flat), *flat)
        while len(self.data) % 4:
            self.data.append(0)
        offset = len(self.data)
        self.data.extend(raw)
        self.views.append({"buffer": 0, "byteOffset": offset,
                           "byteLength": len(raw)})
        ncomp = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}[acc_type]
        acc = {"bufferView": len(self.views) - 1, "componentType": comp_type,
               "count": len(flat) // ncomp, "type": acc_type}
        if minmax:
            acc["min"] = [min(flat[i::ncomp]) for i in range(ncomp)]
            acc["max"] = [max(flat[i::ncomp]) for i in range(ncomp)]
        self.accessors.append(acc)
        return len(self.accessors) - 1


def main():
    args = parse_args()
    blend_path = bpy.data.filepath
    blend_sha = sha256(blend_path)
    rig = bpy.data.objects[RIG]
    scene = bpy.context.scene
    scene.frame_set(POSE_FRAME)
    bpy.context.view_layer.update()
    # posicoes da pose (para validar as juntas herdadas)
    pose_heads = {}
    for b in rig.data.bones:
        head = rig.matrix_world @ rig.pose.bones[b.name].head
        pose_heads[b.name] = blender_to_gltf(head)

    if args.reference:
        joint_names, joints, ibm = joints_from_reference(args.reference, rig)
        rest_fonte = f"herdado do GLB de referencia {os.path.basename(args.reference)} sha256 {sha256(args.reference)}"
    else:
        joint_names, joints, ibm = joints_from_pose(rig)
        rest_fonte = "decomposicao da pose kat.001 frame 2 (sem referencia)"
    joint_index = {n: i for i, n in enumerate(joint_names)}
    globals_g, parents = joint_globals(joints)
    pos_err = max(
        math.dist([globals_g[i][r][3] for r in range(3)],
                  pose_heads[joint_names[i]])
        for i in range(len(joints)))

    # transferencia de pesos do cabelo a partir da cabeca avaliada na pose
    head_ob, head_eo, head_em = evaluated_object("head.002")
    head_weights = vertex_weights(head_ob, head_em, joint_index)
    kd = KDTree(len(head_em.vertices))
    for i, v in enumerate(head_em.vertices):
        kd.insert(head_eo.matrix_world @ v.co, i)
    kd.balance()
    head_transfer = (kd, head_weights)
    head_eo.to_mesh_clear()

    materials, material_index = [], {}
    meshes, mesh_infos = [], []
    buf = BufferBuilder()
    prims_by_name = {}
    infos_by_name = {}
    for name in OBJECTS:  # pose primeiro (rig ainda em POSE frame 2)
        if name in POSE_OBJECTS:
            prims_by_name[name], infos_by_name[name] = build_mesh(
                name, joint_index, materials, material_index, head_transfer)
            infos_by_name[name]["forma"] = "pose kat.001 frame 2"
    rig.data.pose_position = "REST"
    bpy.context.view_layer.update()
    for name in OBJECTS:
        if name not in POSE_OBJECTS:
            prims_by_name[name], infos_by_name[name] = build_mesh(
                name, joint_index, materials, material_index, head_transfer)
            infos_by_name[name]["forma"] = "rest (pose_position=REST)"
    for name in OBJECTS:
        prims, info = prims_by_name[name], infos_by_name[name]
        mesh_infos.append(info)
        gltf_prims = []
        for prim in prims:
            verts = prim["verts"]
            pos = [c for v in verts for c in v[0]]
            nor = [c for v in verts for c in v[1]]
            uv0 = [c for v in verts for c in v[2]]
            uv1 = [c for v in verts for c in v[3]]
            jnt = [c for v in verts for c in v[4]]
            wgt = [c for v in verts for c in v[5]]
            idx = prim["indices"]
            gltf_prims.append({
                "attributes": {
                    "POSITION": buf.add(pos, 5126, "VEC3", minmax=True),
                    "NORMAL": buf.add(nor, 5126, "VEC3"),
                    "TEXCOORD_0": buf.add(uv0, 5126, "VEC2"),
                    "TEXCOORD_1": buf.add(uv1, 5126, "VEC2"),
                    "JOINTS_0": buf.add(jnt, 5123, "VEC4"),
                    "WEIGHTS_0": buf.add(wgt, 5126, "VEC4"),
                },
                "indices": buf.add(idx, 5125 if len(verts) > 65535 else 5123,
                                   "SCALAR"),
                "material": prim["material"],
            })
        meshes.append({"name": bpy.data.objects[name].data.name,
                       "primitives": gltf_prims})

    ibm_flat = [c for m in ibm for c in m]
    ibm_acc = buf.add(ibm_flat, 5126, "MAT4")

    nodes = []
    for j in joints:
        node = {"name": j["name"], "translation": j["translation"],
                "rotation": j["rotation"], "scale": [1, 1, 1]}
        if j["children"]:
            node["children"] = j["children"]
        nodes.append(node)
    mesh_node_start = len(nodes)
    for i, name in enumerate(OBJECTS):
        nodes.append({"name": name, "mesh": i, "skin": 0})
    root_joints = [i for i in range(len(joints)) if i not in parents]
    root_idx = len(nodes)
    nodes.append({
        "name": "ArmatureHibana",
        "children": root_joints + [mesh_node_start + i
                                   for i in range(len(OBJECTS))],
    })

    for m in materials:
        m.pop("_fonte_cor", None)
    gltf = {
        "asset": {
            "version": "2.0",
            "generator": "export_limpo.py (Blender %s)" % bpy.app.version_string,
            "extras": {
                "fonte_blend": os.path.basename(blend_path),
                "fonte_blend_sha256": blend_sha,
                "rest_juntas": rest_fonte,
                "malha": "forma autorada por objeto: body/coat/dress em REST, head/hair/shoes/collar na pose kat.001 frame 2; modificadores viewport, subdiv nivel viewport",
                "ausentes_na_fonte": ["hair.back.001", "panties.001",
                                      "morphs de roupa"],
            },
        },
        "scene": 0,
        "scenes": [{"name": "chars", "nodes": [root_idx]}],
        "nodes": nodes,
        "meshes": meshes,
        "materials": materials,
        "skins": [{"joints": list(range(len(joints))),
                   "inverseBindMatrices": ibm_acc}],
        "accessors": buf.accessors,
        "bufferViews": buf.views,
        "buffers": [{"byteLength": len(buf.data)}],
        "extensionsUsed": ["KHR_materials_specular"],
    }
    json_raw = json.dumps(gltf, separators=(",", ":")).encode()
    json_raw += b" " * ((4 - len(json_raw) % 4) % 4)
    bin_raw = bytes(buf.data)
    bin_raw += b"\x00" * ((4 - len(bin_raw) % 4) % 4)
    total = 12 + 8 + len(json_raw) + 8 + len(bin_raw)
    with open(args.out, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, total))
        f.write(struct.pack("<II", len(json_raw), 0x4E4F534A))
        f.write(json_raw)
        f.write(struct.pack("<II", len(bin_raw), 0x004E4942))
        f.write(bin_raw)

    report = {
        "blend": blend_path,
        "blend_sha256": blend_sha,
        "blender": bpy.app.version_string,
        "saida": os.path.abspath(args.out),
        "saida_sha256": sha256(args.out),
        "saida_bytes": os.path.getsize(args.out),
        "rest_juntas": rest_fonte,
        "juntas": len(joints),
        "erro_max_pos_junta_vs_pose_frame2_m": pos_err,
        "meshes": mesh_infos,
        "materiais": [m["name"] for m in materials],
    }
    print("EXPORT_LIMPO_OK", json.dumps(report, indent=1))
    if args.validacao:
        with open(args.validacao, "w") as f:
            json.dump(report, f, indent=1, ensure_ascii=False)


if __name__ == "__main__":
    main()
