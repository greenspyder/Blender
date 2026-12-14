#!/usr/bin/env python3
"""Auditoria estatica adicional v32 do shader copia-v30 (alem do lint
v31) + auditoria indent offline dos centros/gates da receita. NAO
compila no Godot (sintaxe Godot continua devendo), nao renderiza, nao
decide dose/Q18/tdose. Saida: out/auditoria_estatica_v32.json."""
import hashlib, json, math, re
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
CLAUSULA = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
  "pose/enquadramento do vídeo ou declarar sem equivalente direto; print "
  "isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.")
shader = (BASE/"squeeze_v32.gdshader").read_text()
receita = json.loads((BASE/"receita_base_v30.json").read_text())
cod = re.sub(r"//.*", "", shader)
erros, avisos = [], []
# uniforms: declarados 1x, tipos, todos usados fora da declaracao
decl = re.findall(r"uniform\s+(\w+)\s+(\w+)", cod)
nomes = [n for _, n in decl]
if len(nomes) != len(set(nomes)): erros.append(f"uniform duplicado: {nomes}")
sem_decl = re.sub(r"uniform[^\n]*\n", "", cod)
nao_usados = [n for n in nomes if not re.search(rf"\b{n}\b", sem_decl)]
if nao_usados: avisos.append(f"uniforms nao usados: {nao_usados}")
# funcoes definidas e grafo de chamadas (sem recursao)
funcs = re.findall(r"^(?:vec3|float|void)\s+(\w+)\s*\(", cod, re.M)
esperadas = ["indent_disp", "squeeze_extra", "strip_ao", "disp_of",
             "vertex", "fragment"]
if funcs != esperadas: erros.append(f"funcoes {funcs} != {esperadas}")
corpos = {}
for i, f in enumerate(funcs):
    ini = cod.index(f" {f}(")
    fim = cod.index(f" {funcs[i+1]}(", ini) if i+1 < len(funcs) else len(cod)
    corpos[f] = cod[ini:fim]
grafo = {f: sorted(g for g in funcs if g != f and
                   re.search(rf"\b{g}\s*\(", corpos[f])) for f in funcs}
for f in funcs:
    if re.search(rf"\b{f}\s*\(", corpos[f].split("{", 1)[1]):
        erros.append(f"recursao em {f}")
# smoothstep: edges literais crescentes; simbolicas ap.y+a < ap.y+b
ss = []
for a, b in re.findall(r"smoothstep\(\s*([^,]+),\s*([^,]+),", cod):
    a, b = a.strip(), b.strip()
    ma = re.fullmatch(r"ap\.y \+ ([\d.]+)", a) or re.fullmatch(r"ap\.y - ([\d.]+)", a)
    mb = re.fullmatch(r"ap\.y \+ ([\d.]+)", b) or re.fullmatch(r"ap\.y - ([\d.]+)", b)
    try:
        va, vb = float(a), float(b)
    except ValueError:
        if ma and mb:
            va = float(ma.group(1)) * (1 if "+" in a else -1)
            vb = float(mb.group(1)) * (1 if "+" in b else -1)
        else:
            erros.append(f"smoothstep nao auditavel: {a},{b}"); continue
    ss.append([a, b, va < vb])
    if not va < vb: erros.append(f"smoothstep edge0>=edge1: {a},{b}")
# clamp literais min<max; divisores literais nao-zero
for a, b in re.findall(r"clamp\([^,]+,\s*([\d.]+),\s*([\d.]+)\)", cod):
    if not float(a) < float(b): erros.append(f"clamp invertido {a},{b}")
div_zero = [d for d in re.findall(r"/\s*(0\.0+)\b", cod)]
if div_zero: erros.append("divisao por literal zero")
# varyings: escritos no vertex, lidos no fragment
vary = re.findall(r"varying\s+\w+\s+(\w+);", cod)
for v in vary:
    if not re.search(rf"\b{v}\s*=", corpos["vertex"]):
        erros.append(f"varying {v} nao escrito no vertex")
    if not re.search(rf"\b{v}\b", corpos["fragment"]):
        erros.append(f"varying {v} nao lido no fragment")
# builtins / efeitos colaterais
builtins = {b: len(re.findall(rf"\b{b}\b", cod)) for b in
            ["MODEL_MATRIX", "VERTEX", "NORMAL", "UV", "ALBEDO",
             "ROUGHNESS", "AO"]}
