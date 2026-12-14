#!/usr/bin/env python3
"""V14 costura nadegas: costura inferior ate a dobra sem avental + tom casado.

Base = spec v13 (alvo posado + inversao; domos/gap/clearance/max_local
preservados por construcao - geometria do patch NAO muda). Mudancas v14:
1. DOMINIO/TOPOLOGIA INFERIOR: o flap escalonado v13 e o BURACO inferior
   central (tris originais removidos no corte v11 + flap v13) expondo a
   superficie interna plana; a borda inferior do patch (y~66 centro) nao
   alcanca o shell mantido (y~10-50). V14 restaura os tris ORIGINAIS do
   corpo na dobra inferior (topologia propria do corpo ate a dobra, sem
   avental exposto), exceto: interior do cilindro do canal (entrada da
   peca livre), regiao dos domos y>=82 (oclusores v13 mantidos) e tris em
   frente ao patch acima da sua borda inferior (nao cobrir domo/canal).
2. TOM/MATERIAL: shade v13 tinha degrau 0,78 (patch) vs 1,0 (corpo) na
   costura inteira. V14: f=1,0 exato na borda (feather por distancia a
   borda), escurecimento so no sulco/canal e AO suave da dobra inferior.
   Mesmo material skin.001 (sem textura, rough 0,72, specular 0,8) e mesma
   vertex color do corpo no harness => tom casado por construcao.
3. NORMAIS: suavizacao laplaciana das normais posadas (anti-mancha
   especular) antes de voltar ao rest via A^T (como v13).
Ride = v11C intacta (copia exata). Dose nao presumida: sweep d40/d55/d70.
Referencias: dobra glutea como fold crucial / loops na dobra (Reallusion
CC Body Topology Guide); vertex color como albedo multiplica no Godot
(docs SpatialMaterial / BaseMaterial3D vertex_color_use_as_albedo, flag
sRGB); suavizacao laplaciana/cotangente p/ normais (implicit fairing)."""
import json, os, shutil
import numpy as np
from scipy.spatial import cKDTree
from scipy import sparse as sp

ROOT = os.path.dirname(os.path.abspath(__file__))
V13 = "/home/hatch/workspace/scratch/nadegas-costura-v13-2026-12-14"
V12 = "/home/hatch/workspace/scratch/nadegas-costura-v12-2026-12-14"
V11 = "/home/hatch/workspace/scratch/nadegas-costura-v11-2026-12-14"
OUT = os.path.join(ROOT, "out"); os.makedirs(OUT, exist_ok=True)
GAP_K = 1.185
YMAX = float(os.environ.get("RESTORE_YMAX", "82"))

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
idx0 = np.array(s["idx"]).reshape(-1, 3)
def skin(P, b, w_):
    vh = np.hstack([P, np.ones((len(P), 1))]); out = np.zeros_like(P)
    for k in range(4): out += w_[:, k:k+1] * np.einsum('ij,ikj->ik', vh, M[b[:, k]])[:, :3]
    return out
def frame(P):
    rel = P - c; return np.stack([(rel @ lat)*1000, (rel @ up)*1000, (rel @ post)*1000], 1)
def to_world(F):
    return c + np.outer(F[:, 0]/1000, lat) + np.outer(F[:, 1]/1000, up) + np.outer(F[:, 2]/1000, post)
F0 = frame(skin(rest, bones0, w0))
orig_c = F0[idx0].mean(1)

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

