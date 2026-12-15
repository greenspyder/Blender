"""v6: metrica de oclusao/projecao visivel do dorso/palma nas cameras
f080close/gripclose (mesmas do render_bracos2.gd) + teste dentro/fora
na malha da peca por winding number generalizado (substitui o proxy
elipse palm_clip_e1). Objetivo: projecao visivel do dorso sem esconder
atras de peito/manga, mantendo clip dedos 0 / contato / max_local.
Coordenacao maos v15/squeeze: NENHUM decurl de dict de maos/squeeze e
empilhado sobre o dict de bracos; curl/fan aqui sao os da v5 (braco),
a forma da mao (v15) e o squeeze entram como frentes separadas.
Refs: winding number Jacobson et al. 2013 (dentro/fora robusto p/
malha nao-estanque); oclusao por projecao em depth-buffer / raycast da
camera (visibilidade = fracao projetada nao-ocluida); dorso como plano
amplo, dedos agrupados (ver REFERENCIAS.md). So scratch, OH/OJ e
alta/baixa abertos."""
from build_v5 import *
from build_v5 import _posed_idx
import json, copy

# ---------- peca: triangulos posados (prim0) p/ winding number ----------
_js, _bin = load_glb('proj/penis_hibana.glb')
_pr = _js['meshes'][0]['primitives'][0]
_pen_pos = pen_posed()[0]
_pen_idx = acc_data(_js, _bin, _pr['indices']).reshape(-1, 3).astype(int)
PEN_TRIS = _pen_pos[_pen_idx]           # (T,3,3)
print('pen tris', len(PEN_TRIS), flush=True)

def winding(points, tris=PEN_TRIS):
    """Winding number generalizado (Jacobson/Kavan/Sorkine-Hornung 2013):
    soma dos angulos solidos assinados / 4pi. ~1 dentro, ~0 fora,
    0.5 na superficie; robusto a furos/auto-intersecao."""
    pts = np.atleast_2d(np.asarray(points, float))
    out = np.empty(len(pts))
    A, B, C = tris[:, 0], tris[:, 1], tris[:, 2]
    for i in range(0, len(pts), 64):
        p = pts[i:i+64][:, None, :]                    # (n,1,3)
        a, b, c = A[None]-p, B[None]-p, C[None]-p
        la = np.linalg.norm(a, axis=2); lb = np.linalg.norm(b, axis=2); lc = np.linalg.norm(c, axis=2)
        det = np.einsum('nti,nti->nt', a, np.cross(b, c))
        den = (la*lb*lc + la*np.einsum('nti,nti->nt', b, c)
               + lb*np.einsum('nti,nti->nt', c, a) + lc*np.einsum('nti,nti->nt', a, b))
        out[i:i+64] = np.arctan2(det, den).sum(axis=1) / (2*np.pi)
    return out

# ---------- oclusores: corpo posado + manga/casaco body.010* ----------
# body.011 (sim.prim, morphs MW_O via p_morph) + prims body.010/body_010*
# (manga/casaco; sem morphs de driver offline, declarado) .
_occ_prims = []
for _ni, _name, _pi, _prim, _m in sim.c.meshes():
    if _name.startswith(('body.010', 'body_010')):
        _pos, _idx, _j, _w = sim.c.prim_arrays(_prim)
        _occ_prims.append((_name, _pos, _j, _w, _idx.reshape(-1, 3)))
print('occ prims body010', [(n, len(p)) for n, p, j, w, _i in _occ_prims], flush=True)

def _posed_prim(sm, pos, joints, weights):
    ph = np.concatenate([pos, np.ones((len(pos), 1))], axis=1)
    return np.einsum('nk,nkij,nj->ni', weights, sm[joints], ph)[:, :3]

# mascara mao/palma/dedos no body.011 (excluir a propria mao do oclusor)
_idx_all = np.arange(len(sim.rest))
_handlike = np.array([n.startswith(('DEF-palm', 'DEF-hand', 'DEF-f_', 'DEF-thumb')) for n in dom])
_side_of = np.array([n[-1] if n[-2:] in ('.L', '.R') else '' for n in dom])

def cameras(d):
    """Mesmas cameras do render_bracos2.gd (fov 35, 720x960)."""
    chest = (joint(d, 'DEF-breast.L') + joint(d, 'DEF-breast.R')) / 2
    torso_mid = chest + np.array([0, -0.22, 0])
    grip_mid = (joint(d, 'DEF-hand.L') + joint(d, 'DEF-hand.R')) / 2 + np.array([0, -0.04, 0.03])
    return {
        'f080': (torso_mid + np.array([0, 0.22, 1.18]), torso_mid),
        'grip': (grip_mid + np.array([0.12, 0.10, 0.62]), grip_mid),
    }