for proibido in ["discard", "render_mode", "DEPTH", "EMISSION"]:
    if re.search(rf"\b{proibido}\b", cod):
        avisos.append(f"presente (revisar): {proibido}")
# eixo: axis_a != axis_b (denominador dot(ab,ab) > 0)
def vec3u(n):
    m = re.search(rf"uniform vec3 {n} = vec3\(([^)]+)\)", cod)
    return [float(x) for x in m.group(1).split(",")]
apex_l, apex_r = vec3u("apex_l"), vec3u("apex_r")
axis_a, axis_b = vec3u("axis_a"), vec3u("axis_b")
ab = [b-a for a, b in zip(axis_a, axis_b)]
dot_ab = sum(x*x for x in ab)
if dot_ab <= 0: erros.append("axis_a == axis_b: divisao por zero no extra")
# centros indent offline (mm), espelhamento e assimetria do apice
def centros(ap, sgn):
    return {"palma_mm": [round((ap[0]+0.010*sgn)*1000, 1),
                         round((ap[1]-0.070)*1000, 1),
                         round((ap[2]-0.011)*1000, 1)],
            "dedos_mm": [round((ap[0]-0.022*sgn)*1000, 1),
                         round((ap[1]-0.050)*1000, 1),
                         round((ap[2]+0.004)*1000, 1)]}
cent = {"L": centros(apex_l, 1.0), "R": centros(apex_r, -1.0)}
# dose0 => identidade (H16 disp0): depth~dose, extra guarda, strip~dose
dose0 = {"indent_depth_mm": 0.0,
         "extra_guarda": "indent_amount<=0 retorna vec3(0)" in cod.replace(" ", "")
                         or "indent_amount <= 0.0" in cod,
         "strip_amp": 0.0,
         "conclusao": "dose0 => disp=0 e v_ao=0 por construcao (H16 disp0)"}
if not dose0["extra_guarda"]: erros.append("guarda dose0 do extra ausente")
# limites analiticos FROUXOS (nao sao max_local) e faixa do tint/AO
indent_bound_mm = 8.5*(1+0.80+0.90)          # triangular, dose1
extra_bound_mm = 0.7*math.sqrt(15.5**2+9.5**2+33.0**2)
tint = {}
for dose in (0.0, 0.5, 1.0):
    vao_max = 0.6*dose
    tint[str(dose)] = {"v_ao_max": vao_max,
        "alb_factor_min": [round(1-0.82*vao_max, 3), round(1-vao_max, 3),
                           round(1-1.08*vao_max, 3)],
        "ao_min": round(1-0.55*vao_max, 3)}
    if min(tint[str(dose)]["alb_factor_min"]) < 0:
        erros.append(f"tint negativo dose {dose}")
out = {"clausula": CLAUSULA,
 "metodo": "auditoria estatica offline alem do lint v31; NAO compilacao "
           "Godot, NAO render, dose/Q18/tdose nao decididos",
 "shader_sha256": hashlib.sha256(
     (BASE/"squeeze_v32.gdshader").read_bytes()).hexdigest(),
 "uniforms": decl, "uniforms_nao_usados": nao_usados,
 "funcoes": funcs, "grafo_chamadas": grafo,
 "smoothstep_edges": ss, "varyings": vary, "builtins": builtins,
 "eixo_dot_ab": dot_ab, "centros_indent": cent,
 "apice_L_mm": [round(v*1000, 1) for v in apex_l],
 "apice_R_mm": [round(v*1000, 1) for v in apex_r],
 "dose0_identidade": dose0,
 "limites_frouxos_dose1_mm": {"indent_triangular": indent_bound_mm,
   "extra_triangular_x0.7": round(extra_bound_mm, 2),
   "nota": "limites superiores frouxos por desigualdade triangular; "
           "NAO substituem max_local medido 9.69/4.85 provisorio v30"},
 "tint_ao_por_dose_comparacao": tint,
 "erros": erros, "avisos": avisos}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/auditoria_estatica_v32.json").write_text(
    json.dumps(out, indent=1, ensure_ascii=False)+"\n")
print("auditoria v32 erros:", erros, "avisos:", avisos)
assert not erros, erros
