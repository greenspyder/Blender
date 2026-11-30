"""Build the self-contained hair module from the original BUBUROSTO.blend.
In Blender 5.1 Python, call extract(blend, npz), then run this module in
regular Python with NumPy and Pillow: hair11_glb.py mesh.npz assets/hair11.glb.
"""
import io
import json
import struct
import sys
from pathlib import Path
import numpy as np


def extract(blend, npz):
    import bpy
    with bpy.data.libraries.load(str(blend)) as (_, selected):
        selected.objects = ["hair11.002"]
    mesh = selected.objects[0].data
    mesh.calc_loop_triangles()
    triangles = list(mesh.loop_triangles)
    np.savez(npz, pos=[tuple(v.co) for v in mesh.vertices],
             idx=[i for tri in triangles for i in tri.vertices],
             uv=[tuple(mesh.uv_layers.active.data[k].uv) for tri in triangles for k in tri.loops])


def embed(mesh_file, output):
    from PIL import Image
    doc = {"asset":{"version":"2.0"}, "scene":0, "scenes":[{"nodes":[0]}],
           "nodes":[{"mesh":0,"name":"hair11.002"}], "bufferViews":[], "accessors":[],
           "buffers":[{}], "images":[], "materials":[], "textures":[], "meshes":[]}
    data = bytearray()

    def view(raw_bytes):
        data.extend(bytes(-len(data) % 4))
        index = len(doc["bufferViews"])
        doc["bufferViews"].append(dict(buffer=0, byteOffset=len(data), byteLength=len(raw_bytes)))
        data.extend(raw_bytes)
        return index

    def accessor(values, kind, component):
        a = dict(bufferView=view(values.tobytes()), componentType=component,
                 count=len(values), type=kind)
        if kind == "VEC3":
            a.update(min=values.min(0).tolist(), max=values.max(0).tolist())
        doc["accessors"].append(a)
        return len(doc["accessors"])-1

    src = np.load(mesh_file)
    p = src["pos"][:, [0, 2, 1]].astype("float32")
    p *= [.084, .100, -.101]
    p += [0, 1.501, -.019]
    corners = src["idx"].reshape(-1,3)
    normals = np.zeros_like(p)
    face_normals = np.cross(p[corners[:,1]]-p[corners[:,0]], p[corners[:,2]]-p[corners[:,0]])
    for k in range(3):
        np.add.at(normals, corners[:,k], face_normals)
    normals /= np.maximum(1e-9, np.linalg.norm(normals,axis=1,keepdims=True))
    uv = src["uv"].copy()
    uv[:,1] = 1-uv[:,1]
    verts, indices = np.unique(np.column_stack((corners.ravel(),uv)),axis=0,return_inverse=True)
    original = verts[:,0].astype(int)
    attributes=dict(POSITION=accessor(p[original],'VEC3',5126), NORMAL=accessor(normals[original],'VEC3',5126),
                    TEXCOORD_0=accessor(verts[:,1:].astype('<f4'),'VEC2',5126))
    y,x=np.mgrid[0:256,0:256]/256
    wave=x+.012*np.sin(y*7+x*22)
    strands=.5+.5*np.cos(wave*2*np.pi*42)
    shine=np.exp(-((y-.36-.045*np.sin(x*17))/.075)**2)
    rgb=np.array([56,39,56])+strands[:,:,None]*[15,12,17]+shine[:,:,None]*[44,32,41]
    buf=io.BytesIO()
    Image.fromarray(rgb.astype('uint8')).save(buf,format='PNG')
    image=len(doc['images']);doc['images'].append(dict(name='hair11_amora',mimeType='image/png',bufferView=view(buf.getvalue())))
    tex=len(doc['textures']);doc['textures'].append(dict(source=image))
    mat=len(doc['materials']);doc['materials'].append(dict(name='hair11_amora',doubleSided=True,
        pbrMetallicRoughness=dict(baseColorTexture=dict(index=tex),metallicFactor=0.,roughnessFactor=.84)))
    idx=accessor(indices.reshape(-1).astype('<u2'),'SCALAR',5123)
    primitive=dict(attributes=attributes,indices=idx,material=mat)
    doc['meshes'].append(dict(name='hair11.002',primitives=[primitive]))
    doc['buffers'][0]['byteLength']=len(data)
    data.extend(bytes(-len(data)%4))
    meta=json.dumps(doc,separators=(',',':')).encode()
    meta+=b' '*(-len(meta)%4)
    Path(output).write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(meta)+len(data),len(meta),b'JSON')+
                             meta+struct.pack('<I4s',len(data),b'BIN\0')+data)


if __name__ == "__main__":
    embed(*sys.argv[1:])
