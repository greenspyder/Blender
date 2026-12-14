#!/usr/bin/env python3
"""Rodada 2 — réplica de referência (numpy) de src/r2_*.gd.
Diagnóstico com contexto (pose de referência, visibilidade estilo Pinocchio) e
transferência com consistência geodésica + correção de meio gradiente.
Critérios: CRITERIOS_R2.md (pré-registrados). Uso: python3 tools/ref_python/sandbox_r2.py
"""
import heapq, json, math, os, sys, time
import numpy as np
from scipy.spatial import cKDTree
sys.path.insert(0, os.path.dirname(__file__))
import sandbox_ref as S

NB = S.NB
REG = S.REGIONS
EPS_VIS = 0.001

# ------------------------------------------------------------------ utilidades
def closest_on_seg(P, a, b):
    ab = b - a
    t = np.clip(((P - a) @ ab) / (ab @ ab), 0, 1)
    return a + np.outer(t, ab)

def tri_index(mesh):
    t = mesh["tris"]; P = mesh["pos"]
    cent = P[t].mean(1)
    rad = np.max(np.linalg.norm(P[t] - cent[:, None, :], axis=2), axis=1)
    return dict(tree=cKDTree(cent), maxrad=rad.max())

def seg_crosses(mesh, ti, p0, p1):
    """Möller–Trumbore: o segmento p0→p1 cruza algum triângulo?"""
    mid = 0.5 * (p0 + p1); half = 0.5 * np.linalg.norm(p1 - p0)
    cand = ti["tree"].query_ball_point(mid, half + ti["maxrad"] + 1e-6)
    if not cand: return False
    t = mesh["tris"][cand]; P = mesh["pos"]
    v0, v1, v2 = P[t[:, 0]], P[t[:, 1]], P[t[:, 2]]
    d = p1 - p0
    e1 = v1 - v0; e2 = v2 - v0
    h = np.cross(d, e2); a = np.einsum("ij,ij->i", e1, h)
    ok = np.abs(a) > 1e-12
    f = np.where(ok, 1.0 / np.where(ok, a, 1), 0)
    s = p0 - v0
    u = f * np.einsum("ij,ij->i", s, h)
    q = np.cross(s, e1)
    v = f * (q @ d)
    tt = f * np.einsum("ij,ij->i", e2, q)
    hit = ok & (u >= 0) & (u <= 1) & (v >= 0) & (u + v <= 1) & (tt > 0) & (tt < 1)
    return bool(hit.any())

# ------------------------------------------------------------------ diagnóstico (D)
def pose_ref_fk():
    R = [np.eye(3) for _ in range(NB)]
    for name, ax, deg in (("upperarm_L", (0, 0, 1), 80), ("thigh_L", (0, 0, 1), 20)):
        R[S.BI[name]] = S.rot(ax, deg)
        R[S.BI[name[:-1] + "R"]] = S.rot((0, 0, -1), deg)
    return S.fk(R)

def diagnose_v(mesh, W, variant, ti=None):
    P = mesh["pos"]; N = mesh["normals"]; V = len(P)
    if variant == "pose_ref":
        Rg, ph = pose_ref_fk(); pt = S.posed_tails(Rg, ph)
        Pp = S.lbs(P, W, Rg, ph)
        D = np.stack([S.seg_dist(Pp, ph[b], pt[b]) for b in range(NB)], 1)
        ref = np.argmin(D, 1)
    else:
        D = np.stack([S.seg_dist(P, S.SK["heads"][b], S.SK["tails"][b]) for b in range(NB)], 1)
        ref = np.argmin(D, 1)
        if variant == "visibilidade":
            C = np.stack([closest_on_seg(P, S.SK["heads"][b], S.SK["tails"][b]) for b in range(NB)], 1)  # V,NB,3
            for i in range(V):
                chosen = -1
                for b in np.argsort(D[i], kind="stable"):
                    c = C[i, b]
                    if (c - P[i]) @ N[i] >= 0: continue
                    if seg_crosses(mesh, ti, P[i] - EPS_VIS * N[i], c): continue
                    chosen = b; break
                if chosen >= 0: ref[i] = chosen
    dref = D[np.arange(V), ref]
    bad = (S.HOPS[ref] >= 2) | (D > np.maximum(2.5 * dref, dref + 0.10)[:, None])
    flag_b = (W >= S.TAU_W) & bad
    flagged = flag_b.any(1)
    dom = np.argmax(W, 1)
    return flagged, flag_b[np.arange(V), dom]

