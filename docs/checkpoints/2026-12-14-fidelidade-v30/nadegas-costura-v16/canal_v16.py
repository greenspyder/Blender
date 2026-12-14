#!/usr/bin/env python3
"""V16 costura nadegas: AO/normal da saia central v15 + diagnostico
separado dos 3 defeitos (scratch, geometria patch/saia = v15 intacta).

Diagnostico medido offline sobre spec v15 (d55; d40/d70 analogos):
1. POLIGONOS PALIDOS (slabs retangulares no piso central): NAO e shell
   furando a saia (kept_orig no dominio da saia furando dz>-1: 0 no d55)
   nem a saia (shade central mediana 0,49). E o APRON central forcado
   shade=1,0 na v15 (21 verts |x|<40,y30-110, z med 130,5; tris
   apron_patch centrais 44, shade med 0,988, normal med fn_z=-0,56) +
   borda inferior do patch core com feather p/ 1,0 (verts |x|<40,
   y50-70 shade med 0,941) protrudindo posterior a saia (z~138 vs
   saia z~125-129 na mesma altura). Contraste contra saia 0,24-0,57.
2. SPIKE da ponta: restaurados mantidos abaixo da saia (centroide
   y<10, |x|~0, z 33-102; 10 tris d55) - fora do dominio do filtro
   v15 (y < y_bot-6), silhueta apontuda contra o vestido. Atras deles
   ha shell original baixo (85 tris |x|<30,y<30) + vestido: remover
   nao abre buraco p/ fundo (conferir no render).
3. LINEART lateral (diamantes na coxa): restaurados mantidos fora da
   saia (|x| 116-127, y55-69) + tris grandes do shell da dobra da
   coxa (fn_z~-0,9). Outline e de profundidade: AO/normal nao apaga
   outline; remover restaurado lateral abriria buraco na coxa (flap).
   V16 so AO leve no shell lateral (shell_shade) e declara o limite;
   alavanca futura = extensao lateral da saia ou shell, nao presumida.

Mudancas v16 (so shade/normal + remocao spike; patch/saia geometria,
delta, gap 1,185D, clearance, interpenetracao 0, max_local = v15):
- Apron central: shade 1,0 -> AO gaussiano |x|/y alvo ~0,58 no centro
  inferior, feather p/ 1,0 lateral/alto (costura com shell preservada
  fora do centro). Normal do apron central inclinada p/ direcao da
  saia (baixo-posterior no frame) 0,5.
- Borda inferior patch core (|x|<55, y<85): teto de shade
  0,66->0,92 subindo com y (feather lateral), sem tocar domos/sulco
  (y>=85 ou |x|>=55 intactos; shade mediana domos preservada).
- Saia: piso de shade central 0,24->0,40 (sulco nao vira cinza chapado
  contra os slabs), borda inferior/lateral 0,88->0,80 (tom dos domos
  0,79), normal central inclinada p/ posterior 0,35 onde achatada
  pelo teto de clearance (|x|<D/2+6, taper>=0,3).
- Spike: removidos restaurados mantidos centroide y<22 e |x|<35.
- Shell lateral: shell_shade 0,90 nos verts dos restaurados laterais
  mantidos (|x|>105, y<85) - AO leve, outline declarado persistente.
Ride = spec v15 intacta (=v11C, diff0 esperado). Dose nao presumida:
sweep d40/d55/d70 no mesmo render. Referencias: vertex-color albedo/
AO autorado e normais (docs Godot SpatialMaterial, via v14/v15);
fairing Taubin da saia v15 preservado sem mudanca geometrica."""
import json, os, shutil
import numpy as np

ROOT = os.path.dirname(os.path.abspath(__file__))
V15 = "/home/hatch/workspace/scratch/nadegas-costura-v15-2026-12-14"
V13 = "/home/hatch/workspace/scratch/nadegas-costura-v13-2026-12-14"
V12 = "/home/hatch/workspace/scratch/nadegas-costura-v12-2026-12-14"
OUT = os.path.join(ROOT, "out"); os.makedirs(OUT, exist_ok=True)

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
F0 = frame(skin(rest, bones0, w0))
def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def taper_y(y):
    return 0.10 + 0.90 * smooth(28, 62, y) * smooth(182, 148, y)

