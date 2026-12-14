"""Escritor/leitor glTF 2.0 mínimo (JSON + .bin + PNG) e perfis de exportador/importador SIMULADOS.

Os comportamentos de perda do exportador são MODELADOS a partir de relatos públicos (shader não-PBR
vira material padrão; slot sem triângulos não é escrito; opção de exportar morph/normal desligada).
Não são medições do exportador do Godot 4.7.2."""
import json, os, struct
import numpy as np, cv2
from core import (normalize, face_normals, quant_normal_oct, quant_pos_aabb, quant_normal_snorm)

FLOAT, USHORT, UINT = 5126, 5123, 5125


class Scene:
    """Cena-fonte por canto de triângulo (T,3,K)."""
    def __init__(self, pos, nrm, uv, joints, weights, morph_dpos, morph_dnrm, face_mat, materials,
                 skeleton, morph_names=("respira",)):
        self.pos, self.nrm, self.uv = pos, nrm, uv
        self.joints, self.weights = joints, weights
        self.morph_dpos, self.morph_dnrm = morph_dpos, morph_dnrm
        self.face_mat = face_mat
        self.materials = materials          # [{name, kind: shader|standard|baked, color, texture(uint8 RGBA)}]
        self.skeleton = skeleton
        self.morph_names = list(morph_names)

    def order(self):
        return np.argsort(self.face_mat, kind="stable")


def _weld(cols):
    flat = np.concatenate([c.reshape(len(c), -1).astype(np.float64) for c in cols], 1)
    uniq, inv = np.unique(flat, axis=0, return_inverse=True)
    return uniq, inv.ravel()


class _Buf:
    def __init__(self):
        self.data = bytearray(); self.views = []; self.accessors = []

    def add(self, arr, ctype, typ, target=None, minmax=False):
        arr = np.ascontiguousarray(arr)
        while len(self.data) % 4:
            self.data += b"\0"
        off = len(self.data)
        self.data += arr.tobytes()
        v = {"buffer": 0, "byteOffset": off, "byteLength": arr.nbytes}
        if target:
            v["target"] = target
        self.views.append(v)
        acc = {"bufferView": len(self.views) - 1, "componentType": ctype,
               "count": int(arr.shape[0]), "type": typ}
        if minmax:
            acc["min"] = arr.min(0).tolist(); acc["max"] = arr.max(0).tolist()
        self.accessors.append(acc)
        return len(self.accessors) - 1