def inject_any(mesh, W):
    return S.inject_faults(mesh, W)

def d_experiment(meshes):
    out = {}
    for mk in ("loA", "hiA"):
        m = meshes[mk]; ti = tri_index(m)
        Wt = S.truth_weights(m, S.B_TRUE)
        Wf, F = inject_any(m, Wt)
        allbad = np.zeros(len(m["pos"]), bool)
        for idx in F.values(): allbad[idx] = True
        out[mk] = {}
        for var in ("euclidiano", "pose_ref", "visibilidade"):
            t0 = time.time()
            fl0, _ = diagnose_v(m, Wt, var, ti)
            fl, dm = diagnose_v(m, Wf, var, ti)
            per = {k: dict(n=int(len(idx)), recall=float(fl[idx].mean()), dominados=int(dm[idx].sum())) for k, idx in F.items()}
            tp = int((fl & allbad).sum()); fp = int((fl & ~allbad).sum()); prec = tp / max(tp + fp, 1)
            fp_reg = {r: int((fl0 & (m["region"] == r)).sum()) for r in REG}
            ok = prec >= 0.90 and all(v["recall"] == 1.0 for v in per.values())
            out[mk][var] = dict(precisao=prec, verdadeiros_pos=tp, falsos_pos=fp, por_defeito=per,
                                fp_verdade=int(fl0.sum()), fp_verdade_por_regiao=fp_reg, passa=bool(ok),
                                tempo_s=time.time() - t0)
            print(f"[D] {mk} {var:12s} passa={ok} prec={prec:.3f} FPverdade={int(fl0.sum())} recall={[round(v['recall'],3) for v in per.values()]}", flush=True)
    passing = [v for v in ("euclidiano", "pose_ref", "visibilidade") if out["loA"][v]["passa"] and out["hiA"][v]["passa"]]
    rec = "nenhuma"
    if passing:
        mp = {v: min(out["loA"][v]["precisao"], out["hiA"][v]["precisao"]) for v in passing}
        best = max(mp.values())
        ties = [v for v in passing if best - mp[v] <= 0.01]
        rec = "visibilidade" if "visibilidade" in ties else ties[0]
    out["_veredito"] = dict(passam=passing, recomendado=rec)
    return out

# ------------------------------------------------------------------ transferência (T)
def src_graph(src):
    E = S.edges_of(src["tris"]); P = src["pos"]
    L = np.linalg.norm(P[E[:, 0]] - P[E[:, 1]], axis=1)
    nb = [[] for _ in range(len(P))]
    for (a, b), l in zip(E, L):
        nb[a].append((b, l)); nb[b].append((a, l))
    return nb, float(L.mean())

def geo_ball(nb, seeds, radius):
    dist = {}; h = []
    for s in seeds:
        if s not in dist or dist[s] > 0:
            dist[s] = 0.0; heapq.heappush(h, (0.0, s))
    while h:
        d, v = heapq.heappop(h)
        if d > dist.get(v, math.inf): continue
        for w, l in nb[v]:
            nd = d + l
            if nd <= radius and nd < dist.get(w, math.inf):
                dist[w] = nd; heapq.heappush(h, (nd, w))
    return dist

def gradients(src, Wsrc):
    P = src["pos"]; G = np.zeros((len(P), 3, NB))
    d2 = []
    for k, nbr in enumerate(src["adj"]):
        d2.extend(np.sum((P[nbr] - P[k]) ** 2, 1))
    lam = 1e-3 * float(np.mean(d2))
    for k, nbr in enumerate(src["adj"]):
        D = P[nbr] - P[k]
        A = D.T @ D + lam * np.eye(3)
        G[k] = np.linalg.solve(A, D.T @ (Wsrc[nbr] - Wsrc[k]))
    return G

def weights_from(src, Wsrc, G, matches, mg):
    t = src["tris"]; P = src["pos"]
    out = np.zeros((len(matches), NB))
    for i, (ti_, bary, q, d) in enumerate(matches):
        tri = t[ti_]
        if mg:
            w = np.zeros(NB)
            for k in range(3):
                w += bary[k] * (Wsrc[tri[k]] + 0.5 * (q - P[tri[k]]) @ G[tri[k]])
        else:
            w = bary @ Wsrc[tri]
        out[i] = w
    out = np.clip(out, 0, None)
    return out / out.sum(1, keepdims=True)