stats = {}
for D in [int(d) for d in os.environ.get("DS", "40,55,70").split(",")]:
    spec = json.load(open(f"{V15}/out/spec_ass_d{D}.json"))
    spec13 = json.load(open(f"{V13}/out13/spec_ass_d{D}.json"))
    src = np.array(spec["src_ids"]); boff = np.array(spec["base_offsets"], float)
    delta = np.array(spec["delta"], float)
    pb = np.array(spec["patch_bones"]); pw = np.array(spec["patch_weights"], float)
    npatch = len(pb); nskirt = 546; np14 = npatch - nskirt; apron_start = np14 - 140
    base_rest = rest[src[n0:]] + boff[n0:]; open_rest = base_rest + delta[n0:]
    FPo = frame(skin(open_rest, pb, pw))
    shade = np.array(spec["patch_shade"], float); shade16 = shade.copy()
    # --- apron central AO ---
    Fa = FPo[apron_start:np14]
    wa = np.exp(-((Fa[:, 0] / 48.0) ** 2)) * smooth(115.0, 60.0, Fa[:, 1])
    shade16[apron_start:np14] = 1.0 - 0.55 * wa  # v16b: rodada1 slab lum 149,7->131,1 vs saia 118,3
    # --- borda inferior patch core: teto de shade ---
    Fc = FPo[:apron_start]
    cap = 0.58 + 0.34 * smooth(52.0, 85.0, Fc[:, 1])  # v16b
    wlat = smooth(55.0, 38.0, np.abs(Fc[:, 0])) * smooth(92.0, 78.0, Fc[:, 1])
    capped = np.minimum(shade[:apron_start], cap)
    shade16[:apron_start] = shade[:apron_start] * (1 - wlat) + capped * wlat
    n_capped = int((shade16[:apron_start] < shade[:apron_start] - 1e-4).sum())
    # --- saia: piso central + borda 0,80 ---
    Fs = FPo[np14:]; sh_s = shade[np14:].copy()
    wcen = np.exp(-((Fs[:, 0] / 42.0) ** 2)) * smooth(95.0, 70.0, Fs[:, 1])
    sh_s = np.maximum(sh_s, 0.24 + 0.16 * wcen)          # piso 0,40 no centro
    edge = sh_s >= 0.875                                  # borda v15 0,88
    sh_s[edge] = 0.80
    # feather da borda: verts 0,80-0,875 vizinhos da borda descem proporcional
    near = (sh_s > 0.80) & (sh_s < 0.875)
    sh_s[near] = 0.80 + (sh_s[near] - 0.80) * 0.55
    shade16[np14:] = sh_s
    # --- normais: apron central -> baixo-posterior; saia central -> posterior ---
    bn = np.array(spec["patch_base_normal"], float); bn16 = bn.copy()
    nd = np.array(spec["normal_delta"], float)
    A = np.zeros((npatch, 3, 3))
    for k in range(4):
        A += pw[:, k][:, None, None] * M[pb[:, k]][:, :3, :3]
    # normal posada (aberta) aprox: A @ (bn + nd_patch) ; nd indexado total
    nd_patch = nd[n0:]
    n_posed = np.einsum('ijk,ik->ij', A, bn + nd_patch)
    n_posed /= np.maximum(np.linalg.norm(n_posed, axis=1, keepdims=True), 1e-12)
    n_new = n_posed.copy()
    dir_saia = (-0.85 * up + 0.46 * post); dir_saia /= np.linalg.norm(dir_saia)
    wa_n = (wa * 0.5)[:, None]
    n_new[apron_start:np14] = n_posed[apron_start:np14] * (1 - wa_n) + dir_saia[None, :] * wa_n
    cap_mask = (np.abs(Fs[:, 0]) < D / 2.0 + 6.0) & (taper_y(Fs[:, 1]) >= 0.30)
    ws_n = (cap_mask * 0.35)[:, None]
    n_new[np14:] = n_posed[np14:] * (1 - ws_n) + post[None, :] * ws_n
    n_new /= np.maximum(np.linalg.norm(n_new, axis=1, keepdims=True), 1e-12)
    ang = np.degrees(np.arccos(np.clip((n_new * n_posed).sum(1), -1, 1)))
    # voltar p/ rest: bn16 = A^T n_new - nd_patch (preserva delta base->aberto)
    bn_calc = np.einsum('ijk,ik->ij', np.transpose(A, (0, 2, 1)), n_new) - nd_patch
    bn_calc /= np.maximum(np.linalg.norm(bn_calc, axis=1, keepdims=True), 1e-12)
    bn16 = bn.copy()  # v16b: domos/sulco bn EXATO v15 (sem deriva A nao-ortogonal)
    bn16[apron_start:] = bn_calc[apron_start:]
    # --- spike + shell lateral ---
    tris = np.array(spec["tris_v11"])
    tris13 = set(map(tuple, np.array(spec13["tris_v11"]).tolist()))
    is_shell = (tris < n0).all(1)
    is_restored = np.array([tuple(t) in tris13 for t in tris])
    restored_kept = is_shell & ~is_restored
    Fall = np.vstack([F0, FPo])
    cent = Fall[tris].mean(1)
    spike = restored_kept & (cent[:, 1] < 22.0) & (np.abs(cent[:, 0]) < 35.0)
    tris16 = tris[~spike]
    lat_tris = tris[restored_kept & (np.abs(cent[:, 0]) > 105.0) & (cent[:, 1] < 85.0)]
    shell_shade = {}
    for v in np.unique(lat_tris.ravel()):
        shell_shade[str(int(v))] = 0.90
    print(f"d{D} apron shade min {shade16[apron_start:np14].min():.3f} core capped {n_capped} "
          f"saia shade min/med {sh_s.min():.3f}/{np.median(sh_s):.3f} normal ang med/max "
          f"{np.median(ang):.2f}/{ang.max():.2f} spike removidos {int(spike.sum())} "
          f"lateral tris {len(lat_tris)} shell_shade verts {len(shell_shade)}")
    spec16 = dict(spec); spec16["var"] = "C16"
    spec16["tris_v11"] = tris16.tolist()
    spec16["patch_shade"] = np.round(shade16, 4).tolist()
    spec16["patch_base_normal"] = np.round(bn16, 6).tolist()
    spec16["shell_shade"] = shell_shade
    st = dict(spec["stats"]); st["var"] = "C16"
    st["v16"] = {
        "metodo": "AO apron central + teto shade borda inferior patch + piso/borda saia + normal apron/saia + spike removido + shell_shade lateral",
        "geometria_patch_saia": "identica v15 (base_offsets/delta/tris patch+saia intocados)",
        "apron_shade_min": round(float(shade16[apron_start:np14].min()), 3),
        "apron_central_verts_wa_maior_0_5": int((wa > 0.5).sum()),
        "core_capped_verts": n_capped,
        "saia_shade_min_med": [round(float(sh_s.min()), 3), round(float(np.median(sh_s)), 3)],
        "saia_borda_shade": 0.80,
        "normal_ang_graus_med_max": [round(float(np.median(ang)), 2), round(float(ang.max()), 2)],
        "spike_restaurados_removidos": int(spike.sum()),
        "lateral_restaurados_mantidos": int(len(lat_tris)),
        "shell_shade_verts": len(shell_shade),
        "diagnostico": "palidos=apron shade1,0+borda patch feather0,94 (shell furando=0 d55); spike=restaurados y<10 z33-102 abaixo da saia; lineart lateral=outline profundidade restaurados fora da saia+shell dobra, AO nao apaga outline",
    }
    spec16["stats"] = st
    spec16["v16"] = {"metodo": st["v16"]["metodo"], "D_mm": D, "base": "spec v15 ass (geometria patch/saia intacta)"}
    json.dump(spec16, open(f"{OUT}/spec_ass_d{D}.json", "w"))
    stats[f"ass_d{D}"] = st
    print(f"d{D} max_local {st['max_local_patch']} wall {st['max_local_wall']} gap {st['gap_over_D']} "
          f"clearance {st['clearance_cilindro_mm']} interpen {st['interpenetracao_mm']}")
for D in (40, 55, 70):  # ride intacta v15 (= v11C)
    shutil.copy(f"{V15}/out/spec_ride_d{D}.json", f"{OUT}/spec_ride_d{D}.json")
    stats[f"ride_d{D}"] = json.load(open(f"{V15}/out/spec_ride_d{D}.json"))["stats"]
json.dump(stats, open(f"{OUT}/stats_v16.json", "w"), indent=1)
print("OK", OUT)
