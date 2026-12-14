#!/usr/bin/env python3
"""V15 costura nadegas: suavizar dobra restaurada v14 + tom dos domos.

Base = spec v14 (geometria do patch/dommos/sulco/gap/max_local intactos).
Diagnostico medido: tris restaurados v14 sao 71% centrais (|x|<35) com
normal posada mediana nz=-0,16 (superficie interna) - e isso que le
facetado/jagged com triangulos de lineart (outline de profundidade).
Mudancas v15:
1. SAIA DE PATCH sobre a dobra (fairing): grade suave x[-114,114] do
   underside dos domos (y~84, z amostrado do patch) ate a dobra
   (y 26 centro -> 40 lados, z amostrado do shell mantido +2mm),
   perfil concavo (vinco perto da base), fairing Taubin lambda/mu com
   bordas pinadas (sem encolher). Teto de clearance: nenhum vertice da
   saia entra no cilindro do canal (dist_eixo >= D/2+2 onde taper>=0,3)
   => clearance positivo/interpenetracao 0 preservados, gap 1,185D e
   domos/sulco intocados. Saia igual em base/aberto (delta 0 =>
   max_local da saia 0), shade com feather ate 1,0 exato na borda
   inferior/lateral (sem degrau), normais da grade suavizadas.
2. FILTRO dos restaurados: removidos os que furam a saia
   (centroide z > z_saia(x,y)-3 dentro do dominio) ou internos
   (nz<-0,2 no dominio) - spikes/lineart da regiao somem atras da saia;
   o resto fica como fechamento atras dela.
3. TOM DOMOS: shade interior 0,85->0,79 (tan mais perto do V30/coxas,
   borda continua 1,0 exato via feather), sulco 0,46/15mm -> 0,52/17mm
   (mais legivel), AO da dobra 0,18->0,22. Normais: suavizacao
   bilateral mais forte nos domos (16x0,35, limiar 0,10) protegendo o
   sulco (|x|<22 peso reduzido) - anti-mancha especular sem lavar vinco.
Ride = v11C intacta (copia exata da v14). Dose nao presumida: d40/55/70.
Referencias: Taubin 1995 lambda/mu fairing sem shrinkage
(https://cstopics.com/encyclopedia/graphics/geometry-processing/mesh-algorithms/mesh-smoothing-laplacian-taubin);
dobra glutea/loops (Reallusion CC Body Topology Guide, via v14);
vertex color albedo Godot (via v14)."""
import json, os, shutil
import numpy as np
from scipy.spatial import cKDTree
from scipy import sparse as sp

ROOT = os.path.dirname(os.path.abspath(__file__))
V14 = "/home/hatch/workspace/scratch/nadegas-costura-v14-2026-12-14"
V13 = "/home/hatch/workspace/scratch/nadegas-costura-v13-2026-12-14"
V12 = "/home/hatch/workspace/scratch/nadegas-costura-v12-2026-12-14"
OUT = os.path.join(ROOT, "out"); os.makedirs(OUT, exist_ok=True)
GAP_K = 1.185
SHADE_IN = float(os.environ.get("SHADE_IN", "0.79"))

r = json.load(open(f"{V12}/out/raw_ass.json"))
def mat12(a):
    B = np.array(a[:9]).reshape(3, 3).T; M = np.eye(4); M[:3, :3] = B; M[:3, 3] = a[9:12]; return M
name2idx = {n: i for i, n in enumerate(r["bone_names"])}
M = np.array([mat12(r["bone_global"][name2idx[bn]]) @ mat12(r["bind_poses"][bi])
              for bi, bn in enumerate(r["bind_names"])])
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
    dome = np.exp(-(((np.abs(x) - 58.0) / 40.0) ** 2 + ((y - 105.0) / 58.0) ** 2))
    zbase = 118.0 + 30.0 * smooth(130, 178, y) - 25.0 * smooth(55, 20, y)
    return zbase + 82.0 * dome * (0.35 + 0.65 * taper_y(y))
def axis_z(y, D):
    rim = GAP_K * D / 2.0
    depth = max(22.0, 0.28 * D) if D >= 55 else 15.0
    rim_z = z_surf(np.full_like(np.asarray(y, float), rim), y) - 1.0
    return rim_z - depth * taper_y(y) ** 1.3 + D / 2.0
def vertex_normals(pos, tris):
    n = np.zeros_like(pos)
    a, b, cc = pos[tris[:, 0]], pos[tris[:, 1]], pos[tris[:, 2]]
    fn = np.cross(b - a, cc - a)
    for k in range(3): np.add.at(n, tris[:, k], fn)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
