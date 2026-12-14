"""Analise v13: superficie original posada + patch v12 posado (frame DEF-spine),
condicionamento da matriz de skinning por vertice do patch (inversao)."""
import json, os
import numpy as np
V12 = "/home/hatch/workspace/scratch/nadegas-costura-v12-2026-12-14"
r = json.load(open(f"{V12}/out/raw_ass.json"))
def mat12(a):
    B = np.array(a[:9]).reshape(3, 3).T; M = np.eye(4); M[:3, :3] = B; M[:3, 3] = a[9:12]; return M
name2idx = {n: i for i, n in enumerate(r["bone_names"])}
bind_names = r["bind_names"]
M = np.array([mat12(r["bone_global"][name2idx[bn]]) @ mat12(r["bind_poses"][bi])
              for bi, bn in enumerate(bind_names)])
G = mat12(r["bone_global"][name2idx["DEF-spine"]])
c = G[:3, 3]; lat = G[:3, 0]/np.linalg.norm(G[:3, 0]); up = G[:3, 1]/np.linalg.norm(G[:3, 1]); post = G[:3, 2]/np.linalg.norm(G[:3, 2])
print("spine c", c.round(3), "lat", lat.round(3), "up", up.round(3), "post", post.round(3))
print("bone scale spine cols", np.linalg.norm(G[:3,:3],axis=0).round(3))
s = r["meshes"]["body_011"][0]; rest = np.array(s["verts"]); n0 = len(rest)
bones0 = np.array(s["bones"]).reshape(-1, 4); w0 = np.array(s["weights"]).reshape(-1, 4)
def skin(P, b, w_):
    vh = np.hstack([P, np.ones((len(P), 1))]); out = np.zeros_like(P)
    for k in range(4): out += w_[:, k:k+1] * np.einsum('ij,ikj->ik', vh, M[b[:, k]])[:, :3]
    return out
def frame(P):
    rel = P - c; return np.stack([(rel @ lat)*1000, (rel @ up)*1000, (rel @ post)*1000], 1)
F0 = frame(skin(rest, bones0, w0))
print("orig posed bbox mm x", F0[:,0].min(), F0[:,0].max(), "y", F0[:,1].min(), F0[:,1].max(), "z", F0[:,2].min(), F0[:,2].max())
# superficie posterior na regiao da pelve: z max por bin x,y
sel = (np.abs(F0[:,0])<160)&(F0[:,1]>-160)&(F0[:,1]<200)
print("regiao pelve verts", sel.sum())
for yb in range(-120, 181, 40):
    row=[]
    for xb in range(-140, 141, 35):
        m = sel&(F0[:,0]>=xb)&(F0[:,0]<xb+35)&(F0[:,1]>=yb)&(F0[:,1]<yb+40)
        row.append(f"{np.percentile(F0[m,2],95):6.0f}" if m.sum()>5 else "     .")
    print(f"y {yb:5d} z95 bins x-140..140/35:", " ".join(row))
# perfil central x~0 e domo x~+-60: z95 por y
for xc in (0, 60, -60, 100):
    vals=[]
    for yb in range(-120, 181, 20):
        m = (np.abs(F0[:,0]-xc)<12)&(F0[:,1]>=yb)&(F0[:,1]<yb+20)
        vals.append(f"{np.percentile(F0[m,2],95):.0f}" if m.sum()>3 else ".")
    print(f"x~{xc} z95 y-120..180/20:", " ".join(vals))
for yc in (-40, 0, 40, 80):
    vals=[]
    for xb in range(-140, 141, 20):
        m = (np.abs(F0[:,1]-yc)<12)&(F0[:,0]>=xb)&(F0[:,0]<xb+20)
        vals.append(f"{np.percentile(F0[m,2],95):.0f}" if m.sum()>3 else ".")
    print(f"y~{yc} z95 x-140..140/20:", " ".join(vals))

