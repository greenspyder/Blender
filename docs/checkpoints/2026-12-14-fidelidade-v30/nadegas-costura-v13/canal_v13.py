"""V13 costura nadegas: forma autorada JA NO FRAME POSADO (ass) + inversao
do skinning p/ rest com regularizacao. Alvo posado (frame DEF-spine, mm):
dois domos separados (picos ~200mm em x=+-58,y=105, calibrados na
superficie original posada z95~195-203), sulco/canal desenhado (gap
1,185xD, clearance +0,15..+0,25, sem cratera), feather p/ superficie
original na borda, avental tuck 7mm. Inversao por vertice: rest =
A^-1(alvo-t), A=sum w_b M_b (cond p95 4,13 medido); correcao vs rest
v12 suavizada no grafo + re-projecao iterada (regularizacao tipo
corrective/delta-mush: alvo posado manda, rest fica suave).
Topologia/pesos/tris = v12 (oclusores removidos); ride = v11C intacta.
Referencias: Blender Studio pose shape keys (esculpir no posado, delta
= bonito - deformado); delta mush (Mancewicz et al. 2014, suavizar +
repor detalhe); hyperspectral inverse skinning (Liu et al. 2020,
inversao LBS como problema regularizado)."""
import json, os, shutil
import numpy as np
from scipy.spatial import cKDTree
from scipy import sparse as sp

ROOT = os.path.dirname(os.path.abspath(__file__))
V12 = "/home/hatch/workspace/scratch/nadegas-costura-v12-2026-12-14"
V11 = "/home/hatch/workspace/scratch/nadegas-costura-v11-2026-12-14"
OUT = os.path.join(ROOT, "out13"); os.makedirs(OUT, exist_ok=True)
GAP_K = 1.185

r = json.load(open(f"{V12}/out/raw_ass.json"))
def mat12(a):
    B = np.array(a[:9]).reshape(3, 3).T; M = np.eye(4); M[:3, :3] = B; M[:3, 3] = a[9:12]; return M
name2idx = {n: i for i, n in enumerate(r["bone_names"])}
bind_names = r["bind_names"]
M = np.array([mat12(r["bone_global"][name2idx[bn]]) @ mat12(r["bind_poses"][bi])
              for bi, bn in enumerate(bind_names)])
G = mat12(r["bone_global"][name2idx["DEF-spine"]])
c = G[:3, 3]; lat = G[:3, 0]/np.linalg.norm(G[:3, 0]); up = G[:3, 1]/np.linalg.norm(G[:3, 1]); post = G[:3, 2]/np.linalg.norm(G[:3, 2])
s = r["meshes"]["body_011"][0]; rest = np.array(s["verts"]); n0 = len(rest)
bones0 = np.array(s["bones"]).reshape(-1, 4); w0 = np.array(s["weights"]).reshape(-1, 4)
def skin(P, b, w_):
    vh = np.hstack([P, np.ones((len(P), 1))]); out = np.zeros_like(P)
    for k in range(4): out += w_[:, k:k+1] * np.einsum('ij,ikj->ik', vh, M[b[:, k]])[:, :3]
    return out
def frame(P):
    rel = P - c; return np.stack([(rel @ lat)*1000, (rel @ up)*1000, (rel @ post)*1000], 1)
def to_world(F):
    return c + np.outer(F[:, 0]/1000, lat) + np.outer(F[:, 1]/1000, up) + np.outer(F[:, 2]/1000, post)
F0 = frame(skin(rest, bones0, w0))

def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def taper_y(y):
    return 0.10 + 0.90 * smooth(28, 62, y) * smooth(182, 148, y)
def z_surf(x, y):
    """Superficie posada alvo sem canal: base + domos gaussianos."""
    dome = np.exp(-(((np.abs(x) - 58.0) / 40.0) ** 2 + ((y - 105.0) / 58.0) ** 2))
    zbase = 118.0 + 30.0 * smooth(130, 178, y) - 25.0 * smooth(55, 20, y)
    return zbase + 82.0 * dome * (0.35 + 0.65 * taper_y(y))
