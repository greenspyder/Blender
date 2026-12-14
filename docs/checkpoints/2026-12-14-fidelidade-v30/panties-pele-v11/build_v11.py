#!/usr/bin/env python3
"""v11 panties/pele: pesos do painel casaco (body.010*) identicos/blendados
aos da pele sob ele (nearest-face interpolated no bind, como Data Transfer
Nearest Face Interpolated) EM VEZ de offset de painel/bainha; bainha com
blend suave (alpha cai p/ o original na borda inferior solta). Sem presumir
D2/dose/familia: variantes sobre v8h/v8i (pre-offset), v9a (offset v9) e
v10j (offset painel v10) p/ separar efeito pesos x offset. Alpha e
correspondencia sao funcao so do bind (costura coincidente recebe o mesmo
alvo). Pele/panties intactas; dress so na variante declarada.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
"""
import json, hashlib, os, shutil
import numpy as np
from glb_lib import GLB, Poser
from camada import load_posed, seam, sulco_edge, clearance_grid, fam_of, CLAUSE, B
from scipy.spatial import cKDTree

def ss(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def alpha_win(bind, par):
    x, y, z = bind[:, 0], bind[:, 1], bind[:, 2]
    xmax = par.get('xmax', (0.24, 0.32)); ytop = par.get('ytop', (1.16, 1.24))
    a = (ss(-z, -0.005, 0.035) * ss(y, 0.74, 0.84) * (1 - ss(y, ytop[0], ytop[1]))
         * (1 - ss(np.abs(x), xmax[0], xmax[1])))
    if par.get('hem_fade'):
        lo, hi = par['hem_fade']; a = a * ss(y, lo, hi)
    if par.get('center_fade'):
        lo, hi = par['center_fade']; a = a * ss(np.abs(x), lo, hi)
    return par.get('alpha', 1.0) * a

def closest_tri(Pts, tris):
    """Pts Nx3, tris Mx3x3 -> (dist2 N, bary Nx3, tri_idx N) vetorizado por blocos."""
    best_d2 = np.full(len(Pts), 1e18); best_b = np.zeros((len(Pts), 3)); best_t = np.zeros(len(Pts), int)
    A, Bv, C = tris[:, 0], tris[:, 1], tris[:, 2]
    AB, AC = Bv - A, C - A
    for s in range(0, len(Pts), 256):
        p = Pts[s:s+256]                                   # n x3
        AP = p[:, None, :] - A[None]                        # n x m x3
        d1 = np.einsum('nmi,mi->nm', AP, AB); d2 = np.einsum('nmi,mi->nm', AP, AC)
        # projecao no plano, barycentric nao-clampado depois clamp por regiao simples:
        # resolve [AB.AB AB.AC; AB.AC AC.AC][u;v]=[d1;d2]
        a11 = np.einsum('mi,mi->m', AB, AB); a12 = np.einsum('mi,mi->m', AB, AC); a22 = np.einsum('mi,mi->m', AC, AC)
        det = np.maximum(a11 * a22 - a12 * a12, 1e-18)
        u = (a22[None] * d1 - a12[None] * d2) / det[None]
        v = (a11[None] * d2 - a12[None] * d1) / det[None]
        uc = np.clip(u, 0, 1); vc = np.clip(v, 0, 1 - uc)
        # re-clamp simples suficiente p/ correspondencia de pesos (borda = aresta)
        q = A[None] + uc[:, :, None] * AB[None] + vc[:, :, None] * AC[None]
        dd = np.einsum('nmi,nmi->nm', p[:, None, :] - q, p[:, None, :] - q)
        j = np.argmin(dd, axis=1); n = len(p)
        best_d2[s:s+n] = dd[np.arange(n), j]
        best_b[s:s+n] = np.stack([1 - uc[np.arange(n), j] - vc[np.arange(n), j],
                                  uc[np.arange(n), j], vc[np.arange(n), j]], 1)
        best_t[s:s+n] = j
    return best_d2, best_b, best_t

class SkinSource:
    def __init__(self, P):
        prims = [r for r in P['prims'] if r['fam'] == 'pele']
        self.bind = np.vstack([r['bind'] for r in prims])
        self.J = np.vstack([r['J'] for r in prims]); self.W = np.vstack([r['W'] for r in prims])
        idx = []; off = 0
        for r in prims:
            idx.append(r['idx'] + off); off += len(r['bind'])
        self.idx = np.vstack(idx)
        cen = self.bind[self.idx].mean(1)
        keep = (cen[:, 1] > 0.62) & (cen[:, 1] < 1.32) & (cen[:, 2] < 0.04)
        self.tris_idx = self.idx[keep]
        self.cen = self.bind[self.tris_idx].mean(1)
        self.tree = cKDTree(self.bind)
        # vertice -> triangulos incidentes (so mantidos)
        self.inc = [[] for _ in range(len(self.bind))]
        for ti, t in enumerate(self.tris_idx):
            for vtx in t: self.inc[vtx].append(ti)
    def weights_at(self, pts, sides=None):
        """Retorna lista de dict joint->w interpolado + distancia mm.
        sides: +1/-1/0 por ponto; se !=0, triangulos-fonte so do mesmo lado
        (centroide x mesmo sinal ou |x|<5mm) - nao cruzar o sulco."""
        _, nn = self.tree.query(pts, k=24)
        out = []; dists = np.zeros(len(pts))
        # agrupa por conjunto de triangulos candidatos p/ vetorizar: por ponto, candidatos unicos
        for i, p in enumerate(pts):
            cand = sorted({t for vtx in nn[i] for t in self.inc[vtx]})
            if sides is not None and sides[i] != 0:
                cand = [t for t in cand if sides[i] * self.cen[t, 0] > -0.005] or cand
            if not cand:
                cand = [int(np.argmin(np.linalg.norm(self.bind[self.tris_idx].mean(1) - p, axis=1)))]
            tris = self.bind[self.tris_idx[cand]]
            d2, bary, tj = closest_tri(p[None], tris)
            tri = self.tris_idx[cand[tj[0]]]; b = bary[0]
            w = {}
            for k in range(3):
                for jj, ww in zip(self.J[tri[k]], self.W[tri[k]]):
                    if ww > 1e-5: w[int(jj)] = w.get(int(jj), 0.0) + float(b[k] * ww)
            s = sum(w.values()) or 1.0
            out.append({k: v / s for k, v in w.items()})
            dists[i] = np.sqrt(d2[0]) * 1000
        return out, dists

def blend_weights(J, W, skin_w, alpha):
    Jn = J.copy(); Wn = W.copy(); l1_before = []; l1_after = []
    for i in range(len(J)):
        if alpha[i] <= 1e-4: continue
        orig = {int(j): float(w) for j, w in zip(J[i], W[i]) if w > 1e-5}
        keys = set(orig) | set(skin_w[i])
        l1_before.append(sum(abs(orig.get(k, 0) - skin_w[i].get(k, 0)) for k in keys))
        mix = {k: (1 - alpha[i]) * orig.get(k, 0) + alpha[i] * skin_w[i].get(k, 0) for k in keys}
        top = sorted(mix.items(), key=lambda kv: -kv[1])[:4]
        s = sum(v for _, v in top) or 1.0
        Jn[i] = [k for k, _ in top] + [0] * (4 - len(top))
        Wn[i] = [v / s for _, v in top] + [0.0] * (4 - len(top))
        new = {int(j): float(w) for j, w in zip(Jn[i], Wn[i]) if w > 1e-5}
        l1_after.append(sum(abs(new.get(k, 0) - skin_w[i].get(k, 0)) for k in set(new) | set(skin_w[i])))
    return Jn, Wn, l1_before, l1_after

def vnorm(posed, idx):
    n = np.zeros_like(posed)
    if len(idx):
        a, b, c = posed[idx[:, 0]], posed[idx[:, 1]], posed[idx[:, 2]]
        fn = np.cross(b - a, c - a)
        for i in range(3): np.add.at(n, idx[:, i], fn)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)