def closest_in_tris(src, cand, p):
    t = src["tris"][cand]; P = src["pos"]
    q, bary = S.closest_point_tri(np.broadcast_to(p, (len(cand), 3)), P[t[:, 0]], P[t[:, 1]], P[t[:, 2]])
    dd = np.linalg.norm(q - p, axis=1); k = int(np.argmin(dd))
    return int(cand[k]), bary[k], q[k], float(dd[k])

def consistency(src, tgt, matches, nb, h_src, ring2):
    t = src["tris"]; tp = tgt["pos"]
    anchor = np.array([t[m[0]][int(np.argmax(m[1]))] for m in matches])
    vert_tris = [[] for _ in range(len(src["pos"]))]
    for ti_, tri in enumerate(t):
        for v in tri: vert_tris[v].append(ti_)
    new = list(matches); n_incons = 0; n_fixed = 0
    for i in range(len(tp)):
        js = ring2[i]
        if not js: continue
        dij = np.linalg.norm(tp[js] - tp[i], axis=1)
        G = 2 * dij + 2 * h_src
        ball = geo_ball(nb, [anchor[i]], float(G.max()))
        cons = np.array([ball.get(anchor[j], math.inf) <= g for j, g in zip(js, G)])
        if 2 * cons.sum() < len(js):
            n_incons += 1
            seeds = list({int(anchor[j]) for j, c in zip(js, cons) if not c})
            R = 2 * float(dij.max()) + 2 * h_src
            region = geo_ball(nb, seeds, R)
            cand = sorted({tt for v in region for tt in vert_tris[v] if all(x in region for x in t[tt])})
            if cand:
                new[i] = closest_in_tris(src, np.array(cand), tp[i]); n_fixed += 1
    return new, dict(inconsistentes=n_incons, reprojetados=n_fixed)

def robust_flags(src, tgt, matches):
    tp = tgt["pos"]; diag = np.linalg.norm(tp.max(0) - tp.min(0))
    Dthr = 0.05 * diag; cosT = math.cos(math.radians(35))
    ok = np.zeros(len(tp), bool)
    for i, (ti_, bary, q, d) in enumerate(matches):
        n = bary @ src["normals"][src["tris"][ti_]]; n /= max(np.linalg.norm(n), 1e-12)
        ok[i] = d <= Dthr and n @ tgt["normals"][i] >= cosT
    return ok

def seam_mask(tgt):
    specs = S.parts_spec()
    names = np.array([specs[p]["name"] for p in tgt["part"]])
    is_tl = (names == "torso") | np.char.startswith(names.astype(str), "leg")
    return is_tl & (np.abs(tgt["pos"][:, 1] - 0.97) <= 0.06)

METHODS = ["projecao", "projecao_regiao", "robusta", "consistente", "robusta_consistente"]

