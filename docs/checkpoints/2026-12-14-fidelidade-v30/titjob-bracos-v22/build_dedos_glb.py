"""Build v20 GLBs dedos: nos GLBs fundidos massa os deltas
protoN_fingershort/protoM_fingervol estao ZERADOS (bakeados no
rest; max 0,0, nz 0/12010; no taper nz 668/920) - peso morph nao
faz nada. Forma/comprimento na fonte = autorar delta novo nos
slots morph dos GLBs massa (sem empilhar retopo maos20/21).
Eixo = polilinha rest .01->.02->.03->(.03+(.03-.02)) do dedo
(ponta rest fica ~28mm fora do eixo reto .01->.03; gate duro
excluia a ponta e explodia armMorph - sonda_v20b rodada invalida
parada). Delta suave: w = soma pesos do dedo (continua) x
falloff exp(-(radial/20mm)^2):
- fingershort: -0,22*arclength*tangente*w (encurta ~22% em peso 1)
- fingervol: +0,35*radial*w (espessa ~35% em peso 1; polegar x0,5)
Dose na sonda/render = fshort/fvol. Controles AY/AZ/BA seguem
nos GLBs massa (delta zero, hash v19)."""
from glblib import load_glb, save_glb, append_accessor
from harness import Sim
import numpy as np, hashlib, json

SHORT, VOL = 0.22, 0.35
FINGERS = ['f_index', 'f_middle', 'f_ring', 'f_pinky', 'thumb']

def deltas(sim):
    g = sim.c.global_mats(None)
    names = sim.c.joint_names
    dshort = np.zeros_like(sim.rest); dvol = np.zeros_like(sim.rest)
    for side in 'LR':
        for fn in FINGERS:
            pts = [g[sim.c.name2node[f'DEF-{fn}.{s}.{side}']][:3, 3]
                   for s in ('01', '02', '03')]
            pts.append(pts[2] + (pts[2] - pts[1]))
            cols = [k for k, nm in enumerate(names)
                    if nm.startswith(f'DEF-{fn}.') and nm.endswith('.' + side)]
            w = np.zeros(len(sim.rest))
            for ci in cols:
                w += np.where(sim.joints == ci, sim.weights, 0).sum(axis=1)
            # ponto mais proximo na polilinha + arclength + tangente
            best_d2 = np.full(len(sim.rest), 1e9)
            best_arc = np.zeros(len(sim.rest))
            best_tan = np.zeros_like(sim.rest)
            best_rad = np.zeros_like(sim.rest)
            arc0 = 0.0
            for i in range(3):
                a, b = pts[i], pts[i + 1]
                ab = b - a; L = np.linalg.norm(ab); u = ab / L
                t = np.clip((sim.rest - a) @ u, 0, L)
                closest = a + np.outer(t, u)
                rad = sim.rest - closest
                d2 = (rad ** 2).sum(axis=1)
                m = d2 < best_d2
                best_d2[m] = d2[m]; best_arc[m] = arc0 + t[m]
                best_tan[m] = u; best_rad[m] = rad[m]
                arc0 += L
            rn = np.sqrt(best_d2)
            fall = np.exp(-(rn / 0.020) ** 2)
            ww = w * fall
            fac = 0.5 if fn == 'thumb' else 1.0
            dshort += -SHORT * fac * best_arc[:, None] * best_tan * ww[:, None]
            dvol += VOL * fac * best_rad * ww[:, None]
    return dshort, dvol

def build(src, dst):
    sim = Sim(src)
    ds, dv = deltas(sim)
    js, binb = load_glb(src)
    for n in js['nodes']:
        if n.get('name') != 'body.011':
            continue
        m = js['meshes'][n['mesh']]
        tnames = m['extras']['targetNames']
        prim = m['primitives'][0]
        for nm, d in [('protoN_fingershort', ds), ('protoM_fingervol', dv)]:
            ti = tnames.index(nm)
            prim['targets'][ti]['POSITION'] = append_accessor(
                js, binb, d.astype(np.float32))
            print(dst, nm, 'max_mm', round(float(np.linalg.norm(d, axis=1).max() * 1000), 2),
                  'nz', int((np.linalg.norm(d, axis=1) > 1e-6).sum()))
    save_glb(dst, js, binb)
    h = hashlib.sha256(open(dst, 'rb').read()).hexdigest()
    print(dst, h)
    return h

if __name__ == '__main__':
    out = {}
    out['prop_massa_dedos'] = build('proj/cage_fundido_prop_massa.glb',
                                    'proj/cage_fundido_prop_massa_dedos.glb')
    out['comb_massa_dedos'] = build('proj/cage_fundido_comb_massa.glb',
                                    'proj/cage_fundido_comb_massa_dedos.glb')
    json.dump(out, open('glbs_dedos_v20.json', 'w'), indent=1)
