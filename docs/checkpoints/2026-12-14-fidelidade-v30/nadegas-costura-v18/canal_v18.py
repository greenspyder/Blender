#!/usr/bin/env python3
"""V18 costura nadegas: fairing 3D do campo tuck v17 (recuperar
max_local <= v16) + feather profundidade lateral + notch (scratch).

Base geometrica v16 (bn/delta/domos exatos), metodo v17 (tuck
apron/core atras da saia margem 2,5mm base+aberto, lift saia 1,1mm)
com campo de deslocamento otimizado em 3D (ARAP-lite Gauss-Newton:
residuo (l_aberto-l_base)/l_base_ref por aresta, piso de tuck por
vertice p/ poke nao reabrir, penalidades poke/clearance por vertice,
disp=0 domos/sulco). Diagnostico: fairing escalar (slope/feather/
allowed) e repartir base/delta pioram - gradiente z estica a base e
encolhe o aberto em sentidos opostos nas arestas da parede.
Extensao lateral 5 colunas (x118..154) feather de profundidade entre
colunas, linha superior +5,2mm, margem cobertura restaurados 3,2mm,
shade ->1,0 na borda. Notch: fileira nova abaixo da borda inferior
da saia no centro (x-42..42,y7) sobre o shell. Ride spec v16 intacta.
Sweep d40/d55/d70, dose nao decidida. Clearance cilindro recomputado
proxy posado v13 (limite declarado nos stats).
Refs: Taubin 1995 / ARAP (Sorkine & Alexa 2007) via v15/v17."""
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
def _f(k,d): return float(os.environ.get(k,str(d)))
def _i(k,d): return int(os.environ.get(k,str(d)))
def _lst(k,d): return [float(v) for v in os.environ.get(k,d).split(",")]
FEATHER_X=_lst("FEATHER_X","52,40"); FEATHER_YTOP=_lst("FEATHER_YTOP","90,82")
FEATHER_YBOT=_lst("FEATHER_YBOT","24,34"); ALLOWED_YMAX=_f("ALLOWED_YMAX",90)
ALLOWED_XMAX=_f("ALLOWED_XMAX",60); ALLOWED_YMIN=_f("ALLOWED_YMIN",20)
TARGET_YMAX=_f("TARGET_YMAX",92); FAIR_ITERS=_i("FAIR_ITERS",6); FAIR_ALPHA=_f("FAIR_ALPHA",0.25)
FLOOR_FRAC=_f("FLOOR_FRAC",0.97); EXT_COLS=_lst("EXT_COLS","118,127,136,145,154")
EXT_OFF=_lst("EXT_OFF","3.4,3.0,2.0,1.0,0.35"); EXT_SHADE=_lst("EXT_SHADE","0.88,0.93,0.97,0.99,1.0")
NOTCH_LIFT=_f("NOTCH_LIFT",0.0); NOTCH_REMOVE=_i("NOTCH_REMOVE",0); BASE_FRAC=_f("BASE_FRAC",1.0); NOWRITE=os.environ.get("NOWRITE"); FAIR3D=_i("FAIR3D",1); F3_REG=_f("F3_REG",0.01); F3_SMOOTH=_f("F3_SMOOTH",0.005); F3_BOOST=_f("F3_BOOST",30.0); F3_ITERS=_i("F3_ITERS",60); F3_XY=_f("F3_XY",8.0); F3_WPOKE=_f("F3_WPOKE",0.7); F3_WCLEAR=_f("F3_WCLEAR",0.3)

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
        if abs(x) > 52 or y < 28 or y > TARGET_YMAX: continue
        if y > y_top(x) + 3 or y < y_bot(x) - 4: continue
        poke = z - (skirt_z(x, y) - TUCK_MARGIN)
        poke0[i] = poke
        if poke > 0:
            w = smooth(FEATHER_X[0], FEATHER_X[1], abs(x)) * smooth(FEATHER_YTOP[0], FEATHER_YTOP[1], y) * smooth(FEATHER_YBOT[0], FEATHER_YBOT[1], y)
            target[i] = min(poke, 18.0) * w
    # suavizar no grafo com piso no alvo (vizinhos sobem, pico fica)
    sub = pe[(pe < np14).all(1)]
    Adj = sp.csr_matrix((np.ones(len(sub) * 2),
                         (np.r_[sub[:, 0], sub[:, 1]], np.r_[sub[:, 1], sub[:, 0]])),
                        shape=(np14, np14))
    dg = np.asarray(Adj.sum(1)).ravel(); AdjN = sp.diags(1 / np.maximum(dg, 1)) @ Adj
    tuck = target.copy()
    allowed = (F[:, 1] <= ALLOWED_YMAX) & (np.abs(F[:, 0]) <= ALLOWED_XMAX) & (F[:, 1] >= ALLOWED_YMIN)
    slope = float(os.environ.get("TUCK_SLOPE", "2.0"))
    for _ in range(30):
        nmax = np.zeros(np14)
        np.maximum.at(nmax, sub[:, 0], tuck[sub[:, 1]])
        np.maximum.at(nmax, sub[:, 1], tuck[sub[:, 0]])
        tuck = np.maximum(target, nmax - slope)
        tuck[~allowed] = 0.0
    # suavizacao leve final sem baixar do alvo*0,97 (tira degrau do cone)
    for _ in range(FAIR_ITERS):
        tuck = np.maximum(target * FLOOR_FRAC, tuck + FAIR_ALPHA * (AdjN @ tuck - tuck))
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
    fair3d_info = {}
    if FAIR3D:
        # Fairing 3D (ARAP-lite): disp (base+aberto, delta exato) otimizado
        # p/ minimizar (l_aberto-l_base)/l_base_ref nas arestas do patch,
        # com piso de tuck por vertice (poke nao reabre) e disp=0 nos domos.
        var_mask = np.zeros(npatch, bool)
        seed = np.where((tuck > 0.02))[0]
        var_mask[seed] = True
        for a, b in sub:
            if var_mask[a] or var_mask[b]:
                for v in (a, b):
                    if FPo[v, 1] < 96 and abs(FPo[v, 0]) < 62 and FPo[v, 1] >= 14:
                        var_mask[v] = True
        var_idx = np.where(var_mask)[0]; vpos = {v: i for i, v in enumerate(var_idx)}
        nv = len(var_idx)
        e_mask = var_mask[pe[:, 0]] | var_mask[pe[:, 1]]
        ee = pe[e_mask]
        l0ref = np.linalg.norm(FPb[ee[:, 0]] - FPb[ee[:, 1]], axis=1)
        # peso por razao v17 da aresta (foco no max_local)
        _d0 = disp_mm.copy()
        _lb = np.linalg.norm((FPb[ee[:,0]]+_d0[ee[:,0]])-(FPb[ee[:,1]]+_d0[ee[:,1]]),axis=1)
        _lo = np.linalg.norm((FPo[ee[:,0]]+_d0[ee[:,0]])-(FPo[ee[:,1]]+_d0[ee[:,1]]),axis=1)
        ratio17 = np.abs(_lo-_lb)/np.maximum(_lb,1e-9)
        ew = 1.0 + F3_BOOST*np.maximum(0.0, ratio17-0.25)
        sm_edges = np.array([(a,b) for a,b in sub if var_mask[a] and var_mask[b]])
        disp0 = disp_mm.copy(); x = disp_mm[var_idx].copy()
        zlo = np.full(nv,-22.0)
        zhi = np.where(target[var_idx] > 0.1, -0.97*target[var_idx], 2.0)
        poke_idx = np.array([i for i in range(np14) if poke0[i] > -900 and abs(FPo[i,0]) <= 48
                             and FPo[i,1] <= y_top(FPo[i,0]) + 1 and var_mask[i]])
        def poke_vals(d):
            Fo = FPo[poke_idx] + d[poke_idx]
            lim = np.array([skirt_z(Fo[k,0], Fo[k,1]) + SKIRT_LIFT*np.exp(-((Fo[k,0]/46.0)**2))
                            - TUCK_MARGIN for k in range(len(poke_idx))])
            return Fo[:,2] - lim
        poke0_vals = poke_vals(disp0)  # residual v17 por vertice: nao piorar
        clear_idx = np.where(var_mask[:np14] & (tuck > 0.05))[0]
        def clear_vals(d):
            Fo = FPo[clear_idx] + d[clear_idx]
            return np.hypot(Fo[:,0], Fo[:,2] - axis_z(Fo[:,1], D)) - D/2.0
        clear0_vals = clear_vals(disp0)
        def residuals(xv):
            d = disp0.copy(); d[var_idx] = xv.reshape(nv,3)
            db = (FPb[ee[:,0]]+d[ee[:,0]])-(FPb[ee[:,1]]+d[ee[:,1]])
            do = (FPo[ee[:,0]]+d[ee[:,0]])-(FPo[ee[:,1]]+d[ee[:,1]])
            r_e = ew*(np.linalg.norm(do,axis=1)-np.linalg.norm(db,axis=1))/np.maximum(l0ref,1e-9)
            r_r = (F3_REG*(xv.reshape(nv,3)-disp0[var_idx])).ravel()
            r_s = (F3_SMOOTH*(d[sm_edges[:,0]]-d[sm_edges[:,1]])).ravel() if len(sm_edges) else np.zeros(0)
            r_p = F3_WPOKE*np.maximum(0.0, poke_vals(d) - np.maximum(poke0_vals, 0.0))
            r_c = F3_WCLEAR*np.maximum(0.0, (clear0_vals - 0.3) - clear_vals(d))
            return np.r_[r_e, r_r, r_s, r_p, r_c], d, db, do
        def project(xv):
            X = xv.reshape(nv,3).copy()
            X[:,0] = np.clip(X[:,0],-F3_XY,F3_XY); X[:,1] = np.clip(X[:,1],-F3_XY,F3_XY)
            X[:,2] = np.clip(X[:,2],zlo,zhi); return X.ravel()
        x = project(x.ravel())
        r, d, db, do = residuals(x); cost = float(r@r); cost0 = cost
        for it in range(F3_ITERS):
            ne = len(ee); J = np.zeros((len(r), nv*3))
            lb = np.maximum(np.linalg.norm(db,axis=1),1e-9); lo = np.maximum(np.linalg.norm(do,axis=1),1e-9)
            g = ew[:,None]*(do/lo[:,None]-db/lb[:,None])/np.maximum(l0ref,1e-9)[:,None]
            for ei,(a,b) in enumerate(ee):
                if var_mask[a]: J[ei, vpos[a]*3:vpos[a]*3+3] += g[ei]
                if var_mask[b]: J[ei, vpos[b]*3:vpos[b]*3+3] -= g[ei]
            J[ne:ne+nv*3,:] = F3_REG*np.eye(nv*3)
            ro = ne+nv*3
            for ei,(a,b) in enumerate(sm_edges):
                for k in range(3):
                    J[ro+ei*3+k, vpos[a]*3+k] += F3_SMOOTH
                    J[ro+ei*3+k, vpos[b]*3+k] -= F3_SMOOTH
            ro += len(sm_edges)*3
            pv = poke_vals(d)
            for k,i in enumerate(poke_idx):
                if pv[k] > max(poke0_vals[k], 0.0):
                    Fo = FPo[i] + d[i]; h=1.0
                    gx = (skirt_z(Fo[0]+h,Fo[1])-skirt_z(Fo[0]-h,Fo[1]))/(2*h)
                    gy = (skirt_z(Fo[0],Fo[1]+h)-skirt_z(Fo[0],Fo[1]-h))/(2*h)
                    J[ro+k, vpos[i]*3:vpos[i]*3+3] = F3_WPOKE*np.array([-gx,-gy,1.0])
            ro += len(poke_idx)
            cv = clear_vals(d)
            for k,i in enumerate(clear_idx):
                if cv[k] < clear0_vals[k] - 0.3:
                    Fo = FPo[i] + d[i]; dz = Fo[2]-axis_z(np.array([Fo[1]]),D)[0]
                    nn = max(np.hypot(Fo[0],dz),1e-9)
                    J[ro+k, vpos[i]*3:vpos[i]*3+3] = -F3_WCLEAR*np.array([Fo[0]/nn,0.0,dz/nn])
            step = np.linalg.lstsq(np.vstack([J, 0.05*np.eye(nv*3)]),
                                   np.r_[-r, np.zeros(nv*3)], rcond=None)[0]
            ok=False
            for sc in (1.0,0.5,0.25,0.125):
                xn = project(x+sc*step); rn, dn, dbn, don = residuals(xn); cn=float(rn@rn)
                if cn < cost: x,r,d,db,do,cost = xn,rn,dn,dbn,don,cn; ok=True; break
            if not ok: break
        disp_mm = d
        fair3d_info = {"vars":int(nv),"edges":int(len(ee)),"cost0":round(cost0,4),
                       "cost":round(cost,4),"disp_xy_max_mm":round(float(np.abs(disp_mm[var_idx][:,:2]).max()),2),
                       "disp_z_min_mm":round(float(disp_mm[var_idx][:,2].min()),2)}
        print(f" FAIR3D d{D} vars {nv} cost {cost0:.3f}->{cost:.3f} xy_max {fair3d_info['disp_xy_max_mm']}")
    A = np.zeros((npatch, 3, 3))
    for k in range(4):
        A += pw[:, k][:, None, None] * M[pb[:, k]][:, :3, :3]
    disp_world = (disp_mm[:,0:1]/1000.0)*lat[None,:] + (disp_mm[:,1:2]/1000.0)*up[None,:] + (disp_mm[:,2:3]/1000.0)*post[None,:]
    disp_rest = np.linalg.solve(A, disp_world[:, :, None])[:, :, 0]
    delta17 = delta.copy(); delta17[n0:] = delta[n0:] + (1-BASE_FRAC)*disp_rest
    boff17 = boff.copy(); boff17[n0:] = boff[n0:] + BASE_FRAC*disp_rest
    FPb17 = frame(skin(base_rest + BASE_FRAC*disp_rest, pb, pw))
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
    if os.environ.get("DIAG2"):
        print(" DIAG2 skirt rows y/z center:", [(round(float(S[j,19,1]),1),round(float(S[j,19,2]),1)) for j in range(14)])
        print(" DIAG2 skirt top y profile x=-114..114:", [round(float(S[0,i,1]),1) for i in range(0,39,6)])
        print(" DIAG2 skirt bot row (x,y,z):", [(round(float(S[-1,i,0]),0),round(float(S[-1,i,1]),1),round(float(S[-1,i,2]),1)) for i in range(14,25)])
        m=np.where((np.abs(Fo17[:np14,0])<10)&(Fo17[:np14,1]<50))[0]
        print(" DIAG2 patch center low:", [(int(i),np.round(Fo17[i],1).tolist(),round(float(tuck[i]),1)) for i in m[np.argsort(Fo17[m,1])[:12]]])
        print(" DIAG2 skirt center low verts:", [(j,np.round(Fo17[np14+j*39+19],1).tolist()) for j in range(14)])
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
        cols_x = [sgn * v for v in EXT_COLS]
        grid = []  # [col][row] -> indice local novo (relativo a npatch)
        for ci, x in enumerate(cols_x):
            col = []
            for j in [-1] + list(range(14)):
                jj = max(j, 0)
                y = float(S[jj, edge_col, 1]) + (5.2 if j < 0 else 0.0)
                z_edge = float(S[jj, edge_col, 2])
                m = (np.abs(F0[:, 0] - x) < 9) & (np.abs(F0[:, 1] - y) < 9)
                z_shell = float(np.percentile(F0[m, 2], 90)) if m.sum() >= 3 else z_edge - 6 * (ci + 1)
                # restaurados laterais na celula: cobrir o vertice mais alto
                mr = lat_mask & (np.abs(cent_shell[:, 0] - x) < 10) & (np.abs(cent_shell[:, 1] - y) < 10)
                z_rest = float(F0[shell_tris[mr]].max(axis=(0, 1))[2]) if mr.any() else -999.0
                off = EXT_OFF[ci]
                z = max(z_shell + off, z_rest + 3.2 if z_rest > -900 else -999.0,
                        z_edge - 4.0 * (ci + 1))
                if ci == 0:
                    z = max(z, z_edge - 4.0)
                ext_F.append([x, y, z]); col.append(len(ext_F) - 1)
                ei = edge_idx[jj]
                ext_src.append(int(src[n0 + ei])); ext_bones.append(pb[ei]); ext_weights.append(pw[ei])
                ext_shade.append(0.99 if j < 0 else EXT_SHADE[ci]); ext_bn.append(bn16[ei])
            grid.append(col)
        # suavizar z ao longo das linhas (sem baixar abaixo do alvo-0,5)
        Z = np.array([[ext_F[grid[ci][j]][2] for j in range(15)] for ci in range(len(EXT_COLS))])
        for _ in range(3):
            Zs = Z.copy()
            Zs[:, 1:-1] = 0.25 * Z[:, :-2] + 0.5 * Z[:, 1:-1] + 0.25 * Z[:, 2:]
            Z = np.maximum(Zs, Z - 0.5)
        # feather de profundidade entre colunas (sem baixar >0,4: cobertura)
        for _ in range(2):
            Zs = Z.copy()
            Zs[1:-1] = 0.25*Z[:-2] + 0.5*Z[1:-1] + 0.25*Z[2:]
            Zs[-1] = 0.35*Z[-2] + 0.65*Z[-1]
            Z = np.maximum(Zs, Z - 0.4)
        for ci in range(len(EXT_COLS)):
            for j in range(15):
                ext_F[grid[ci][j]][2] = float(Z[ci, j])
        # tris: borda -> col0 -> col1 -> col2 (winding da saia v15)
        prev = [n0 + edge_idx[0]] + [n0 + ei for ei in edge_idx]
        for ci in range(len(EXT_COLS)):
            cur = [n0 + npatch + grid[ci][j] for j in range(15)]
            for j in range(14):
                a, b, cc, d = prev[j], cur[j], prev[j + 1], cur[j + 1]
                cand = [[a, cc, b], [b, cc, d]] if sgn > 0 else [[b, cc, a], [d, cc, b]]
                ext_tris += [t for t in cand if len(set(t)) == 3]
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
    if os.environ.get("DIAG3"):
        rc = cent_shell[restored_kept]
        m0=(np.abs(cent_shell[:,0])<35)&(cent_shell[:,1]<35)&(cent_shell[:,2]>15)
        print(" DIAG3 shell centro-baixo (cent,rest):", [(np.round(cent_shell[i],1).tolist(),bool(restored_kept[i])) for i in np.where(m0)[0]])
        mp=np.where(Fo17[:np14,1]<35)[0]
        print(" DIAG3 patch y<35:", [(int(i),np.round(Fo17[i],1).tolist()) for i in mp[:30]], "n=",len(mp))
        m = (np.abs(rc[:,0])<30)&(rc[:,1]<30)
        print(" DIAG3 restaurados centro-baixo centroides:", np.round(rc[m],1).tolist())
        m2 = (np.abs(rc[:,0])>95)&(rc[:,1]<100)
        print(" DIAG3 restaurados laterais centroides:", np.round(rc[m2],1).tolist())
        lat_verts = np.unique(shell_tris[lat_mask].ravel())
        print(" DIAG3 verts laterais x/y/z:", np.round(F0[lat_verts],1).tolist())
        print(" DIAG3 ext_F:", np.round(ext_F,1).tolist())
    cover = [ext_z(cx, cy) - cz for cx, cy, cz in lat_cent]
    cover = np.array(cover) if len(cover) else np.array([999.0])
    # ---------- notch: fileira abaixo da borda inferior da saia (centro) ----------
    notch_F, notch_src, notch_bones, notch_weights, notch_shade, notch_bn, notch_tris = [],[],[],[],[],[],[]
    if NOTCH_LIFT >= 0:
        xs_n = np.arange(-42.0, 42.1, 6.0)
        for x in xs_n:
            m = (np.abs(F0[:,0]-x) < 7) & (F0[:,1] > -2) & (F0[:,1] < 17)
            z_shell = float(F0[m,2].max()) if m.any() else 30.0
            feather = smooth(42, 24, abs(x))
            z = z_shell + 0.2 + 1.3*feather
            notch_F.append([x, 7.0, z])
            col = int(np.argmin(np.abs(xs - x))); ei = np14 + 13*39 + col
            notch_src.append(int(src[n0+ei])); notch_bones.append(pb[ei])
            notch_weights.append(pw[ei]); notch_shade.append(float(shade16[ei])); notch_bn.append(bn16[ei])
        Zn = np.array([q[2] for q in notch_F])
        for _ in range(2):
            Zn[1:-1] = np.maximum(0.25*Zn[:-2]+0.5*Zn[1:-1]+0.25*Zn[2:], Zn[1:-1]-0.4)
        for k in range(len(notch_F)): notch_F[k][2] = float(Zn[k])
        base_new = n0 + npatch + next_
        for k in range(len(xs_n)-1):
            c0 = int(np.argmin(np.abs(xs-xs_n[k]))); c1 = int(np.argmin(np.abs(xs-xs_n[k+1])))
            a, b = n0+np14+13*39+c0, n0+np14+13*39+c1
            cc, d = base_new+k, base_new+k+1
            # normal posterior (+z no frame): escolhe winding pelo sinal
            pa = np.r_[S[-1,c0]]; pb_ = np.r_[S[-1,c1]]
            nrm = np.cross(pb_-pa, np.array(notch_F[k])-pa)
            notch_tris += [[a,b,cc],[b,d,cc]] if nrm[2] > 0 else [[a,cc,b],[b,cc,d]]
    notch_F = np.array(notch_F) if notch_F else np.zeros((0,3))
    nnotch = len(notch_F)
    if nnotch:
        notch_bones = np.array(notch_bones); notch_weights = np.array(notch_weights,float)
        An = np.zeros((nnotch,3,3)); tn = np.zeros((nnotch,3))
        for k in range(4):
            An += notch_weights[:,k][:,None,None]*M[notch_bones[:,k]][:,:3,:3]
            tn += notch_weights[:,k][:,None]*M[notch_bones[:,k]][:,:3,3]
        notch_rest = np.linalg.solve(An,(to_world(notch_F)-tn)[:,:,None])[:,:,0]
        err_notch = float(np.linalg.norm(frame(skin(notch_rest,notch_bones,notch_weights))-notch_F,axis=1).max())
    else:
        notch_rest = np.zeros((0,3)); err_notch = 0.0
    # cobertura por vertice dos restaurados laterais
    lat_verts = np.unique(shell_tris[lat_mask].ravel()) if lat_mask.any() else np.array([],int)
    lat_verts = np.array([v for v in lat_verts if abs(F0[v,0]) >= 110])
    cover_v = np.array([ext_z(F0[v,0],F0[v,1])-F0[v,2] for v in lat_verts]) if len(lat_verts) else np.array([999.0])
    # clearance cilindro recomputado (proxy posado da definicao v13)
    rim_ = GAP_K*D/2.0
    def axis13(y):
        depth_ = max(22.0, 0.28*D) if D >= 55 else 15.0
        return z_surf(np.full_like(np.asarray(y,float), rim_), y) - 1.0 - depth_ + D/2.0
    wall_m = (np.abs(Fo17[:apron_start,0]) <= rim_+2) & (np.abs(Fo17[:apron_start,1]-105) < 45)
    clear_cil = float((np.hypot(Fo17[:apron_start][wall_m,0],
                        Fo17[:apron_start][wall_m,2]-axis13(Fo17[:apron_start][wall_m,1]))-D/2.0).min())
    wall_m16 = (np.abs(FPo[:apron_start,0]) <= rim_+2) & (np.abs(FPo[:apron_start,1]-105) < 45)
    clear_cil16 = float((np.hypot(FPo[:apron_start][wall_m16,0],
                        FPo[:apron_start][wall_m16,2]-axis13(FPo[:apron_start][wall_m16,1]))-D/2.0).min())
    # ---------- montar spec17 ----------
    spec17 = dict(spec); spec17["var"] = "C18"
    spec17["tris_v11"] = tris.tolist() + ext_tris + notch_tris
    spec17["src_ids"] = src.tolist() + ext_src + notch_src
    spec17["attr_bary"] = spec["attr_bary"] + [[int(i), int(i), 0.0] for i in ext_src+notch_src]
    spec17["base_offsets"] = np.round(boff17, 6).tolist() + np.round(ext_rest - rest[ext_src], 6).tolist() + (np.round(notch_rest - rest[notch_src], 6).tolist() if nnotch else [])
    spec17["delta"] = np.round(delta17, 6).tolist() + [[0.0, 0.0, 0.0]] * (next_+nnotch)
    spec17["normal_delta"] = spec["normal_delta"] + [[0.0, 0.0, 0.0]] * (next_+nnotch)
    spec17["patch_bones"] = pb.tolist() + ext_bones.astype(int).tolist() + (notch_bones.astype(int).tolist() if nnotch else [])
    spec17["patch_weights"] = pw.tolist() + np.round(ext_weights, 6).tolist() + (np.round(notch_weights,6).tolist() if nnotch else [])
    spec17["patch_shade"] = shade16.tolist() + ext_shade + notch_shade
    spec17["patch_base_normal"] = bn16.tolist() + np.round(np.array(ext_bn), 6).tolist() + (np.round(np.array(notch_bn),6).tolist() if nnotch else [])
    bn_exact = bool(np.array_equal(np.array(spec17["patch_base_normal"][:npatch]), bn16))
    base_exact = bool(np.array_equal(np.array(spec17["delta"][:len(delta)]), np.round(delta,6)))
    st = dict(spec["stats"]); st["var"] = "C18"
    st["max_local_patch"] = ml_patch; st["max_local_wall"] = ml_wall
    st["v18"] = {
        "metodo": "fairing 3D ARAP-lite do campo tuck v17 (disp base+aberto, delta/bn exatos, piso poke) + extensao lateral 5 colunas feather profundidade + linha superior + fileira notch inferior; base geometrica v16",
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
        "fair3d": fair3d_info,
        "max_local_v17_patch_parede": {"40":[0.560,0.560],"55":[0.449,0.449],"70":[0.298,0.296]}[str(D)],
        "lateral_cobertura_vertice_min_mm": round(float(cover_v.min()),2),
        "lateral_verts_cobertos": int((cover_v>0).sum()),
        "lateral_verts": int(len(cover_v)),
        "notch_verts": int(nnotch), "notch_tris": int(len(notch_tris)),
        "notch_err_rest_max_mm": round(err_notch,4),
        "clearance_cilindro_recomp_mm": round(clear_cil,2),
        "clearance_cilindro_recomp_v16_mm": round(clear_cil16,2),
        "clearance_cilindro_nota": "recomputado definicao v13 com eixo zfloor+D/2, selecao posada core |x|<=rim+2 |y-105|<45 (w_feather material v13 indisponivel: proxy, limite declarado); comparar v16 mesma formula",
    }
    spec17["stats"] = st
    spec17["v18"] = {"metodo": st["v18"]["metodo"], "D_mm": D,
                     "base": "spec v16 ass (bn/delta/domos exatos; base_offsets fairing tuck+lift; extensao lateral feather; notch)"}
    json.dump(spec17, open(f"{OUT}/spec_ass_d{D}.json", "w")) if not NOWRITE else None
    stats[f"ass_d{D}"] = st
    print(f"d{D} tuck verts {int(tucked.sum())} max {tuck.max():.1f}mm poke {poke0[poke0>-900].max():.1f}->"
          f"{poke1.max():.2f} (>{0}: {int((poke1>0).sum())}) lift {lift.max():.2f} "
          f"max_local {ml_patch}/{ml_wall} (v16 {ml_patch_v16}/{ml_wall_v16}) "
          f"saia_clear {skirt_clear:.2f} tuck_clear {tuck_clear0:.2f}->{tuck_clear:.2f} "
          f"domos_disp {dome_disp_max:.3f} ext {next_}v/{len(ext_tris)}t lat_cover min {cover.min():.2f} vert {cover_v.min():.2f} notch {nnotch}v clear_cil {clear_cil:.2f}(v16 {clear_cil16:.2f}) "
          f"({int((cover>0).sum())}/{len(cover)}) err {err_disp.max():.3f}/{err_ext.max():.3f}")
for D in (() if NOWRITE else (40, 55, 70)):  # ride intacta v16 (= v11C)
    shutil.copy(f"{V16}/out/spec_ride_d{D}.json", f"{OUT}/spec_ride_d{D}.json")
    stats[f"ride_d{D}"] = json.load(open(f"{V16}/out/spec_ride_d{D}.json"))["stats"]
json.dump(stats, open(f"{OUT}/stats_v18.json", "w"), indent=1) if not NOWRITE else None
print("OK", OUT)
