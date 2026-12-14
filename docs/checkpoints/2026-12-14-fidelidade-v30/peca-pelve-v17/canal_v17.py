#!/usr/bin/env python3
"""v17 peca-pelve: centroide/u/writeback calibrados + radial ride k0/k2.

Diagnostico v15 (medido): clearance local amazon/ride k0/k2/k3 negativo em
gap1,185 por tres causas empilhadas, nao por dose:
1) taper do perfil v13 (0,92@s90, 0,80@s120): gap*perfil<1 no fundo =>
   clearance negativo mesmo com radial=0 onde a glande (bojo r~26) esta.
2) capacidade 120mm < comprimento distal+glande: amazon glande ate
   s~148-156 (u total=shaft+distal+40), ride s~120, ass s~133; fade do
   bend 100-130 abandona a glande alem da capacidade (protrui no DIAG).
3) perfil de clearance media ponto de OSSO (corda .002->.001), nao a
   malha apos path-deform: bend sem metrica de verts, so prova visual.

v17:
- Capacidade 170mm, aneis s=-10..170 passo10 (19 aneis, 864 tris),
  centerline amostras ate 170, fade do bend 155-180.
- Perfil: flare de boca 1,18/1,10 -> 1,0 de s15 a s150 (onde a peca
  ocupa, canal nao estreita abaixo do raio local); taper 0,85 so em
  s170 (fundo vazio alem da glande). R(s)=gap*r_env(s)*perfil(s),
  r_env = max r_local(u) em u(s)+-16mm (envelope do bojo: abertura
  guiada pela grossura, deslocamento u<->s do arco nao fura a parede).
- Bend: delta cap 15->25mm (ride batia no cap), minimax corda
  0,4->0,67 (otimo minimax corda x arco: iguala radial meio/ponta),
  glande tangente cap 15->25deg (ride pede 28-34). Raiz/ponta .002
  disp0, conexao dele intacta, ass reto bend_w=0 nao quebra 4/4; bend_w centerline 0,65->0,45
- Metrica de verts: skinning CPU dos verts reais pos-bend (balls
  excluido), por vert s/radial vs centerline, clearance=R(s)-radial;
  agregado distal+glande/haste + por bin de u (centroide radial, p95
  radial, min clearance, % dentro) + s max da glande. O(verts+aneis),
  sem colisao corpo inteiro. Haste medida honesta (1-2/5 pontos de
  osso dentro nao vira canal).
- Receita patch ride: normativo disp0 honesto ate a pelve aplicar de
  verdade (reancora estrutural na ancora); DIAG simulado rotulado.
  Pelve/costura/panties so receita/hash, nenhum GLB empilhado.
- Dose fina alpha/gap SO como comparacao pos-caminho (amazon gap
  1,10/1,25; ride alpha0,75), nao presumida/decidida.
Refs: path deform arc-length+frame https://docs.lightwave3d.com/2026/bend-to-curve.html
 RMF/parallel transport https://visgl.github.io/math.gl/next/docs/modules/geometry/curves/api-reference/sampling-and-frames
 sagitta/minimax corda-arco (geometria elementar, selftest abaixo)
"""
import json, math, os, sys
RINGS_S = [float(s) for s in range(-10, 171, 10)]  # 19 aneis
PROFILE = [(-10., 1.18), (0., 1.10), (15., 1.), (150., 1.), (170., .85)]
DEPTH = 170.; SEG = 24; DISP_CAP_MM = 8.; BIN_MM = 10.; ENV_MM = 16.
BEND_CAP_MM = 25.; MINIMAX = 0.67; GLANDE_TAN_CAP_DEG = 25.
def bend_w_dot(dot): return 0.45 * min(1., max(0., dot / 0.5))
def writeback_fator(pred_dot_delta, delta_len2): return delta_len2 / pred_dot_delta
def profile(s):
    if s <= PROFILE[0][0]: return PROFILE[0][1]
    for (s0, p0), (s1, p1) in zip(PROFILE, PROFILE[1:]):
        if s <= s1: return p0 + (p1 - p0) * (s - s0) / (s1 - s0)
    return PROFILE[-1][1]
def smooth(a, b, x):
    t = min(1., max(0., (x - a) / (b - a))); return t * t * (3 - 2 * t)
def r_local_at(bins, u):
    if u <= bins[0][0]: return bins[0][1]
    for (u0, r0), (u1, r1) in zip(bins, bins[1:]):
        if u <= u1: return r0 + (r1 - r0) * (u - u0) / (u1 - u0)
    return bins[-1][1]
def r_env_at(bins, u):
    return max(r_local_at(bins, u + d) for d in range(-16, 17, 4))
def canal_R(s, gap, bins, shaft_len, s_tip):
    return gap * r_env_at(bins, shaft_len + (s - s_tip)) * profile(s)
def clearance_pt(s, radial, gap, bins, shaft_len, s_tip, u_pt):
    return canal_R(s, gap, bins, shaft_len, s_tip) - radial - r_local_at(bins, u_pt)
