#!/usr/bin/env python3
"""Analise v14: regiao inferior do patch v13 (flap/avental) no frame posado.
Reconstroi F0 (original posado), patch v13 posado (re-skinning do spec),
tris originais vs mantidos; fatias em y e colunas em x."""
import json, os
import numpy as np
V13 = "/home/hatch/workspace/scratch/nadegas-costura-v13-2026-12-14"
V12 = "/home/hatch/workspace/scratch/nadegas-costura-v12-2026-12-14"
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
F0 = frame(skin(rest, bones0, w0))
spec = json.load(open(f"{V13}/out13/spec_ass_d55.json"))
src = np.array(spec["src_ids"]); boff = np.array(spec["base_offsets"], float); delta = np.array(spec["delta"], float)
pb = np.array(spec["patch_bones"]); pw = np.array(spec["patch_weights"], float)
base_rest = rest[src[n0:]] + boff[n0:]; open_rest = base_rest + delta[n0:]
FPb = frame(skin(base_rest, pb, pw)); FPo = frame(skin(open_rest, pb, pw))
tris = np.array(spec["tris_v11"]); kept = tris[(tris < n0).all(1)]
patch_tris = tris[(tris >= n0).any(1)]
print(f"n0={n0} patch={len(pb)} tris_orig={len(idx0)} kept={len(kept)} patch_tris={len(patch_tris)}")
print("patch posed bbox x", FPo[:,0].min(), FPo[:,0].max(), "y", FPo[:,1].min(), FPo[:,1].max(), "z", FPo[:,2].min(), FPo[:,2].max())
# fatias y: original (verts z>0), patch, kept centroids
kc = F0[kept].mean(1); pc = FPo[np.clip(patch_tris-n0,0,len(pb)-1)].mean(1)
print("\n y_band | orig verts |x|<130 z>30: n, z_p50, z_p95, |x|max | patch tris n, zmed | kept tris n, zmed")
for y0 in range(-20, 201, 20):
    m = (F0[:,1]>=y0)&(F0[:,1]<y0+20)&(np.abs(F0[:,0])<130)&(F0[:,2]>30)
    mp = (pc[:,1]>=y0)&(pc[:,1]<y0+20)
    mk = (kc[:,1]>=y0)&(kc[:,1]<y0+20)&(np.abs(kc[:,0])<130)&(kc[:,2]>30)
    if m.sum():
        print(f"{y0:4d}..{y0+20:4d} | n={m.sum():5d} z50={np.median(F0[m,2]):6.1f} z95={np.percentile(F0[m,2],95):6.1f} xmax={np.abs(F0[m,0]).max():6.1f} | patch n={mp.sum():4d} zmed={np.median(pc[mp,2]) if mp.sum() else 0:6.1f} | kept n={mk.sum():5d} zmed={np.median(kc[mk,2]) if mk.sum() else 0:6.1f}")
print("\ncolunas x (patch aberto): y_min, z no y_min, y da linha inferior por |x|")
for x0 in range(0, 121, 15):
    m = np.abs(np.abs(FPo[:,0])-x0) < 8
    if m.sum():
        i = np.where(m)[0][np.argmin(FPo[m,1])]
        print(f"|x|~{x0:3d} n={m.sum():4d} y_min={FPo[i,1]:6.1f} z={FPo[i,2]:6.1f}  y_p5={np.percentile(FPo[m,1],5):6.1f}")
print("\noriginal central |x|<30: perfil y -> z_max (superficie posterior)")
for y0 in range(-40, 201, 10):
    m = (F0[:,1]>=y0)&(F0[:,1]<y0+10)&(np.abs(F0[:,0])<30)
    if m.sum(): print(f"y {y0:4d} n={m.sum():4d} zmax={F0[m,2].max():6.1f} zmed={np.median(F0[m,2]):6.1f} zmin={F0[m,2].min():6.1f}")
print("\noriginal |x| 40..80 (domo/coxa): y -> z_max")
for y0 in range(-40, 201, 10):
    m = (F0[:,1]>=y0)&(F0[:,1]<y0+10)&(np.abs(F0[:,0])>40)&(np.abs(F0[:,0])<80)
    if m.sum(): print(f"y {y0:4d} n={m.sum():4d} zmax={F0[m,2].max():6.1f} zmed={np.median(F0[m,2]):6.1f}")
# shade / normais
sh = np.array(spec["patch_shade"]); print("\nshade patch min/med/max", sh.min(), np.median(sh), sh.max(), "apron shade", sh[-140:].min(), sh[-140:].max())
nb = np.array(spec["patch_base_normal"]); nd = np.array(spec["normal_delta"])[n0:]
print("normal base |n| med", np.median(np.linalg.norm(nb,axis=1)), "aberto |n| med", np.median(np.linalg.norm(nb+nd,axis=1)))
# tris originais removidos na regiao inferior central
orig_c = F0[idx0].mean(1)
kept_set = set(map(tuple, np.sort(kept,axis=1).tolist()))
removed = np.array([tuple(sorted(t.tolist())) not in kept_set for t in idx0])
print(f"\ntris orig removidos total={removed.sum()}")
for y0 in range(-20, 161, 20):
    m = removed & (orig_c[:,1]>=y0)&(orig_c[:,1]<y0+20)&(np.abs(orig_c[:,0])<130)
    mk = (~removed) & (orig_c[:,1]>=y0)&(orig_c[:,1]<y0+20)&(np.abs(orig_c[:,0])<130)&(orig_c[:,2]>30)
    print(f"y {y0:4d} removidos={m.sum():4d} zmed={np.median(orig_c[m,2]) if m.sum() else 0:6.1f} | mantidos(z>30)={mk.sum():4d}")
np.savez(os.path.join(os.path.dirname(os.path.abspath(__file__)), "out", "analise_cache.npz"),
         F0=F0, FPb=FPb, FPo=FPo) if os.path.isdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "out")) else None
