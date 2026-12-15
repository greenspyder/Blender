"""v7: metrica de silhueta do dorso legivel + prototipo de orientacao/
forma da mao (nos/polos FIXOS da ancora v6 - nao repetir varredura
no/polo). Silhueta = forma projetada VISIVEL (oclusao por triangulo
v6) da mao+palma por lado/camera: area (celulas 2px), solidez
(area/fecho convexo), extensao (area/bbox), alongamento PCA, angulo
do eixo principal vs vertical, largura/altura. Dedos em aranha =
vertices visiveis mas solidez baixa; dorso plano empilhado do V30 =
solidez alta, eixo alinhado a haste, area ampla. Componentes
separados; composto so ordena candidatos.
Coordenacao: maos v15 (receita dedo08/manga B-C, doses abertas) e
v16 (viva, retopologia punho) e squeeze v27 (viva, receita/hash,
dose aberta) NAO empilhados neste dict - nenhum decurl de dict de
maos/squeeze sobre o dict de bracos; H16 disp0 (mesma cage/b2).
Refs: silhueta legivel = forma cheia le antes do detalhe, fusao/
tangencia mata leitura (ver REFERENCIAS.md). So scratch, OH/OJ e
alta/baixa abertos, Lucas julga v5/v6/v6b/v7."""
from build_v6 import *
from build_v6 import _posed_idx, _occ_prims, _posed_prim, _body_tris, _tri_tag, _handlike, _side_of, cameras, _project
import json, copy

# ancora v6 (params do metrics_v6.json OHv6) - no/polo fixos
ANCHOR = {'xl': 0.0061, 'yl': 0.6981, 'zl': 0.1841, 'xr': -0.0086,
          'yr': 0.628, 'zr': 0.1801, 'pole_ly': 0.1772, 'pole_lz': -0.6339}
ANCHOR_B = {'xl': 0.0062, 'yl': 0.703, 'zl': 0.1842, 'xr': -0.0054,
            'yr': 0.6268, 'zr': 0.182, 'pole_ly': 0.1634, 'pole_lz': -0.6542}
MID_CURLS = {'f_index': 0.14, 'f_middle': 0.10, 'f_ring': 0.15, 'f_pinky': 0.22}

def cand7(p, anchor=ANCHOR, pole_r=(-1, -0.55, 0.05)):
    """Candidato v7: so orientacao/forma (medial/back/tilt/roll/curl/
    fan/thumb/twist). No (xl..zr) e polo da ancora, intocados."""
    curls = {f: min(0.6, v * p['curls']) for f, v in MID_CURLS.items()}
    return build_v5((anchor['xl'], anchor['yl'], anchor['zl']),
        (anchor['xr'], anchor['yr'], anchor['zr']),
        (1, anchor['pole_ly'], anchor['pole_lz']), pole_r,
        medial=(p['medial'], p.get('medial_r', p['medial'])),
        back=(p['back'], p['back']),
        tilt=(p['tilt'], p.get('tilt_r', p['tilt'])), curls=curls,
        thumbf=(p['thumb_l'], p['thumb_r']),
        fan={'f_index': (p['fan_index_l'], p['fan_index_r']),
             'f_middle': p.get('fan_middle', 0),
             'f_ring': p['fan_ring'], 'f_pinky': p['fan_pinky']},
        roll=(p['roll'], p['roll'] + p.get('roll_off', 0.05)),
        twist=(p['twist_l'], p['twist_r']))

BASE7 = {'medial': 0.5337, 'back': 0.0072, 'tilt': 0.0076, 'roll': 0.2375,
         'curls': 0.911, 'fan_index_l': 24, 'fan_index_r': 12,
         'fan_ring': 3, 'fan_pinky': -4, 'thumb_l': 0.68, 'thumb_r': 0.9,
         'twist_l': -40, 'twist_r': 0}

def _hull_area(pts):
    """Area do fecho convexo (monotone chain), pts Nx2 px."""
    p = sorted(set(map(tuple, np.round(pts, 1).tolist())))
    if len(p) < 3:
        return 0.0
    def cross(o, a, b):
        return (a[0]-o[0])*(b[1]-o[1]) - (a[1]-o[1])*(b[0]-o[0])
    lower = []
    for pt in p:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], pt) <= 0:
            lower.pop()
        lower.append(pt)
    upper = []
    for pt in reversed(p):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], pt) <= 0:
            upper.pop()
        upper.append(pt)
    hull = lower[:-1] + upper[:-1]
    if len(hull) < 3:
        return 0.0
    a = 0.0
    for i in range(len(hull)):
        x1, y1 = hull[i]; x2, y2 = hull[(i+1) % len(hull)]
        a += x1*y2 - x2*y1
    return abs(a) / 2

