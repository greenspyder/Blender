#!/usr/bin/env python3
"""Estreita somente a pele externa da cabeça do GLB, por altura e afastamento do centro."""
import hashlib
import json
import math
import struct
import sys


def smooth(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3.0 - 2.0 * t)


def accessor_offset(gltf, index, bin_offset):
    acc = gltf["accessors"][index]
    view = gltf["bufferViews"][acc["bufferView"]]
    return (bin_offset + view.get("byteOffset", 0) + acc.get("byteOffset", 0),
            acc["count"], view.get("byteStride", 12))


def main():
    source, target = sys.argv[1:3]
    strength = float(sys.argv[3]) if len(sys.argv) > 3 else 0.24
    data = bytearray(open(source, "rb").read())
    json_len = struct.unpack_from("<I", data, 12)[0]
    gltf = json.loads(data[20:20 + json_len])
    bin_offset = 20 + json_len + 8
    primitive = gltf["meshes"][7]["primitives"][0]
    assert gltf["materials"][primitive["material"]]["name"] == "skin.face.003"
    offset, count, stride = accessor_offset(gltf, primitive["attributes"]["POSITION"], bin_offset)
    changed = 0
    widths_before = {}
    widths_after = {}
    for i in range(count):
        at = offset + i * stride
        x, y, z = struct.unpack_from("<3f", data, at)
        band = int((y - 1.50) // 0.02)
        if 0 <= band <= 10:
            widths_before[band] = max(widths_before.get(band, 0.0), abs(x))
        # Centro da boca e do nariz intactos; queixo, crânio e topo com queda suave.
        weight = (smooth(1.535, 1.575, y) * (1.0 - smooth(1.675, 1.710, y))
                  * smooth(0.035, 0.075, abs(x)))
        new_x = x * (1.0 - strength * weight)
        if 0 <= band <= 10:
            widths_after[band] = max(widths_after.get(band, 0.0), abs(new_x))
        if new_x != x:
            struct.pack_into("<f", data, at, new_x)
            changed += 1
    open(target, "wb").write(data)
    print("verts_alterados", changed, "forca", strength)
    for band in sorted(widths_before):
        lo = 1.50 + band * 0.02
        print("faixa_y_%.3f_%.3f largura_mm %.1f -> %.1f" %
              (lo, lo + 0.02, widths_before[band] * 2000.0,
               widths_after.get(band, 0.0) * 2000.0))
    print("sha256_antes", hashlib.sha256(open(source, "rb").read()).hexdigest())
    print("sha256_depois", hashlib.sha256(open(target, "rb").read()).hexdigest())


if __name__ == "__main__":
    main()