spec = json.load(open(f"{V12}/out12/spec_ass_d55.json"))
src = np.array(spec["src_ids"]); boff = np.array(spec["base_offsets"]); delta = np.array(spec["delta"])
base = rest[src] + boff; base[:n0] = rest; open_ = base + delta
pb = np.array(spec["patch_bones"]); pw = np.array(spec["patch_weights"], float)
FPb = frame(skin(base[n0:], pb, pw)); FPo = frame(skin(open_[n0:], pb, pw))
for nm, F in (("patch base posed", FPb), ("patch open posed", FPo)):
    print(nm, "x", F[:,0].min().round(0), F[:,0].max().round(0), "y", F[:,1].min().round(0), F[:,1].max().round(0), "z", F[:,2].min().round(0), F[:,2].max().round(0),
          "z p50/p95", np.percentile(F[:,2],[50,95]).round(0))
# xy autorado (frame do spec, rest) vs posado: correlacao/deslocamento
fr = spec["frame"]; fc=np.array(fr["c"]); flat=np.array(fr["lat"]); fup=np.array(fr["up"]); fpost=np.array(fr["post"])
rel = open_[n0:] - fc
ax = np.stack([(rel@flat)*1000,(rel@fup)*1000,(rel@fpost)*1000],1)
print("authored frame c", fc.round(3), "lat", flat.round(3), "up", fup.round(3), "post", fpost.round(3))
print("authored bbox x", ax[:,0].min().round(0), ax[:,0].max().round(0), "y", ax[:,1].min().round(0), ax[:,1].max().round(0), "z", ax[:,2].min().round(0), ax[:,2].max().round(0))
print("corr authored x vs posed x", np.corrcoef(ax[:,0],FPo[:,0])[0,1].round(3),
      "y vs y", np.corrcoef(ax[:,1],FPo[:,1])[0,1].round(3), "z vs z", np.corrcoef(ax[:,2],FPo[:,2])[0,1].round(3))
# mapa authored->posed por bins de y autorado (mediana posada)
for yb in range(-80, 101, 40):
    m=(ax[:,1]>=yb)&(ax[:,1]<yb+40)
    if m.sum(): print(f"auth y {yb}..{yb+40} n={m.sum()} posed med x{FPo[m,0].mean():.0f} y{np.median(FPo[m,1]):.0f} z{np.median(FPo[m,2]):.0f} z95 {np.percentile(FPo[m,2],95):.0f}")
for xb in range(-64, 65, 32):
    m=(ax[:,0]>=xb)&(ax[:,0]<xb+32)
    print(f"auth x {xb}..{xb+32} n={m.sum()} posed med x{np.median(FPo[m,0]):.0f} y{np.median(FPo[m,1]):.0f} z{np.median(FPo[m,2]):.0f} z95 {np.percentile(FPo[m,2],95):.0f}")
# condicionamento A_i = sum w M_b (3x3)
A = np.zeros((len(pb),3,3)); t = np.zeros((len(pb),3))
for k in range(4):
    A += pw[:,k][:,None,None]*M[pb[:,k]][:,:3,:3]
    t += pw[:,k][:,None]*M[pb[:,k]][:,:3,3]
sv = np.linalg.svd(A, compute_uv=False)
det = np.linalg.det(A)
print("A sv min p5/p50/p95", np.percentile(sv[:,2],[5,50,95]).round(3), "sv max p50/p95", np.percentile(sv[:,0],[50,95]).round(3),
      "cond p50/p95/max", np.percentile(sv[:,0]/sv[:,2],[50,95,100]).round(2), "det p5/p50", np.percentile(det,[5,50]).round(3))
# ossos dominantes do patch
from collections import Counter
dom = Counter()
for k in range(len(pb)):
    j = int(np.argmax(pw[k])); dom[bind_names[pb[k,j]]] += 1
print("ossos dominantes patch:", dom.most_common(10))
dom0 = Counter()
mreg = np.where(sel)[0]
for i in mreg:
    j=int(np.argmax(w0[i])); dom0[bind_names[bones0[i,j]]] += 1
print("ossos dominantes regiao orig:", dom0.most_common(10))
# tris mantidos/removidos: superficie mantida posada perto do patch
tris = np.array(spec["tris_v11"]); kept = tris[(tris<n0).all(1)]
kc = F0[kept].mean(1)
print("kept tris", len(kept), "centroide regiao", ((np.abs(kc[:,0])<160)&(kc[:,1]>-160)&(kc[:,1]<200)).sum())
np.savez(os.path.join(os.path.dirname(os.path.abspath(__file__)), "out13", "analise_cache.npz"),
         F0=F0, FPb=FPb, FPo=FPo, ax=ax, sv=sv)