def signed_poke(P, fam):
    coat = P['fams']['casaco']; cn = vnorm(coat['posed'], coat['idx'])
    tree = cKDTree(coat['posed']); f = P['fams'][fam]; b = f['bind']
    m = (b[:, 2] < -0.01) & (b[:, 1] > 0.78) & (b[:, 1] < 1.20) & (np.abs(b[:, 0]) < 0.30)
    pts = f['posed'][m]; d, j = tree.query(pts)
    signed = np.einsum('ij,ij->i', pts - coat['posed'][j], cn[j])
    near = d < 0.08
    return dict(n_near80=int(near.sum()), poke_gt2mm=int((near & (signed > 0.002)).sum()),
                signed_p95_near_mm=round(float(np.percentile(signed[near] * 1000, 95)), 1) if near.sum() else None)

VARIANTS = {
 # pre-offset (dose-camada v8h): pesos em vez de offset, bainha blend suave
 "v11a": dict(base="v8h", alpha=1.0, hem_fade=(0.80, 0.92)),
 # bainha tambem identica (sem fade) - contraste bainha solta
 "v11b": dict(base="v8h", alpha=1.0, hem_fade=None),
 # blend parcial 0,55
 "v11c": dict(base="v8h", alpha=0.55, hem_fade=(0.80, 0.92)),
 # outra familia dose v8i
 "v11d": dict(base="v8i", alpha=1.0, hem_fade=(0.80, 0.92)),
 # sobre offset v9 (sem painel v10)
 "v11g": dict(base="v9a", alpha=1.0, hem_fade=(0.80, 0.92)),
 # sobre offset painel v10j (empilhado declarado: fecha furo below?)
 "v11e": dict(base="v10j", alpha=1.0, hem_fade=(0.80, 0.92)),
 # casaco + dress blend 0,55 (complemento com roupa)
 "v11f": dict(base="v8h", alpha=1.0, hem_fade=(0.80, 0.92), dress_alpha=0.55),
}

