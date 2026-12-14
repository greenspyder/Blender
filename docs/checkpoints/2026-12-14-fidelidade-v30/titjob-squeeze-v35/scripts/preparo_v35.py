#!/usr/bin/env python3
"""02_preparo_offline v35: continuidade de DERIVADA/NORMAL do blend da v34
e pesos alternativos. A v34 zerou o salto de VALOR em x=0 (1,1731 ->
~0,0003mm) com smoothstep cubico; resta saber se sobra vinco de normal:
salto de gradiente d(disp)/dx em x=0 e nas bordas x=+-h, e o gx de
diferenca finita e=4mm que o shader usa p/ normal. Compara pesos
linear/cosseno/cubico(smoothstep)/quintico(smootherstep, shader novo
squeeze_v35_quintico.gdshader NAO adotado) em h=10/20mm: desvio max vs
original (grade na faixa |x|<=20mm), dw/dx max analitico, salto de gradiente
unilateral d=0,5mm, |Delta gx| e=4mm entre x=-2/+2mm, apices H16,
dose0/linearidade. NAO decide dose/Q18/tdose/largura/peso, NAO e
max_local, NAO compila/renderiza (guarda v32 exit2)."""
import json, math
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
BASE = Path(__file__).resolve().parent.parent
APEX_L = (0.0943, 0.6478, 0.2760); APEX_R = (-0.0890, 0.6553, 0.2780)
AXIS_A = (-0.0018, 0.5729, 0.1651); AXIS_B = (0.0056, 0.7875, 0.1711)
ESCALA_EXTRA = 0.7
HS = (0.010, 0.020)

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


PESOS = {
    "linear":   (lambda t: t, 0.5),                    # dw/dx max = 0.5/h; w' salta nas bordas
    "cosseno":  (lambda t: 0.5 * (1 - math.cos(math.pi * t)), math.pi / 4),
    "cubico":   (lambda t: t * t * (3 - 2 * t), 0.75),  # smoothstep v34
    "quintico": (lambda t: t * t * t * (t * (t * 6 - 15) + 10), 0.9375),
}
def peso(nome, x, h):
    t = min(1.0, max(0.0, (x + h) / (2 * h)))
    return PESOS[nome][0](t)
from functools import lru_cache
@lru_cache(maxsize=None)
def lados_c(x, y, z, dose):
    return lados((x, y, z), dose)
def disp_peso(wp, dose, nome, h):
    ir, il, ex = lados_c(round(wp[0],6), round(wp[1],6), round(wp[2],6), dose)
    return add(mix(ir, il, peso(nome, wp[0], h)), ex)

# --- desvio vs original: grade na faixa |x|<=20mm (fora dela todo peso
# == original por construcao), x passo 2mm, y/z como v33/v34, dose1.
# Orig max: conferido no argmax da v34 + grade grossa de sanidade.
res = {(n, h): {"desvio_max_mm": 0.0, "desvio_argmax": None} for n in PESOS for h in HS}
total = 0
for x in frange(-0.020, 0.020, 0.002):
    for y in frange(0.40, 0.95, 0.005):
        for z in frange(0.0, 0.36, 0.01):
            total += 1
            ir, il, ex = lados((x, y, z), 1.0)
            d_orig = add(il if x >= 0 else ir, ex)
            for h in HS:
                if abs(x) >= h: continue
                for n in PESOS:
                    dv = math.dist(add(mix(ir, il, peso(n, x, h)), ex), d_orig)
                    r = res[(n, h)]
                    if dv > r["desvio_max_mm"]:
                        r["desvio_max_mm"], r["desvio_argmax"] = dv, (x, y, z)
