#!/usr/bin/env python3
"""Receita bind/juntas v19 (reproduzivel, sem warp opaco).

Converte a oposicao CMC + flip anatomico do scratch (render_v19.gd) em
dados autoraveis no bind limpo: juntas em coords de frame da mao
(f=distal, w=pinky-index, n=f x w; mm, origem=pulso DEF-hand),
eixo bind do polegar, direcao-alvo de oposicao, rotacao de arco
(eixo+angulo) CMC, posicoes-alvo das juntas thumb.02/.03 apos oposicao,
taper da ponta, curl por junta, ancora de palma, flip de placement x-,
secao/pad/knuckle e iluminacao simetrica. Rodar: python3 gerar_receita_v19.py
-> receita_bind_juntas_v19.json (deterministico).
Juntas de entrada: centroides ponderados DEF-* medidos no render v18
(log [joint_frame], male.glb) -- no bind limpo, substituir pelas juntas
autoradas e re-rodar; a receita (formulas/parametros) nao muda.
"""
import json, math
from pathlib import Path

B = Path(__file__).resolve().parent

# juntas medidas (mm, frame f/w/n) v18 render.log [joint_frame]
JOINTS = {
 "L": {"thumb.01": [-1.1635, -28.63926, -8.073254], "thumb.02": [29.57542, -36.54984, -12.55146],
       "thumb.03": [56.39509, -37.51811, -15.02637], "f_index.01": [45.42508, -21.5943, 1.874501],
       "f_middle.01": [55.97534, 0.0, 0.0], "f_pinky.01": [39.06418, 34.424, 1.874502]},
 "R": {"thumb.01": [-1.24169, -28.34051, 8.308007], "thumb.02": [29.49587, -36.66753, 12.40578],
       "thumb.03": [56.24126, -37.70732, 15.07142], "f_index.01": [45.52568, -21.54136, -1.831898],
       "f_middle.01": [56.00719, 0.0, 0.0], "f_pinky.01": [39.00097, 34.4522, -1.831897]},
}
PARAMS = {
 "dir_des_frame_fwn": [0.94, -0.18, -0.30],   # n multiplicado por anat (+1 L / -1 R)
 "alonga_axial": 0.98,                        # v18 0.88 = curto
 "taper_perp": {"proximal": 0.92, "ponta": 0.62, "axial_mm": [35.0, 60.0]},
 "blend_base_mm": [6.0, 38.0], "blend_max": 0.92,
 "curl_deg_MCP_PIP_DIP": {"f_index": [28, 42, 24], "f_middle": [34, 50, 28],
                          "f_ring": [40, 58, 32], "f_pinky": [46, 66, 36], "thumb": [20, 30, 12]},
 "fan": {"f_index": 0.38, "f_middle": 0.06, "f_ring": 0.22, "f_pinky": 0.48, "thumb": 0.0},
 "secao": {"SEG_W": {"01": 0.92, "02": 0.88, "03": 0.80}, "SEG_N": {"01": 1.50, "02": 1.42, "03": 1.30},
           "thumb_mult_w": 0.94, "thumb_mult_n": 0.90, "inflate_dedo": 1.15, "inflate_palma": 1.14,
           "pad_mm": 3.0, "pad_thumb_mm": 2.1, "knuckle_mm": 2.8, "knuckle_thumb_mm": 2.0},
 "palma": {"ancora_frame_mm": [11.5, 8.4, 17.4], "ancora_n_vezes_anat": True,
           "concha_transversal_mm": 27.0, "concha_longitudinal_mm": 11.5},
 "placement": {"f_des": "(-s*0.48,0.64,0.27) norm", "palm_des": "(-s*0.42,0.61,-0.49) norm",
               "flip_xminus": "w_des=-w_des, n_des=-n_des (geometria R em frame e (f,w,-n) da L; sem flip = 180deg em torno de f)",
               "alvo_palma_SQUEEZE_m": [0.104, 0.628, 0.210], "alvo_palma_CONTACT_m": [0.110, 0.604, 0.198],
               "escala": 0.92},
 "iluminacao": {"key": {"rot_deg": [-35, 14, 0], "energia": 0.64, "sombra": True},
                "fills_espelhados": {"rot_deg": [[-18, 52, 0], [-18, -52, 0]], "energia": 0.32, "sombra": False},
                "ambiente": {"cor": [0.85, 0.85, 0.88], "energia": 1.0},
                "v18": "key(-35,30)0.80 + fill tras(-10,-140)0.35 = x- plana"},
 "contato_preservado": "shader squeeze byte-identico v17/v18/v19; indent/AO/cap/doses 0/0.75/1.0 sem decidir dose",
}

