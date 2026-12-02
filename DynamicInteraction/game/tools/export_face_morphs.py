"""Write the authored face and brow deltas the Godot importer drops."""
import json
import struct
from pathlib import Path

GLB = Path(__file__).resolve().parents[1] / "assets" / "buburosto.glb"
OUT = {
    13: Path(__file__).resolve().parents[1] / "assets" / "buburosto_face_morphs.bin",
    14: Path(__file__).resolve().parents[1] / "assets" / "buburosto_brow_morphs.bin",
}


def document_and_blob(path: Path):
    data = path.read_bytes()
    json_length = struct.unpack_from("<I", data, 12)[0]
    document = json.loads(data[20 : 20 + json_length])
    bin_header = 12 + 8 + json_length
    bin_length = struct.unpack_from("<I", data, bin_header)[0]
    return document, data[bin_header + 8 : bin_header + 8 + bin_length]


def pack_mesh(document, blob, mesh_index: int) -> bytes:
    mesh = document["meshes"][mesh_index]
    names = mesh["extras"]["targetNames"]
    primitive = mesh["primitives"][0]
    payload = bytearray()
    base = document["accessors"][primitive["attributes"]["POSITION"]]
    base_view = document["bufferViews"][base["bufferView"]]
    base_start = base_view["byteOffset"] + base.get("byteOffset", 0)
    positions = blob[base_start : base_start + base["count"] * 12]
    payload += struct.pack("<4sHHI", b"ROMF", 2, len(names), base["count"])
    payload += positions
    for name, target in zip(names, primitive["targets"]):
        encoded = name.encode()
        accessor = document["accessors"][target["POSITION"]]
        view = document["bufferViews"][accessor["bufferView"]]
        start = view["byteOffset"] + accessor.get("byteOffset", 0)
        raw = blob[start : start + accessor["count"] * 12]
        payload += struct.pack("<H", len(encoded)) + encoded + raw
    return bytes(payload)


def main() -> None:
    document, blob = document_and_blob(GLB)
    for mesh_index, path in OUT.items():
        packed = pack_mesh(document, blob, mesh_index)
        path.write_bytes(packed)
        print(path.name, len(packed))


if __name__ == "__main__":
    main()