def channel(x, y, rim, depth, x_mat=None, cyl_r=None):
    xm = x if x_mat is None else x_mat
    rim_z = z_surf(np.full_like(x, rim), y) - 1.0
    dep = depth * taper_y(y) ** 1.3
    zfloor = rim_z - dep
    rim_y = rim * (0.22 + 0.78 * taper_y(y))
    u = np.clip(np.abs(x) / np.maximum(rim_y, 1e-6), 0, 1)
    prof = 1.0 - (1.0 - u ** 2) ** 0.85
    zrel = dep * prof
    if cyl_r:
        rr_ = cyl_r + 4.0
        arc = rr_ - np.sqrt(np.maximum(rr_ ** 2 - np.minimum(np.abs(x), rr_ * 0.98) ** 2, 0.0))
        t_bl = smooth(0.65 * rim_y, rim_y, np.abs(x))
        zrel = (1 - t_bl) * np.minimum(arc, dep) + t_bl * dep
    zc = zfloor + zrel
    za = z_surf(xm, y)
    w = smooth(rim_y + 10, rim_y - 2, np.abs(x))
    return w * zc + (1 - w) * za, rim_z, zfloor

def vertex_normals(pos, tris):
    n = np.zeros_like(pos)
    a, b, cc = pos[tris[:, 0]], pos[tris[:, 1]], pos[tris[:, 2]]
    fn = np.cross(b - a, cc - a)
    for k in range(3): np.add.at(n, tris[:, k], fn)
    ln = np.linalg.norm(n, axis=1, keepdims=True)
    return n / np.maximum(ln, 1e-12)

