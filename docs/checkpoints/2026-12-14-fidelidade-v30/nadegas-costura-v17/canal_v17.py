#!/usr/bin/env python3
"""V17 costura nadegas: apron recolhido atras da saia + saia sobre a
borda + extensao lateral sem buraco (scratch, geometria sobre v16).

Base v16 fechada por hash (scripts/passo_fontes.py): AO casou o tom
(luminancia gap 43,7->7,1) e spike sumiu, mas slabs leem placas
planas com aresta (apron central + borda inferior do patch
protrudindo posterior a saia: poke medido d55 apron max 15,6mm,
core max 8,0mm), notch central e diamantes laterais persistem.

Prototipo geometrico v17 (so delta do blend aberto; base/blend0,
domos/sulco, bn e normal_delta EXATOS v16 nos verts existentes):
1. TUCK: verts core+apron (|x|<=64, y28-92, dentro do dominio da
   saia) que furam a saia sao recolhidos anterior (-post) ate
   z <= z_saia(x,y)-2,5mm, feather lateral/topo, campo suavizado no
   grafo do patch com piso no alvo (sem cliff, sem tocar y>=94:
   domos/sulco intocados). Deslocamento posado -> rest via A^-1,
   somado ao delta (blend0 exato).
2. SAIA SOBRE A BORDA: saia central sobe +1,1mm posterior (delta,
   feather gaussiano x e janela de linhas, zero nas bordas da
   grade) - dentro da margem de clearance da saia (2,0mm v15/v16).
3. EXTENSAO LATERAL: 3 colunas novas por lado (x=+-121/128/135,
   14 linhas = 84 verts, 78 tris) costuradas na borda da saia
   (x=+-114), z sobre o shell/restaurados laterais (+1,2..1,6mm,
   feather p/ shell na coluna externa), shade 0,84->0,94 p/ shell,
   bn/bones/weights copiados da borda. Sem remover restaurado
   lateral (sem buraco na coxa); diamantes ficam atras da extensao.
Ride = spec v16 intacta (=v11C, diff0 esperado). Dose nao presumida:
sweep d40/d55/d70. Gates medidos: max_local patch/parede (razao de
aresta aberto/base, formula v13/v15), poke residual vs saia,
clearance ao eixo do cilindro (formula v15 axis_z) p/ saia e p/
verts recolhidos, interpenetracao, gap 1,185D (intocado),
cobertura dos restaurados laterais, bn/base/domos exatos.
Referencias: fairing/offset de superficie e feather de borda
(Taubin 1995 via v15; docs Godot blend shapes/vertex color via
v14/v15); recolhimento atras de superficie de cobertura = mesmo
principio do filtro de restaurados v15, agora geometrico."""
import json, os, shutil
import numpy as np
from scipy import sparse as sp

ROOT = os.path.dirname(os.path.abspath(__file__))
V16 = "/home/hatch/workspace/scratch/nadegas-costura-v16-2026-12-14"
V13 = "/home/hatch/workspace/scratch/nadegas-costura-v13-2026-12-14"
V12 = "/home/hatch/workspace/scratch/nadegas-costura-v12-2026-12-14"
OUT = os.path.join(ROOT, "out"); os.makedirs(OUT, exist_ok=True)
GAP_K = 1.185
TUCK_MARGIN = float(os.environ.get("TUCK_MARGIN", "2.5"))
SKIRT_LIFT = float(os.environ.get("SKIRT_LIFT", "1.1"))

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