def t_experiment(meshes, PC, diag_variant):
    cases = {"alta_baixa_A": ("hi0", "loA"), "alta_baixa_B": ("hi0", "loB"), "baixa_alta_A": ("lo0", "hiA")}
    out = {}
    names = [m + s for m in METHODS for s in ("", "_mg")]
    for cname, (sk_, tk_) in cases.items():
        src, tgt = meshes[sk_], meshes[tk_]
        Ws = S.truth_weights(src, S.B_TRUE); Wt = S.truth_weights(tgt, S.B_TRUE)
        sq = S.SurfaceQuery(src)
        t0 = time.time()
        m_un = [sq.closest(p) for p in tgt["pos"]]
        m_rg = [sq.closest(p, tgt["part"][i]) for i, p in enumerate(tgt["pos"])]
        nb, h_src = src_graph(src)
        ring2 = S.k_ring(tgt, 2)
        m_cs, cinfo = consistency(src, tgt, m_un, nb, h_src, ring2)
        G = gradients(src, Ws)
        t_common = time.time() - t0
        ti = tri_index(tgt)
        fl_truth, _ = diagnose_v(tgt, Wt, diag_variant, ti)
        base_flags = int(fl_truth.sum())
        seam = seam_mask(tgt)
        truth_posed = {p: S.lbs(tgt["pos"], Wt, *PC[(p, 1.0)]) for p in S.POSES}
        out[cname] = dict(_comum=dict(consistencia=cinfo, marcados_verdade=base_flags, n_costura=int(seam.sum()),
                                      tempo_matches_s=t_common, h_src=h_src))
        for name in names:
            mg = name.endswith("_mg"); base = name[:-3] if mg else name
            matches = {"projecao": m_un, "robusta": m_un, "projecao_regiao": m_rg,
                       "consistente": m_cs, "robusta_consistente": m_cs}[base]
            W = weights_from(src, Ws, G, matches, mg)
            info = {}
            if base.startswith("robusta"):
                ok = robust_flags(src, tgt, matches)
                W = S.inpaint(tgt, W, ok); info["nao_casados"] = int((~ok).sum())
            tv = 0.5 * np.abs(W - Wt).sum(1)
            regs = {r: dict(erro_peso_medio=float(tv[tgt["region"] == r].mean()), deform_max_cm=0.0) for r in REG}
            seam_max = 0.0
            for p in S.POSES:
                d = np.linalg.norm(S.lbs(tgt["pos"], W, *PC[(p, 1.0)]) - truth_posed[p], axis=1) * 100
                for r in REG:
                    regs[r]["deform_max_cm"] = max(regs[r]["deform_max_cm"], float(d[tgt["region"] == r].max()))
                seam_max = max(seam_max, float(d[seam].max()))
            fl, _ = diagnose_v(tgt, W, diag_variant, ti)
            c1 = all(regs[r]["erro_peso_medio"] <= 0.02 for r in REG)
            c2 = all(regs[r]["deform_max_cm"] <= 1.0 for r in REG)
            c3 = seam_max <= 1.0
            c4 = int(fl.sum()) <= base_flags
            out[cname][name] = dict(regioes=regs, costura_max_cm=seam_max, marcados=int(fl.sum()),
                                    condicoes=dict(c1=c1, c2=c2, c3=c3, c4=c4), passa=bool(c1 and c2 and c3 and c4), info=info)
            wm = max(regs[r]["erro_peso_medio"] for r in REG); wd = max(regs[r]["deform_max_cm"] for r in REG)
            print(f"[T] {cname:13s} {name:24s} passa={c1 and c2 and c3 and c4} pesoMed={wm:.4f} defMax={wd:.3f} costura={seam_max:.3f} marc={int(fl.sum())}/{base_flags}", flush=True)
    passing = [n for n in names if all(out[c][n]["passa"] for c in cases)]
    def worst(n): return max(out[c][n]["regioes"][r]["deform_max_cm"] for c in cases for r in REG)
    def simplicity(n): return (n.endswith("_mg"), n.startswith("robusta"))
    rec = "nenhum"
    if passing:
        nolab = [n for n in passing if not n.startswith("projecao_regiao")]
        pool = nolab if nolab else passing
        best = min(worst(n) for n in pool)
        ties = sorted([n for n in pool if worst(n) - best <= 0.05], key=simplicity)
        rec = ties[0]
    out["_veredito"] = dict(passam=passing, recomendado=rec, pior_deform_cm={n: worst(n) for n in names},
                            pior_costura_cm={n: max(out[c][n]["costura_max_cm"] for c in cases) for n in names},
                            pior_peso_medio={n: max(out[c][n]["regioes"][r]["erro_peso_medio"] for c in cases for r in REG) for n in names})
    return out

def main():
    outdir = os.path.join(os.path.dirname(__file__), "..", "..", "results", "python_ref")
    os.makedirs(outdir, exist_ok=True)
    t0 = time.time()
    meshes = dict(hi0=S.build_mesh("hi", 0.0), lo0=S.build_mesh("lo", 0.0), loA=S.build_mesh("lo", 0.006),
                  loB=S.build_mesh("lo", 0.012), hiA=S.build_mesh("hi", 0.006))
    PC = S.pose_cache()
    R = {}
    R["D_diagnostico"] = d_experiment(meshes)
    dv = R["D_diagnostico"]["_veredito"]["recomendado"]
    dv = dv if dv != "nenhuma" else "visibilidade"
    R["T_transferencia"] = t_experiment(meshes, PC, dv)
    R["R_regressao"] = dict(E3=S.e3_limits(meshes["loA"], PC)["_veredito"], E5=S.e5_twist()["_veredito"])
    R["R_regressao"]["passa"] = R["R_regressao"]["E3"]["recomendado"] == "max3_min0.01" and R["R_regressao"]["E5"]["recomendado"] == "T2_linear"
    R["tempo_total_s"] = time.time() - t0
    json.dump(R, open(os.path.join(outdir, "python_ref_r2_results.json"), "w"), indent=1, ensure_ascii=False)
    print("OK", R["tempo_total_s"], "regressao", R["R_regressao"])

if __name__ == "__main__":
    main()
