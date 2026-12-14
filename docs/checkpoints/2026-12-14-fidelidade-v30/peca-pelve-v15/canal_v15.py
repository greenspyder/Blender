#!/usr/bin/env python3
"""v15 peca-pelve: R(s) local + bend distal na curvatura + receita patch ride.

1) Raio local: verts skinados da peca (balls excluido) binados por arco u
   root->tip(.002)->end(.001)->glande alem do .001; r_local(u)=p95 do bin
   (10mm, suavizado 3 bins). Canal R(s)=gap*r_local(u(s))*perfil(s),
   u(s)=shaft_len+(s-s_tip); aneis a cada 10mm s=-10..120 (624 tris).
   Clearance local = R(s)-radial-r_local(u). Sem colisao corpo inteiro:
   O(verts da peca + aneis).
2) Bend: path-deform CPU dos verts distais (u>shaft, blend smoothstep
   shaft-10..shaft+15): centro vai p/ centerline em s=s_tip+(u-shaft),
   offset radial roda por rotacao minima distal_dir->tangente(s)
   (parallel-transport aprox, sem twist de Frenet). Writeback raw calibrado x3 por probe visual (mult1 nao moveu, mult3 moveu glande p/ tubo; escala armature/pose). Alpha dose via lerp
   posicao alinhada v14 -> curvada (0=identidade/regressao, 1=curva).
   Raiz/ponta .002 fixos: conexao dele intacta; ass centerline reta
   (bend_w=0) nao pode quebrar 4/4.
3) Patch ride: Plane_001 offset 109-129mm da ancora (v14) = disp 0 honesto
   no normativo. Receita p/ pelve v14: reancorar patch na ancora
   (vetor ancora-vert_mais_proximo medido no harness, em mundo e no local
   do pai PelvisPlaneAttachment); prova DIAG-only rotulada com translacao
   simulada, nunca normativo, nenhum GLB empilhado (pelve/costura/panties
   so receita/hash). Abertura tangencial cap 8mm, sem cratera; desliza
   pele ate abertura (guia v13 mantida). Alpha/gap NAO decididos.
Refs: path deform arc-length+frame https://docs.lightwave3d.com/2026/bend-to-curve.html
 RMF/parallel transport https://visgl.github.io/math.gl/next/docs/modules/geometry/curves/api-reference/sampling-and-frames
 Frenet twist https://mattdesl.svbtle.com/shaping-curves-with-parametric-equations
"""
import json, math, os, sys
RINGS_S = [float(s) for s in range(-10, 121, 10)]  # 14 aneis
PROFILE = [(-10., 1.18), (0., 1.10), (15., 1.), (35., 1.), (60., .97), (90., .92), (120., .80)]
DEPTH = 120.; SEG = 24; DISP_CAP_MM = 8.; BIN_MM = 10.
def profile(s):
    if s <= PROFILE[0][0]: return PROFILE[0][1]
    for (s0, p0), (s1, p1) in zip(PROFILE, PROFILE[1:]):
        if s <= s1: return p0 + (p1 - p0) * (s - s0) / (s1 - s0)
    return PROFILE[-1][1]
def smooth(a, b, x):
    t = min(1., max(0., (x - a) / (b - a))); return t * t * (3 - 2 * t)
def r_local_at(bins, u):
    """bins: [(u_centro, r95)] ordenados; interp linear, clamp nas pontas."""
    if u <= bins[0][0]: return bins[0][1]
    for (u0, r0), (u1, r1) in zip(bins, bins[1:]):
        if u <= u1: return r0 + (r1 - r0) * (u - u0) / (u1 - u0)
    return bins[-1][1]
def canal_R(s, gap, bins, shaft_len, s_tip):
    return gap * r_local_at(bins, shaft_len + (s - s_tip)) * profile(s)
def clearance_local(s, radial, gap, bins, shaft_len, s_tip):
    u = shaft_len + (s - s_tip)
    return canal_R(s, gap, bins, shaft_len, s_tip) - radial - r_local_at(bins, u)
def bend_weight(u, shaft_len):
    return smooth(shaft_len - 10., shaft_len + 15., u)
def opening_disp(s, radial, r_mouth, s_closest):
    if radial >= r_mouth: return 0.
    return min(DISP_CAP_MM, (r_mouth - radial) * (1 - smooth(10, 45, abs(s - s_closest))))
def selftest():
    ck = []
    def c(n, cond): ck.append({"check": n, "ok": bool(cond)})
    # bins sinteticos: haste r95 16, glande (u~190) r95 26
    bins = [(50., 16.), (100., 16.5), (150., 20.), (190., 26.), (210., 18.)]
    c("r_local_glande_maior_haste", r_local_at(bins, 190) > r_local_at(bins, 50) + 8)
    c("r_local_clamp_pontas", r_local_at(bins, -99) == 16. and r_local_at(bins, 999) == 18.)
    c("R_boca_usa_local_nao_global", abs(canal_R(0, 1.185, bins, 100., 0.) - 1.185 * 16.5 * 1.10) < 1e-9)
    c("R_sobe_onde_glande_esta", canal_R(90, 1.185, bins, 100., 0.) > canal_R(0, 1.185, bins, 100., 0.))
    c("clearance_radial0_gap1185_positivo", clearance_local(90, 0., 1.185, bins, 100., 0.) > 0)
    c("clearance_gap10_radial0_perfil", abs(clearance_local(35, 0., 1.0, bins, 100., 0.) - (r_local_at(bins, 135) * 1.0 - r_local_at(bins, 135))) < 1e-9)
    c("bend_peso_haste0_distal1", bend_weight(50, 100.) == 0. and bend_weight(150, 100.) == 1.)
    c("bend_peso_pivo_intermediario", 0. < bend_weight(100, 100.) < 1.)
    c("disp_cap8_sem_cratera", opening_disp(0, 0., 30., 0.) == 8.)
    c("disp_fora_zero", opening_disp(0, 99., 30., 0.) == 0.)
    c("tris_624", (len(RINGS_S) - 1) * SEG * 2 == 624)
    # sagitta: corda reta vs curva R=200mm, arco 80mm -> desvio meio ~4mm;
    # bend poe o meio na centerline (radial 0 por construcao do centro)
    sag = 200 - math.sqrt(200**2 - 40**2)
    c("sagitta_corda_positiva", sag > 3.5)
    out = {"checks": ck, "ok": all(x["ok"] for x in ck),
           "alpha_variantes": [0, 1.0], "gap_k_variantes": [1.0, 1.185, 1.35],
           "disp_cap_mm": DISP_CAP_MM, "bin_mm": BIN_MM, "aneis_s": RINGS_S,
           "nota": "alpha/gap doses NAO decididas; R(s) local p95 incl glande; bend path-deform distal; patch ride receita reancora, normativo disp honesto"}
    os.makedirs(os.path.join(os.path.dirname(os.path.abspath(__file__)), "out"), exist_ok=True)
    json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "out/canal_selftest.json"), "w"), indent=1)
    print("selftest", out["ok"], f"{sum(x['ok'] for x in ck)}/{len(ck)}")
    return 0 if out["ok"] else 1
if __name__ == "__main__":
    sys.exit(selftest() if "--selftest" in sys.argv else 0)