stats = {}
for D in [int(d) for d in os.environ.get("DS", "40,55,70").split(",")]:
    spec = json.load(open(f"{V16}/out/spec_ass_d{D}.json"))
    spec13 = json.load(open(f"{V13}/out13/spec_ass_d{D}.json"))
    src = np.array(spec["src_ids"]); boff = np.array(spec["base_offsets"], float)
    delta = np.array(spec["delta"], float)
    pb = np.array(spec["patch_bones"]); pw = np.array(spec["patch_weights"], float)
    npatch = len(pb); nskirt = 546; np14 = npatch - nskirt; apron_start = np14 - 140
    base_rest = rest[src[n0:]] + boff[n0:]; open_rest = base_rest + delta[n0:]
    FPb = frame(skin(base_rest, pb, pw)); FPo = frame(skin(open_rest, pb, pw))
    tris = np.array(spec["tris_v11"])
    # grafo do patch (verts locais) p/ suavizar tuck + max_local
    patch_tris = tris[(tris >= n0).any(1)] - n0
    patch_tris = patch_tris[(patch_tris >= 0).all(1)]
    pe = np.unique(np.sort(np.vstack([patch_tris[:, [0, 1]], patch_tris[:, [1, 2]],
                                      patch_tris[:, [2, 0]]]), axis=1), axis=0)
    def max_local(Fo_, Fb_=None):
        l1 = np.linalg.norm(Fo_[pe[:, 0]] - Fo_[pe[:, 1]], axis=1)
        Fb_ = FPb if Fb_ is None else Fb_
        l0 = np.linalg.norm(Fb_[pe[:, 0]] - Fb_[pe[:, 1]], axis=1)
        ratio = np.abs(l1 - l0) / np.maximum(l0, 1e-9)
        rim = GAP_K * D / 2.0
        wall = (np.abs(Fo_[pe[:, 0], 0]) < rim + 6) & (np.abs(Fo_[pe[:, 1], 0]) < rim + 6)
        return ([round(float(ratio.max()), 3), round(float(np.percentile(ratio, 95)), 3), int(len(ratio))],
                [round(float(ratio[wall].max()), 3), round(float(np.percentile(ratio[wall], 95)), 3), int(wall.sum())])
    ml_patch_v16, ml_wall_v16 = max_local(FPo)
    # ---------- saia: grade 14x39 ----------
    S = FPo[np14:].reshape(14, 39, 3); xs = S[0, :, 0].copy()
    def skirt_z(x, y):
        # interpola z por coluna (y decrescente nas linhas) e depois em x
        zcol = np.array([np.interp(y, S[::-1, i, 1], S[::-1, i, 2]) for i in range(39)])
        return float(np.interp(x, xs, zcol))
    def y_top(x): return float(np.interp(x, xs, S[0, :, 1]))
    def y_bot(x): return float(np.interp(x, xs, S[-1, :, 1]))
    # ---------- 1. tuck apron/core atras da saia ----------
    F = FPo[:np14]
    target = np.zeros(np14); poke0 = np.full(np14, -999.0)
    for i in range(np14):
        x, y, z = F[i]
        if abs(x) > 52 or y < 28 or y > 92: continue
        if y > y_top(x) + 3 or y < y_bot(x) - 4: continue
        poke = z - (skirt_z(x, y) - TUCK_MARGIN)
        poke0[i] = poke
        if poke > 0:
            w = smooth(52, 40, abs(x)) * smooth(90, 82, y) * smooth(24, 34, y)  # v17b
            target[i] = min(poke, 18.0) * w
    # suavizar no grafo com piso no alvo (vizinhos sobem, pico fica)
    sub = pe[(pe < np14).all(1)]
    Adj = sp.csr_matrix((np.ones(len(sub) * 2),
                         (np.r_[sub[:, 0], sub[:, 1]], np.r_[sub[:, 1], sub[:, 0]])),
                        shape=(np14, np14))
    dg = np.asarray(Adj.sum(1)).ravel(); AdjN = sp.diags(1 / np.maximum(dg, 1)) @ Adj
    tuck = target.copy()
    allowed = (F[:, 1] <= 90) & (np.abs(F[:, 0]) <= 60) & (F[:, 1] >= 20)
    slope = float(os.environ.get("TUCK_SLOPE", "2.0"))
    for _ in range(30):
        nmax = np.zeros(np14)
        np.maximum.at(nmax, sub[:, 0], tuck[sub[:, 1]])
        np.maximum.at(nmax, sub[:, 1], tuck[sub[:, 0]])
        tuck = np.maximum(target, nmax - slope)
        tuck[~allowed] = 0.0
    # suavizacao leve final sem baixar do alvo*0,97 (tira degrau do cone)
    for _ in range(6):
        tuck = np.maximum(target * 0.97, tuck + 0.25 * (AdjN @ tuck - tuck))
        tuck[~allowed] = 0.0
    # ---------- 2. saia sobre a borda (+lift central) ----------
    lift = np.zeros(nskirt)
    trow = np.repeat(np.linspace(0, 1, 14)[:, None], 39, 1).ravel()
    Fs = FPo[np14:]
    lift = SKIRT_LIFT * np.exp(-((Fs[:, 0] / 46.0) ** 2)) * \
        smooth(0.0, 0.25, trow) * smooth(1.0, 0.75, trow) * smooth(80, 64, np.abs(Fs[:, 0]))
    # deslocamentos posados (mm, frame) -> delta rest via A^-1
    disp_mm = np.zeros((npatch, 3))
    disp_mm[:np14, 2] = -tuck
    disp_mm[np14:, 2] = lift
    A = np.zeros((npatch, 3, 3))
    for k in range(4):
        A += pw[:, k][:, None, None] * M[pb[:, k]][:, :3, :3]
    disp_world = (disp_mm[:, 2:3] / 1000.0) * post[None, :]
    disp_rest = np.linalg.solve(A, disp_world[:, :, None])[:, :, 0]
    delta17 = delta.copy()
    boff17 = boff.copy(); boff17[n0:] = boff[n0:] + disp_rest
    FPb17 = frame(skin(base_rest + disp_rest, pb, pw))
    Fo17 = frame(skin(base_rest + disp_rest + delta[n0:], pb, pw))
    err_disp = np.linalg.norm((Fo17 - FPo) - disp_mm, axis=1)
    # poke residual (saia ja levantada: z_saia + lift interp aprox pelo lift medio central)
    poke1 = []
    for i in range(np14):
        if poke0[i] > -900 and abs(FPo[i, 0]) <= 48 and FPo[i, 1] <= y_top(FPo[i, 0]) + 1:
            x, y, z = Fo17[i]
            poke1.append(z - (skirt_z(x, y) + SKIRT_LIFT * np.exp(-((x / 46.0) ** 2)) - TUCK_MARGIN))
    poke1 = np.array(poke1)
    ml_patch, ml_wall = max_local(Fo17, FPb17)
    if os.environ.get("DIAG"):
        l1=np.linalg.norm(Fo17[pe[:,0]]-Fo17[pe[:,1]],axis=1); l0=np.linalg.norm(FPb17[pe[:,0]]-FPb17[pe[:,1]],axis=1)
        ratio=np.abs(l1-l0)/np.maximum(l0,1e-9); o=np.argsort(-ratio)[:10]
        for e in o:
            a,b=pe[e]; print(f" DIAG edge {a}-{b} ratio {ratio[e]:.3f} l0 {l0[e]:.2f} l1 {l1[e]:.2f} Fo {np.round(FPo[a],1)}->{np.round(Fo17[a],1)} | {np.round(FPo[b],1)}->{np.round(Fo17[b],1)} tuck {tuck[a] if a<np14 else -1:.1f}/{tuck[b] if b<np14 else -1:.1f}")
        res=[]
        for i in range(np14):
            if poke0[i]>-900:
                x,y,z=Fo17[i]; res.append((z-(skirt_z(x,y)+SKIRT_LIFT*np.exp(-((x/46.0)**2))-TUCK_MARGIN),i))
        for v,i in sorted(res,reverse=True)[:10]:
            print(f" DIAG poke_res {v:.2f} idx {i} Fo {np.round(FPo[i],1)} tuck {tuck[i]:.1f} target {target[i]:.1f}")
    # clearance ao eixo (v15): saia levantada + verts recolhidos
    def clear_axis(F_):
        az = axis_z(F_[:, 1], D)
        return np.hypot(F_[:, 0], F_[:, 2] - az) - D / 2.0
    m_taper = taper_y(Fo17[np14:, 1]) >= 0.30
    skirt_clear = float(clear_axis(Fo17[np14:])[m_taper].min())
    tucked = tuck > 0.05
    tuck_clear = float(clear_axis(Fo17[:np14][tucked]).min()) if tucked.any() else 999.0
    tuck_clear0 = float(clear_axis(FPo[:np14][tucked]).min()) if tucked.any() else 999.0
    # domos/sulco exatos: verts y>=94 ou |x|>=70 sem deslocamento
    dome_mask = np.zeros(npatch, bool); dome_mask[:np14] = (FPo[:np14, 1] >= 96) | (np.abs(FPo[:np14, 0]) >= 62)
    dome_disp_max = float(np.linalg.norm(Fo17[dome_mask] - FPo[dome_mask], axis=1).max())
    # ---------- 3. extensao lateral da saia ----------
    tris13 = set(map(tuple, np.array(spec13["tris_v11"]).tolist()))
    shell_tris = tris[(tris < n0).all(1)]
    restored_kept = np.array([tuple(t) not in tris13 for t in shell_tris])
    cent_shell = F0[shell_tris].mean(1)
    lat_mask = restored_kept & (np.abs(cent_shell[:, 0]) > 105) & (cent_shell[:, 1] < 90)
    lat_cent = cent_shell[lat_mask]
    ext_F, ext_src, ext_bones, ext_weights, ext_shade, ext_bn = [], [], [], [], [], []
    ext_tris = []
    shade16 = np.array(spec["patch_shade"], float)
    bn16 = np.array(spec["patch_base_normal"], float)
    for sgn in (-1, 1):
        edge_col = 0 if sgn < 0 else 38
        edge_idx = [np14 + j * 39 + edge_col for j in range(14)]  # local patch
        cols_x = [sgn * v for v in (118.0, 127.0, 136.0)]  # v17b
        grid = []  # [col][row] -> indice local novo (relativo a npatch)
        for ci, x in enumerate(cols_x):
            col = []
            for j in range(14):
                y = float(S[j, edge_col, 1]); z_edge = float(S[j, edge_col, 2])
                m = (np.abs(F0[:, 0] - x) < 9) & (np.abs(F0[:, 1] - y) < 9)
                z_shell = float(np.percentile(F0[m, 2], 90)) if m.sum() >= 3 else z_edge - 6 * (ci + 1)
                # restaurados laterais na celula: cobrir o vertice mais alto
                mr = lat_mask & (np.abs(cent_shell[:, 0] - x) < 10) & (np.abs(cent_shell[:, 1] - y) < 10)
                z_rest = float(F0[shell_tris[mr]].max(axis=(0, 1))[2]) if mr.any() else -999.0
                off = (3.0, 2.6, 1.2)[ci]  # v17b: cobertura lateral com margem
                z = max(z_shell + off, z_rest + 1.2 if z_rest > -900 else -999.0,
                        z_edge - 4.0 * (ci + 1))
                if ci == 0:
                    z = max(z, z_edge - 4.0)
                ext_F.append([x, y, z]); col.append(len(ext_F) - 1)
                ei = edge_idx[j]
                ext_src.append(int(src[n0 + ei])); ext_bones.append(pb[ei]); ext_weights.append(pw[ei])
                ext_shade.append((0.88, 0.93, 0.97)[ci]); ext_bn.append(bn16[ei])
            grid.append(col)
        # suavizar z ao longo das linhas (sem baixar abaixo do alvo-0,5)
        Z = np.array([[ext_F[grid[ci][j]][2] for j in range(14)] for ci in range(3)])
        for _ in range(3):
            Zs = Z.copy()
            Zs[:, 1:-1] = 0.25 * Z[:, :-2] + 0.5 * Z[:, 1:-1] + 0.25 * Z[:, 2:]
            Z = np.maximum(Zs, Z - 0.5)
        for ci in range(3):
            for j in range(14):
                ext_F[grid[ci][j]][2] = float(Z[ci, j])
        # tris: borda -> col0 -> col1 -> col2 (winding da saia v15)
        prev = [n0 + ei for ei in edge_idx]
        for ci in range(3):
            cur = [n0 + npatch + grid[ci][j] for j in range(14)]
            for j in range(13):
                a, b, cc, d = prev[j], cur[j], prev[j + 1], cur[j + 1]
                if sgn > 0:
                    ext_tris += [[a, cc, b], [b, cc, d]]
                else:
                    ext_tris += [[b, cc, a], [d, cc, b]]
            prev = cur
    ext_F = np.array(ext_F); next_ = len(ext_F)
    ext_bones = np.array(ext_bones); ext_weights = np.array(ext_weights, float)
    Aext = np.zeros((next_, 3, 3)); text = np.zeros((next_, 3))
    for k in range(4):
        Aext += ext_weights[:, k][:, None, None] * M[ext_bones[:, k]][:, :3, :3]
        text += ext_weights[:, k][:, None] * M[ext_bones[:, k]][:, :3, 3]
    ext_rest = np.linalg.solve(Aext, (to_world(ext_F) - text)[:, :, None])[:, :, 0]
    err_ext = np.linalg.norm(frame(skin(ext_rest, ext_bones, ext_weights)) - ext_F, axis=1)
    # cobertura dos restaurados laterais pela extensao (z_ext(x,y) > centroide)
    def ext_z(x, y):
        # interpola na grade de extensao do lado certo
        pts = ext_F[np.sign(ext_F[:, 0]) == np.sign(x)]
        if len(pts) == 0: return -999.0
        cols = sorted(set(pts[:, 0]))
        zcol = []
        for cx in cols:
            col = pts[pts[:, 0] == cx]; o = np.argsort(col[:, 1])
            zcol.append(np.interp(y, col[o, 1], col[o, 2]))
        # incluir borda da saia x=+-114
        edge_col = 0 if x < 0 else 38
        zb = np.interp(y, S[::-1, edge_col, 1], S[::-1, edge_col, 2])
        return float(np.interp(x, [np.sign(x) * 114.0] + cols, [zb] + zcol))
    cover = [ext_z(cx, cy) - cz for cx, cy, cz in lat_cent]
    cover = np.array(cover) if len(cover) else np.array([999.0])
    # ---------- montar spec17 ----------
    spec17 = dict(spec); spec17["var"] = "C17"
    spec17["tris_v11"] = tris.tolist() + ext_tris
    spec17["src_ids"] = src.tolist() + ext_src
    spec17["attr_bary"] = spec["attr_bary"] + [[int(i), int(i), 0.0] for i in ext_src]
    spec17["base_offsets"] = np.round(boff17, 6).tolist() + np.round(ext_rest - rest[ext_src], 6).tolist()
    spec17["delta"] = np.round(delta17, 6).tolist() + [[0.0, 0.0, 0.0]] * next_
    spec17["normal_delta"] = spec["normal_delta"] + [[0.0, 0.0, 0.0]] * next_
    spec17["patch_bones"] = pb.tolist() + ext_bones.astype(int).tolist()
    spec17["patch_weights"] = pw.tolist() + np.round(ext_weights, 6).tolist()
    spec17["patch_shade"] = shade16.tolist() + ext_shade
    spec17["patch_base_normal"] = bn16.tolist() + np.round(np.array(ext_bn), 6).tolist()
    bn_exact = bool(np.array_equal(np.array(spec17["patch_base_normal"][:npatch]), bn16))
    base_exact = bool(np.array_equal(np.array(spec17["delta"][:len(delta)]), np.round(delta,6)))
    st = dict(spec["stats"]); st["var"] = "C17"
    st["max_local_patch"] = ml_patch; st["max_local_wall"] = ml_wall
    st["v17"] = {
        "metodo": "tuck apron/core atras da saia (base+aberto, margem 2,5mm) + lift saia central 1,1mm + extensao lateral 3 colunas/lado sem remover restaurado",
        "tuck_verts": int(tucked.sum()),
        "tuck_max_mm": round(float(tuck.max()), 2),
        "tuck_apron_verts": int((tuck[apron_start:np14] > 0.05).sum()),
        "tuck_core_verts": int((tuck[:apron_start] > 0.05).sum()),
        "poke_max_antes_mm": round(float(poke0[poke0 > -900].max()), 2),
        "poke_residual_max_mm": round(float(poke1.max()), 2),
        "poke_residual_acima_0": int((poke1 > 0).sum()),
        "skirt_lift_max_mm": round(float(lift.max()), 2),
        "saia_clearance_eixo_min_mm": round(skirt_clear, 2),
        "tuck_clearance_eixo_antes_min_mm": round(tuck_clear0, 2),
        "tuck_clearance_eixo_depois_min_mm": round(tuck_clear, 2),
        "interpenetracao_eixo_mm": round(float(max(0.0, -min(skirt_clear, tuck_clear))), 2),
        "max_local_v16_patch_parede": [ml_patch_v16, ml_wall_v16],
        "domos_sulco_disp_max_mm": round(dome_disp_max, 4),
        "bn_exato_v16": bn_exact, "delta_exato_v16": base_exact,
        "disp_err_max_mm": round(float(err_disp.max()), 4),
        "extensao_verts": int(next_), "extensao_tris": int(len(ext_tris)),
        "extensao_err_rest_max_mm": round(float(err_ext.max()), 4),
        "lateral_restaurados": int(len(lat_cent)),
        "lateral_cobertura_min_mm": round(float(cover.min()), 2),
        "lateral_cobertos": int((cover > 0).sum()),
        "gap_over_D": GAP_K,
    }
    spec17["stats"] = st
    spec17["v17"] = {"metodo": st["v17"]["metodo"], "D_mm": D,
                     "base": "spec v16 ass (bn/delta/domos exatos; base_offsets tuck+lift; extensao lateral)"}
    json.dump(spec17, open(f"{OUT}/spec_ass_d{D}.json", "w"))
    stats[f"ass_d{D}"] = st
    print(f"d{D} tuck verts {int(tucked.sum())} max {tuck.max():.1f}mm poke {poke0[poke0>-900].max():.1f}->"
          f"{poke1.max():.2f} (>{0}: {int((poke1>0).sum())}) lift {lift.max():.2f} "
          f"max_local {ml_patch}/{ml_wall} (v16 {ml_patch_v16}/{ml_wall_v16}) "
          f"saia_clear {skirt_clear:.2f} tuck_clear {tuck_clear0:.2f}->{tuck_clear:.2f} "
          f"domos_disp {dome_disp_max:.3f} ext {next_}v/{len(ext_tris)}t lat_cover min {cover.min():.2f} "
          f"({int((cover>0).sum())}/{len(cover)}) err {err_disp.max():.3f}/{err_ext.max():.3f}")
for D in (40, 55, 70):  # ride intacta v16 (= v11C)
    shutil.copy(f"{V16}/out/spec_ride_d{D}.json", f"{OUT}/spec_ride_d{D}.json")
    stats[f"ride_d{D}"] = json.load(open(f"{V16}/out/spec_ride_d{D}.json"))["stats"]
json.dump(stats, open(f"{OUT}/stats_v17.json", "w"), indent=1)
print("OK", OUT)