def sub(a, b): return [a[i] - b[i] for i in range(3)]
def dot(a, b): return sum(a[i] * b[i] for i in range(3))
def cross(a, b): return [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]]
def norm(a):
    l = math.sqrt(dot(a, a)); return [x / l for x in a]
def smooth01(a, b, x):
    t = min(max((x - a) / (b - a), 0.0), 1.0); return t * t * (3 - 2 * t)
def rot_axis(v, axis, ang):
    c, s = math.cos(ang), math.sin(ang)
    return [v[i]*c + cross(axis, v)[i]*s + axis[i]*dot(axis, v)*(1-c) for i in range(3)]

def oposicao(side):
    anat = 1.0 if side == "L" else -1.0
    j = JOINTS[side]; base = j["thumb.01"]
    axis_bind = norm(sub(j["thumb.03"], base))
    d = PARAMS["dir_des_frame_fwn"]
    dir_des = norm([d[0], d[1], d[2] * anat])
    rot_ax = norm(cross(axis_bind, dir_des))
    ang = math.acos(max(-1.0, min(1.0, dot(axis_bind, dir_des))))
    alvo = {}
    for name in ["thumb.02", "thumb.03"]:
        c = sub(j[name], base)
        axial = dot(c, axis_bind)
        perp = [c[i] - axis_bind[i] * axial for i in range(3)]
        perp_rot = rot_axis(perp, rot_ax, ang)
        taper = PARAMS["taper_perp"]["proximal"] + (PARAMS["taper_perp"]["ponta"] - PARAMS["taper_perp"]["proximal"]) \
            * smooth01(*PARAMS["taper_perp"]["axial_mm"], axial)
        full = [dir_des[i] * axial * PARAMS["alonga_axial"] + perp_rot[i] * taper for i in range(3)]
        blend = smooth01(*PARAMS["blend_base_mm"], math.sqrt(dot(c, c))) * PARAMS["blend_max"]
        pos = [base[i] + c[i] * (1 - blend) + full[i] * blend for i in range(3)]
        alvo[name] = {"bind_frame_mm": j[name], "alvo_oposicao_frame_mm": [round(x, 3) for x in pos],
                      "axial_mm": round(axial, 3), "taper": round(taper, 4), "blend": round(blend, 4)}
    return {"anat": anat, "eixo_bind_thumb01_03_frame": [round(x, 6) for x in axis_bind],
            "dir_des_frame": [round(x, 6) for x in dir_des],
            "rotacao_CMC": {"eixo_frame": [round(x, 6) for x in rot_ax], "angulo_deg": round(math.degrees(ang), 3),
                            "nota": "abducao+flexao+rotacao medial do 1o metacarpo; aplicar em torno de thumb.01, blend tenar 6-38mm"},
            "juntas_alvo": alvo,
            "comprimento_cadeia_mm": {"bind": round(math.sqrt(dot(sub(j['thumb.03'], base), sub(j['thumb.03'], base))), 3),
                                      "alvo_thumb03": round(math.sqrt(dot(sub(alvo['thumb.03']['alvo_oposicao_frame_mm'], base),
                                                                          sub(alvo['thumb.03']['alvo_oposicao_frame_mm'], base))), 3)}}

out = {"receita": "bind/juntas v19 oposicao CMC + flip anatomico (autoravel, sem warp opaco)",
       "frame": "f=distal(pulso->f_middle.01), w=pinky-index, n=f x w; mm; origem pulso DEF-hand; anat=+1 L/-1 R (n R invertido)",
       "parametros": PARAMS, "L_xplus": oposicao("L"), "R_xminus": oposicao("R")}
# simetria da receita: alvo R deve espelhar L em n (f,w iguais, n invertido)
err = []
for name in ["thumb.02", "thumb.03"]:
    a = out["L_xplus"]["juntas_alvo"][name]["alvo_oposicao_frame_mm"]
    b = out["R_xminus"]["juntas_alvo"][name]["alvo_oposicao_frame_mm"]
    err.append([round(abs(a[0]-b[0]), 3), round(abs(a[1]-b[1]), 3), round(abs(a[2]+b[2]), 3)])
out["simetria_receita_erro_mm_df_dw_dn"] = {"thumb.02": err[0], "thumb.03": err[1],
    "nota": "residuo = assimetria das juntas de entrada male.glb; parametros/formulas identicos L/R"}
(B / "receita_bind_juntas_v19.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(json.dumps({"L": out["L_xplus"], "R": out["R_xminus"], "simetria": out["simetria_receita_erro_mm_df_dw_dn"]}, indent=1))