def _project(pts, cam_pos, target, W=360, H=480, fov_deg=35.0):
    fwd = target - cam_pos; fwd /= np.linalg.norm(fwd)
    right = np.cross(fwd, [0, 1, 0]); right /= np.linalg.norm(right)
    up = np.cross(right, fwd)
    rel = pts - cam_pos
    depth = rel @ fwd
    fy = (H/2) / np.tan(np.deg2rad(fov_deg/2)); fx = fy
    u = W/2 + fx * (rel @ right) / np.maximum(depth, 1e-6)
    v = H/2 - fy * (rel @ up) / np.maximum(depth, 1e-6)
    return u, v, depth

_body_tris = sim.idx.reshape(-1, 3)
_tri_tag = np.zeros(len(_body_tris), dtype=int)  # 1=L mao, 2=R mao (propria mao nao oclui)
for _s, _tag in (('L', 1), ('R', 2)):
    _own = _handlike & (_side_of == _s)
    _tri_tag[_own[_body_tris].any(axis=1)] = _tag

def occlusion(d, sm, palm_by_side, hand_by_side):
    """Fracao visivel dos verts de palma e mao por lado/camera: raycast
    da camera contra triangulos oclusores (corpo sem a propria mao +
    manga/casaco body.010 + peca), bins 2D 8px, baricentrico+depth
    interpolado; ocluido se depth_oclusor < depth_vert - 3mm.
    Maos dele (hands_pov) fora do modelo offline, declarado."""
    body = _posed_idx(sm, _idx_all)
    tris_list = [body[_body_tris]]; tags = [_tri_tag]
    off = 0
    sleeve_verts = []
    for _n, p, j, w, idx in _occ_prims:
        sleeve_verts.append(_posed_prim(sm, p, j, w))
    sleeve = np.vstack(sleeve_verts)
    for (_n, p, j, w, idx) in _occ_prims:
        tris_list.append(sleeve[off:off+len(p)][idx]); tags.append(np.zeros(len(idx), dtype=int)); off += len(p)
    tris_list.append(PEN_TRIS); tags.append(np.zeros(len(PEN_TRIS), dtype=int))
    tris = np.vstack(tris_list); tag = np.concatenate(tags)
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
            for kind, pts in (('palm', palm_by_side[s]), ('hand', hand_by_side[s])):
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
                res[f'occ_{cam_name}_{kind}_vis_{s}'] = round(float(vis.mean()), 3)
                res[f'occ_{cam_name}_{kind}_inframe_{s}'] = round(float(inframe.mean()), 3)
                cells = len(set(zip((pv[vis]//2).astype(int).tolist(), (pu[vis]//2).astype(int).tolist()))) if vis.any() else 0
                res[f'occ_{cam_name}_{kind}_cells_{s}'] = int(cells)
    return res

def eval6(label, d, winding_fingers=False):
    r = eval5(label, d)
    glob = sim.c.global_mats(d)
    sm = np.stack([glob[j] @ sim.c.ibm[k] for k, j in enumerate(sim.c.joints)])
    palm_all = _posed_idx(sm, idx_palm)
    h = _posed_idx(sm, idx_hand)
    palm_by, hand_by = {}, {}
    for s in 'LR':
        palm_by[s] = palm_all[np.array([n.endswith('.'+s) for n in pdom])]
        hand_by[s] = np.vstack([h[np.array([n.endswith('.'+s) for n in hdom])], palm_by[s]])
        w = winding(palm_by[s])
        r[f'palm_wind_inside_{s}'] = int((w > 0.5).sum())
        r[f'palm_wind_max_{s}'] = round(float(w.max()), 3)
        r[f'palm_wind_mean_{s}'] = round(float(w.mean()), 3)
    if winding_fingers:
        f = _posed_idx(sm, np.where(sim.fing_mask)[0])
        wf = winding(f)
        r['finger_wind_inside'] = int((wf > 0.5).sum())
        r['finger_wind_max'] = round(float(wf.max()), 3)
    r.update(occlusion(d, sm, palm_by, hand_by))
    r['score6'] = score6(r)
    return r

def score6(r):
    # duros: clip dedos (proxy elipse herdado) + palma dentro da malha
    # (winding) ; visibilidade dorso f080/grip e o alvo novo; contato/
    # cover/max_local/peito_in mantidos sem afrouxar.
    vis = (r['occ_f080_palm_vis_L'] + r['occ_f080_palm_vis_R']
           + r['occ_grip_palm_vis_L'] + r['occ_grip_palm_vis_R'])
    cells = (r['occ_f080_palm_cells_L'] + r['occ_f080_palm_cells_R']
             + r['occ_grip_palm_cells_L'] + r['occ_grip_palm_cells_R'])
    return (r['hand_clip']*2000 + r['hand_deep']*1000
            + (r['palm_wind_inside_L'] + r['palm_wind_inside_R'])*40
            - vis*900 - cells*1.5
            - r['contact_cap']*2 - r['fingers_contact_ge1']*50
            - r['cover_hi']*0.5 - r['cover_front']*0.3
            - (r['palm_contact_L'] + r['palm_contact_R'])*3
            + max(0, r['palm_mind_L_mm']-3)*25 + max(0, r['palm_mind_R_mm']-3)*25
            + (1-r['palm_normal_absz_L'])*300 + (1-r['palm_normal_absz_R'])*300
            + r['fan_max_deg_L']*4 + r['fan_max_deg_R']*4
            - min(r['elbow_out_L'], 150)*0.8 - min(r['elbow_out_R'], 160)*0.4
            + r['breast_in']*1.2 + max(0, 12-r['trunk_mind_mm'])*8
            + max(0, r['maxloc_arm_proxy']-7.1)*120
            + max(0, r['mind_mm']-4)*4
            + max(0, r['wrist_bend_deg_L']-75)*3 + max(0, r['wrist_bend_deg_R']-75)*3
            - (r['knuckle_L'][1] + r['knuckle_R'][1])*60
            + max(0, 55-r['contact'])*30 + max(0, 400-r['cover_hi'])*2
            + max(0, 30-r['palm_contact_L'])*10 + max(0, 30-r['palm_contact_R'])*10
            + max(0, 9-r['fingers_contact_ge1'])*200)

if __name__ == '__main__':
    # sanidade winding: centro da haste dentro, longe fora
    print('wind centro haste', winding([[0.0, 0.70, 0.20], [0.0, 0.70, 0.45], [0.3, 0.7, 0.2]]))
    for name in ('OHv5', 'OJv5', 'OHv5b', 'OHv4', 'OHv3'):
        d = json.load(open(f'proj/dicts/depois_bracos{name}.json'))
        r = eval6(name, d, winding_fingers=True)
        print(name, 'clip', r['hand_clip'], 'cont', r['contact'], r['fingers_contact_ge1'],
              'coverhi', r['cover_hi'], 'palmwind_in', r['palm_wind_inside_L'], r['palm_wind_inside_R'],
              'palmclip_e1', r['palm_clip_e1_L'], r['palm_clip_e1_R'],
              'fingwind_in', r.get('finger_wind_inside'),
              'vis_f080_palm', r['occ_f080_palm_vis_L'], r['occ_f080_palm_vis_R'],
              'vis_grip_palm', r['occ_grip_palm_vis_L'], r['occ_grip_palm_vis_R'],
              'cells_f080', r['occ_f080_palm_cells_L'], r['occ_f080_palm_cells_R'],
              'cells_grip', r['occ_grip_palm_cells_L'], r['occ_grip_palm_cells_R'],
              'maxloc', r['maxloc_arm_proxy'], r['maxloc_arm_p99_proxy'],
              'score6', round(r['score6'], 1), flush=True)

MID_CURLS = {'f_index': 0.14, 'f_middle': 0.10, 'f_ring': 0.15, 'f_pinky': 0.22}
def cand(p, pole_r=(-1, -0.55, 0.05)):
    """Candidato v6 a partir de params do sweep (curl = escala do curl
    de braco v5; nenhum decurl maos/squeeze empilhado)."""
    curls = {f: min(0.6, v*p['curls']) for f, v in MID_CURLS.items()}
    return build_v5((p['xl'], p['yl'], p['zl']), (p['xr'], p['yr'], p['zr']),
        (1, p['pole_ly'], p['pole_lz']), pole_r,
        medial=(p['medial'], p['medial']), back=(p['back'], p['back']),
        tilt=(p['tilt'], p['tilt']), curls=curls, thumbf=(0.68, 0.9),
        fan={'f_index': (24, 12), 'f_ring': 3, 'f_pinky': -4},
        roll=(p['roll'], p['roll']+0.05), twist=(-40, 0))