def silhouette(d, sm):
    """Silhueta visivel mao+palma por lado/camera. Reusa o modelo de
    oclusao v6 (corpo sem a propria mao + manga body.010 + peca;
    maos dele fora do offline, declarado), devolvendo a FORMA dos
    vertices visiveis projetados, nao so a fracao."""
    body = _posed_idx(sm, np.arange(len(sim.rest)))
    tris_list = [body[_body_tris]]; tags = [_tri_tag]
    sleeve_verts = [_posed_prim(sm, p, j, w) for (_n, p, j, w, idx) in _occ_prims]
    sleeve = np.vstack(sleeve_verts); off = 0
    for (_n, p, j, w, idx) in _occ_prims:
        tris_list.append(sleeve[off:off+len(p)][idx])
        tags.append(np.zeros(len(idx), dtype=int)); off += len(p)
    tris_list.append(PEN_TRIS); tags.append(np.zeros(len(PEN_TRIS), dtype=int))
    tris = np.vstack(tris_list); tag = np.concatenate(tags)
    palm_all = _posed_idx(sm, idx_palm); h = _posed_idx(sm, idx_hand)
    hand_by = {}
    for s in 'LR':
        hand_by[s] = np.vstack([h[np.array([n.endswith('.'+s) for n in hdom])],
                                palm_all[np.array([n.endswith('.'+s) for n in pdom])]])
    res = {}
    W, H, CELL = 360, 480, 8
    GW, GH = W//CELL, H//CELL
    for cam_name, (cam_pos, target) in cameras(d).items():
        tu, tv, tdep = _project(tris.reshape(-1, 3), cam_pos, target)
        tu = tu.reshape(-1, 3); tv = tv.reshape(-1, 3); tdep = tdep.reshape(-1, 3)
        valid = (tdep > 0.02).all(axis=1)
        cx0 = np.clip((tu.min(1)//CELL).astype(int), 0, GW-1); cx1 = np.clip((tu.max(1)//CELL).astype(int), 0, GW-1)
        cy0 = np.clip((tv.min(1)//CELL).astype(int), 0, GH-1); cy1 = np.clip((tv.max(1)//CELL).astype(int), 0, GH-1)
        bins = [[] for _ in range(GW*GH)]
        for ti in np.where(valid)[0]:
            for cy in range(cy0[ti], cy1[ti]+1):
                base = cy*GW
                for cx in range(cx0[ti], cx1[ti]+1):
                    bins[base+cx].append(ti)
        bins = [np.array(b, dtype=int) if b else None for b in bins]
        for s in 'LR':
            own_tag = 1 if s == 'L' else 2
            pts = hand_by[s]
            pu, pv, pdep = _project(pts, cam_pos, target)
            inframe = (pu >= 0) & (pu < W) & (pv >= 0) & (pv < H) & (pdep > 0)
            vis = np.zeros(len(pts), dtype=bool)
            for i in range(len(pts)):
                if not inframe[i]:
                    continue
                cell = bins[int(pv[i]//CELL)*GW + int(pu[i]//CELL)]
                if cell is None:
                    vis[i] = True; continue
                cand = cell[tag[cell] != own_tag]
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
                odep = a[inside]*tdep[cand[inside], 0] + b[inside]*tdep[cand[inside], 1] + c[inside]*tdep[cand[inside], 2]
                vis[i] = not (odep < pdep[i] - 0.003).any()
            pre = f'sil_{cam_name}_{s}'
            res[pre+'_vis_frac'] = round(float(vis.mean()), 3)
            if vis.sum() < 8:
                for k in ('cells', 'hull_px', 'solidity', 'extent', 'elong',
                          'axis_deg', 'w_px', 'h_px', 'aspect'):
                    res[pre+'_'+k] = 0
                continue
            q = np.column_stack([pu[vis], pv[vis]])
            cells = len(set(zip((q[:, 1]//2).astype(int).tolist(),
                                (q[:, 0]//2).astype(int).tolist())))
            area = cells * 4.0
            hull = _hull_area(q)
            wpx = float(q[:, 0].max()-q[:, 0].min()); hpx = float(q[:, 1].max()-q[:, 1].min())
            cov = np.cov((q - q.mean(0)).T)
            evals, evecs = np.linalg.eigh(cov)
            elong = float(np.sqrt(max(evals[1], 1e-9)/max(evals[0], 1e-9)))
            axis = evecs[:, 1]
            axis_deg = float(np.degrees(np.arccos(np.clip(abs(axis[1]), 0, 1))))
            res[pre+'_cells'] = int(cells)
            res[pre+'_hull_px'] = round(float(hull), 1)
            res[pre+'_solidity'] = round(float(area/max(hull, 1.0)), 3)
            res[pre+'_extent'] = round(float(area/max(wpx*hpx, 1.0)), 3)
            res[pre+'_elong'] = round(elong, 2)
            res[pre+'_axis_deg'] = round(axis_deg, 1)
            res[pre+'_w_px'] = round(wpx, 1); res[pre+'_h_px'] = round(hpx, 1)
            res[pre+'_aspect'] = round(wpx/max(hpx, 1.0), 3)
    # composto legibilidade (so ordena; componentes acima decidem)
    leg = 0.0
    for cam in ('f080', 'grip'):
        for s in 'LR':
            pre = f'sil_{cam}_{s}'
            leg += (res[pre+'_solidity'] * np.sqrt(max(res[pre+'_cells'], 0))
                    * max(0.0, 1 - res[pre+'_axis_deg']/90.0))
    res['sil_legibility'] = round(float(leg), 2)
    return res

def eval7(label, d, winding_fingers=False):
    r = eval6(label, d, winding_fingers=winding_fingers)
    glob = sim.c.global_mats(d)
    sm = np.stack([glob[j] @ sim.c.ibm[k] for k, j in enumerate(sim.c.joints)])
    r.update(silhouette(d, sm))
    r['score7'] = score7(r)
    return r

def score7(r):
    """score6 (clip/contato/cover/max_local sem afrouxar) + silhueta:
    premia legibilidade/solidez/area, penaliza eixo torto e fan."""
    sol = sum(r[f'sil_{c}_{s}_solidity'] for c in ('f080', 'grip') for s in 'LR')
    axis = sum(r[f'sil_{c}_{s}_axis_deg'] for c in ('f080', 'grip') for s in 'LR')
    return (r['score6'] - r['sil_legibility']*14 - sol*260 + axis*1.6)

if __name__ == '__main__':
    for name in ('OHv5', 'OHv6', 'OJv6', 'OHv6b', 'OJv6b'):
        d = json.load(open(f'proj/dicts/depois_bracos{name}.json'))
        r = eval7(name, d, winding_fingers=True)
        print(name, 'clip', r['hand_clip'], 'fingwind', r['finger_wind_inside'],
              'cont', r['contact'], r['fingers_contact_ge1'], 'coverhi', r['cover_hi'],
              'palmwind', r['palm_wind_inside_L'], r['palm_wind_inside_R'],
              'vis_palm', r['occ_f080_palm_vis_L'], r['occ_f080_palm_vis_R'],
              'leg', r['sil_legibility'], 'score6', round(r['score6'], 1),
              'score7', round(r['score7'], 1), 'maxloc', r['maxloc_arm_proxy'], flush=True)
        for cam in ('f080', 'grip'):
            for s in 'LR':
                pre = f'sil_{cam}_{s}'
                print('  ', pre, 'vis', r[pre+'_vis_frac'], 'cells', r[pre+'_cells'],
                      'sol', r[pre+'_solidity'], 'ext', r[pre+'_extent'],
                      'elong', r[pre+'_elong'], 'axis', r[pre+'_axis_deg'],
                      'wxh', r[pre+'_w_px'], r[pre+'_h_px'], flush=True)
    # sanidade: cand7(BASE7) reproduz OHv6?
    d = cand7(BASE7)
    r = eval7('cand7_base', d)
    print('cand7_base leg', r['sil_legibility'], 'score7', round(r['score7'], 1),
          'cont', r['contact'], 'clip', r['hand_clip'], flush=True)
