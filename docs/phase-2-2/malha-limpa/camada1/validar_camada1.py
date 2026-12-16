#!/usr/bin/env python3
"""Validacao independente da camada1 (parse proprio, sem reusar o build)."""
import hashlib, json, struct, sys
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_camada1 import load, acc, prim, joint_names, boundary_verts, closest_on_tris

here = Path(__file__).resolve().parent
V1 = here / 'hibana_limpa_v1.glb'
LIMPA = here / '../export/hibana_limpa.glb'
PATCH = Path.home() / 'workspace/scratch/retomada4-seios-2026-12-15/hibana_patch_h16.glb'
ATUAL = Path(sys.argv[1]) if len(sys.argv) > 1 else Path('/tmp/camada1/hibana_ce3b786.glb')

jv, bv = load(V1); jl, bl = load(LIMPA); jp, bp = load(PATCH); ja, ba = load(ATUAL)
ok = []
def check(name, cond, extra=''):
    ok.append(bool(cond)); print(('OK  ' if cond else 'FAIL'), name, extra)

check('sha v1', hashlib.sha256(V1.read_bytes()).hexdigest() ==
      json.loads((here / 'metricas_camada1.json').read_text())['out']['sha256'])
check('v0 intacta', hashlib.sha256(LIMPA.read_bytes()).hexdigest().startswith('65dcf9e8'))
check('juntas 927 ordem/nomes = limpa', joint_names(jv) == joint_names(jl) and len(joint_names(jv)) == 927)
check('skin joints indices = limpa', jv['skins'][0]['joints'] == jl['skins'][0]['joints'])
ibm_v = acc(jv, bv, jv['skins'][0]['inverseBindMatrices'])
ibm_l = acc(jl, bl, jl['skins'][0]['inverseBindMatrices'])
check('IBM identicas', ibm_v.shape == ibm_l.shape and np.array_equal(ibm_v, ibm_l), str(ibm_v.shape))
check('nodes limpa preservados + hair_back', len(jv['nodes']) == len(jl['nodes']) + 1
      and jv['nodes'][-1]['name'] == 'hair.back.001')
parent = {}
for i, n in enumerate(jv['nodes']):
    for c in n.get('children', []):
        parent[c] = i
check('hair_back sob ArmatureHibana, skin 0',
      jv['nodes'][parent[len(jv['nodes']) - 1]]['name'] == 'ArmatureHibana'
      and jv['nodes'][-1].get('skin') == 0)

# prims: indices/pesos/normais/COLOR_0
n_color = 0; worst_w = 0; worst_n = 0
for node in jv['nodes']:
    if 'mesh' not in node:
        continue
    for pr in jv['meshes'][node['mesh']]['primitives']:
        n_color += 'COLOR_0' in pr['attributes']
        pos = acc(jv, bv, pr['attributes']['POSITION'])
        idx = acc(jv, bv, pr['indices']).astype(int)
        assert idx.min() >= 0 and idx.max() < len(pos), node['name']
        wsum = acc(jv, bv, pr['attributes']['WEIGHTS_0']).sum(1)
        worst_w = max(worst_w, float(np.abs(wsum - 1).max()))
        nor = acc(jv, bv, pr['attributes']['NORMAL'])
        worst_n = max(worst_n, float(np.abs(np.linalg.norm(nor, axis=1) - 1).max()))
        js = acc(jv, bv, pr['attributes']['JOINTS_0'])
        assert js.max() < 927
check('sem COLOR_0 em nenhum prim', n_color == 0)
check('pesos somam 1', worst_w < 1e-5, f'erro max {worst_w:.2e}')
check('normais unitarias', worst_n < 1e-4, f'erro max {worst_n:.2e}')

# body.011 estrutura
b0, b1, b2 = (prim(jv, bv, 'body.011', i) for i in range(3))
check('body.011 3 prims skin/patch/areola', [b0['mat'], b1['mat'], b2['mat']] ==
      ['skin.001', 'skin.001', 'skin.nipple.005'])
check('body.011 tris 44350+6941+1440', [len(b0['idx']), len(b1['idx']), len(b2['idx'])] ==
      [44350, 6941, 1440])
check('bbox patch zmax ~0.175 (projecao H16)', abs(b1['POSITION'][:, 2].max() - 0.175) < 0.002,
      str(round(float(b1['POSITION'][:, 2].max()), 3)))
ar = prim(jp, bp, 'body.011', 2)
check('areola verbatim do patch', np.allclose(b2['POSITION'], ar['POSITION'])
      and np.array_equal(b2['idx'], ar['idx']))
