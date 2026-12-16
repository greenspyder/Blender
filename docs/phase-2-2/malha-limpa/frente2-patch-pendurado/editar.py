#!/usr/bin/env python3
"""Frente2 v1: patch pendurado nas poses flexionadas.
Causa medida: casca da parte inferior da pelve e pesada nas coxas
(DEF-thigh), patch anatomico 96% DEF-ass -> na flexao/abducao se separam
e o patch le pingente vermelho no vao entre as coxas (ride/boner/amazon).
Correcao: encontrar no meio.
- Patch: 35% do peso DEF-ass.L/R -> DEF-thigh.L/R (mesmo lado).
- Casca faixa central (|x|<4cm, y .80-.98, z -.05..09): ate 60% do peso
  das coxas -> DEF-ass mesmo lado, com falloff lateral.
- Labios fechados: x visivel do patch *0.6 (juntos, fenda fina ref).
- Interior escuro suavizado p/ rosa-pele; anus (y>.90 escuro) mais discreto
  (sem coracao). Residual: interior do opening tambem suaviza.
Uso: editar.py <entrada.glb> <saida.glb> [patch_thigh] [shell_ass]
"""
import json, struct, sys
import numpy as np

src, dst = sys.argv[1], sys.argv[2]
PATCH_THIGH = float(sys.argv[3]) if len(sys.argv) > 3 else 0.35
SHELL_ASS = float(sys.argv[4]) if len(sys.argv) > 4 else 0.60

d = bytearray(open(src, 'rb').read())
ln = struct.unpack('<I', d[12:16])[0]
g = json.loads(d[20:20+ln])
off = 20 + ln
bln = struct.unpack('<I', d[off:off+4])[0]
buf_off = off + 8

def view(ai):
    a = g['accessors'][ai]; bv = g['bufferViews'][a['bufferView']]
    dt = {5126:'<f4',5123:'<u2',5125:'<u4',5121:'u1'}[a['componentType']]
    n = {'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
    o = buf_off + bv.get('byteOffset',0) + a.get('byteOffset',0)
    return np.frombuffer(d, dtype=dt, count=a['count']*n, offset=o).reshape(-1,n)

names = [g['nodes'][j].get('name') for j in g['skins'][0]['joints']]
JIDX = {n:i for i,n in enumerate(names)}

def transfer(J, W, mask, src_names, dst_name_of, frac):
    """Move frac do peso de src_names p/ dst (funcao do nome fonte)."""
    moved = 0.0
    for i in np.nonzero(mask)[0]:
        for s in range(4):
            nm = names[J[i,s]]
            if nm in src_names and W[i,s] > 0:
                amt = W[i,s] * (frac[i] if hasattr(frac,'__len__') else frac)
                if amt <= 0: continue
                dn = dst_name_of(nm); di = JIDX[dn]
                slots = [k for k in range(4) if J[i,k] == di]
                if slots:
                    W[i,slots[0]] += amt; W[i,s] -= amt; moved += amt
                else:
                    # usa menor slot que nao seja a fonte
                    cand = [k for k in range(4) if k != s]
                    k = min(cand, key=lambda k: W[i,k])
                    if W[i,k] < amt:  # so se nao perder peso maior
                        W[i,s] += W[i,k] - amt
                        J[i,k] = di; W[i,k] = amt; moved += amt
        tot = W[i].sum()
        if tot > 0: W[i] /= tot
    return moved

# --- patch prim3 ---
prim = g['meshes'][3]['primitives'][3]
pos = view(prim['attributes']['POSITION'])
col = view(prim['attributes']['COLOR_0'])
J = view(prim['attributes']['JOINTS_0']); W = view(prim['attributes']['WEIGHTS_0'])
vis = col[:,3] >= 0.35
pos[vis,0] *= 0.6
lum = col[:,:3].mean(1)
dark = vis & (lum < 0.42)
col[dark,:3] = col[dark,:3]*0.45 + np.array([0.78,0.45,0.38],dtype=np.float32)*0.55
anus = vis & (pos[:,1] > 0.90) & (lum < 0.52)
col[anus,:3] = col[anus,:3]*0.4 + np.array([0.82,0.52,0.42],dtype=np.float32)*0.6
print('patch vis',vis.sum(),'dark suavizados',dark.sum(),'anus',anus.sum())
m = transfer(J, W, np.ones(len(pos),bool),
             {'DEF-ass.L','DEF-ass.R'},
             lambda nm: 'DEF-thigh.' + nm[-1], PATCH_THIGH)
print('patch peso ass->thigh movido', round(float(m),1))

# --- casca prim0 faixa central inferior ---
prim0 = g['meshes'][3]['primitives'][0]
p0 = view(prim0['attributes']['POSITION'])
J0 = view(prim0['attributes']['JOINTS_0']); W0 = view(prim0['attributes']['WEIGHTS_0'])
mask = (np.abs(p0[:,0]) < 0.04) & (p0[:,1] > 0.80) & (p0[:,1] < 0.98) & (p0[:,2] > -0.05) & (p0[:,2] < 0.09)
frac = np.zeros(len(p0), dtype=np.float32)
frac[mask] = SHELL_ASS * (1.0 - np.abs(p0[mask,0])/0.04)
m0 = transfer(J0, W0, mask,
              {'DEF-thigh.L','DEF-thigh.R','DEF-thigh.L.001','DEF-thigh.R.001'},
              lambda nm: 'DEF-ass.' + ('L' if '.L' in nm else 'R'), frac)
print('casca faixa central verts',int(mask.sum()),'peso thigh->ass movido',round(float(m0),1))

open(dst,'wb').write(d)
print('escrito',dst)
