"""Metricas perna: spread joelho/pe, raio coxa/canela por t,
max_local legdose 0/.6/1/1.3, coxa isolada, peito disp0, gap/vale."""
import json
import numpy as np
from base_v import mwV, dO, dK, sim
from harness import maxlocal, Sim

delta = np.load('deltas_perna.npz')['protoPerna_legfix']
p, _ = sim.posed(dO, mwV()); rest, idx = sim.rest, sim.idx
res = {}
def leg_stats(P, lab):
    out = {}
    for side, sgn in (('L', 1), ('R', -1)):
        hip = sim.joint_pos(dO, f'DEF-thigh.{side}'); knee = sim.joint_pos(dO, f'DEF-shin.{side}')
        ank = sim.joint_pos(dO, f'DEF-foot.{side}')
        # verts da perna pelo x posed e y baixo
        sel = (np.sign(P[:, 0]) == sgn) & (P[:, 1] < 0.48)
        def rad(A, B, tlo, thi):
            AB = B-A; t = ((P[sel]-A) @ AB)/(AB @ AB)
            proj = A+np.clip(t, 0, 1)[:, None]*AB
            r = np.linalg.norm(P[sel]-proj, axis=1)
            m = (t >= tlo) & (t < thi)
            return round(float(np.percentile(r[m], 95)*1000)) if m.any() else None
        out[side] = {'knee_x_mm': round(float(knee[0]*1000)), 'ank_x_mm': round(float(ank[0]*1000)),
                     'xmax_mm': round(float(np.abs(P[sel, 0]).max()*1000)),
                     'coxa_p95_t25': rad(hip, knee, 0.15, 0.35), 'coxa_p95_t50': rad(hip, knee, 0.4, 0.6),
                     'coxa_p95_t85': rad(hip, knee, 0.75, 0.95), 'canela_p95_t30': rad(knee, ank, 0.2, 0.4),
                     'canela_p95_t85': rad(knee, ank, 0.75, 0.95)}
    res[lab] = out; print(lab, out, flush=True)
leg_stats(p, 'base_legdose0')
leg_stats(p+0.6*delta, 'legdose06')
leg_stats(p+delta, 'legdose10')
for dose in (0.0, 0.6, 1.0, 1.3):
    res[f'maxlocal_{dose}'] = maxlocal(rest, p+dose*delta, idx)
    print('maxlocal', dose, res[f'maxlocal_{dose}'], flush=True)
breast = (rest[:, 1] > 1.24) & (rest[:, 1] < 1.48)
res['peito_disp_max_mm'] = round(float(np.linalg.norm(delta[breast], axis=1).max()*1000), 3)
sim2 = Sim('proj/cage_perna.glb')
res['geometria'] = {'verts': len(sim2.rest), 'targets': len(sim2.prim['targets']),
                    'rest_igual': bool(np.allclose(sim2.rest, rest))}
for thigh in ('a', 'b'):
    pp, _ = sim2.posed(dK, mwV('b2', thigh, qdose=0, thighslim=0, rdose=0, rthigh=0, ndose=0,
                               sdose=0, fvol=0, fshort=0, tuck=0, pdose=0, bdose=0, npdose=0,
                               thdose=0, udose=0, vdose=0, xdose=0))
    res[f'coxa_isolada_{thigh}'] = maxlocal(sim2.rest, pp, sim2.idx)
    print('coxa isolada', thigh, res[f'coxa_isolada_{thigh}'], flush=True)
json.dump(res, open('out/metricas.json', 'w'), indent=1, default=str)
print('metricas OK peito_disp', res['peito_disp_max_mm'])