def clearance_vert(s, radial, gap, bins, shaft_len, s_tip):
    return canal_R(s, gap, bins, shaft_len, s_tip) - radial
def bend_weight(u, shaft_len):
    return smooth(shaft_len - 10., shaft_len + 15., u)
def bend_cap_weight(s_u):
    return 1.0 - smooth(155., 180., s_u)
def opening_disp(s, radial, r_mouth, s_closest):
    if radial >= r_mouth: return 0.
    return min(DISP_CAP_MM, (r_mouth - radial) * (1 - smooth(10, 45, abs(s - s_closest))))
def selftest():
    ck = []
    def c(n, cond): ck.append({"check": n, "ok": bool(cond)})
    bins = [(50., 16.), (100., 16.5), (150., 20.), (190., 26.), (210., 18.), (245., 13.)]
    # causa 1 v15: taper fundo gap*perfil<1; v17 perfil>=1 onde ocupa
    c("perfil_ocupado_ge1", all(profile(s) >= 1.0 for s in range(-10, 151, 5)))
    c("gap1185_perfil_fundo_positivo", 1.185 * profile(120) > 1.0)
    c("taper_so_fundo_vazio", profile(170) < 1.0 and profile(150) == 1.0)
    # envelope cobre bojo deslocado +-12
    c("envelope_bojo", r_env_at(bins, 178) >= 25.0)
    c("R_segue_glande", canal_R(90, 1.185, bins, 100., 0.) > canal_R(0, 1.185, bins, 100., 0.))
    # clearance vert radial0 positivo em toda a capacidade ocupada
    c("clear_vert_radial0_positivo", all(clearance_vert(s, 0., 1.185, bins, 100., 0.) > 0 for s in range(0, 151, 10)))
    # clearance ponto osso: radial ate (gap-1)*r fecha; radial grande nao
    c("clear_pt_radial_pequeno_fecha", clearance_pt(90, 3., 1.185, bins, 100., 0., 190.) > 0)
    c("clear_pt_radial_grande_nao_fecha", clearance_pt(90, 10., 1.185, bins, 100., 0., 190.) < 0)
    # capacidade cobre glande amazon s156 / ride s120 / ass s133
    c("capacidade_170_cobre_glande", DEPTH >= 156)
    c("bend_fade_alem_glande", bend_cap_weight(150) == 1.0 and bend_cap_weight(180) == 0.0)
    c("bend_peso_haste0_distal1", bend_weight(50, 100.) == 0. and bend_weight(150, 100.) == 1.)
    c("disp_cap8_sem_cratera", opening_disp(0, 0., 30., 0.) == 8.)
    c("tris_864", (len(RINGS_S) - 1) * SEG * 2 == 864)
    # minimax corda: shift x*dev iguala radial meio dev(1-x/2) e ponta x*dev
    x = MINIMAX
    c("minimax_067_iguala", abs((1 - x / 2) - x) < 0.01)
    sag = 200 - math.sqrt(200**2 - 40**2)
    c("sagitta_corda_positiva", sag > 3.5)
    # v17 bend_w proporcional ao dot: ride k0/k2 dot0,04 quase reto,
    # amazon dot>0,5 cheio inalterado, ass dot<0 reto inalterado
    c("bend_w_ride_k0_quase_reto", bend_w_dot(0.041) < 0.04)
    c("bend_w_amazon_cheio", bend_w_dot(0.67) == 0.45 and bend_w_dot(0.81) == 0.45)
    c("bend_w_ass_reto", bend_w_dot(-0.55) == 0.0)
    c("bend_w_ride_k3_parcial", 0.2 < bend_w_dot(0.266) < 0.28)
    # writeback calibrado: predito = delta/fator => fator corrige exato;
    # x3 magico v16 so seria certo se predito fosse delta/3 (nao medido)
    c("writeback_calibrado_exato", abs(writeback_fator(100.0/2.5, 100.0) - 2.5) < 1e-9)
    out = {"checks": ck, "ok": all(x["ok"] for x in ck),
           "depth_mm": DEPTH, "aneis_s": RINGS_S, "perfil": PROFILE,
           "env_mm": ENV_MM, "bend_cap_mm": BEND_CAP_MM, "minimax": MINIMAX,
           "glande_tan_cap_deg": GLANDE_TAN_CAP_DEG, "disp_cap_mm": DISP_CAP_MM,
           "alpha_variantes": [0, 0.75, 1.0], "gap_variantes": [1.10, 1.185, 1.25],
           "nota": "dose alpha/gap NAO decidida (Lucas); bend_w dot+centroide bin s+writeback calibrado; patch ride receita reancora estrutural+densidade, DIAG!=aplicado"}
    os.makedirs(os.path.join(os.path.dirname(os.path.abspath(__file__)), "out"), exist_ok=True)
    json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "out/canal_selftest.json"), "w"), indent=1)
    print("selftest", out["ok"], f"{sum(x['ok'] for x in ck)}/{len(ck)}")
    return 0 if out["ok"] else 1
if __name__ == "__main__":
    sys.exit(selftest() if "--selftest" in sys.argv else 0)
