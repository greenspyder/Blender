#!/usr/bin/env python3
"""02_preparo_offline v34: espelho numerico CPU da variante blend
(squeeze_v34_blend.gdshader) contra o campo original (squeeze_v34.gdshader,
copia byte-identica d9a60262). A v33 mediu salto de campo 1,17mm dose1 no
plano x=0 (troca sgn/apice assimetrico). Variante: indent avaliado nos dois
lados e misturado por w=smoothstep(-h,+h,x). Compara h candidatas
(5/10/20/30/45mm): salto residual x=0, max|disp| grade densa, Jacobiano
(e=4mm como a normal do shader), desvio max vs original, disp nos apices
H16, dose0 identidade e linearidade. NAO adota variante, NAO decide
dose/Q18/tdose/largura, NAO e max_local (exige malha/frame real), NAO
compila nem renderiza Godot (guarda v32 exit2)."""
import json, math
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
APEX_L = (0.0943, 0.6478, 0.2760); APEX_R = (-0.0890, 0.6553, 0.2780)
AXIS_A = (-0.0018, 0.5729, 0.1651); AXIS_B = (0.0056, 0.7875, 0.1711)
ESCALA_EXTRA = 0.7
HS = (0.005, 0.010, 0.020, 0.030, 0.045)

def ss(a, b, x):
    t = min(1.0, max(0.0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
def norm(v):
    n = math.sqrt(sum(c * c for c in v)); return tuple(c / n for c in v)
def mix(a, b, w): return tuple(a[i] + (b[i] - a[i]) * w for i in range(3))
def add(a, b): return tuple(a[i] + b[i] for i in range(3))

def indent_lado(wp, dose, ap, sgn):
    x, y, z = wp
    palma = (ap[0] + 0.010 * sgn, ap[1] - 0.070, ap[2] - 0.011)
    dedos = (ap[0] - 0.022 * sgn, ap[1] - 0.050, ap[2] + 0.004)
    th = math.tanh(x / 0.055) * ss(0.140, 0.280, z)
    mask = (1 - ss(ap[1] + 0.020, ap[1] + 0.120, y)) * ss(0.040, 0.160, z) * ss(ap[1] - 0.220, ap[1] - 0.100, y)
    d1 = math.dist((0, 0, 0), tuple((wp[i] - palma[i]) * s for i, s in enumerate((0.82, 1.22, 1.0))))
    g1 = math.exp(-0.5 * (d1 / 0.060) ** 2)
    d2 = math.dist((0, 0, 0), tuple((wp[i] - dedos[i]) * s for i, s in enumerate((0.85, 1.25, 1.0))))
    g2 = math.exp(-0.5 * (d2 / 0.045) ** 2)
    in1 = norm((-0.50 * th, 0.28, -0.82)); in2 = norm((-0.32 * th, 0.48, -0.82))
    ring = math.exp(-0.5 * ((d1 - 0.070) / 0.035) ** 2)
    dcap = math.hypot(x - ap[0], y - ap[1])
    mask_b = ((1 - ss(ap[1] + 0.080, ap[1] + 0.180, y)) * ss(0.040, 0.160, z)
              * ss(ap[1] - 0.180, ap[1] - 0.080, y) * ss(0.032, 0.060, dcap))
    outw = norm((-0.35 * th, 0.55, 0.76)); depth = 0.0085 * dose
    return tuple(mask * depth * (g1 * in1[i] + 0.80 * g2 * in2[i])
                 + mask_b * depth * 0.90 * ring * outw[i] for i in range(3))

def extra(wp, dose, amount=1.0):
    if dose <= 0 or amount <= 0: return (0.0, 0.0, 0.0)
    x, y, z = wp; ax = abs(x)
    ab = tuple(AXIS_B[i] - AXIS_A[i] for i in range(3))
    t = min(1.0, max(0.0, sum((wp[i] - AXIS_A[i]) * ab[i] for i in range(3)) / sum(c * c for c in ab)))
    dist = math.dist(wp, tuple(AXIS_A[i] + t * ab[i] for i in range(3)))
    g = math.exp(-0.5 * (dist / 0.090) ** 2) * min(1.0, max(0.0, 1 - ax / 0.180))
    g *= ss(0.500, 0.600, y) * (1 - ss(0.820, 0.940, y)) * ss(0.040, 0.160, z)
    dx = -math.tanh(x / 0.095) * 0.008 * dose * g * ss(0.140, 0.280, z)
    pil = (math.exp(-0.5 * ((ax - 0.054) / 0.060) ** 2) * math.exp(-0.5 * ((y - 0.673) / 0.150) ** 2)
           * ss(0.180, 0.320, z))
    ugate = ss(0.020, 0.075, ax) * ss(0.140, 0.280, z)
    uy = math.exp(-0.5 * ((y - 0.753) / 0.160) ** 2)
    upil = math.exp(-0.5 * ((ax - 0.059) / 0.060) ** 2) * uy * ugate
    udx = -math.tanh(x / 0.095) * 0.0075 * dose * uy * ugate * min(1.0, max(0.0, 1 - ax / 0.170))
    return (ESCALA_EXTRA * (dx + udx),
            ESCALA_EXTRA * (0.003 * dose * pil + 0.0065 * dose * upil),
            ESCALA_EXTRA * (0.016 * dose * pil + 0.017 * dose * upil))

def lados(wp, dose):
    """(indent_R, indent_L, extra) no ponto: base comum original/blend."""
    return (indent_lado(wp, dose, APEX_R, -1.0),
            indent_lado(wp, dose, APEX_L, 1.0), extra(wp, dose))

def disp_orig(wp, dose):
    ir, il, ex = lados(wp, dose)
    return add(il if wp[0] >= 0 else ir, ex)

def disp_blend(wp, dose, h):
    ir, il, ex = lados(wp, dose)
    return add(mix(ir, il, ss(-h, h, wp[0])), ex)

def frange(a, b, s):
    n = int(round((b - a) / s)); return [a + i * s for i in range(n + 1)]

# --- grade densa dose1 (mesma da v33): lados+extra 1x por ponto, blend barato
res = {h: {"max_disp_mm": 0.0, "argmax": None, "desvio_max_mm": 0.0,
           "desvio_argmax": None} for h in HS}
orig_max, orig_arg, total = 0.0, None, 0
for x in frange(-0.20, 0.20, 0.004):
    for y in frange(0.40, 0.95, 0.005):
        for z in frange(0.0, 0.36, 0.01):
            total += 1
            ir, il, ex = lados((x, y, z), 1.0)
            d_orig = add(il if x >= 0 else ir, ex)
            m = math.dist((0, 0, 0), d_orig)
            if m > orig_max: orig_max, orig_arg = m, (x, y, z)
            for h in HS:
                if abs(x) >= h: continue  # blend == original fora da faixa
                d_b = add(mix(ir, il, ss(-h, h, x)), ex)
                r = res[h]
                mb = math.dist((0, 0, 0), d_b)
                if mb > r["max_disp_mm"]: r["max_disp_mm"], r["argmax"] = mb, (x, y, z)
                dv = math.dist(d_b, d_orig)
                if dv > r["desvio_max_mm"]:
                    r["desvio_max_mm"], r["desvio_argmax"] = dv, (x, y, z)
for h in HS:  # max global = max(fora da faixa=orig, dentro) ; orig_arg fora de toda faixa
    r = res[h]
    if orig_max >= r["max_disp_mm"]:
        r["max_disp_mm"], r["argmax"] = orig_max, orig_arg

# --- salto residual x=0 por h (eps 1e-6 e 1mm), dose1
for h in HS:
    saltos = {}
    for eps in (1e-6, 0.001):
        m, arg = 0.0, None
        for y in frange(0.45, 0.90, 0.005):
            for z in frange(0.0, 0.36, 0.01):
                s = math.dist(disp_blend((-eps, y, z), 1.0, h),
                              disp_blend((eps, y, z), 1.0, h))
                if s > m: m, arg = s, (y, z)
        saltos[str(eps)] = {"salto_max_mm": round(m * 1000, 6),
                            "em_y_z_m": [round(v, 3) for v in arg]}
    res[h]["salto_x0_dose1"] = saltos

# --- Jacobiano e=4mm (grade grossa da v33), original e blend por h
e = 0.004
jac = {h: [0.0, None] for h in HS}; jac_orig = [0.0, None]
for x in frange(-0.18, 0.18, 0.008):
    for y in frange(0.45, 0.90, 0.01):
        for z in frange(0.02, 0.34, 0.02):
            pts = [(x, y, z)] + [tuple(v + (e if i == k else 0) for i, v in enumerate((x, y, z)))
                                 for k in range(3)]
            lad = [lados(p, 1.0) for p in pts]
            def campo(j, h):
                ir, il, ex = lad[j]
                if h is None:
                    return add(il if pts[j][0] >= 0 else ir, ex)
                return add(mix(ir, il, ss(-h, h, pts[j][0])), ex)
            for h in (None,) + HS:
                base = campo(0, h); fro = 0.0
                for k in range(3):
                    fro += sum(((campo(k + 1, h)[c] - base[c]) / e) ** 2 for c in range(3))
                fro = math.sqrt(fro)
                alvo = jac_orig if h is None else jac[h]
                if fro > alvo[0]: alvo[0], alvo[1] = fro, (x, y, z)
for h in HS:
    res[h]["jacobiano_frobenius_max"] = round(jac[h][0], 4)
    res[h]["jacobiano_argmax_xyz_m"] = [round(v, 3) for v in jac[h][1]]

# --- apices H16: blend vs original (h<|x| do apice => exato) + dose0/linearidade
apices = {}
for nome, ap in (("L", APEX_L), ("R", APEX_R)):
    apices[nome] = {
        "orig_mm": [round(c * 1000, 2) for c in disp_orig(ap, 1.0)],
        "blend_vs_orig_max_mm": {str(h): round(math.dist(
            disp_blend(ap, 1.0, h), disp_orig(ap, 1.0)) * 1000, 6) for h in HS}}
erro0 = erro_lin = 0.0
for x in frange(-0.18, 0.18, 0.02):
    for y in frange(0.45, 0.90, 0.025):
        for z in frange(0.0, 0.36, 0.04):
            for h in HS:
                erro0 = max(erro0, math.dist((0, 0, 0), disp_blend((x, y, z), 0.0, h)))
                d1, dh = disp_blend((x, y, z), 1.0, h), disp_blend((x, y, z), 0.5, h)
                erro_lin = max(erro_lin, math.dist(tuple(0.5 * c for c in d1), dh))

candidatas = {}
for h in HS:
    r = res[h]
    candidatas[str(h)] = {
        "meia_largura_mm": h * 1000,
        "salto_x0_dose1": r["salto_x0_dose1"],
        "max_disp_dose1_mm": round(r["max_disp_mm"] * 1000, 3),
        "argmax_xyz_m": [round(v, 3) for v in r["argmax"]],
        "desvio_max_vs_orig_dose1_mm": round(r["desvio_max_mm"] * 1000, 4),
        "desvio_argmax_xyz_m": ([round(v, 3) for v in r["desvio_argmax"]]
                                if r["desvio_argmax"] else None),
        "jacobiano_frobenius_max": r["jacobiano_frobenius_max"],
        "jacobiano_argmax_xyz_m": r["jacobiano_argmax_xyz_m"],
        "dw_dx_max_por_m": round(0.75 / h, 2),
    }

metricas = {
    "clausula": "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.",
    "metodo": "espelho numerico CPU da variante blend smoothstep(x) vs campo original d9a60262; SEM Godot/render; dose 0/0.5/1.0 so comparacao, dose/Q18/tdose/largura abertos; variante NAO adotada",
    "original_reproduzido_v33": {
        "grade_pontos": total,
        "max_disp_dose1_mm": round(orig_max * 1000, 3),
        "argmax_xyz_m": [round(v, 3) for v in orig_arg],
        "jacobiano_frobenius_max": round(jac_orig[0], 4),
        "jacobiano_argmax_xyz_m": [round(v, 3) for v in jac_orig[1]],
        "nota": "v33: max 22,557mm em (-0.072,0.71,0.32), Jacobiano 0.4006, salto x0 1.1731mm"},
    "candidatas_h": candidatas,
    "apices_h16_dose1": apices,
    "dose0_erro_max_mm_todas_h": erro0 * 1000,
    "linearidade_dose_erro_max_mm_todas_h": round(erro_lin * 1000, 6),
    "strip": "inalterado (funcao de |x|, ja continua em x=0); teto 0.6 da v33",
    "max_local_provisorio_herdado_v30": {"dose1": 9.69, "dose0.5": 4.85,
                                         "nota": "provisorio eixo v29; remediar no frame real, com e sem blend"},
    "compilou_no_godot": False, "renderizou": False, "variante_adotada": False,
}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/metricas_v34.json").write_text(json.dumps(metricas, indent=1, ensure_ascii=False) + "\n")
contrato_render = {
    "condicao": "guarda v32 (../titjob-squeeze-v32-2026-12-14/scripts/checar_liberacao_v32.py) exit0, re-checada imediatamente antes de CADA Godot (anti-TOCTOU)",
    "sequencia": ["indent real H16 (palma/dedos do trio fechado) antes de empilhar GLB/decurl",
                  "um Godot/projeto via /proc, nunca pkill amplo",
                  "shader so body.011/titjob_OH; reimport/mtime; compilar original E variante blend",
                  "compilar dose 0/0.5/1.0, grep SCRIPT ERROR/shader error",
                  "render SEM ROUPA hide so dress_001*+panties_001*, nunca body_010* normativo",
                  "frontal V30 mesma pose + perfil + ZOOM linha media x=0 (original vs blend, h candidata), folha lado a lado ou sem equivalente direto",
                  "olhar/julgar manual; max_local remedido com e sem blend; Lucas/PC/S25 portao final"],
    "sem": "integracao/commit/push; H16 disp0 nao iterar; tL rejeitado; vestido ok; dose/largura nao presumidas; variante nao adotada sem render",
}
(BASE / "out/contrato_render_v34.json").write_text(json.dumps(contrato_render, indent=1, ensure_ascii=False) + "\n")
print("orig", metricas["original_reproduzido_v33"])
for h, c in candidatas.items():
    print(h, "salto1e-6", c["salto_x0_dose1"]["1e-06"]["salto_max_mm"],
          "salto1mm", c["salto_x0_dose1"]["0.001"]["salto_max_mm"],
          "maxdisp", c["max_disp_dose1_mm"], "desvio", c["desvio_max_vs_orig_dose1_mm"],
          "jac", c["jacobiano_frobenius_max"])
print("apices", apices, "erro0", erro0 * 1000, "lin", erro_lin * 1000)
