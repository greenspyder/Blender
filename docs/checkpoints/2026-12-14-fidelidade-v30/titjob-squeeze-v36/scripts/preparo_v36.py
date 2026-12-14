#!/usr/bin/env python3
"""02_preparo_offline v36: familia CENTRO-PLANO contra o residuo da v35.
A v35 mediu salto de gradiente x=0 2,5479 -> ~0,228 em TODO peso
(linear/cosseno/cubico/quintico), lido como residuo intrinseco do campo.
Teste decisivo que faltava: peso com dw/dx=0 NO CENTRO,
w_cp(t)=t-sin(4*pi*t)/(4*pi), t=(x+h)/(2h) (dw/dx=0 em x=0 e x=+-h,
picos 1/h em x=+-h/2), e a familia w=mix(cubico,w_cp,a), a=0/0.5/1,
+ quintico como referencia, h=10/20mm, dose1: salto de gradiente
unilateral d=0,5mm em x=0/+-h/2/+-h, |Delta gx| e=4mm no centro e em
+-h/2, desvio max vs original (grade v35), dw/dx centro/max, apices
H16, dose0/linearidade. Campo indent/extra copiado da v35 (mesma
receita). NAO decide dose/Q18/tdose/largura/peso, NAO e max_local,
NAO compila/renderiza (guarda v32 exit2), variante NAO adotada."""
import json, math
from pathlib import Path
from functools import lru_cache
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



def w_cub(t): return t * t * (3 - 2 * t)
def w_cp(t): return t - math.sin(4 * math.pi * t) / (4 * math.pi)
def w_quint(t): return t ** 3 * (t * (t * 6 - 15) + 10)
# nome -> (funcao, dw/dx no centro x fator 1/h, dw/dx max x 1/h)
# cp50 max numerico de (0.5*6t(1-t)+0.5*(1-cos4pi t))/2 conferido abaixo.
PESOS = {
    "cubico_a0": (w_cub, 0.75, 0.75),
    "cp50_a0.5": (lambda t: 0.5 * w_cub(t) + 0.5 * w_cp(t), 0.375, None),
    "centroplano_a1": (w_cp, 0.0, 1.0),
    "quintico_ref": (w_quint, 0.9375, 0.9375),
}
def peso(nome, x, h):
    t = min(1.0, max(0.0, (x + h) / (2 * h)))
    return PESOS[nome][0](t)
@lru_cache(maxsize=None)
def lados_c(x, y, z, dose):
    return lados((x, y, z), dose)
def disp_peso(wp, dose, nome, h):
    ir, il, ex = lados_c(round(wp[0], 6), round(wp[1], 6), round(wp[2], 6), dose)
    return add(mix(ir, il, peso(nome, wp[0], h)), ex)
def disp_orig(wp, dose):
    ir, il, ex = lados(wp, dose)
    return add(il if wp[0] >= 0 else ir, ex)

# dw/dx max numerico (fator 1/h) por peso, t passo 1e-4
dwdx_max = {}
for n, (f, dc, dm) in PESOS.items():
    dwdx_max[n] = round(max((f(min(1.0, t + 1e-4)) - f(t)) / 1e-4
                            for t in frange(0.0, 0.9999, 0.0005)) / 2, 4)

# desvio vs original: mesma grade da v35 (faixa |x|<=20mm x2mm y5mm z10mm)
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
def delta_gx(fn, xa, e=0.004):
    m, arg = 0.0, None
    for y in frange(0.45, 0.90, 0.01):
        for z in frange(0.0, 0.36, 0.02):
            def gx(x):
                a, b = fn((x, y, z)), fn((x + e, y, z))
                return tuple((b[i] - a[i]) / e for i in range(3))
            s = math.dist(gx(xa), gx(xa + e))
            if s > m: m, arg = s, (y, z)
    return round(m, 4), [round(v, 3) for v in arg]