def export(scene, path, export_normals=True, export_morphs=True, bake_shaders=True):
    """Escreve path (.gltf) + .bin + PNGs. Retorna relatório do que o exportador descartou."""
    d = os.path.dirname(path); base = os.path.splitext(os.path.basename(path))[0]
    buf = _Buf()
    gl = {"asset": {"version": "2.0", "generator": "mesh_delivery_sandbox-sim"},
          "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [], "meshes": [], "materials": [],
          "images": [], "textures": [], "samplers": [{"magFilter": 9729, "minFilter": 9987}]}
    dropped = []
    mat_index = {}
    used = sorted(set(scene.face_mat.tolist()))
    for mi, mat in enumerate(scene.materials):
        if mi not in used:
            dropped.append(("material", mat["name"], "slot sem triângulos não é escrito"))
            continue
        if mat["kind"] == "shader" and not (bake_shaders and mat.get("texture") is not None):
            dropped.append(("material", mat["name"], "shader procedural não conversível -> material padrão"))
            continue
        m = {"name": mat["name"], "pbrMetallicRoughness": {"metallicFactor": 0.0, "roughnessFactor": 0.9}}
        if mat.get("texture") is not None:
            img = os.path.join(d, f"{base}_{mat['tex_name']}.png")
            if not any(im["uri"] == os.path.basename(img) for im in gl["images"]):
                cv2.imwrite(img, cv2.cvtColor(mat["texture"], cv2.COLOR_RGBA2BGRA))
                gl["images"].append({"uri": os.path.basename(img)})
                gl["textures"].append({"sampler": 0, "source": len(gl["images"]) - 1})
            ti = [i for i, im in enumerate(gl["images"]) if im["uri"] == os.path.basename(img)][0]
            m["pbrMetallicRoughness"]["baseColorTexture"] = {"index": ti}
        else:
            m["pbrMetallicRoughness"]["baseColorFactor"] = list(map(float, mat["color"])) + [1.0]
        mat_index[mi] = len(gl["materials"]); gl["materials"].append(m)
    prims = []
    for mi in used:
        sel = np.where(scene.face_mat == mi)[0]
        cols = [scene.pos[sel], scene.uv[sel], scene.joints[sel], scene.weights[sel],
                scene.morph_dpos[sel]]
        if export_normals:
            cols.insert(1, scene.nrm[sel])
            cols.append(scene.morph_dnrm[sel])
        T = len(sel)
        flat = [c.reshape(T * 3, -1) for c in cols]
        uniq, inv = _weld(flat)
        sizes = [f.shape[1] for f in flat]; offs = np.cumsum([0] + sizes)
        part = [uniq[:, offs[i]:offs[i + 1]] for i in range(len(sizes))]
        k = 0
        P = part[k].astype(np.float32); k += 1
        N = None
        if export_normals:
            N = normalize(part[k]).astype(np.float32); k += 1
        UV = part[k].astype(np.float32); k += 1
        J = part[k].astype(np.uint16); k += 1
        W = part[k].astype(np.float32); k += 1
        DP = part[k].astype(np.float32); k += 1
        DN = part[k].astype(np.float32) if export_normals else None
        attrs = {"POSITION": buf.add(P, FLOAT, "VEC3", 34962, True),
                 "TEXCOORD_0": buf.add(UV, FLOAT, "VEC2", 34962),
                 "JOINTS_0": buf.add(J, USHORT, "VEC4", 34962),
                 "WEIGHTS_0": buf.add(W, FLOAT, "VEC4", 34962)}
        if N is not None:
            attrs["NORMAL"] = buf.add(N, FLOAT, "VEC3", 34962)
        prim = {"attributes": attrs, "indices": buf.add(inv.astype(np.uint32), UINT, "SCALAR", 34963)}
        if mi in mat_index:
            prim["material"] = mat_index[mi]
        if export_morphs:
            t = {"POSITION": buf.add(DP, FLOAT, "VEC3", 34962, True)}
            if DN is not None:
                t["NORMAL"] = buf.add(DN, FLOAT, "VEC3", 34962)
            prim["targets"] = [t]
        prims.append(prim)
    if not export_morphs:
        dropped.append(("morph", scene.morph_names[0], "exportação de morphs desligada"))
    if not export_normals:
        dropped.append(("atributo", "NORMAL", "normais customizadas não exportadas"))
    mesh = {"name": "Torso", "primitives": prims}
    if export_morphs:
        mesh["weights"] = [0.0]; mesh["extras"] = {"targetNames": scene.morph_names}
    gl["meshes"].append(mesh)
    # esqueleto
    skel = scene.skeleton
    nb = len(skel)
    gl["nodes"].append({"name": "Torso", "mesh": 0, "skin": 0})
    joint_nodes = []
    for i, (name, parent, rest) in enumerate(skel):
        t = rest - (skel[parent][2] if parent >= 0 else 0)
        gl["nodes"].append({"name": name, "translation": list(map(float, t))})
        joint_nodes.append(len(gl["nodes"]) - 1)
    for i, (name, parent, rest) in enumerate(skel):
        kids = [joint_nodes[j] for j, s in enumerate(skel) if s[1] == i]
        if kids:
            gl["nodes"][joint_nodes[i]]["children"] = kids
    roots = [joint_nodes[i] for i, s in enumerate(skel) if s[1] < 0]
    gl["scenes"][0]["nodes"] = [0] + roots
    ibm = np.stack([np.array([[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, 0], [-r[0], -r[1], -r[2], 1]],
                             np.float32) for _, _, r in skel]).reshape(nb, 16)
    gl["skins"] = [{"joints": joint_nodes, "inverseBindMatrices": buf.add(ibm, FLOAT, "MAT4")}]
    binname = base + ".bin"
    with open(os.path.join(d, binname), "wb") as f:
        f.write(buf.data)
    gl["buffers"] = [{"uri": binname, "byteLength": len(buf.data)}]
    gl["bufferViews"] = buf.views; gl["accessors"] = buf.accessors
    for k in ("images", "textures"):
        if not gl[k]:
            del gl[k]
    with open(path, "w") as f:
        json.dump(gl, f)
    return {"dropped": dropped}