stats = {}
for D in [int(d) for d in os.environ.get("DS","40,55,70").split(",")]:
    spec = json.load(open(f"{V12}/out12/spec_ass_d{D}.json"))
    src = np.array(spec["src_ids"]); boff = np.array(spec["base_offsets"], float)
    delta = np.array(spec["delta"], float)
    base12 = rest[src] + boff; base12[:n0] = rest; open12 = base12 + delta
    pb = np.array(spec["patch_bones"]); pw = np.array(spec["patch_weights"], float)
    npatch = len(pb); apron_start = npatch - 140
    tris = np.array(spec["tris_v11"])
    patch_tris = tris[(tris >= n0).any(1)] - n0
    patch_tris = patch_tris[(patch_tris >= 0).all(1)]
    pe = np.unique(np.sort(np.vstack([patch_tris[:, [0, 1]], patch_tris[:, [1, 2]],
                                      patch_tris[:, [2, 0]]]), axis=1), axis=0)
    Adj = sp.csr_matrix((np.ones(len(pe) * 2),
                         (np.r_[pe[:, 0], pe[:, 1]], np.r_[pe[:, 1], pe[:, 0]])),
                        shape=(npatch, npatch))
    dg = np.asarray(Adj.sum(1)).ravel(); AdjN = sp.diags(1 / np.maximum(dg, 1)) @ Adj
    # coordenadas materiais = grade verdadeira (px,py) do v11 (reconstruida;
    # mx,my do frame do spec misturam z_base em my e ondulam a grade -
    # lap do alvo 4,23mm antes do ARAP, rodada 2 rejeitada)
    def rho_dom(x, y):
        return ((np.abs(x) / 112.0) ** 4 + (np.abs(y - 38.0) / 100.0) ** 4) ** 0.25
    def ybot(x):
        return -10.0 - 30.0 * np.exp(-(((np.abs(x) - 58.0) / 40.0) ** 2))
    xs_half = [0, 4, 8, 12.5, 17, 22, 27.5, 33.5, 40, 47, 54, 61, 68, 75, 82, 89, 96, 104, 112]
    xs = np.array([-x for x in reversed(xs_half[1:])] + xs_half, float)
    ys = np.arange(-97.5, 140.1, 5.5)
    node_id = {}
    for j, yy in enumerate(ys):
        for i, xx in enumerate(xs):
            if rho_dom(xx, yy) <= 1.0 and yy >= ybot(xx):
                node_id[(i, j)] = len(node_id)
    import math as _math
    def warp(xx, yy):
        sgn = 1 if xx >= 0 else -1
        dx_, dy_ = xx - sgn * 60.0, yy - 8.0
        rr = _math.hypot(dx_, dy_)
        if rr < 1e-6: return xx, yy
        win = smooth(1.0, 0.82, rho_dom(xx, yy))
        f = 1 + 0.030 * _math.sin(2 * _math.pi * rr / 36.0) * _math.exp(-rr / 95.0) * win
        return sgn * 60.0 + dx_ * f, 8.0 + dy_ * f
    grid_xy = np.array([warp(xs[i], ys[j]) for (i, j) in sorted(node_id, key=node_id.get)])
    quads = []
    for (i, j), nid in list(node_id.items()):
        if all((i + di, j + dj) in node_id for di, dj in [(1, 0), (0, 1), (1, 1)]):
            quads.append([node_id[(i, j)], node_id[(i + 1, j)], node_id[(i + 1, j + 1)], node_id[(i, j + 1)]])
    used_nodes = sorted(set(sum([list(q) for q in quads], [])))
    grid_xy = grid_xy[used_nodes]
    assert len(grid_xy) == apron_start, (len(grid_xy), apron_start)
    # anel de borda + avental (mesma construcao v11)
    remap = {old: k for k, old in enumerate(used_nodes)}
    quads_r = [[remap[a] for a in q] for q in quads]
    edge_dir = {}
    for a, b, cc, d in quads_r:
        for e in [(a, b), (b, cc), (cc, d), (d, a)]:
            edge_dir.setdefault((min(e), max(e)), []).append(e)
    bnd = [v[0] for v in edge_dir.values() if len(v) == 1]
    nxt_map = {}
    for a, b in bnd: nxt_map.setdefault(a, []).append(b)
    ring = [bnd[0][0]]
    for _ in range(len(bnd) + 2):
        cands = [w for w in nxt_map.get(ring[-1], []) if w not in ring]
        if not cands: break
        ring.append(cands[0])
    assert len(ring) == 140, len(ring)
    apron_xy = []
    for nid in ring:
        p = grid_xy[nid]; dirv = p - np.array([0.0, 38.0])
        apron_xy.append(p + dirv / max(np.linalg.norm(dirv), 1e-9) * 14.0)
    patch_xy = np.vstack([grid_xy, np.array(apron_xy)])
    px, py = patch_xy[:, 0], patch_xy[:, 1]
    # mapa grade -> posado (mm, frame DEF-spine): domo px=+-60 -> x=+-55..58,
    # py=8 (centro do domo) -> y=105
    xt = px * 0.94
    yt = 105.0 + np.where(py >= 8.0, (py - 8.0) * 0.62, (py - 8.0) * 1.12)
    rho = rho_dom(px, py)
    w_feather = np.maximum(smooth(0.88, 0.99, rho),
                           np.maximum(smooth(-35, -58, py), smooth(115, 138, py)) * 0.7)
    w_feather = np.maximum(w_feather, smooth(14, 2, py - ybot(px)) * 0.5)
    w_feather[apron_start:] = 1.0
    # z_ref posado: superficie original (IDW) p/ feather/avental
    cand = np.where((np.abs(F0[:, 0]) < 170) & (F0[:, 1] > -40) & (F0[:, 1] < 230) & (F0[:, 2] > 0))[0]
    tree_xy = cKDTree(F0[cand][:, :2])
    _, nn = tree_xy.query(np.stack([xt, yt], 1), k=8)
    dxy = np.linalg.norm(np.stack([xt, yt], 1)[:, None, :] - F0[cand][nn][:, :, :2], axis=2)
    widw = 1.0 / np.maximum(dxy, 2.0) ** 2
    z_ref = (widw * F0[cand][nn][:, :, 2]).sum(1) / widw.sum(1)
    z_ref = np.minimum(z_ref, z_surf(xt, yt) + 28.0)
    for _ in range(12):  # z_ref sem degrau de shell (como v11 z_top)
        z_ref = z_ref + 0.5 * (AdjN @ z_ref - z_ref)
    # ---- alvo base (fechado): domos + preenchimento do sulco - vinco estreito
    rim = GAP_K * D / 2.0; depth = max(22.0, 0.28 * D) if D >= 55 else 15.0
    fill = 48.0 * np.exp(-((xt / 16.0) ** 2)) * taper_y(yt)
    vinco = 10.0 * np.exp(-((xt / 13.0) ** 2)) * taper_y(yt)
    z_base_a = z_surf(xt, yt) + fill - vinco
    z_base = (1 - w_feather) * z_base_a + w_feather * (z_ref - 3.0)
    # ---- alvo aberto: canal + abertura lateral (nunca cratera)
    dx_open = np.sign(xt) * (0.16 * D) * np.exp(-(((np.abs(xt) - 62) / 42) ** 2)) \
        * taper_y(yt) * smooth(1.0, 0.85, rho)
    x_open = xt + dx_open
    z_open_a, rim_z_arr, zfloor_arr = channel(x_open, yt, rim, depth, x_mat=xt, cyl_r=D / 2.0)
    lift = 8.0 * (D / 55.0) * np.exp(-(((np.abs(xt) - 52) / 46) ** 2)) * taper_y(yt) \
        * smooth(rim, rim + 18, np.abs(x_open))
    z_open = (1 - w_feather) * (z_open_a + lift) + w_feather * (z_ref - 3.0)
    # avental: fora +10mm, tuck 7mm abaixo da superficie original
    dirv = np.stack([xt, yt - 105.0], 1); dirv /= np.maximum(np.linalg.norm(dirv, axis=1, keepdims=True), 1e-9)
    xa, ya = xt.copy(), yt.copy()
    xa[apron_start:] += dirv[apron_start:, 0] * 4.0
    ya[apron_start:] += dirv[apron_start:, 1] * 4.0
    z_base[apron_start:] = z_ref[apron_start:] - 25.0
    z_open[apron_start:] = z_ref[apron_start:] - 25.0
    dx_open[apron_start:] = 0.0; x_open[apron_start:] = xa[apron_start:]
    base_mm = np.stack([xa, ya, z_base], 1)
    open_mm = np.stack([x_open, ya, z_open], 1)
    # ---- ARAP-lite posado: razoes de aresta aberto/base -> teto max_local
    def lap_med(F):
        return float(np.median(np.linalg.norm((F - AdjN @ F)[w_feather < 0.3], axis=1)))
    print(f"d{D} lap alvo base {lap_med(base_mm):.2f} aberto pre-ARAP {lap_med(open_mm):.2f}")
    for _ in range(3):  # suaviza alvo (anti-faceta), avental fixo
        base_mm = base_mm + 0.35 * (AdjN @ base_mm - base_mm) * (1 - w_feather)[:, None]
        open_mm = open_mm + 0.35 * (AdjN @ open_mm - open_mm) * (1 - w_feather)[:, None]
    base_mm[apron_start:, 2] = z_ref[apron_start:] - 25.0
    open_mm[apron_start:, 2] = z_ref[apron_start:] - 25.0
    print(f"d{D} lap alvo suavizado base {lap_med(base_mm):.2f} aberto {lap_med(open_mm):.2f}")
    l0p = np.linalg.norm(base_mm[pe[:, 0]] - base_mm[pe[:, 1]], axis=1)
    wmov = smooth(1.0, 0.92, rho); wmov[apron_start:] = 0.0
    def arap(open_mm, iters, maxmove_from=None):
        start = open_mm.copy()
        for it in range(iters):
            if it and it % 400 == 0:  # delta-mush leve: suaviza sem dobrar
                open_mm = open_mm + 0.15 * (AdjN @ open_mm - open_mm) * wmov[:, None]
            d_ = open_mm[pe[:, 1]] - open_mm[pe[:, 0]]
            ln = np.maximum(np.linalg.norm(d_, axis=1), 1e-9)
            tgt = np.clip(ln, l0p * 0.78, l0p * 1.22)
            corr = ((ln - tgt) / ln)[:, None] * d_ * 0.5
            wa, wb = wmov[pe[:, 0]], wmov[pe[:, 1]]; ws = np.maximum(wa + wb, 1e-9)
            mov = np.zeros_like(open_mm); wsum = np.zeros(len(open_mm))
            np.add.at(mov, pe[:, 0], corr * (2 * wa / ws)[:, None])
            np.add.at(mov, pe[:, 1], -corr * (2 * wb / ws)[:, None])
            np.add.at(wsum, pe[:, 0], 1); np.add.at(wsum, pe[:, 1], 1)
            open_mm = open_mm + mov / np.maximum(wsum, 1)[:, None] * 0.9 * wmov[:, None]
            open_mm[np.abs(xt) < 0.1, 0] = 0.0
            if maxmove_from is not None:
                dm = open_mm - maxmove_from
                dn = np.linalg.norm(dm, axis=1, keepdims=True)
                open_mm = maxmove_from + dm * np.minimum(1.0, 18.0 / np.maximum(dn, 1e-9))
        return open_mm
    open_mm = arap(open_mm, 3200, maxmove_from=open_mm.copy())
    print(f"d{D} lap aberto pos-ARAP {lap_med(open_mm):.2f}")
    def clearance_enforce(open_mm, margin):
        ax_z = zfloor_arr + D / 2.0
        vx, vz = open_mm[:, 0], open_mm[:, 2] - ax_z
        dist = np.hypot(vx, vz)
        need = (dist < D / 2.0 + margin) & (np.abs(open_mm[:, 0]) < rim + 2) \
            & (taper_y(yt) > 0.8) & (w_feather < 0.3) & (dist > 1e-6)
        if need.any():
            f = (D / 2.0 + margin) / dist[need]
            open_mm[need, 0] = vx[need] * f
            open_mm[need, 2] = ax_z[need] + vz[need] * f
        return open_mm, int(need.sum())
    open_mm, ncl = clearance_enforce(open_mm, 0.3)
    open_mm = arap(open_mm, 400)
    open_mm, ncl2 = clearance_enforce(open_mm, 0.30)
    open_mm = arap(open_mm, 120)
    open_mm, ncl3 = clearance_enforce(open_mm, 0.27)
    # anti-cratera: domo aberto nunca abaixo da base (nodo material)
    dome_floor = (np.abs(xt) > rim + 8) & (w_feather < 0.6)
    for _ in range(3):
        open_mm[dome_floor, 2] = np.maximum(open_mm[dome_floor, 2], base_mm[dome_floor, 2] + 0.2)
        open_mm = arap(open_mm, 200)
        open_mm, _ = clearance_enforce(open_mm, 0.27)
    open_mm[dome_floor, 2] = np.maximum(open_mm[dome_floor, 2], base_mm[dome_floor, 2] + 0.2)
    print(f"d{D} lap aberto final {lap_med(open_mm):.2f}")
    # ---- inversao do skinning com regularizacao
    A = np.zeros((npatch, 3, 3)); t = np.zeros((npatch, 3))
    for k in range(4):
        A += pw[:, k][:, None, None] * M[pb[:, k]][:, :3, :3]
        t += pw[:, k][:, None] * M[pb[:, k]][:, :3, 3]
    Ainv = np.linalg.inv(A)
    # grafo do patch (AdjN) ja construido acima
    # ancora so no avental (tuck); interior/borda: inversao quase exata
    # (cond max 4,35). Regularizacao = suavizar so a componente de alta
    # frequencia da correcao + re-projecao ate erro posado < 0,3mm.
    # (v13 rodada 1: suavizacao forte 24x0,45 destruiu a correcao de
    # ~50mm: erro p95 6,95mm, max_local 3,73 - rejeitada.)
    anchor = np.ones(npatch); anchor[apron_start:] = 0.8
    def invert(target_mm, rest_ref):
        target_w = to_world(target_mm)
        rest_exact = np.einsum('ijk,ik->ij', Ainv, target_w - t)
        corr = (rest_exact - rest_ref) * anchor[:, None]
        for _ in range(3):  # regularizacao leve (alta frequencia)
            corr = corr + 0.30 * (AdjN @ corr - corr)
        rest_new = rest_ref + corr
        for _ in range(16):  # re-projecao convergente
            err_w = target_w - skin(rest_new, pb, pw)
            if np.percentile(np.linalg.norm(err_w, axis=1) * 1000, 95) < 0.3:
                break
            step = np.einsum('ijk,ik->ij', Ainv, err_w) * anchor[:, None]
            step = step + 0.20 * (AdjN @ step - step)
            rest_new = rest_new + 0.85 * step
        return rest_new
    base_rest = invert(base_mm, base12[n0:])
    open_rest = invert(open_mm, open12[n0:])
    # ---- metricas posadas (re-skinning do rest invertido)
    FPb = frame(skin(base_rest, pb, pw)); FPo = frame(skin(open_rest, pb, pw))
    FP12 = frame(skin(open12[n0:], pb, pw))
    interior = w_feather < 0.3
    err_b = np.linalg.norm(FPb - base_mm, axis=1); err_o = np.linalg.norm(FPo - open_mm, axis=1)
    l1p = np.linalg.norm(FPo[pe[:, 0]] - FPo[pe[:, 1]], axis=1)
    l0q = np.linalg.norm(FPb[pe[:, 0]] - FPb[pe[:, 1]], axis=1)
    ratio = np.abs(l1p - l0q) / np.maximum(l0q, 1e-9)
    wall = (np.abs(open_mm[pe[:, 0], 0]) < rim + 6) & (np.abs(open_mm[pe[:, 1], 0]) < rim + 6)
    central = np.abs(yt) < 150
    zfloor_c = float(np.median(zfloor_arr[(np.abs(yt - 105) < 45) & (np.abs(xt) < 5)]))
    wall_pts = (np.abs(FPo[:, 0]) <= rim + 2) & (np.abs(yt - 105) < 45) & interior
    dist_axis = np.hypot(FPo[wall_pts, 0], FPo[wall_pts, 2] - (zfloor_arr[wall_pts] + D / 2.0))
    clearance = float(dist_axis.min() - D / 2.0)
    dome_nodes = (np.abs(xt) > rim + 14) & (w_feather < 0.5)
    dz_dome = FPo[dome_nodes, 2] - FPb[dome_nodes, 2]
    min_dz = float(dz_dome.min())
    _am = np.where(dome_nodes)[0][int(np.argmin(dz_dome))]
    print(f"d{D} min_dz {min_dz:.2f} em xt={xt[_am]:.0f} yt={yt[_am]:.0f} feather={w_feather[_am]:.2f} dz p1/p5 {np.percentile(dz_dome,[1,5]).round(2)}")
    # separacao dos domos (aberto e base): pico por lado x sulco central
    def sep(F):
        pk = []
        for sgn in (-1, 1):
            m = (np.sign(F[:, 0]) == sgn) & (np.abs(np.abs(F[:, 0]) - 58) < 25) & (np.abs(F[:, 1] - 105) < 35) & interior
            pk.append(float(F[m, 2].max()))
        m0 = (np.abs(F[:, 0]) < 6) & (np.abs(F[:, 1] - 105) < 20) & interior
        return pk, float(np.median(F[m0, 2]))
    pk_o, sul_o = sep(FPo); pk_b, sul_b = sep(FPb); pk_12, sul_12 = sep(FP12)
    # suavidade posada: |laplaciano| mediano interior (mm)
    # stretch posado vs rest (arestas)
    def stretch(restP, F):
        a = np.linalg.norm(restP[pe[:, 0]] - restP[pe[:, 1]], axis=1)
        b = np.linalg.norm(F[pe[:, 0]] - F[pe[:, 1]], axis=1) / 1000.0
        rr = b / np.maximum(a, 1e-9)
        return dict(p50=round(float(np.median(rr)), 3), p95=round(float(np.percentile(rr, 95)), 3),
                    max=round(float(rr.max()), 3))
    sv = np.linalg.svd(A, compute_uv=False)
    st = dict(spec["stats"])
    st.update({
        "var": "C13", "frame_alvo": "posado_DEF-spine",
        "gap_over_D": GAP_K, "gap_central_mm": round(2 * rim, 1),
        "clearance_cilindro_mm": round(clearance, 2),
        "interpenetracao_mm": round(max(0.0, -clearance), 2),
        "min_dz_domo_mm": round(min_dz, 2),
        "max_local_patch": [round(float(ratio.max()), 3), round(float(np.percentile(ratio, 95)), 3), int(len(ratio))],
        "max_local_wall": [round(float(ratio[wall].max()), 3), round(float(np.percentile(ratio[wall], 95)), 3), int(wall.sum())],
        "dome_peak_z_mm": round(max(pk_o), 1), "cleft_floor_z_mm": round(sul_o, 1),
        "inversao": {
            "cond_p50": round(float(np.median(sv[:, 0] / sv[:, 2])), 2),
            "cond_p95": round(float(np.percentile(sv[:, 0] / sv[:, 2], 95)), 2),
            "cond_max": round(float((sv[:, 0] / sv[:, 2]).max()), 2),
            "erro_posado_base_mm": [round(float(np.percentile(err_b[interior], q)), 2) for q in (50, 95, 100)],
            "erro_posado_aberto_mm": [round(float(np.percentile(err_o[interior], q)), 2) for q in (50, 95, 100)],
            "rest_disp_vs_v12_mm": [round(float(np.percentile(np.linalg.norm(open_rest - open12[n0:], axis=1) * 1000, q)), 1) for q in (50, 95, 100)],
        },
        "domos": {"v12_picos": [round(v, 1) for v in pk_12], "v12_sulco": round(sul_12, 1),
                  "v13_base_picos": [round(v, 1) for v in pk_b], "v13_base_sulco": round(sul_b, 1),
                  "v13_aberto_picos": [round(v, 1) for v in pk_o], "v13_aberto_sulco": round(sul_o, 1)},
        "laplaciano_posado_med_mm": {"v12": round(lap_med(FP12), 2), "v13_aberto": round(lap_med(FPo), 2),
                                     "v13_base": round(lap_med(FPb), 2)},
        "laplaciano_rest_med_mm": {"v12": round(float(np.median(np.linalg.norm((open12[n0:] - AdjN @ open12[n0:])[interior], axis=1)) * 1000), 2),
                                   "v13_aberto": round(float(np.median(np.linalg.norm((open_rest - AdjN @ open_rest)[interior], axis=1)) * 1000), 2)},
        "stretch_posado": {"v12": stretch(open12[n0:], FP12), "v13_aberto": stretch(open_rest, FPo)},
        "clearance_enforce_nodes": [ncl, ncl2, ncl3],
        "patch_posed_bbox": {"x": [round(float(FPo[:, 0].min()), 0), round(float(FPo[:, 0].max()), 0)],
                             "y": [round(float(FPo[:, 1].min()), 0), round(float(FPo[:, 1].max()), 0)],
                             "z": [round(float(FPo[:, 2].min()), 0), round(float(FPo[:, 2].max()), 0)]},
    })
    # ---- normais: alvo posado -> rest via A^T
    nb_posed = vertex_normals(to_world(base_mm), patch_tris)
    no_posed = vertex_normals(to_world(open_mm), patch_tris)
    def n_to_rest(n_posed):
        nr = np.einsum('ijk,ik->ij', np.transpose(A, (0, 2, 1)), n_posed)
        return nr / np.maximum(np.linalg.norm(nr, axis=1, keepdims=True), 1e-12)
    nb_rest, no_rest = n_to_rest(nb_posed), n_to_rest(no_posed)
    # ---- oclusores mantidos vs patch v13 (dentes/flap na frente do alvo)
    tree_p = cKDTree(FPo[:, :2])
    kept_mask = (tris < n0).all(1); kept = tris[kept_mask]
    kc = F0[kept].mean(1)
    dxy_k, nn_k = tree_p.query(kc[:, :2], k=6); pz_k = FPo[nn_k, 2].max(1)
    occ = (kc[:, 2] > pz_k + 0) & (dxy_k[:, 0] < 16) & (kc[:, 1] < 170) & (kc[:, 1] > 0) & (np.abs(kc[:, 0]) < 130)
    occ_verts = set(kept[occ].ravel().tolist())
    near = np.array([bool(set(t_.tolist()) & occ_verts) for t_ in kept])
    occ2 = occ | (near & (kc[:, 2] > pz_k - 8) & (dxy_k[:, 0] < 22) & (kc[:, 1] < 140))
    # flap central inferior: remanescente do shell abaixo do patch
    flap = (np.abs(kc[:, 0]) < 55) & (kc[:, 1] > 0) & (kc[:, 1] < 68) & (kc[:, 2] > 55)
    occ2 = occ2 | flap
    st["flap_inferior_removidos"] = int(flap.sum())
    print(f"d{D} flap inferior removidos {int(flap.sum())}")
    tris13 = np.delete(tris, np.where(kept_mask)[0][occ2], axis=0)
    st["oclusores_v13_removidos"] = int(occ2.sum())
    print(f"d{D} oclusores v13 removidos {int(occ2.sum())} (strict {int(occ.sum())})")
    # ---- shade: casar tom do domo mantido + sulco legivel
    shade13 = (0.78 - 0.38 * np.exp(-((px / 17.0) ** 2)) * taper_y(yt)
               - 0.12 * smooth(70, 45, yt) * np.exp(-(((np.abs(px) - 58) / 40.0) ** 2)))
    shade13[apron_start:] = 0.78
    # ---- spec v13
    spec13 = dict(spec); spec13["var"] = "C13"; spec13["stats"] = st
    spec13["tris_v11"] = tris13.tolist()
    spec13["patch_shade"] = np.round(shade13, 4).tolist()
    boff13 = np.zeros_like(boff); boff13[n0:] = base_rest - rest[src[n0:]]
    delta13 = np.zeros_like(delta); delta13[n0:] = open_rest - base_rest
    nd13 = np.array(spec["normal_delta"], float); nd13[n0:] = no_rest - nb_rest
    spec13["base_offsets"] = np.round(boff13, 6).tolist()
    spec13["delta"] = np.round(delta13, 6).tolist()
    spec13["normal_delta"] = np.round(nd13, 6).tolist()
    spec13["patch_base_normal"] = np.round(nb_rest, 6).tolist()
    spec13["v13"] = {"metodo": "alvo_posado+inversao_regularizada", "D_mm": D}
    json.dump(spec13, open(f"{OUT}/spec_ass_d{D}.json", "w"))
    stats[f"ass_d{D}"] = st
    _we = pe[int(np.argmax(ratio))]
    print(f"d{D} pior aresta ratio {ratio.max():.3f} nos {_we} xt {xt[_we].round(0)} yt {yt[_we].round(0)} feather {w_feather[_we].round(2)}")
    print(f"d{D} max_local {st['max_local_patch']} wall {st['max_local_wall']} clearance {clearance:.2f} "
          f"min_dz {min_dz:.2f} picos {pk_o} sulco {sul_o:.1f} (v12 {pk_12}/{sul_12:.1f}) "
          f"err_aberto p95 {np.percentile(err_o[interior],95):.2f} lap {lap_med(FP12):.2f}->{lap_med(FPo):.2f}")
for D in (40, 55, 70):  # ride intacta v11C
    shutil.copy(f"{V11}/out/spec_ride_d{D}.json", f"{OUT}/spec_ride_d{D}.json")
    stats[f"ride_d{D}"] = json.load(open(f"{V11}/out/spec_ride_d{D}.json"))["stats"]
json.dump(stats, open(f"{OUT}/stats_v13.json", "w"), indent=1)
print("OK", OUT)