orig_fn = lambda wp: disp_orig(wp, 1.0)
referencia = {
    "original_salto_gradiente_x0": grad_salto(orig_fn, 0.0),
    "original_delta_gx_centro_e4mm": delta_gx(orig_fn, -0.002),
    "v35_residuo_x0_todo_peso": "~0,228 (2,5479 original); quintico ganha borda perde centro",
    "nota": "reproducao do original confere com a v35 se 2,5479/0,4009",
}
comparacao = {}
for n in PESOS:
    comparacao[n] = {}
    for h in HS:
        fn = lambda wp, n=n, h=h: disp_peso(wp, 1.0, n, h)
        r = res[(n, h)]
        comparacao[n][str(h)] = {
            "meia_largura_mm": h * 1000,
            "dw_dx_centro_por_m": round(PESOS[n][1] / h, 2),
            "dw_dx_max_por_m": round(dwdx_max[n] / h, 2),
            "desvio_max_vs_orig_dose1_mm": round(r["desvio_max_mm"] * 1000, 4),
            "desvio_argmax_xyz_m": [round(v, 3) for v in r["desvio_argmax"]],
            "salto_gradiente_x0": grad_salto(fn, 0.0),
            "salto_gradiente_+h/2": grad_salto(fn, h / 2),
            "salto_gradiente_-h/2": grad_salto(fn, -h / 2),
            "salto_gradiente_borda_+h": grad_salto(fn, h),
            "salto_gradiente_borda_-h": grad_salto(fn, -h),
            "delta_gx_centro_e4mm": delta_gx(fn, -0.002),
            "delta_gx_+h/2_e4mm": delta_gx(fn, h / 2 - 0.002),
            "delta_gx_-h/2_e4mm": delta_gx(fn, -h / 2 - 0.002),
        }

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
    "metodo": "espelho CPU: familia centro-plano a=0/0.5/1 + quintico ref, h=10/20mm dose1; salto gradiente d=0,5mm x=0/+-h/2/+-h, |Delta gx| e=4mm centro/+-h/2, desvio grade v35; SEM Godot/render; dose/Q18/tdose/largura/peso abertos; variante centro-plano NAO adotada",
    "grade_faixa_pontos": total,
    "referencia": referencia,
    "comparacao": comparacao,
    "apices_h16_blend_vs_orig_mm": apices,
    "dose0_erro_max_mm": erro0 * 1000,
    "linearidade_dose_erro_max_mm": round(erro_lin * 1000, 6),
    "continuidade_analitica": {
        "centroplano": "C1 em x=0 e x=+-h (dw/dx=0 nos tres); dw/dx max 1/h em x=+-h/2; w'' salta nas bordas",
        "cp50": "dw/dx centro metade do cubico; picos deslocados p/ +-h/2 atenuados",
        "cubico": "C1 bordas; dw/dx max 0,75/h NO centro",
        "quintico": "C2 bordas; dw/dx max 0,9375/h no centro"},
    "max_local_provisorio_herdado_v30": {"dose1": 9.69, "dose0.5": 4.85,
        "nota": "provisorio eixo v29; remediar no frame real, com e sem blend"},
    "compilou_no_godot": False, "renderizou": False, "variante_adotada": False,
}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/metricas_v36.json").write_text(json.dumps(metricas, indent=1, ensure_ascii=False) + "\n")
contrato_render = {
    "condicao": "guarda v32 (../titjob-squeeze-v32-2026-12-14/scripts/checar_liberacao_v32.py) exit0: trio bracos v7/maos v16/unificado v11 fechado hash+folha E fila livre, re-checada imediatamente antes de CADA Godot (anti-TOCTOU)",
    "sequencia": ["indent real H16 (palma/dedos do trio fechado) antes de empilhar GLB/decurl",
                  "um Godot/projeto via /proc, nunca pkill amplo",
                  "shader so body.011/titjob_OH; reimport/mtime; compilar original E cubico E quintico E centroplano a=0/0.5/1",
                  "compilar dose 0/0.5/1.0 h=0.01/0.02, grep SCRIPT ERROR/shader error",
                  "render SEM ROUPA hide so dress_001*+panties_001*, nunca body_010* normativo (body_010* mantido)",
                  "frontal V30 mesma pose/enquadramento + perfil + ZOOM x=0 e x=+-h/2 (pico dw/dx do centro-plano), folha lado a lado ou sem equivalente direto",
                  "olhar/julgar manual; max_local remedido com e sem blend; Lucas/PC/S25 portao final"],
    "sem": "integracao/commit/push; H16 disp0 nao iterar; tL rejeitado; vestido ok; dose/Q18/tdose/largura/peso nao presumidos; variante nao adotada sem render",
}
(BASE / "out/contrato_render_v36.json").write_text(json.dumps(contrato_render, indent=1, ensure_ascii=False) + "\n")
print("ref", referencia)
for n in PESOS:
    for h in HS:
        c = comparacao[n][str(h)]
        print(n, h, "desvio", c["desvio_max_vs_orig_dose1_mm"],
              "grad0", c["salto_gradiente_x0"][0], "grad_h2", c["salto_gradiente_+h/2"][0],
              "grad_borda", c["salto_gradiente_borda_+h"][0],
              "dgx_c", c["delta_gx_centro_e4mm"][0], "dgx_h2", c["delta_gx_+h/2_e4mm"][0],
              "dwdx_c", c["dw_dx_centro_por_m"], "dwdx_max", c["dw_dx_max_por_m"])
print("apices", apices, "erro0", erro0 * 1000, "lin", erro_lin * 1000)
