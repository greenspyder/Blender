#!/usr/bin/env python3
"""Diagnostico + prototipos de reparo do rosto (scratch, sem dose presumida).

Causa-raiz medida (GLB a GLB): o pacote cabelo-depois16b perdeu, vs o pacote
rosto-varianteM (L80M60, cum aprovado nao regredido):
 - COLOR_0 (vertex color/blush) da primitiva skin.face do head.002;
 - fator palido skin.face.003.vc (0.911,0.656,0.492) -> tan (0.704,0.467,0.306);
 - material vermelho skin.lips -> cor de pele (boca some no close);
 - skin.001/skin.face.004 tambem escurecidos para o mesmo tan;
 - face mais estreita (meia-largura 73,0 -> 69,5 mm) e boca menor
   (32,5x9,8 -> 27,5x6,2 mm). Olhos: bbox identica nos dois pacotes.
Variantes comparaveis (Lucas decide; nenhuma e "a dose"):
 A_mat      = so reparo de material + COLOR_0 transplantado da M
              (mesma contagem/ordem de vertices: 10741, conferido);
 B_mat_boca = A + labios reescalados ao bbox da M (x1,180, y x1,575 c/ centro);
 C_completa = B + bochecha: skin.face x escalado com falloff suave ate a
              meia-largura da M (olhos/labios/cabelo intocados).
Referencias: proporcoes anime (olhos ~1/2 altura, boca ~1/3 nariz-queixo,
rosto ~5 larguras de olho) - biorust.com/tutorials/face-proportions-anime/ e
animefacelab.com/tutorials/how-to-draw-anime-head-proportions/ ; aqui o alvo
e restaurar o pacote aprovado, nao aplicar regra generica.
"""
import copy, hashlib, json, struct
from pathlib import Path
import numpy as np

BASE = Path(__file__).resolve().parent
SCR = Path.home() / "workspace/scratch"
SRC16 = SCR / "cabelo-depois16-2026-12-14/proj/depois16b.glb"
SRCM = SCR / "rosto-varianteM-2026-12-14/stash_glb/varianteL80M60.glb"

def parse(p):
    d = Path(p).read_bytes()
    ln = struct.unpack("<I", d[12:16])[0]
    g = json.loads(d[20:20+ln])
    off = 20 + ln
    bln = struct.unpack("<I", d[off:off+4])[0]
    binbuf = bytearray(d[off+8:off+8+bln])
    return g, binbuf

