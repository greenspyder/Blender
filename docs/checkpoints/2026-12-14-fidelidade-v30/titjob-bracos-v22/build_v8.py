"""v8: braco inteiro legivel sem roupa verdade (body_010 oculto,
excecao rotulada Lucas 2026-12-15) + naturalidade da dobra do
cotovelo/pronacao. Reconciliacao: v7 morreu no 04_render (renders
OHv7/OJv7/OHv7b existem, OJv7b/diag nao, sheets vazias, sem
julgamento/relatorio/manifesto/DONE) e renderizou com casaco/mangas
body_010 VISIVEIS - a manga horizontal e quem engole o braco no
frontal. A metrica offline v6/v7 tambem contava body.010 como
oclusor. v8 mede o braco inteiro (upper_arm+forearm+mao) na camera
frontal corpo inteiro, COM e SEM body_010 oclusor (delta do casaco),
gap de negative space do cotovelo vs silhueta do tronco, angulo
projetado antebraco/braco vs vertical. Prototipo: doses AUTORADAS
de twist (pronacao do antebraco compensada no punho) sobre os params
vencedores v7 - SEM varredura no/polo, SEM empilhar decurl de
maos/squeeze, no/polo ancora v6 fixos, H16 disp0 mesma cage/b2.
Mao dela propria ligada ao braco, nunca flutuante/procedural; maos
dele POV intactas. Q31/OH/OJ/alta-baixa abertos, Lucas julga."""
from build_v7 import *
from build_v6 import _posed_idx, _occ_prims, _posed_prim, _body_tris, _project
import json, copy

# params vencedores v7 (metrics_v7.json OHv7, origem s7_31) e tradeoff
# v7b (s7_19_t0.35) - lidos do ref copiado, nao re-digitados
_m7 = {r['label']: r for r in json.load(open('metrics_v7_ref.json'))}
PARAMS_V7 = _m7['OHv7']['params']
PARAMS_V7B = _m7['OHv7b']['params']

# doses autoradas de twist (pronacao): T0 = v7 como esta; T1/T2/T3
# giram a pronacao dos dois lados p/ dorso/antebraco lerem p/ camera
# e a dobra do cotovelo nao torcer a pele. So orientacao.
TWIST_DOSES = {
    'T0_v7': (PARAMS_V7['twist_l'], PARAMS_V7['twist_r']),
    'T1': (-30.0, -10.0),
    'T2': (-70.0, 30.0),
    'T3': (-40.0, 0.0),
}

def cand8(twist, pole_r=(-1, -0.55, 0.05), params=None):
    p = dict(params or PARAMS_V7)
    p['twist_l'], p['twist_r'] = twist
    return cand7(p, pole_r=pole_r), p

_SEG = {}
for _s in 'LR':
    _SEG[_s] = {
        'upper': np.where(dom == f'DEF-upper_arm.{_s}')[0],
        'fore': np.where(dom == f'DEF-forearm.{_s}')[0],
        'hand': np.where(np.array([n.endswith('.'+_s) and n.startswith(
            ('DEF-hand', 'DEF-palm', 'DEF-f_', 'DEF-thumb')) for n in dom]))[0],
    }
_trunk_idx = np.where(np.array([n.startswith(('DEF-spine', 'DEF-breast',
    'DEF-hips', 'DEF-pelvis')) for n in dom]))[0]

