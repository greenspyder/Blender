#!/usr/bin/env python3
"""Build v22: controles prop/retopoA/banda_blow/formaA/formaB v21 por
hash (npz copiados) + thumbA75/thumbA/thumbB (pesos polegar R
restaurados retopoA alpha 0,75/1,0/1,0 sobre geometria formaA/B
intacta) + sonda authored rejeitada medida. Interface bracos20
AY/AZ/BA/BB/BC/BD (bracos21 sem DONE+REL+folha na coleta) auditada
sem empilhar; dicts orientacao/empilhamento auditados separados.
Gate max_local 1,7 sem afrouxar; H16 disp 0 (pos identica)."""
import sys, json, hashlib, shutil
sys.path.insert(0, '/home/hatch/workspace/scratch/maos-v22-2026-12-14')
from lib22 import *
from thicken15 import finger_area
EXTRA = {f"bracos20{op}": json.load(open(f"{B22}/proj/dicts_bracos20/depois_bracosOP{op}v20.json"))
         for op in ["AY", "AZ", "BA", "BB", "BC", "BD"]}
EXTRA.update({f"titjob_{n}": d for n, d in orient_dicts().items()})
EXTRA["titjob_cascataA"] = json.load(open(f"{B22}/proj/dicts_v18/titjob_cascataA.json"))
EXTRA["titjob_cascataB"] = json.load(open(f"{B22}/proj/dicts_v18/titjob_cascataB.json"))
out = {"clausula": CLAUSE,
 "metodo": "eixo pos-v21: sem dose axial/radial; geometria formaA/B intacta (pos identica, H16 disp 0). Pesos polegar R restaurados p/ distribuicao retopoA mesma topologia (blend denso feather massa thumb.R, L intocado) alpha sonda 0.5/0.75/1.0 + authored65R sonda; escolhidos thumbA75/thumbA(1.0)/thumbB(1.0) opcoes separadas. Posicao empilhada/orientacao: dicts separados empilhaY/rollX15/rollXm15/rollZ15 sobre cascataA + interface bracos20 AY/AZ/BA controles x BB/BC/BD juntaY (bracos21 sem DONE+REL+folha na coleta=nao usada), sem empilhar candidata, sem presumir Q31/comb/saddleW/cascata/dose/manga/prop. Grip dele 0.2.",
 "sonda_thumb": {}, "variants": {}}
def sha(p): return hashlib.sha256(open(p, 'rb').read()).hexdigest()
def record(name, P, J, W, tri, extra):
    aud, _ = audit(J, W, P, tri, dicts_extra=EXTRA)
    t, side = tvals(P); mask = np.isin(dom_of(J, W), WRIST['L'] + WRIST['R']) & (t > 0.9) & (t < 1.45)
    sad = {"titjob_cascataA": EXTRA["titjob_cascataA"], "base": dicts["base"],
           "bracos20AY": EXTRA["bracos20AY"]}
    out["variants"][name] = {"auditoria": aud, "gate": gate_summary(aud),
        "wdisc": wdisc(P, J, W, tri), "band": band_stats15(P, tri, mask),
        "saddle": saddle_stats(P, J, W, tri, sad),
        "area_dedos": finger_area(P, J, W, tri), "thumb_dom": thumb_dom(J, W),
        "diag_L": diagnose(P, J, W, tri)["L"], "diag_R": diagnose(P, J, W, tri)["R"],
        "verts": int(len(P)), "tris": int(len(tri)), **extra}
    print(name, out["variants"][name]["gate"], "thumbR",
          [out["variants"][name]["thumb_dom"][f"thumb.0{i}.R"] for i in (1, 2, 3)], flush=True)
    json.dump(out, open(f"{B22}/metrics_v22.json", "w"), indent=1)
for name in ["controle_prop", "retopoA", "banda_blow", "formaA", "formaB"]:
    src = f"{B21}/v21_{name}.npz"; dst = f"{B22}/v22_{name}.npz"
    shutil.copy(src, dst)
    z = np.load(dst); P, J, W, tri = z["pos"], z["Jn"], z["Wn"], z["tri"]; set_tri(tri)
    record(name, P, J, W, tri, {"controle_v21_npz_sha256": sha(dst), "origem": src})
zr = np.load(f"{B21}/v21_retopoA.npz"); Jr, Wr = zr["Jn"], zr["Wn"]
for forma, doses in [("formaA", [0.5, 0.75, 1.0]), ("formaB", [0.5, 0.75, 1.0])]:
    z = np.load(f"{B21}/v21_{forma}.npz")
    P, J, W, tri, UV, mask = z["pos"], z["Jn"], z["Wn"], z["tri"], z["uv"], z["mask"]
    set_tri(tri)
    for alpha in doses:
        J2, W2, info = restore_thumbR(J, W, Jr, Wr, alpha)
        aud, _ = audit(J2, W2, P, tri)
        out["sonda_thumb"][f"{forma}_restore{alpha}"] = {
            "gate": gate_summary(aud), "thumb_dom": thumb_dom(J2, W2), **info}
        print("sonda", forma, alpha, gate_summary(aud)["metric"],
              gate_summary(aud)["banda_t"]["pior"], thumb_dom(J2, W2), flush=True)
    Ja, Wa, _ = authored_weights(P, J, W, alpha=0.65, only=("thumb", "R"))
    aud, _ = audit(Ja, Wa, P, tri)
    out["sonda_thumb"][f"{forma}_authored65R"] = {
        "gate": gate_summary(aud), "thumb_dom": thumb_dom(Ja, Wa),
        "nota": "rejeitado medido se gate explode; nao vira GLB"}
    print("sonda", forma, "authored65R", gate_summary(aud)["metric"], flush=True)
    json.dump(out, open(f"{B22}/metrics_v22.json", "w"), indent=1)
for name, forma, alpha in [("thumbA75", "formaA", 0.75), ("thumbA", "formaA", 1.0),
                           ("thumbB", "formaB", 1.0)]:
    z = np.load(f"{B21}/v21_{forma}.npz")
    P, J, W, tri, UV, mask = z["pos"], z["Jn"], z["Wn"], z["tri"], z["uv"], z["mask"]
    set_tri(tri)
    J2, W2, info = restore_thumbR(J, W, Jr, Wr, alpha)
    disp = float(np.abs(P - z["pos"]).max())
    record(name, P, J2, W2, tri, {"base_forma": forma, "restore": info,
           "disp_pos_max_m_vs_forma": disp, "H16_disp": 0})
    np.savez(f"{B22}/v22_{name}.npz", pos=P, Jn=J2, Wn=W2, tri=tri, uv=UV, mask=mask)
print("done build22")