def acc_bytes(g, buf, ai):
    a = g["accessors"][ai]; bv = g["bufferViews"][a["bufferView"]]
    s = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    ncomp = {"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4}[a["type"]]
    dt = {5126:"f4",5123:"u2",5125:"u4",5121:"u1"}[a["componentType"]]
    arr = np.frombuffer(bytes(buf[s:s+a["count"]*ncomp*np.dtype(dt).itemsize]), dtype=dt).reshape(a["count"], ncomp).copy()
    return arr, s

def write_glb(g, buf, path):
    js = json.dumps(g, separators=(",", ":")).encode()
    js += b" " * ((4 - len(js) % 4) % 4)
    bb = bytes(buf); bb += b"\x00" * ((4 - len(bb) % 4) % 4)
    total = 12 + 8 + len(js) + 8 + len(bb)
    out = struct.pack("<III", 0x46546C67, 2, total)
    out += struct.pack("<II", len(js), 0x4E4F534A) + js
    out += struct.pack("<II", len(bb), 0x004E4942) + bb
    Path(path).write_bytes(out)
    return hashlib.sha256(out).hexdigest()

gm, bufm = parse(SRCM)
# COLOR_0 da M (head.002 prim0)
prim_m = gm["meshes"][7]["primitives"][0]
assert "COLOR_0" in prim_m["attributes"]
cores, _ = acc_bytes(gm, bufm, prim_m["attributes"]["COLOR_0"])
pos_m, _ = acc_bytes(gm, bufm, prim_m["attributes"]["POSITION"])

metricas = {"diagnostico_pacotes": {}, "variantes": {}}
for nome, path in [("M_L80M60", SRCM), ("cabelo16b", SRC16)]:
    g, buf = parse(path)
    head = g["meshes"][7]["primitives"]
    def bbox(pi):
        a = g["accessors"][head[pi]["attributes"]["POSITION"]]
        return {"min": a["min"], "max": a["max"],
                "largura_mm": round((a["max"][0]-a["min"][0])*1000, 2),
                "altura_mm": round((a["max"][1]-a["min"][1])*1000, 2)}
    metricas["diagnostico_pacotes"][nome] = {
        "skin_face_prim0": bbox(0), "olhos_prim10": bbox(10), "labios_prim8": bbox(8),
        "color_0_skin_face": "COLOR_0" in head[0]["attributes"],
        "materiais": {str(i): {"nome": g["materials"][i].get("name"),
                      "baseColorFactor": g["materials"][i].get("pbrMetallicRoughness", {}).get("baseColorFactor")}
                      for i in (5, 13, 19, 22)},
        "morphs_head": len(head[0].get("targets", [])),
    }

def variante(tag, boca=False, bochecha=False):
    g, buf = parse(SRC16)
    head = g["meshes"][7]["primitives"]
    pos16, _ = acc_bytes(g, buf, head[0]["attributes"]["POSITION"])
    assert len(pos16) == len(cores) == 10741, (len(pos16), len(cores))
    # ordem de vertices compativel? correlacao de y entre pacotes
    corr_y = float(np.corrcoef(pos_m[:,1], pos16[:,1])[0,1])
    # 1) materiais restaurados da M (pele palida + labios vermelhos)
    for i in (5, 13, 19, 22):
        g["materials"][i]["name"] = gm["materials"][i]["name"]
        g["materials"][i]["pbrMetallicRoughness"] = copy.deepcopy(gm["materials"][i]["pbrMetallicRoughness"])
    # 2) COLOR_0 transplantado (append no buffer)
    while len(buf) % 4: buf.append(0)
    off = len(buf); raw = cores.astype("<f4").tobytes() if cores.dtype == np.float32 else cores.tobytes()
    # preserva dtype original da M
    a_m = gm["accessors"][prim_m["attributes"]["COLOR_0"]]
    buf += raw
    g["bufferViews"].append({"buffer": 0, "byteOffset": off, "byteLength": len(raw)})
    g["accessors"].append({"bufferView": len(g["bufferViews"])-1, "componentType": a_m["componentType"],
                           "count": a_m["count"], "type": a_m["type"],
                           "normalized": a_m.get("normalized", False)})
    if not g["accessors"][-1]["normalized"]: del g["accessors"][-1]["normalized"]
    head[0]["attributes"]["COLOR_0"] = len(g["accessors"]) - 1
    g["buffers"][0]["byteLength"] = len(buf)
    disp_max = 0.0
    # 3) boca ao bbox da M
    if boca:
        ai = head[8]["attributes"]["POSITION"]; pos, s = acc_bytes(g, buf, ai)
        orig = pos.copy()
        cx = (pos[:,0].min()+pos[:,0].max())/2; cy_m = 1.63766  # centro M
        cy = (pos[:,1].min()+pos[:,1].max())/2
        pos[:,0] = cx + (pos[:,0]-cx) * (0.032497/0.027537)
        pos[:,1] = cy_m + (pos[:,1]-cy) * (0.009759/0.006202)
        buf[s:s+pos.nbytes] = pos.astype("<f4").tobytes()
        a = g["accessors"][ai]; a["min"] = pos.min(0).tolist(); a["max"] = pos.max(0).tolist()
        disp_max = max(disp_max, float(np.linalg.norm(pos-orig, axis=1).max()))
    # 4) bochecha: alarga skin.face com falloff (nao toca olhos/labios/cabelo)
    if bochecha:
        ai = head[0]["attributes"]["POSITION"]; pos, s = acc_bytes(g, buf, ai)
        orig = pos.copy()
        # peso: maximo na faixa da bochecha (y 1,60-1,68), zero topo/queixo
        y = pos[:,1]
        w = np.clip(1 - np.abs(y-1.64)/0.07, 0, 1); w = w*w*(3-2*w)
        # so frente/laterais (z alto), nao a nuca
        wz = np.clip((pos[:,2]-0.02)/0.06, 0, 1)
        fator = 1 + (0.072996/0.069506 - 1) * w * wz
        pos[:,0] = pos[:,0] * fator
        buf[s:s+pos.nbytes] = pos.astype("<f4").tobytes()
        a = g["accessors"][ai]; a["min"] = pos.min(0).tolist(); a["max"] = pos.max(0).tolist()
        disp_max = max(disp_max, float(np.linalg.norm(pos-orig, axis=1).max()))
    (BASE/"out").mkdir(exist_ok=True); (BASE/"proj").mkdir(exist_ok=True)
    h = write_glb(g, buf, BASE/"out"/f"rosto_{tag}.glb")
    write_glb(g, buf, BASE/"proj"/f"rosto_{tag}.glb")
    metricas["variantes"][tag] = {"sha256": h, "corr_y_vertices_M_vs_16b": round(corr_y,4),
        "max_local_deslocamento_mm": round(disp_max*1000,3),
        "boca": boca, "bochecha": bochecha}
    print(tag, h, "max_disp_mm", round(disp_max*1000,3), "corr_y", round(corr_y,4))

# referencia 16b intocada p/ comparacao no mesmo render
import shutil
shutil.copy(SRC16, BASE/"proj/rosto_ref16b.glb")
variante("A_mat")
variante("B_mat_boca", boca=True)
variante("C_completa", boca=True, bochecha=True)
(BASE/"out/metricas.json").write_text(json.dumps(metricas, indent=1, ensure_ascii=False)+"\n")
print(json.dumps(metricas["diagnostico_pacotes"], indent=1))