_CORR = dict(hem_fade=(0.80, 0.92), center_fade=(0.03, 0.07),
             xmax=(0.19, 0.26), ytop=(1.12, 1.20), side_constrained=True)
VARIANTS.update({
 # iteracao 2: correspondencia por lado + centro/cunha preservado + janela lateral
 "v11h": dict(base="v8h", alpha=1.0, **_CORR),
 "v11i": dict(base="v8h", alpha=1.0, **{**_CORR, 'hem_fade': None}),
 "v11j": dict(base="v8h", alpha=0.55, **_CORR),
 "v11k": dict(base="v8i", alpha=1.0, **_CORR),
 "v11l": dict(base="v9a", alpha=1.0, **_CORR),
 "v11m": dict(base="v10j", alpha=1.0, **_CORR),
 "v11n": dict(base="v8h", alpha=1.0, **{**_CORR, 'center_fade': None}),
 "v11o": dict(base="v8h", alpha=1.0, dress_alpha=0.55, **_CORR),
})
only = os.environ.get("ONLY")
if only: VARIANTS = {k: v for k, v in VARIANTS.items() if k in only.split(",")}
report = {"clausula": CLAUSE, "variants": {}}
for tag, par in VARIANTS.items():
    base = par['base']
    ddir = B + f"/proj/dicts_{tag}"; os.makedirs(ddir, exist_ok=True)
    for pose in ["ass", "base", "titjob", "ride", "amazon", "blow", "boner", "cum"]:
        src = B + f"/proj/dicts_{base}/{pose}.json"
        if os.path.exists(src): shutil.copy(src, ddir + f"/{pose}.json")
    P = load_posed(base, "ass"); src_skin = SkinSource(P)
    glb = GLB(B + f"/proj/{base}.glb")
    stats = []; all_dist = []; l1b_all = []; l1a_all = []; n_alpha = 0
    for m in glb.g['meshes']:
        fam = fam_of(m['name'])
        if fam not in ("casaco", "dress"): continue
        if fam == "dress" and not par.get('dress_alpha'): continue
        for pi, pr in enumerate(m['primitives']):
            if 'JOINTS_0' not in pr['attributes']: continue
            pos = glb.acc(pr['attributes']['POSITION']).astype(float)
            J = glb.acc(pr['attributes']['JOINTS_0']).astype(int)
            W = glb.acc(pr['attributes']['WEIGHTS_0']).astype(float)
            a = alpha_win(pos, par)
            if fam == "dress": a = a * par['dress_alpha'] / par.get('alpha', 1.0)
            sel = a > 1e-4
            if not sel.any(): continue
            sides = None
            if par.get('side_constrained'):
                jn = P['poser'].jname
                isL = np.array([n.endswith('.L') or '.L.' in n for n in jn])
                isR = np.array([n.endswith('.R') or '.R.' in n for n in jn])
                massL = (W * isL[J]).sum(1); massR = (W * isR[J]).sum(1)
                sides = np.where(massL > massR + 0.05, 1, np.where(massR > massL + 0.05, -1, 0))[sel]
            skin_w, dist = src_skin.weights_at(pos[sel], sides)
            Jn, Wn = J.copy(), W.copy()
            Js, Ws, l1b, l1a = blend_weights(J[sel], W[sel], skin_w, a[sel])
            Jn[sel], Wn[sel] = Js, Ws
            jcomp = glb.g['accessors'][pr['attributes']['JOINTS_0']]['componentType']
            pr['attributes']['JOINTS_0'] = glb.add_accessor(Jn.astype(np.uint16 if jcomp == 5123 else np.uint8), jcomp, 'VEC4')
            pr['attributes']['WEIGHTS_0'] = glb.add_accessor(Wn.astype(np.float32), 5126, 'VEC4')
            stats.append((m['name'], fam, int(sel.sum()), round(float(a.max()), 3)))
            if fam == "casaco":
                all_dist.append(dist); l1b_all += l1b; l1a_all += l1a; n_alpha += int(sel.sum())
    data = glb.save(B + f"/proj/{tag}.glb"); sha = hashlib.sha256(data).hexdigest()
    for suf in ["emit_eye_white_002", "emit_eyelashes_002", "emit_eyes_002", "emit_skin_face_002"]:
        s = B + f"/proj/{base}_{suf}.png"
        if os.path.exists(s): shutil.copy(s, B + f"/proj/{tag}_{suf}.png")
    Pv = load_posed(tag, "ass")
    mets = dict(sulco_pele=sulco_edge(Pv, "pele"), sulco_casaco=sulco_edge(Pv, "casaco"),
                sulco_dress=sulco_edge(Pv, "dress"), costura=seam(Pv),
                poke_pele=signed_poke(Pv, "pele"), poke_dress=signed_poke(Pv, "dress"),
                clearance_pele_casaco=clearance_grid(Pv, "pele", "casaco"),
                clearance_dress_casaco=clearance_grid(Pv, "dress", "casaco"))
    disp = {}
    for pose in ["ass", "base", "titjob"]:
        Pb = load_posed(base, pose); Pn = load_posed(tag, pose)
        disp[pose] = {}
        for fam in ["pele", "casaco", "dress"]:
            d = np.linalg.norm(Pn['fams'][fam]['posed'] - Pb['fams'][fam]['posed'], axis=1) * 1000
            disp[pose][fam] = dict(med=round(float(np.median(d)), 2), p95=round(float(np.percentile(d, 95)), 1),
                                   max=round(float(d.max()), 1))
    dist = np.concatenate(all_dist) if all_dist else np.zeros(1)
    report["variants"][tag] = dict(
        params={k: (list(v) if isinstance(v, tuple) else v) for k, v in par.items()}, sha256=sha,
        prims=stats, n_casaco_alpha=n_alpha,
        dist_pele_mm=dict(med=round(float(np.median(dist)), 1), p90=round(float(np.percentile(dist, 90)), 1),
                          max=round(float(dist.max()), 1)),
        wL1_casaco=dict(antes_med=round(float(np.median(l1b_all)), 3), depois_med=round(float(np.median(l1a_all)), 3),
                        depois_p90=round(float(np.percentile(l1a_all, 90)), 3)),
        metrics_ass=mets, disp_vs_base_mm=disp)
    print(tag, "base", base, sha[:12], "n_alpha", n_alpha, "dist_med", round(float(np.median(dist)), 1),
          "wL1", report["variants"][tag]["wL1_casaco"], "casaco", mets['sulco_casaco'],
          "costura", mets['costura'], "poke", mets['poke_pele'], mets['poke_dress'],
          "clear", mets['clearance_pele_casaco']['celulas_poke_gt2mm'], mets['clearance_pele_casaco']['poke_max_mm'],
          "disp_ass_casaco", disp['ass']['casaco'], "disp_base", disp['base']['casaco'],
          "disp_titjob", disp['titjob']['casaco'], flush=True)
if only and os.path.exists(B + "/build_v11.json"):
    old = json.load(open(B + "/build_v11.json")); old["variants"].update(report["variants"]); report = old
json.dump(report, open(B + "/build_v11.json", "w"), indent=1, ensure_ascii=False)
print("-> build_v11.json")