_NP = {FLOAT: np.float32, USHORT: np.uint16, UINT: np.uint32}
_NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def load(path, compress=False, normal_mode="oct16"):
    """Lê o glTF. compress=True simula a compressão de atributos do importador (posição 16 bits
    no AABB, normal octaédrica 16 bits). Sem NORMAL -> normais planas (regra da especificação)."""
    d = os.path.dirname(path)
    gl = json.load(open(path))
    data = open(os.path.join(d, gl["buffers"][0]["uri"]), "rb").read()

    def acc(i):
        a = gl["accessors"][i]; v = gl["bufferViews"][a["bufferView"]]
        n = a["count"] * _NC[a["type"]]
        arr = np.frombuffer(data, _NP[a["componentType"]], n, v["byteOffset"])
        return arr.reshape(a["count"], _NC[a["type"]]).astype(np.float64)

    mats = gl.get("materials", [])
    textures = {}
    out = {"primitives": [], "materials": [m["name"] for m in mats], "morphs": [], "bones": [],
           "normals_generated": False}
    mesh = gl["meshes"][0]
    out["morphs"] = list(mesh.get("extras", {}).get("targetNames", [])) if mesh["primitives"][0].get("targets") else []
    for p in mesh["primitives"]:
        idx = acc(p["indices"]).astype(int).reshape(-1, 3)
        P = acc(p["attributes"]["POSITION"])
        UV = acc(p["attributes"]["TEXCOORD_0"])
        J = acc(p["attributes"]["JOINTS_0"]).astype(int)
        W = acc(p["attributes"]["WEIGHTS_0"])
        if "NORMAL" in p["attributes"]:
            N = acc(p["attributes"]["NORMAL"])
            Nc = N[idx]
        else:
            fn = face_normals(P, idx)
            Nc = np.repeat(fn[:, None], 3, 1)
            out["normals_generated"] = True
        if compress:
            P = quant_pos_aabb(P, 16)
            Nc = quant_normal_oct(Nc, 16) if normal_mode == "oct16" else quant_normal_snorm(Nc, 8)
        elif normal_mode == "snorm8":
            Nc = quant_normal_snorm(Nc, 8)
        prim = {"pos": P[idx], "nrm": Nc, "uv": UV[idx], "joints": J[idx], "weights": W[idx]}
        if p.get("targets"):
            prim["morph_dpos"] = acc(p["targets"][0]["POSITION"])[idx]
        mi = p.get("material")
        prim["material"] = mats[mi]["name"] if mi is not None else None
        tex = None
        if mi is not None:
            bct = mats[mi]["pbrMetallicRoughness"].get("baseColorTexture")
            if bct is not None:
                img = gl["images"][gl["textures"][bct["index"]]["source"]]["uri"]
                if img not in textures:
                    textures[img] = cv2.cvtColor(cv2.imread(os.path.join(d, img), cv2.IMREAD_UNCHANGED),
                                                 cv2.COLOR_BGRA2RGBA)
                tex = textures[img]
            else:
                prim["color"] = mats[mi]["pbrMetallicRoughness"].get("baseColorFactor", [1, 1, 1, 1])[:3]
        else:
            prim["color"] = [0.8, 0.8, 0.8]   # material padrão
        prim["texture"] = tex
        out["primitives"].append(prim)
    skin = gl.get("skins", [{}])[0]
    out["bones"] = [gl["nodes"][j]["name"] for j in skin.get("joints", [])]
    # repouso mundial dos ossos a partir das IBM
    if skin:
        ibm = acc(skin["inverseBindMatrices"]).reshape(-1, 4, 4)
        out["bone_rest"] = [-m[3, :3] for m in ibm]
    return out


def concat(imp, key):
    return np.concatenate([p[key] for p in imp["primitives"]], 0)