orig_arg = (-0.072, 0.71, 0.32)  # argmax v33/v34
orig_max = math.dist((0, 0, 0), disp_orig(orig_arg, 1.0))
for x in frange(-0.20, 0.20, 0.016):
    for y in frange(0.40, 0.95, 0.02):
        for z in frange(0.0, 0.36, 0.04):
            m = math.dist((0, 0, 0), disp_orig((x, y, z), 1.0))
            if m > orig_max: orig_max, orig_arg = m, (x, y, z)

# --- salto de gradiente unilateral (d=0,5mm) em x=0 e bordas +-h; e
# |Delta gx| do shader (diferenca finita e=4mm) entre x=-2mm e +2mm.
# Campo original incluso como referencia (salto de valor vira gradiente).
def grad_salto(fn, x0, d=0.0005):
    m, arg = 0.0, None
    for y in frange(0.45, 0.90, 0.01):
        for z in frange(0.0, 0.36, 0.02):
            f0, fm, fp = fn((x0, y, z)), fn((x0 - d, y, z)), fn((x0 + d, y, z))
            gl = tuple((f0[i] - fm[i]) / d for i in range(3))
            gr = tuple((fp[i] - f0[i]) / d for i in range(3))
            s = math.dist(gl, gr)
            if s > m: m, arg = s, (y, z)
    return round(m, 4), [round(v, 3) for v in arg]
def delta_gx(fn, e=0.004):
    m, arg = 0.0, None
    for y in frange(0.45, 0.90, 0.01):
        for z in frange(0.0, 0.36, 0.02):
            def gx(x):
                a, b = fn((x, y, z)), fn((x + e, y, z))
                return tuple((b[i] - a[i]) / e for i in range(3))
            s = math.dist(gx(-0.002), gx(0.002))
            if s > m: m, arg = s, (y, z)
    return round(m, 4), [round(v, 3) for v in arg]

orig_fn = lambda wp: disp_orig(wp, 1.0)
referencia_original = {
    "max_disp_dose1_mm": round(orig_max * 1000, 3),
    "argmax_xyz_m": [round(v, 3) for v in orig_arg],
    "salto_gradiente_x0": grad_salto(orig_fn, 0.0),
    "delta_gx_e4mm_entre_-2_+2mm": delta_gx(orig_fn),
    "nota": "v34: salto valor x0 1,1731mm; aqui o mesmo salto lido como gradiente/normal",
}
comparacao = {}
for n in PESOS:
    comparacao[n] = {}
    for h in HS:
        fn = lambda wp, n=n, h=h: disp_peso(wp, 1.0, n, h)
        r = res[(n, h)]
        comparacao[n][str(h)] = {
            "meia_largura_mm": h * 1000,
            "dw_dx_max_por_m": round(PESOS[n][1] / h, 2),
            "desvio_max_vs_orig_dose1_mm": round(r["desvio_max_mm"] * 1000, 4),
            "desvio_argmax_xyz_m": [round(v, 3) for v in r["desvio_argmax"]],
            "salto_gradiente_x0": grad_salto(fn, 0.0),
            "salto_gradiente_borda_+h": grad_salto(fn, h),
            "salto_gradiente_borda_-h": grad_salto(fn, -h),
            "delta_gx_e4mm_entre_-2_+2mm": delta_gx(fn),
        }

# --- apices H16 + dose0/linearidade (todos os pesos, h candidatas)
apices = {}
for nome_ap, ap in (("L", APEX_L), ("R", APEX_R)):
    apices[nome_ap] = {n: {str(h): round(math.dist(
        disp_peso(ap, 1.0, n, h), disp_orig(ap, 1.0)) * 1000, 6) for h in HS}
        for n in PESOS}
erro0 = erro_lin = 0.0
for x in frange(-0.18, 0.18, 0.02):
    for y in frange(0.45, 0.90, 0.025):
        for z in frange(0.0, 0.36, 0.04):
            for n in PESOS:
                for h in HS:
                    erro0 = max(erro0, math.dist((0, 0, 0), disp_peso((x, y, z), 0.0, n, h)))
                    d1 = disp_peso((x, y, z), 1.0, n, h)
                    dh = disp_peso((x, y, z), 0.5, n, h)
                    erro_lin = max(erro_lin, math.dist(tuple(0.5 * c for c in d1), dh))

