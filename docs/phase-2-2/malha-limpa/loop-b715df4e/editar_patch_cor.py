#!/usr/bin/env python3
"""Clareia a cor visivel do patch anatomico no GLB.

A primitiva patch.mesh.anatomica usa COLOR_0 como albedo. Na base
b715df4e os vertices visiveis (alfa > 0,35) tinham media RGB
(0,533; 0,259; 0,260), lendo blob vermelho escuro contra o rosa
palido de b1/81. Este script remapeia so o RGB pela luminancia
original (centro continua mais escuro que a borda), preserva alfa,
posicao, morph, pesos e o tamanho do arquivo.
"""
import json
import struct
import sys

import numpy as np

GLB = sys.argv[1]
STRENGTH = float(sys.argv[2]) if len(sys.argv) > 2 else 1.0

data = bytearray(open(GLB, "rb").read())
json_len = struct.unpack("<I", data[12:16])[0]
gltf = json.loads(data[20:20 + json_len])
bin_off = 20 + json_len + 8


def color_array(prim_index):
    prim = gltf["meshes"][3]["primitives"][prim_index]
    acc = gltf["accessors"][prim["attributes"]["COLOR_0"]]
    view = gltf["bufferViews"][acc["bufferView"]]
    start = bin_off + view.get("byteOffset", 0) + acc.get("byteOffset", 0)
    return np.frombuffer(data, dtype="<f4", count=acc["count"] * 4,
                         offset=start).reshape(-1, 4)


# Patch: paleta rosa palida ancorada no vermelho original.
patch = color_array(3)
r = patch[:, 0].astype(np.float64)
# t=0 centro/fenda escura, t=1 borda externa palida.
t = np.clip((r - 0.31) / 0.62, 0.0, 1.0)
dark = np.array([0.66, 0.34, 0.36])
mid = np.array([0.90, 0.58, 0.55])
pale = np.array([0.97, 0.74, 0.64])
target = np.where((t < 0.55)[:, None],
                  dark + (mid - dark) * (t / 0.55)[:, None],
                  mid + (pale - mid) * ((t - 0.55) / 0.45)[:, None])
# So mexe onde o patch aparece; alfa baixo ja e pele palida.
weight = np.clip(patch[:, 3] * 1.6, 0.0, 1.0)[:, None] * STRENGTH
patch[:, :3] = (patch[:, :3] * (1.0 - weight) + target * weight).astype("<f4")

# Canal: COLOR_0 multiplicava o material escuro e dobrava o
# escurecimento. Sobe para rosa medio, sem virar dente palido.
canal = color_array(5)
canal_target = np.array([0.78, 0.52, 0.52], dtype=np.float64)
canal[:, :3] = (canal[:, :3] * (1.0 - STRENGTH)
                + canal_target * STRENGTH).astype("<f4")

open(GLB, "wb").write(data)
visible = patch[patch[:, 3] > 0.35]
print("patch visivel RGB medio", visible[:, :3].mean(axis=0),
      "canal RGB medio", canal[:, :3].mean(axis=0), "strength", STRENGTH)