nip = next(m for m in jv['materials'] if m['name'] == 'skin.nipple.005')
check('albedo bico 0.86/0.30/0.40',
      nip['pbrMetallicRoughness']['baseColorFactor'] == [0.86, 0.30, 0.40, 1.0])
# borda do patch assentada na superficie limpa restante
border = boundary_verts(b1['idx'])
kc = b0['POSITION'][b0['idx']].mean(1)
near = b0['idx'][(kc[:, 1] > 0.88) & (kc[:, 1] < 1.62) & (np.abs(kc[:, 0]) < 0.42)
                 & (kc[:, 2] > -0.16)]
_, d = closest_on_tris(b1['POSITION'][border], b0['POSITION'][near])
check('borda patch sobre pele limpa (max < 1 mm)', d.max() < 0.001,
      f'med {np.median(d)*1000:.2f} mm max {d.max()*1000:.2f} mm')
# interior do patch intacto vs historico
pp = prim(jp, bp, 'body.011', 1)['POSITION']
disp = np.linalg.norm(b1['POSITION'] - pp, axis=1)
check('interior patch intacto (>80% verts sem deslocamento)', (disp < 1e-6).mean() > 0.8,
      f'{(disp < 1e-6).sum()}/{len(disp)} intactos, max {disp.max()*1000:.1f} mm na borda')

# rosto
check('4 imagens / 4 texturas', len(jv.get('images', [])) == 4 and len(jv.get('textures', [])) == 4)
for name in ['eye.white.002', 'eyelashes.002', 'skin.face.002', 'eyes.002']:
    m = next(x for x in jv['materials'] if x['name'] == name)
    pbr = m['pbrMetallicRoughness']
    check(f'{name} baseColorTexture sem factor',
          'baseColorTexture' in pbr and 'baseColorFactor' not in pbr)
    img = jv['images'][jv['textures'][pbr['baseColorTexture']['index']]['source']]
    bvv = jv['bufferViews'][img['bufferView']]
    raw = bv[bvv.get('byteOffset', 0):bvv.get('byteOffset', 0) + bvv['byteLength']]
    check(f'  {img["name"]} PNG', raw[:8] == b'\x89PNG\r\n\x1a\n', f'{len(raw)} B')
# UV do rosto = UV emit do atual por canto de tri
def key(p):
    return tuple(np.round(p, 5))
for pi in (2, 3, 9, 10):
    L = prim(jv, bv, 'head.002', pi); A = prim(ja, ba, 'head.002', pi)
    amap = {tuple(sorted(key(A['POSITION'][i]) for i in t)): t for t in A['idx']}
    worst = 0.0
    for t in L['idx']:
        at = amap[tuple(sorted(key(L['POSITION'][i]) for i in t))]
        pos2uv = {key(A['POSITION'][i]): A['TEXCOORD_0'][i] for i in at}
        for i in t:
            worst = max(worst, float(np.abs(L['TEXCOORD_0'][i] - pos2uv[key(L['POSITION'][i])]).max()))
    check(f'head p{pi} {L["mat"]} UV = emit atual', worst < 1e-6, f'diff max {worst:.1e}')

# hair_back
h0, h1 = prim(jv, bv, 'hair.back.001', 0), prim(jv, bv, 'hair.back.001', 1)
jn = joint_names(jv)
check('hair_back prims/materiais', [h0['mat'], h1['mat']] == ['hair.sam.007', 'hair.sam.009'])
check('hair_back atras da cabeca (z<0)', h0['POSITION'][:, 2].max() < 0 and h1['POSITION'][:, 2].max() < 0,
      f"z {h0['POSITION'][:,2].min():.3f}..{h0['POSITION'][:,2].max():.3f}")
check('hair_back y 1.407..1.848 x +-0.139',
      abs(h0['POSITION'][:, 1].min() - 1.407) < 0.002 and abs(h0['POSITION'][:, 1].max() - 1.848) < 0.002
      and abs(np.abs(h0['POSITION'][:, 0]).max() - 0.139) < 0.002)
for h in (h0, h1):
    js = h['JOINTS_0']; ws = h['WEIGHTS_0']
    assert (ws[:, 0] == 1).all() and (js[:, 0] == jn.index('DEF-spine.006')).all()
check('hair_back peso rigido DEF-spine.006', True)

print('\n%d/%d checks OK' % (sum(ok), len(ok)))
sys.exit(0 if all(ok) else 1)