def movavg(v, k=5):
    pad = np.pad(v, k//2, mode="edge")
    return np.convolve(pad, np.ones(k)/k, mode="valid")

stats = {}
for D in [int(d) for d in os.environ.get("DS", "40,55,70").split(",")]:
    spec = json.load(open(f"{V14}/out/spec_ass_d{D}.json"))
    spec13 = json.load(open(f"{V13}/out13/spec_ass_d{D}.json"))
    src = np.array(spec["src_ids"]); boff = np.array(spec["base_offsets"], float)
    delta = np.array(spec["delta"], float)
    pb = np.array(spec["patch_bones"]); pw = np.array(spec["patch_weights"], float)
    npatch = len(pb); apron_start = npatch - 140
    base_rest = rest[src[n0:]] + boff[n0:]; open_rest = base_rest + delta[n0:]
    FPb = frame(skin(base_rest, pb, pw)); FPo = frame(skin(open_rest, pb, pw))
    tris = np.array(spec["tris_v11"])
    tris13 = set(map(tuple, np.array(spec13["tris_v11"]).tolist()))
    is_restored = np.array([tuple(t) not in tris13 for t in tris])
    restored = tris[is_restored]
    kept_orig = tris[(tris < n0).all(1) & ~is_restored]
    shell_verts = np.unique(kept_orig.ravel())
    # ---------- saia: grade x cols, t rows ----------
    xs = np.arange(-114.0, 114.1, 6.0); ncol = len(xs)
    ts = np.linspace(0, 1, 14); nrow = len(ts)
    y_top = 84.0 - 10.0 * smooth(70, 114, np.abs(xs))
    y_bot = 16.0 + 24.0 * smooth(40, 110, np.abs(xs))  # v15b: desce no centro p/ cobrir spike da ponta
    # z_top amostrado do patch (sem apron), z_bot do shell mantido
    def sample_z(F, yq, half=12.0, pct=90, xq=None):
        xq = xs if xq is None else xq
        out = np.full(len(xq), np.nan)
        for i, x in enumerate(xq):
            m = (np.abs(F[:, 0] - x) < 7) & (np.abs(F[:, 1] - yq[i]) < half)
            if m.sum() >= 3: out[i] = np.percentile(F[m, 2], pct)
        good = ~np.isnan(out)
        out = np.interp(xq, xq[good], out[good])
        return movavg(movavg(out))
    z_top = sample_z(FPo[:apron_start], y_top) + 0.2  # v15b: offset minimo anti-seam de profundidade
    z_bot = sample_z(F0[shell_verts], y_bot) + 2.0
    z_bot = np.minimum(z_bot, z_top - 18.0)
    X = np.repeat(xs[None, :], nrow, 0)
    Y = y_top[None, :] + (y_bot - y_top)[None, :] * ts[:, None]
    prof = ts ** 1.35  # concavo: vinco perto da base
    Z = z_top[None, :] + (z_bot - z_top)[None, :] * prof[:, None]
    # laterais: fundir no shell amostrado na mesma altura
    for i, x in enumerate(xs):
        if abs(x) > 96:
            w = smooth(96, 114, abs(x))
            zs = sample_z(F0[shell_verts], Y[:, i], half=10.0, xq=np.full(nrow, x)) + 2.0
            Z[:, i] = Z[:, i] * (1 - w) + np.maximum(zs, Z[:, i] - 25.0) * w
    # teto de clearance do cilindro do canal
    az = axis_z(Y, D)
    rad = D / 2.0 + 2.0
    inside_x = np.abs(X) < rad
    zcap = az - np.sqrt(np.maximum(rad**2 - X**2, 0.0))
    cap_mask = inside_x & (taper_y(Y) >= 0.30)
    Z = np.where(cap_mask, np.minimum(Z, zcap), Z)
    # fairing Taubin na grade (bordas pinadas), so z
    for _ in range(24):
        for lam in (0.45, -0.48):
            lap = np.zeros_like(Z)
            lap[1:-1, 1:-1] = (Z[:-2, 1:-1] + Z[2:, 1:-1] + Z[1:-1, :-2] + Z[1:-1, 2:]) / 4 - Z[1:-1, 1:-1]
            Z = Z + lam * lap
            Z = np.where(cap_mask, np.minimum(Z, zcap), Z)
    skirt_F = np.stack([X.ravel(), Y.ravel(), Z.ravel()], 1)
    nskirt = len(skirt_F)
    skirt_tris_local = []
    for j in range(nrow - 1):
        for i in range(ncol - 1):
            a = j * ncol + i; b = a + 1; cc = a + ncol; d = cc + 1
            skirt_tris_local += [[a, cc, b], [b, cc, d]]
    skirt_tris_local = np.array(skirt_tris_local)
    # orientacao: normal media deve apontar p/ posterior (+z frame)
    sn = vertex_normals(to_world(skirt_F), skirt_tris_local)
    if (sn @ post).mean() < 0:
        skirt_tris_local = skirt_tris_local[:, [0, 2, 1]]
        sn = vertex_normals(to_world(skirt_F), skirt_tris_local)
    # suavizar normais da saia (laplaciano na grade)
    for _ in range(8):
        S = sn.reshape(nrow, ncol, 3).copy()
        avg = (np.roll(S, 1, 0) + np.roll(S, -1, 0) + np.roll(S, 1, 1) + np.roll(S, -1, 1)) / 4
        S[1:-1, 1:-1] += 0.4 * (avg[1:-1, 1:-1] - S[1:-1, 1:-1])
        sn = S.reshape(-1, 3)
        sn /= np.maximum(np.linalg.norm(sn, axis=1, keepdims=True), 1e-12)
    # bones/weights da saia: vizinho mais proximo do patch (xy)
    _, nn = cKDTree(FPo[:, :2]).query(skirt_F[:, :2], k=1)
    sk_bones, sk_weights = pb[nn], pw[nn]
    # rest da saia: resolver skin(p)=alvo via A,t por vertice
    A = np.zeros((nskirt, 3, 3)); tv = np.zeros((nskirt, 3))
    for k in range(4):
        A += sk_weights[:, k][:, None, None] * M[sk_bones[:, k]][:, :3, :3]
        tv += sk_weights[:, k][:, None] * M[sk_bones[:, k]][:, :3, 3]
    target_w = to_world(skirt_F)
    skirt_rest = np.linalg.solve(A, (target_w - tv)[:, :, None])[:, :, 0]
    # verificacao: skin(skirt_rest) volta ao alvo
    err = np.linalg.norm(frame(skin(skirt_rest, sk_bones, sk_weights)) - skirt_F, axis=1)
    _, src_sk = cKDTree(F0[:, :2]).query(skirt_F[:, :2], k=1)
    # shade da saia: mesma formula do patch, feather p/ 1 na base/laterais
    def shade_formula(F):
        sulco = 0.52 * np.exp(-((F[:, 0] / 17.0) ** 2)) * taper_y(F[:, 1])
        parede = 0.16 * np.exp(-(((np.abs(F[:, 0]) - GAP_K * D / 2.0) / 14.0) ** 2)) * taper_y(F[:, 1])
        dobra = 0.22 * smooth(88.0, 58.0, F[:, 1]) * np.exp(-(((np.abs(F[:, 0]) - 55.0) / 55.0) ** 2))
        return 1.0 - ((1.0 - SHADE_IN) + np.clip(sulco + parede + dobra, 0, 0.55))
    t_grid = np.repeat(ts[:, None], ncol, 1).ravel()
    edge_w = np.maximum(smooth(0.72, 1.0, t_grid),
                        smooth(100, 114, np.abs(skirt_F[:, 0])))
    skirt_shade = shade_formula(skirt_F) * (1 - edge_w) + 0.88 * edge_w  # v15b: 1,0 lia banda palida (saia encara a luz)
    # ---------- filtro dos restaurados ----------
    cent = F0[restored].mean(1)
    a, b, cc = F0[restored[:, 0]], F0[restored[:, 1]], F0[restored[:, 2]]
    fn = np.cross(b - a, cc - a); fn /= np.maximum(np.linalg.norm(fn, axis=1, keepdims=True), 1e-12)
    # normal no frame: componente post
    fn_post = fn @ post
    # z da saia interpolado em (x,y) do centroide
    from scipy.interpolate import RegularGridInterpolator
    # grade nao e regular em y (y depende de x): interpolar por t
    t_of = np.clip((np.interp(cent[:, 0], xs, y_top) - cent[:, 1]) /
                   np.maximum(np.interp(cent[:, 0], xs, y_top - y_bot), 1), 0, 1)
    z_sk = np.array([np.interp(t_of[k], ts, Z[:, np.argmin(np.abs(xs - cent[k, 0]))])
                     for k in range(len(cent))])
    in_dom = (np.abs(cent[:, 0]) <= 116) & (cent[:, 1] <= np.interp(cent[:, 0], xs, y_top) + 4) \
             & (cent[:, 1] >= np.interp(cent[:, 0], xs, y_bot) - 6)
    # v15c: qualquer vertice furando a saia remove o tri (poligonos palidos)
    poke = np.zeros(len(cent), bool)
    for k in range(len(cent)):
        for vtx in F0[restored[k]]:
            if abs(vtx[0]) > 116: continue
            tt = np.clip((np.interp(vtx[0], xs, y_top) - vtx[1]) /
                         max(np.interp(vtx[0], xs, y_top - y_bot), 1), 0, 1)
            if vtx[2] > np.interp(tt, ts, Z[:, np.argmin(np.abs(xs - vtx[0]))]) - 1.0:
                poke[k] = True; break
    drop = in_dom & ((cent[:, 2] > z_sk - 3.0) | (fn_post < -0.2) | poke)
    tris15 = np.vstack([tris[~is_restored], restored[~drop],
                        skirt_tris_local + n0 + npatch])
    print(f"d{D} saia {nskirt} verts {len(skirt_tris_local)} tris err_rest max {err.max():.3f}mm "
          f"restaurados {len(restored)} removidos {int(drop.sum())} mantidos {int((~drop).sum())}")
    # ---------- tom/normais do patch ----------
    patch_tris = tris[(tris >= n0).any(1)] - n0
    patch_tris = patch_tris[(patch_tris >= 0).all(1)]
    pe = np.unique(np.sort(np.vstack([patch_tris[:, [0, 1]], patch_tris[:, [1, 2]],
                                      patch_tris[:, [2, 0]]]), axis=1), axis=0)
    Adj = sp.csr_matrix((np.ones(len(pe) * 2),
                         (np.r_[pe[:, 0], pe[:, 1]], np.r_[pe[:, 1], pe[:, 0]])),
                        shape=(npatch, npatch))
    dg = np.asarray(Adj.sum(1)).ravel(); AdjN = sp.diags(1 / np.maximum(dg, 1)) @ Adj
    from collections import Counter
    ec = Counter()
    for t in patch_tris:
        for e in [(t[0], t[1]), (t[1], t[2]), (t[2], t[0])]:
            ec[tuple(sorted(e))] += 1
    bnd_nodes = sorted({v for e, n in ec.items() if n == 1 for v in e})
    dbnd, _ = cKDTree(FPo[bnd_nodes][:, :2]).query(FPo[:, :2], k=1)
    feather = smooth(2.0, 26.0, dbnd)
    shade15 = 1.0 - feather * (1.0 - shade_formula(FPo))
    shade15[apron_start:] = 1.0
    Ap = np.zeros((npatch, 3, 3))
    for k in range(4):
        Ap += pw[:, k][:, None, None] * M[pb[:, k]][:, :3, :3]
    def smooth_normals(F):
        n = vertex_normals(to_world(F), patch_tris)
        n_init = n.copy()
        var = 1.0 - np.linalg.norm(AdjN @ n, axis=1)
        wbil = np.clip(1.0 - var / 0.10, 0.10, 1.0)
        wsulco = 0.35 + 0.65 * smooth(6, 22, np.abs(F[:, 0]))
        for _ in range(16):
            n = n + 0.35 * (AdjN @ n - n) * (feather * wbil * wsulco)[:, None]
            n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
        ang = np.degrees(np.arccos(np.clip((n * n_init).sum(1), -1, 1)))
        return n, ang
    nb_posed, ang_b = smooth_normals(FPb)
    no_posed, ang_o = smooth_normals(FPo)
    def n_to_rest(n_posed, Amat):
        nr = np.einsum('ijk,ik->ij', np.transpose(Amat, (0, 2, 1)), n_posed)
        return nr / np.maximum(np.linalg.norm(nr, axis=1, keepdims=True), 1e-12)
    nb_rest, no_rest = n_to_rest(nb_posed, Ap), n_to_rest(no_posed, Ap)
    sk_n_rest = n_to_rest(sn, A)
    # ---------- montar spec15 ----------
    spec15 = dict(spec); spec15["var"] = "C15"
    spec15["tris_v11"] = tris15.tolist()
    spec15["src_ids"] = src.tolist() + src_sk.astype(int).tolist()
    spec15["attr_bary"] = spec["attr_bary"] + [[int(i), int(i), 0.0] for i in src_sk]
    spec15["base_offsets"] = boff.tolist() + np.round(skirt_rest - rest[src_sk], 6).tolist()
    spec15["delta"] = delta.tolist() + [[0.0, 0.0, 0.0]] * nskirt
    nd15 = np.array(spec["normal_delta"], float); nd15[n0:] = no_rest - nb_rest
    spec15["normal_delta"] = np.round(nd15, 6).tolist() + [[0.0, 0.0, 0.0]] * nskirt
    spec15["patch_bones"] = pb.tolist() + sk_bones.astype(int).tolist()
    spec15["patch_weights"] = pw.tolist() + np.round(sk_weights, 6).tolist()
    spec15["patch_shade"] = np.round(shade15, 4).tolist() + np.round(skirt_shade, 4).tolist()
    spec15["patch_base_normal"] = np.round(nb_rest, 6).tolist() + np.round(sk_n_rest, 6).tolist()
    # metricas: patch inalterado => max_local/gap = v14 (recompute ratio)
    l1 = np.linalg.norm(FPo[pe[:, 0]] - FPo[pe[:, 1]], axis=1)
    l0 = np.linalg.norm(FPb[pe[:, 0]] - FPb[pe[:, 1]], axis=1)
    ratio = np.abs(l1 - l0) / np.maximum(l0, 1e-9)
    rim = GAP_K * D / 2.0
    wall = (np.abs(FPo[pe[:, 0], 0]) < rim + 6) & (np.abs(FPo[pe[:, 1], 0]) < rim + 6)
    # clearance da saia ao cilindro
    dist_axis = np.hypot(skirt_F[:, 0], skirt_F[:, 2] - axis_z(skirt_F[:, 1], D))
    m_taper = taper_y(skirt_F[:, 1]) >= 0.30
    skirt_clear = float((dist_axis[m_taper] - D / 2.0).min())
    st = dict(spec["stats"])
    st.update({
        "var": "C15",
        "max_local_patch": [round(float(ratio.max()), 3), round(float(np.percentile(ratio, 95)), 3), int(len(ratio))],
        "max_local_wall": [round(float(ratio[wall].max()), 3), round(float(np.percentile(ratio[wall], 95)), 3), int(wall.sum())],
        "v15": {
            "saia_verts": int(nskirt), "saia_tris": int(len(skirt_tris_local)),
            "saia_err_rest_max_mm": round(float(err.max()), 4),
            "saia_clearance_min_mm": round(skirt_clear, 3),
            "saia_max_local": 0.0,
            "restaurados_v14": int(len(restored)),
            "restaurados_removidos": int(drop.sum()),
            "restaurados_mantidos": int((~drop).sum()),
            "shade_interior": SHADE_IN,
            "shade_borda_max_desvio": round(float(np.abs(shade15[bnd_nodes] - 1.0).max()), 4),
            "shade_min": round(float(shade15.min()), 3),
            "shade_mediana": round(float(np.median(shade15[:apron_start])), 3),
            "normal_suavizacao_graus_med_p95": [round(float(np.median(ang_o)), 2), round(float(np.percentile(ang_o, 95)), 2)],
            "patch_geometria": "identica v14 (base_offsets/delta intocados)",
        },
    })
    spec15["stats"] = st
    spec15["v15"] = {"metodo": "saia_fairing_dobra+filtro_restaurados+shade079_sulco052+normais_bilaterais16",
                     "D_mm": D, "base": "spec v14 ass (geometria patch intacta)"}
    json.dump(spec15, open(f"{OUT}/spec_ass_d{D}.json", "w"))
    stats[f"ass_d{D}"] = st
    print(f"d{D} max_local {st['max_local_patch']} wall {st['max_local_wall']} gap {st['gap_over_D']} "
          f"clearance {st['clearance_cilindro_mm']} saia_clear {skirt_clear:.2f} "
          f"shade_med {st['v15']['shade_mediana']} normal med/p95 {st['v15']['normal_suavizacao_graus_med_p95']}")
for D in (40, 55, 70):  # ride intacta v11C (= v14)
    shutil.copy(f"{V14}/out/spec_ride_d{D}.json", f"{OUT}/spec_ride_d{D}.json")
    stats[f"ride_d{D}"] = json.load(open(f"{V14}/out/spec_ride_d{D}.json"))["stats"]
json.dump(stats, open(f"{OUT}/stats_v15.json", "w"), indent=1)
print("OK", OUT)