stats = {}
for D in [int(d) for d in os.environ.get("DS", "40,55,70").split(",")]:
    spec = json.load(open(f"{V13}/out13/spec_ass_d{D}.json"))
    src = np.array(spec["src_ids"]); boff = np.array(spec["base_offsets"], float)
    delta = np.array(spec["delta"], float)
    pb = np.array(spec["patch_bones"]); pw = np.array(spec["patch_weights"], float)
    npatch = len(pb); apron_start = npatch - 140
    base_rest = rest[src[n0:]] + boff[n0:]; open_rest = base_rest + delta[n0:]
    FPb = frame(skin(base_rest, pb, pw)); FPo = frame(skin(open_rest, pb, pw))
    tris = np.array(spec["tris_v11"])
    kept = tris[(tris < n0).all(1)]
    patch_tris = tris[(tris >= n0).any(1)] - n0
    patch_tris = patch_tris[(patch_tris >= 0).all(1)]
    pe = np.unique(np.sort(np.vstack([patch_tris[:, [0, 1]], patch_tris[:, [1, 2]],
                                      patch_tris[:, [2, 0]]]), axis=1), axis=0)
    Adj = sp.csr_matrix((np.ones(len(pe) * 2),
                         (np.r_[pe[:, 0], pe[:, 1]], np.r_[pe[:, 1], pe[:, 0]])),
                        shape=(npatch, npatch))
    dg = np.asarray(Adj.sum(1)).ravel(); AdjN = sp.diags(1 / np.maximum(dg, 1)) @ Adj
    # nos de borda do patch (arestas com 1 tri) + avental
    from collections import Counter
    ec = Counter()
    for t in patch_tris:
        for e in [(t[0], t[1]), (t[1], t[2]), (t[2], t[0])]:
            ec[tuple(sorted(e))] += 1
    bnd_nodes = sorted({v for e, n in ec.items() if n == 1 for v in e})
    # ---- 1. restaurar tris originais da dobra inferior
    kept_set = set(map(tuple, np.sort(kept, axis=1).tolist()))
    removed = np.array([tuple(sorted(t.tolist())) not in kept_set for t in idx0])
    tree_p = cKDTree(FPo[:, :2])
    dxy, nn = tree_p.query(orig_c[:, :2], k=4)
    patch_z = FPo[nn, 2].max(1)
    # borda inferior do patch por coluna x (bins 10mm, suavizado)
    bins = np.arange(-130, 131, 10); bottom = np.full(len(bins), 999.0)
    for i, bx in enumerate(bins):
        m = np.abs(FPo[:, 0] - bx) < 12
        if m.sum(): bottom[i] = np.percentile(FPo[m, 1], 2)
    bottom = np.minimum(bottom, np.roll(bottom, 1)); bottom = np.minimum(bottom, np.roll(bottom, -1))
    bot_at = np.interp(orig_c[:, 0], bins, bottom)
    dist_axis = np.hypot(orig_c[:, 0], orig_c[:, 2] - axis_z(orig_c[:, 1], D))
    restore = (removed & (orig_c[:, 2] > 30) & (orig_c[:, 1] < YMAX)
               & (np.abs(orig_c[:, 0]) < 130)
               & ((dist_axis > D / 2.0 + 2.0) | (taper_y(orig_c[:, 1]) < 0.30))
               & ((orig_c[:, 1] < bot_at + 6.0) | (orig_c[:, 2] < patch_z - 1.0) | (dxy[:, 0] > 20.0))
               & ~((orig_c[:, 1] > 70) & (np.abs(orig_c[:, 0]) < 45)))
    # verts dos restaurados dentro do cilindro (checagem, nao so centroide)
    vd = np.hypot(F0[:, 0], F0[:, 2] - axis_z(F0[:, 1], D))
    tri_in_cyl = ((vd[idx0] < D / 2.0 + 1.0) & (taper_y(F0[idx0, 1]) >= 0.30)).any(1)
    restore = restore & ~tri_in_cyl
    rv = F0[idx0[restore].ravel()]
    rv_dist = np.hypot(rv[:, 0], rv[:, 2] - axis_z(rv[:, 1], D))
    rv_in = int(((rv_dist < D / 2.0) & (taper_y(rv[:, 1]) >= 0.30)).sum())
    tris14 = np.vstack([tris, idx0[restore]])
    print(f"d{D} restaurados dobra inferior: {int(restore.sum())} tris "
          f"(y {orig_c[restore,1].min():.0f}..{orig_c[restore,1].max():.0f}, "
          f"|x|max {np.abs(orig_c[restore,0]).max():.0f}, verts no cilindro {rv_in})")
    # ---- 2. shade casado: f=1 na borda, sulco/dobra escuros no interior
    dbnd, _ = cKDTree(FPo[bnd_nodes][:, :2]).query(FPo[:, :2], k=1)
    feather = smooth(2.0, 26.0, dbnd)          # 0 na borda -> 1 interior
    sulco = 0.46 * np.exp(-((FPo[:, 0] / 15.0) ** 2)) * taper_y(FPo[:, 1])
    parede = 0.16 * np.exp(-(((np.abs(FPo[:, 0]) - GAP_K * D / 2.0) / 14.0) ** 2)) * taper_y(FPo[:, 1])
    dobra_ao = 0.18 * smooth(88.0, 58.0, FPo[:, 1]) * np.exp(-(((np.abs(FPo[:, 0]) - 55.0) / 55.0) ** 2))
    # interior 0,85 casa o tom tan das coxas mantidas (patch encara a luz);
    # borda continua 1,0 exato via feather - sem degrau na costura
    shade14 = 1.0 - feather * (0.15 + np.clip(sulco + parede + dobra_ao, 0, 0.50))
    shade14[apron_start:] = 1.0
    # ---- 3. normais posadas suavizadas -> rest via A^T
    A = np.zeros((npatch, 3, 3))
    for k in range(4):
        A += pw[:, k][:, None, None] * M[pb[:, k]][:, :3, :3]
    def smooth_normals(F):
        n = vertex_normals(to_world(F), patch_tris)
        n0_ = n.copy()
        # bilateral: nao suaviza atraves do vinco (vizinhanca divergente)
        var = 1.0 - np.linalg.norm(AdjN @ n, axis=1)
        wbil = np.clip(1.0 - var / 0.06, 0.15, 1.0)
        for _ in range(10):
            n = n + 0.35 * (AdjN @ n - n) * (feather * wbil)[:, None]
            n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
        ang = np.degrees(np.arccos(np.clip((n * n0_).sum(1), -1, 1)))
        return n, ang
    nb_posed, ang_b = smooth_normals(FPb)
    no_posed, ang_o = smooth_normals(FPo)
    def n_to_rest(n_posed):
        nr = np.einsum('ijk,ik->ij', np.transpose(A, (0, 2, 1)), n_posed)
        return nr / np.maximum(np.linalg.norm(nr, axis=1, keepdims=True), 1e-12)
    nb_rest, no_rest = n_to_rest(nb_posed), n_to_rest(no_posed)
    # ---- metricas: patch inalterado => max_local/gap/clearance = v13 (recompute ratio)
    l1 = np.linalg.norm(FPo[pe[:, 0]] - FPo[pe[:, 1]], axis=1)
    l0 = np.linalg.norm(FPb[pe[:, 0]] - FPb[pe[:, 1]], axis=1)
    ratio = np.abs(l1 - l0) / np.maximum(l0, 1e-9)
    rim = GAP_K * D / 2.0
    wall = (np.abs(FPo[pe[:, 0], 0]) < rim + 6) & (np.abs(FPo[pe[:, 1], 0]) < rim + 6)
    st = dict(spec["stats"])
    st.update({
        "var": "C14",
        "max_local_patch": [round(float(ratio.max()), 3), round(float(np.percentile(ratio, 95)), 3), int(len(ratio))],
        "max_local_wall": [round(float(ratio[wall].max()), 3), round(float(np.percentile(ratio[wall], 95)), 3), int(wall.sum())],
        "v14": {
            "restaurados_dobra_inferior": int(restore.sum()),
            "restaurados_y_mm": [round(float(orig_c[restore, 1].min()), 1), round(float(orig_c[restore, 1].max()), 1)],
            "restaurados_verts_no_cilindro": rv_in,
            "shade_borda_max_desvio": round(float(np.abs(shade14[bnd_nodes] - 1.0).max()), 4),
            "shade_min": round(float(shade14.min()), 3),
            "normal_suavizacao_graus_med_p95": [round(float(np.median(ang_o)), 2), round(float(np.percentile(ang_o, 95)), 2)],
            "patch_geometria": "identica v13 (base_offsets/delta intocados)",
        },
    })
    spec14 = dict(spec); spec14["var"] = "C14"; spec14["stats"] = st
    spec14["tris_v11"] = tris14.tolist()
    spec14["patch_shade"] = np.round(shade14, 4).tolist()
    nd14 = np.array(spec["normal_delta"], float); nd14[n0:] = no_rest - nb_rest
    spec14["normal_delta"] = np.round(nd14, 6).tolist()
    spec14["patch_base_normal"] = np.round(nb_rest, 6).tolist()
    spec14["v14"] = {"metodo": "restaurar_dobra_inferior+shade_feather1+normais_suavizadas",
                     "D_mm": D, "base": "spec v13 ass (geometria patch intacta)"}
    json.dump(spec14, open(f"{OUT}/spec_ass_d{D}.json", "w"))
    stats[f"ass_d{D}"] = st
    print(f"d{D} max_local {st['max_local_patch']} wall {st['max_local_wall']} "
          f"gap {st['gap_over_D']} clearance {st['clearance_cilindro_mm']} "
          f"shade_borda_desvio {st['v14']['shade_borda_max_desvio']} shade_min {st['v14']['shade_min']} "
          f"normal_ang med/p95 {st['v14']['normal_suavizacao_graus_med_p95']}")
for D in (40, 55, 70):  # ride intacta v11C (= v13)
    shutil.copy(f"{V13}/out13/spec_ride_d{D}.json", f"{OUT}/spec_ride_d{D}.json")
    stats[f"ride_d{D}"] = json.load(open(f"{V13}/out13/spec_ride_d{D}.json"))["stats"]
json.dump(stats, open(f"{OUT}/stats_v14.json", "w"), indent=1)
print("OK", OUT)
