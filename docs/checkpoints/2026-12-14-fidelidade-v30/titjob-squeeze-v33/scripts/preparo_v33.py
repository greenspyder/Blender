#!/usr/bin/env python3
"""02_preparo_offline v33: espelho numerico CPU do campo squeeze_v33.gdshader
(copia byte-identica d9a60262). Mede o que a auditoria estatica v32 nao mediu:
max|disp| e onde, gradiente (Jacobiano, e=4mm como a normal do shader),
continuidade no plano x=0 (troca de sgn/apice), dose0 identidade numerica,
linearidade de dose, disp nos apices H16 vs receita, max do strip.
NAO e max_local (esse exige malha/frame real), NAO decide dose/Q18/tdose,
NAO compila nem renderiza Godot."""
import json, math
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
APEX_L = (0.0943, 0.6478, 0.2760); APEX_R = (-0.0890, 0.6553, 0.2780)
AXIS_A = (-0.0018, 0.5729, 0.1651); AXIS_B = (0.0056, 0.7875, 0.1711)
ESCALA_EXTRA = 0.7

def ss(a, b, x):
    t = min(1.0, max(0.0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
def norm(v):
    n = math.sqrt(sum(c * c for c in v)); return tuple(c / n for c in v)

def indent(wp, dose):
    x, y, z = wp; sgn = 1.0 if x >= 0 else -1.0
    ap = APEX_L if sgn > 0 else APEX_R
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

def disp(wp, dose, amount=1.0):
    a, b = indent(wp, dose), extra(wp, dose, amount)
    return tuple(a[i] + b[i] for i in range(3))

def strip(wp, dose):
    x, y, z = wp; ax = abs(x)
    return (0.6 * dose * math.exp(-0.5 * ((ax - 0.032) / 0.026) ** 2)
            * ss(0.558, 0.638, y) * (1 - ss(0.818, 0.898, y)) * ss(0.100, 0.240, z))

def frange(a, b, s):
    n = int(round((b - a) / s)); return [a + i * s for i in range(n + 1)]

# grade densa dose1: max|disp|, max strip, distribuicao
maxd, argmax, maxs, acima5, total = 0.0, None, 0.0, 0, 0
for x in frange(-0.20, 0.20, 0.004):
    for y in frange(0.40, 0.95, 0.005):
        for z in frange(0.0, 0.36, 0.01):
            total += 1
            d = math.dist((0, 0, 0), disp((x, y, z), 1.0))
            if d > maxd: maxd, argmax = d, (x, y, z)
            if d > 0.005: acima5 += 1
            maxs = max(maxs, strip((x, y, z), 1.0))

# Jacobiano (e=4mm, igual a normal do shader) em grade grossa: norma Frobenius
e = 0.004; maxj, argj = 0.0, None
for x in frange(-0.18, 0.18, 0.008):
    for y in frange(0.45, 0.90, 0.01):
        for z in frange(0.02, 0.34, 0.02):
            base = disp((x, y, z), 1.0); fro = 0.0
            for i in range(3):
                p = [x, y, z]; p[i] += e
                fro += sum(((disp(tuple(p), 1.0)[k] - base[k]) / e) ** 2 for k in range(3))
            fro = math.sqrt(fro)
            if fro > maxj: maxj, argj = fro, (x, y, z)

# continuidade x=0 (troca sgn/apice): salto entre -eps e +eps
saltos = {}
for eps in (1e-6, 0.001):
    m, arg = 0.0, None
    for y in frange(0.45, 0.90, 0.005):
        for z in frange(0.0, 0.36, 0.01):
            s = math.dist(disp((-eps, y, z), 1.0), disp((eps, y, z), 1.0))
            if s > m: m, arg = s, (y, z)
    saltos[str(eps)] = {"salto_max_mm": round(m * 1000, 4), "em_y_z_m": [round(v, 3) for v in arg]}

# dose0 identidade + linearidade dose (amostra deterministica)
erro0 = erro_lin = 0.0
for x in frange(-0.18, 0.18, 0.02):
    for y in frange(0.45, 0.90, 0.025):
        for z in frange(0.0, 0.36, 0.04):
            erro0 = max(erro0, math.dist((0, 0, 0), disp((x, y, z), 0.0)), abs(strip((x, y, z), 0.0)))
            d1, dh = disp((x, y, z), 1.0), disp((x, y, z), 0.5)
            erro_lin = max(erro_lin, math.dist(tuple(0.5 * c for c in d1), dh))

receita = json.loads((BASE / "receita_base_v30.json").read_text())
apices = {}
for nome, ap in (("L", APEX_L), ("R", APEX_R)):
    d = [round(c * 1000, 2) for c in disp(ap, 1.0)]
    ref = receita["apice_body011_disp_dose1_mm"][nome]
    apices[nome] = {"espelho_mm": d, "receita_mm": ref,
                    "diff_max_mm": round(max(abs(d[i] - ref[i]) for i in range(3)), 2)}

metricas = {
    "clausula": "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.",
    "metodo": "espelho numerico CPU das formulas do shader (copia byte-identica d9a60262); SEM Godot/render; dose 0/0.5/1.0 so comparacao, dose/Q18/tdose abertos",
    "grade_densa_dose1": {"pontos": total, "x_m": [-0.20, 0.20], "y_m": [0.40, 0.95], "z_m": [0.0, 0.36],
                          "max_disp_mm": round(maxd * 1000, 3),
                          "argmax_xyz_m": [round(v, 3) for v in argmax],
                          "pontos_acima_5mm_pct": round(100 * acima5 / total, 2),
                          "strip_max": round(maxs, 4)},
    "jacobiano_e4mm_dose1": {"frobenius_max": round(maxj, 4),
                             "argmax_xyz_m": [round(v, 3) for v in argj],
                             "nota": "gradiente do campo; <1 = sem dobra local do campo em si; NAO e max_local da malha"},
    "continuidade_x0_dose1": saltos,
    "dose0_erro_max_mm": erro0 * 1000,
    "linearidade_dose_erro_max_mm": round(erro_lin * 1000, 6),
    "apices_dose1_vs_receita": apices,
    "equivalencia_herdada_v30": {"diff_max_mm_dose1_body011": 0.00038, "nota": "herdada, nao remedida"},
    "max_local_provisorio_herdado_v30": {"dose1": 9.69, "dose0.5": 4.85, "nota": "provisorio eixo v29; remediar no frame real"},
    "compilou_no_godot": False, "renderizou": False,
}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/metricas_v33.json").write_text(json.dumps(metricas, indent=1, ensure_ascii=False) + "\n")
contrato_render = {
    "condicao": "guarda v32 (../titjob-squeeze-v32-2026-12-14/scripts/checar_liberacao_v32.py) exit0, re-checada imediatamente antes de CADA Godot (anti-TOCTOU)",
    "sequencia": ["indent real H16 (palma/dedos do trio fechado) antes de empilhar GLB/decurl",
                  "um Godot/projeto via /proc, nunca pkill amplo",
                  "shader so body.011/titjob_OH; reimport/mtime",
                  "compilar dose 0/0.5/1.0, grep SCRIPT ERROR/shader error",
                  "render SEM ROUPA hide so dress_001*+panties_001*, nunca body_010* normativo",
                  "frontal V30 mesma pose + perfil, folha lado a lado ou sem equivalente direto",
                  "olhar/julgar manual; max_local remedido; Lucas/PC/S25 portao final"],
    "sem": "integracao/commit/push; H16 disp0 nao iterar; tL rejeitado; vestido ok; dose nao presumida",
}
(BASE / "out/contrato_render_v33.json").write_text(json.dumps(contrato_render, indent=1, ensure_ascii=False) + "\n")
print(json.dumps(metricas["grade_densa_dose1"], ensure_ascii=False))
print("jacobiano", metricas["jacobiano_e4mm_dose1"], "x0", saltos, "apices", apices)