def _vis_points(pts, tris, tag, own_tag, cam_pos, target):
    """Fracao visivel + celulas projetadas (mesmo raycast v6/v7)."""
    W, H, CELL = 360, 480, 8
    GW, GH = W//CELL, H//CELL
    tu, tv, tdep = _project(tris.reshape(-1, 3), cam_pos, target)
    tu = tu.reshape(-1, 3); tv = tv.reshape(-1, 3); tdep = tdep.reshape(-1, 3)
    valid = (tdep > 0.02).all(axis=1)
    cx0 = np.clip((tu.min(1)//CELL).astype(int), 0, GW-1)
    cx1 = np.clip((tu.max(1)//CELL).astype(int), 0, GW-1)
    cy0 = np.clip((tv.min(1)//CELL).astype(int), 0, GH-1)
    cy1 = np.clip((tv.max(1)//CELL).astype(int), 0, GH-1)
    bins = [[] for _ in range(GW*GH)]
    for ti in np.where(valid)[0]:
        for cy in range(cy0[ti], cy1[ti]+1):
            base = cy*GW
            for cx in range(cx0[ti], cx1[ti]+1):
                bins[base+cx].append(ti)
    pu, pv, pdep = _project(pts, cam_pos, target)
    vis = np.zeros(len(pts), dtype=bool)
    for i in range(len(pts)):
        if not (0 <= pu[i] < W and 0 <= pv[i] < H and pdep[i] > 0):
            continue
        cell = bins[int(pv[i]//CELL)*GW + int(pu[i]//CELL)]
        if not cell:
            vis[i] = True; continue
        cand = np.array([t for t in cell if tag[t] != own_tag], dtype=int)
        if len(cand) == 0:
            vis[i] = True; continue
        x0, y0 = tu[cand, 0], tv[cand, 0]
        x1, y1 = tu[cand, 1], tv[cand, 1]
        x2, y2 = tu[cand, 2], tv[cand, 2]
        den = (y1-y2)*(x0-x2) + (x2-x1)*(y0-y2)
        ok = np.abs(den) > 1e-9
        if not ok.any():
            vis[i] = True; continue
        cand = cand[ok]; den = den[ok]
        x0, y0, x1, y1, x2, y2 = x0[ok], y0[ok], x1[ok], y1[ok], x2[ok], y2[ok]
        a = ((y1-y2)*(pu[i]-x2) + (x2-x1)*(pv[i]-y2)) / den
        b = ((y2-y0)*(pu[i]-x2) + (x0-x2)*(pv[i]-y2)) / den
        c = 1 - a - b
        inside = (a >= -0.01) & (b >= -0.01) & (c >= -0.01)
        if not inside.any():
            vis[i] = True; continue
        odep = (a[inside]*tdep[cand[inside], 0] + b[inside]*tdep[cand[inside], 1]
                + c[inside]*tdep[cand[inside], 2])
        vis[i] = not (odep < pdep[i] - 0.003).any()
    cells = len(set(zip((pv[vis]//2).astype(int).tolist(),
                        (pu[vis]//2).astype(int).tolist()))) if vis.any() else 0
    return vis, cells, pu, pv

def arm_legibility(d):
    """Braco inteiro na camera frontal corpo inteiro do render
    (centro bbox ~y0,575, dist ~2,39, fov35): visibilidade por
    segmento/lado sem body_010 (sem roupa verdade) e com body_010
    (delta casaco), gap cotovelo vs tronco projetado, angulos."""
    glob = sim.c.global_mats(d)
    sm = np.stack([glob[j] @ sim.c.ibm[k] for k, j in enumerate(sim.c.joints)])
    body = _posed_idx(sm, np.arange(len(sim.rest)))
    # tag: 1/2 = braco+mao do lado (nao se auto-oclui), 0 = resto
    tag = np.zeros(len(_body_tris), dtype=int)
    for s, t in (('L', 1), ('R', 2)):
        own = np.zeros(len(sim.rest), dtype=bool)
        for seg in _SEG[s].values():
            own[seg] = True
        tag[own[_body_tris].any(axis=1)] = t
    tris_sem = np.vstack([body[_body_tris], PEN_TRIS])
    tag_sem = np.concatenate([tag, np.zeros(len(PEN_TRIS), dtype=int)])
    sleeve = np.vstack([_posed_prim(sm, p, j, w) for (_n, p, j, w, _i) in _occ_prims])
    off = 0; sleeve_tris = []
    for (_n, p, j, w, idx) in _occ_prims:
        sleeve_tris.append(sleeve[off:off+len(p)][idx]); off += len(p)
    tris_com = np.vstack([tris_sem] + sleeve_tris)
    tag_com = np.concatenate([tag_sem,
        np.zeros(sum(len(t) for t in sleeve_tris), dtype=int)])
    cam_pos = np.array([0.0, 0.575, 2.44]); target = np.array([0.0, 0.575, 0.05])
    trunk = body[_trunk_idx]
    tu_t, tv_t, _ = _project(trunk, cam_pos, target)
    res = {}
    for s in 'LR':
        own_tag = 1 if s == 'L' else 2
        for seg, idx in _SEG[s].items():
            pts = body[idx]
            vis, cells, _pu, _pv = _vis_points(pts, tris_sem, tag_sem,
                                               own_tag, cam_pos, target)
            visc, cellsc, _a, _b = _vis_points(pts, tris_com, tag_com,
                                               own_tag, cam_pos, target)
            res[f'arm_front_{seg}_{s}_vis_semroupa'] = round(float(vis.mean()), 3)
            res[f'arm_front_{seg}_{s}_cells_semroupa'] = int(cells)
            res[f'arm_front_{seg}_{s}_vis_comcasaco'] = round(float(visc.mean()), 3)
            res[f'arm_front_{seg}_{s}_cells_comcasaco'] = int(cellsc)
        S = joint(d, f'DEF-upper_arm.{s}'); E = joint(d, f'DEF-forearm.{s}')
        Wp = joint(d, f'DEF-hand.{s}')
        eu, ev, _ = _project(E[None], cam_pos, target)
        band = np.abs(tv_t - ev[0]) < 12
        trunk_edge = float(np.abs(tu_t[band] - 180).max()) if band.any() else 0.0
        res[f'elbow_gap_px_{s}'] = round(float(abs(eu[0]-180) - trunk_edge), 1)
        for nm, a, b in (('upper', S, E), ('fore', E, Wp)):
            pa, _x, _y = _project(np.vstack([a, b]), cam_pos, target)
            _u, pv2, _d = _project(np.vstack([a, b]), cam_pos, target)
            du, dv = pa[1]-pa[0], pv2[1]-pv2[0]
            res[f'{nm}_axis_deg_{s}'] = round(float(np.degrees(
                np.arctan2(abs(du), abs(dv) + 1e-9))), 1)
    res['arm_legibility'] = round(float(sum(
        res[f'arm_front_{seg}_{s}_vis_semroupa']
        for seg in ('upper', 'fore', 'hand') for s in 'LR')), 3)
    return res

def eval8(label, d, winding_fingers=False):
    r = eval7(label, d, winding_fingers=winding_fingers)
    r.update(arm_legibility(d))
    return r

if __name__ == '__main__':
    for name in ('OHv7', 'OHv7b', 'OHv6'):
        d = json.load(open(f'proj/dicts/depois_bracos{name}.json'))
        r = arm_legibility(d)
        print(name, 'arm_leg', r['arm_legibility'],
              {k: v for k, v in r.items() if 'vis_semroupa' in k or 'gap' in k},
              flush=True)
