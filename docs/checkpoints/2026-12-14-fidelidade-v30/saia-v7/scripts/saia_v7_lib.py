"""Nucleo saia v7 (scratch 0.0.10, sem integracao/commit/dose presumidos).
Uniao dress.001* do GLB v6a; pares de fronteira da cintura (bind<8mm,
y 0.85-1.25, componentes distintas) medidos posados; target NOVO
corr_hip_flex_ride nos fragmentos torso/hip_ass que nao o tinham
(dress.001_hip_ass, dress.001_torso, dress.001_torso_x_hip_ass), delta
autorado posado no ride fechando os pares restantes. Sem ponte/membrana,
nenhuma geometria nova, corpo e demais meshes intocados. breast_*_x_torso
fora (y>1.27, acima da banda da cintura)."""
import sys, json, collections
from pathlib import Path
import numpy as np
from scipy.spatial import cKDTree
BASE = Path(__file__).resolve().parent.parent
V5 = BASE.parent / "saia-v5-2026-12-14"  # glb_lib + dicts/aux (mesmos da v6)
V6 = BASE.parent / "saia-v6-2026-12-14"
NOVOS = {"dress.001_hip_ass", "dress.001_torso", "dress.001_torso_x_hip_ass"}
sys.path.insert(0, str(V5))
from glb_lib import GLB, Poser  # noqa: E402
CLAUSE = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/"
          "enquadramento do vídeo ou declarar sem equivalente direto; print "
          "isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.")
POSES = ["ride", "boner", "amazon", "base"]
MW = {"ride": 1.0, "boner": 1.0, "amazon": 0.0, "base": 0.0}  # driver probe v5

def components(idx, n):
    parent = list(range(n))
    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]; x = parent[x]
        return x
    for t in idx:
        for a, b in [(t[0], t[1]), (t[1], t[2])]:
            ra, rb = find(int(a)), find(int(b))
            if ra != rb: parent[ra] = rb
    comp = {}; C = np.zeros(n, int)
    for i in range(n):
        r = find(i); comp.setdefault(r, len(comp)); C[i] = comp[r]
    return C

def load_parts(glb_path):
    g = GLB(str(glb_path))
    parts = []
    for mi, m in enumerate(g.g["meshes"]):
        nm = m.get("name", "")
        if not nm.startswith("dress.001"): continue
        tn = m.get("extras", {}).get("targetNames", [])
        for pi, p in enumerate(m["primitives"]):
            pos = g.acc(p["attributes"]["POSITION"]).astype(float)
            idx = g.acc(p["indices"]).reshape(-1, 3).astype(int)
            J = g.acc(p["attributes"]["JOINTS_0"]).astype(int)
            W = g.acc(p["attributes"]["WEIGHTS_0"]).astype(float)
            delta = np.zeros_like(pos); ti = -1
            if "corr_hip_flex_ride" in tn:
                ti = tn.index("corr_hip_flex_ride")
                delta = g.acc(p["targets"][ti]["POSITION"]).astype(float)
            ec = collections.Counter()
            for t in idx:
                for a, b in [(t[0], t[1]), (t[1], t[2]), (t[2], t[0])]:
                    ec[tuple(sorted((int(a), int(b))))] += 1
            bnd = np.zeros(len(pos), bool)
            for (a, b), c in ec.items():
                if c == 1: bnd[a] = bnd[b] = True
            adj = [set() for _ in range(len(pos))]
            for t in idx:
                for a, b in [(t[0], t[1]), (t[1], t[2]), (t[2], t[0])]:
                    adj[a].add(int(b)); adj[b].add(int(a))
            parts.append(dict(mi=mi, nm=nm, pi=pi, pos=pos, idx=idx, J=J, W=W,
                              delta=delta, ti=ti, C=components(idx, len(pos)),
                              bnd=bnd, adj=[sorted(s) for s in adj],
                              editable=(ti >= 0), novo=(nm in NOVOS)))
    return g, parts

def union_arrays(parts):
    allpos = np.vstack([p["pos"] for p in parts])
    part_id = np.concatenate([np.full(len(p["pos"]), i) for i, p in enumerate(parts)])
    comp_id = np.concatenate([p["C"] for p in parts])
    bnd = np.concatenate([p["bnd"] for p in parts])
    key = np.array([f"{parts[part_id[i]]['nm']}[{parts[part_id[i]]['pi']}]c{comp_id[i]}"
                    for i in range(len(allpos))])
    offs = np.concatenate([[0], np.cumsum([len(p["pos"]) for p in parts])])
    return allpos, part_id, comp_id, bnd, key, offs

def waist_pairs(parts):
    allpos, part_id, comp_id, bnd, key, offs = union_arrays(parts)
    band = np.where(bnd & (allpos[:, 1] > 0.85) & (allpos[:, 1] < 1.25))[0]
    tree = cKDTree(allpos[band]); pairs = []
    for ii, jj in tree.query_pairs(0.008):
        i, j = int(band[ii]), int(band[jj])
        if key[i] != key[j] and np.linalg.norm(allpos[i] - allpos[j]) > 0.001:
            pairs.append((i, j))
    return np.array(sorted(pairs)), (allpos, part_id, comp_id, bnd, key, offs)

def posed_union(g, parts, pose, deltas=None, weights=None):
    poser = Poser(g, str(V5 / "proj/aux_driver.gd"))
    poser.global_poses(json.load(open(V5 / f"proj/dicts931/{pose}.json")))
    out = []
    for k, p in enumerate(parts):
        J, W = (weights[k] if weights else (p["J"], p["W"]))
        d = deltas[k] if deltas is not None else p["delta"]
        out.append(poser.skin_verts(p["pos"], J, W, MW[pose] * d))
    return np.vstack(out), poser

def pair_stats(pairs, allpos, posed, key, sel=None):
    pr = pairs if sel is None else pairs[sel]
    if len(pr) == 0: return dict(n=0)
    pd = np.linalg.norm(posed[pr[:, 0]] - posed[pr[:, 1]], axis=1) * 1000
    bd = np.linalg.norm(allpos[pr[:, 0]] - allpos[pr[:, 1]], axis=1) * 1000
    cnt = collections.defaultdict(list)
    for (i, j), d in zip(pr, pd):
        cnt[" x ".join(sorted((key[i], key[j])))].append(d)
    top = [dict(par=k, n=len(v), med_mm=round(float(np.median(v)), 1),
                p90_mm=round(float(np.percentile(v, 90)), 1),
                max_mm=round(float(np.max(v)), 1))
           for k, v in sorted(cnt.items(), key=lambda kv: -np.median(kv[1]))[:10]]
    return dict(n=int(len(pr)), bind_med_mm=round(float(np.median(bd)), 1),
                med_mm=round(float(np.median(pd)), 1),
                p90_mm=round(float(np.percentile(pd, 90)), 1),
                max_mm=round(float(pd.max()), 1),
                gt20=int((pd > 20).sum()), gt40=int((pd > 40).sum()), top=top)

def front_central_sel(pairs, allpos):
    return np.array([abs(allpos[i, 0]) < 0.13 and abs(allpos[j, 0]) < 0.13
                     and allpos[i, 2] > 0.04 and allpos[j, 2] > 0.04
                     for i, j in pairs])