metricas = {
    "clausula": "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.",
    "metodo": "espelho CPU: salto de gradiente d(disp)/dx unilateral d=0,5mm em x=0/+-h e |Delta gx| e=4mm (normal do shader) p/ pesos linear/cosseno/cubico/quintico em h=10/20mm, dose1; SEM Godot/render; dose/Q18/tdose/largura/peso abertos; variante quintica NAO adotada",
    "grade_faixa_pontos": total, "grade_nota": "desvio na faixa |x|<=20mm x passo2mm y5mm z10mm; gradiente y10mm z20mm; fora da faixa desvio=0 por construcao",
    "referencia_original": referencia_original,
    "comparacao_pesos": comparacao,
    "apices_h16_blend_vs_orig_mm": apices,
    "dose0_erro_max_mm": erro0 * 1000,
    "linearidade_dose_erro_max_mm": round(erro_lin * 1000, 6),
    "continuidade_analitica": {
        "linear": "C0; w' salta 0->0,5/h nas bordas",
        "cosseno": "C1 nas bordas (w'=0); w'' salta",
        "cubico": "C1 nas bordas (w'=0); w''=+-1,5/h^2 nas bordas, salta p/ 0 fora",
        "quintico": "C2 nas bordas (w'=w''=0); dw/dx max maior (0,9375/h vs 0,75/h cubico)"},
    "max_local_provisorio_herdado_v30": {"dose1": 9.69, "dose0.5": 4.85,
        "nota": "provisorio eixo v29; remediar no frame real, com e sem blend"},
    "compilou_no_godot": False, "renderizou": False, "variante_adotada": False,
}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/metricas_v35.json").write_text(json.dumps(metricas, indent=1, ensure_ascii=False) + "\n")
contrato_render = {
    "condicao": "guarda v32 (../titjob-squeeze-v32-2026-12-14/scripts/checar_liberacao_v32.py) exit0, re-checada imediatamente antes de CADA Godot (anti-TOCTOU)",
    "sequencia": ["indent real H16 (palma/dedos do trio fechado) antes de empilhar GLB/decurl",
                  "um Godot/projeto via /proc, nunca pkill amplo",
                  "shader so body.011/titjob_OH; reimport/mtime; compilar original E blend cubico E quintico",
                  "compilar dose 0/0.5/1.0 h=0.01/0.02, grep SCRIPT ERROR/shader error",
                  "render SEM ROUPA hide so dress_001*+panties_001*, nunca body_010* normativo (body_010* mantido)",
                  "frontal V30 mesma pose/enquadramento + perfil + ZOOM linha media x=0 (original vs cubico vs quintico), folha lado a lado ou sem equivalente direto",
                  "olhar/julgar manual; max_local remedido com e sem blend; Lucas/PC/S25 portao final"],
    "sem": "integracao/commit/push; H16 disp0 nao iterar; tL rejeitado; vestido ok; dose/largura/peso nao presumidos; variante nao adotada sem render",
}
(BASE / "out/contrato_render_v35.json").write_text(json.dumps(contrato_render, indent=1, ensure_ascii=False) + "\n")
print("orig", referencia_original)
for n in PESOS:
    for h in HS:
        c = comparacao[n][str(h)]
        print(n, h, "desvio", c["desvio_max_vs_orig_dose1_mm"], "dwdx", c["dw_dx_max_por_m"],
              "grad_x0", c["salto_gradiente_x0"][0], "grad_borda", c["salto_gradiente_borda_+h"][0],
              "dgx", c["delta_gx_e4mm_entre_-2_+2mm"][0])
print("apices", apices, "erro0", erro0 * 1000, "lin", erro_lin * 1000)
