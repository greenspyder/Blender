#!/usr/bin/env python3
"""v22: posicao empilhada/orientacao + pesos/dominancia polegar corrigida.
Sem dose axial/radial nova: geometria formaA/B v21 intacta (disp H16=0),
so pesos do polegar R restaurados p/ distribuicao retopoA (mesma
topologia/ordem de verts) + dicts de orientacao/empilhamento separados.
Controles prop/retopoA/banda_blow/formaA/formaB por hash.
Referencias em REFERENCIAS.md; doses medidas na Hibana."""
import sys, json, copy, math
sys.path.insert(0, '/home/hatch/workspace/scratch/maos-v21-2026-12-14')
from lib21 import *
B22 = "/home/hatch/workspace/scratch/maos-v22-2026-12-14"
B21 = "/home/hatch/workspace/scratch/maos-v21-2026-12-14"

def top4(D):
    D = np.clip(D, 0, None)
    idx = np.argsort(-D, axis=1)[:, :4]
    vals = np.take_along_axis(D, idx, 1)
    vals = vals / np.maximum(vals.sum(1, keepdims=True), 1e-9)
    return idx.astype(int), vals

def thumb_dom(J, W):
    dom = dom_of(J, W)
    return {f"thumb.0{i}.{s}": int((dom == R.name2joint[f"DEF-thumb.0{i}.{s}"]).sum())
            for s in "LR" for i in (1, 2, 3)}

def restore_thumbR(J, W, Jr, Wr, alpha):
    """Blend denso forma->retopoA so onde massa thumb.R (retopo ou forma)
    existe, feather clip(massa*1.5); L intocado (dominancia saudavel)."""
    D = dense(J, W); Dr = dense(Jr, Wr)
    th = [R.name2joint[f"DEF-thumb.0{i}.R"] for i in (1, 2, 3)]
    mass = np.maximum(Dr[:, th].sum(1), D[:, th].sum(1))
    fe = np.clip(mass * 1.5, 0, 1)
    D2 = D + (alpha * fe)[:, None] * (Dr - D)
    J2, W2 = top4(D2)
    moved = np.abs(D2 - D).sum(1) / 2
    info = {"alpha": alpha, "verts_feather_gt0": int((fe > 0).sum()),
            "verts_peso_gt01": int((moved > 0.01).sum()),
            "massa_movida_max": round(float(moved.max()), 3)}
    return J2, W2, info

def qmul(a, b):
    ax, ay, az, aw = a; bx, by, bz, bw = b
    return [aw*bx + ax*bw + ay*bz - az*by,
            aw*by - ax*bz + ay*bw + az*bx,
            aw*bz + ax*by - ay*bx + az*bw,
            aw*bw - ax*bx - ay*by - az*bz]

def orient_dicts():
    """Dicts separados sobre titjob_cascataA (sem empilhar candidata):
    empilhaY = pos local DEF-hand L y-0,01 / R y+0,01 (juntaY bracos20
    transposto p/ mao; probe, nao IK); rollX15/rollXm15 = rot local
    DEF-hand +-15deg eixo X local (pronacao/supinacao de mao, probe);
    rollZ15 = +-15deg eixo Z local espelhado L/R. Auditados/renderizados
    como opcoes, nenhum presumido."""
    base = json.load(open(f"{B22}/proj/dicts_v18/titjob_cascataA.json"))
    out = {}
    d = copy.deepcopy(base)
    d["DEF-hand.L"]["pos"][1] -= 0.01; d["DEF-hand.R"]["pos"][1] += 0.01
    out["empilhaY"] = d
    for name, axis, deg in [("rollX15", (1, 0, 0), 15), ("rollXm15", (1, 0, 0), -15),
                            ("rollZ15", (0, 0, 1), 15)]:
        d = copy.deepcopy(base)
        for s in "LR":
            sg = 1 if s == "L" else -1
            ang = math.radians(deg * (sg if axis == (0, 0, 1) else 1))
            q = [axis[0]*math.sin(ang/2), axis[1]*math.sin(ang/2),
                 axis[2]*math.sin(ang/2), math.cos(ang/2)]
            e = d[f"DEF-hand.{s}"]
            e["rot"] = qmul(e["rot"], q)
        out[name] = d
    for name, d in out.items():
        json.dump(d, open(f"{B22}/proj/dicts_v22/titjob_{name}.json", "w"))
    return out
