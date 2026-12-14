#!/usr/bin/env python3
"""Etapa 02_preparo_offline v31: prepara compilacao/render do shader v30
SEM compilar/renderizar (fila ocupada + trio nao fechado por hash).
Lint offline do shader copia-identica, uniforms x receita base v30,
snapshot fila /proc + trio, metricas herdadas v30 rotuladas provisorias,
contrato de render futuro. Nao chama Godot."""
import hashlib, json, re, subprocess, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
CLAUSULA = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
  "pose/enquadramento do vídeo ou declarar sem equivalente direto; print "
  "isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.")
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
shader = (BASE/"squeeze_v31.gdshader").read_text()
receita = json.loads((BASE/"receita_base_v30.json").read_text())
fontes = json.loads((BASE/"out/fontes.json").read_text())
codigo = re.sub(r"//.*", "", shader)  # sem comentarios p/ lint de identificadores
erros = []
if not codigo.strip().startswith("shader_type spatial;"):
    erros.append("sem shader_type spatial")
for a, b in [("{", "}"), ("(", ")"), ("[", "]")]:
    if codigo.count(a) != codigo.count(b):
        erros.append(f"desbalanceado {a}{b}: {codigo.count(a)}x{codigo.count(b)}")
for proibido in ["shelf", "bulge", "canal", "contact_ao"]:
    if re.search(rf"\b{proibido}\w*\s*\(", codigo):
        erros.append(f"funcao proibida presente (empilharia sobre H16): {proibido}")
def uniform_vec3(nome):
    m = re.search(rf"uniform vec3 {nome} = vec3\(([^)]+)\)", codigo)
    return [float(x) for x in m.group(1).split(",")] if m else None
uniforms = {"apex_l": uniform_vec3("apex_l"), "apex_r": uniform_vec3("apex_r"),
            "axis_a": uniform_vec3("axis_a"), "axis_b": uniform_vec3("axis_b"),
            "escala_extra": float(re.search(r"uniform float escala_extra = ([\d.]+)", codigo).group(1))}
esperado = {"apex_l": [v/1000 for v in receita["uniforms"]["apex_l_mm"]],
            "apex_r": [v/1000 for v in receita["uniforms"]["apex_r_mm"]],
            "axis_a": [v/1000 for v in receita["uniforms"]["axis_a_mm"]],
            "axis_b": [v/1000 for v in receita["uniforms"]["axis_b_mm"]],
            "escala_extra": receita["uniforms"]["escala_extra"]}
for k, v in esperado.items():
    got = uniforms[k]
    ok = (abs(got-v) < 1e-9) if isinstance(v, float) else \
        all(abs(a-b) < 1e-9 for a, b in zip(got, v))
    if not ok:
        erros.append(f"uniform {k}: shader {got} != receita {v}")
assert not erros, erros
# guarda de liberacao ao vivo (somente leitura; exit 2 = bloqueado, esperado)
r = subprocess.run([sys.executable, str(BASE/"scripts/checar_liberacao.py")],
                   capture_output=True, text=True)
lib = json.loads(r.stdout)
assert lib["liberado_compilar_renderizar"] == (r.returncode == 0)
metricas = {
 "clausula": CLAUSULA,
 "metodo": "offline: lint shader copia-identica v30 + uniforms x receita + guarda fila/trio; SEM compilar no Godot, SEM render (nao competir prioridades)",
 "shader_v31_sha256": sha(BASE/"squeeze_v31.gdshader"),
 "shader_identico_ao_v30": sha(BASE/"squeeze_v31.gdshader") ==
   "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
 "receita_base_sha256": sha(BASE/"receita_base_v30.json"),
 "lint_erros": erros,
 "uniforms_shader": uniforms,
 "uniforms_conferem_receita": True,
 "equivalencia_herdada_v30": {
   "diff_max_mm_dose1_body011": 0.00038, "diff_max_mm_grade_aleatoria": 0.00045,
   "nota": "medida na v30 (espelho float32 x campo Python), NAO remedida nem compilacao Godot; sintaxe Godot continua devendo"},
 "max_local_provisorio_herdado_v30": {"dose1": 9.69, "dose0.5": 4.85,
   "nota": "provisorio: eixo peca v29 sem claim de peca real; dose/Q18/tdose nao decididos"},
 "liberacao_snapshot": lib,
 "compilou_no_godot": False, "renderizou": False,
}
contrato = {
 "clausula": CLAUSULA,
 "condicao_para_compilar_renderizar": [
   "scripts/checar_liberacao.py exit 0: trio bracos v7/maos v16/unificado v11 fechado por hash (RELATORIO da versao+DONE+MANIFESTO) E zero Godot em /proc",
   "re-medir indent contra palma/dedos reais no frame H16 antes de empilhar qualquer GLB/decurl do trio",
   "um Godot/projeto conferido via /proc antes de cada chamada; nao competir com perna/bracos/maos/rosto/circulo"],
 "sequencia_futura": [
   "clonar proj base do trio fechado p/ scratch da frente de render (nunca editar projeto vivo/integrado)",
   "copiar squeeze_v31.gdshader (d9a60262) p/ proj, aplicar SOMENTE superficie body.011, frame posado titjob_OH via MODEL_MATRIX",
   "reimport: conferir mtime .scn importado > GLB/shader; se nao, --import --quit antes do render",
   "compilar: render minimo titjob dose 0/0.5/1.0 (comparacao, dose nao decidida) e grep SCRIPT ERROR/shader error no log; erro de compilacao = parar e relatar, nao ajustar dose/Q18/tdose",
   "render SEM ROUPA: hide somente dress_001* + panties_001*; body_010* visivel no normativo (nunca hide normativo; variante sem body_010 so DIAG rotulado)",
   "cameras: frontal mesma pose/enquadramento do V30 + perfil; folha V30 lado a lado ou declarar sem equivalente direto (perfil do video sem equivalente = declarar)",
   "julgamento visual manual apos olhar a folha (etapa manual kit v3); portao max_local remedido no frame real",
   "sem integracao/commit/push nesta frente; H16 perfeito nao iterar; pre-tL/vestido preservados; Lucas/PC/S25 portao final"],
 "estado_agora": {"liberado": lib["liberado_compilar_renderizar"],
   "trio_fechou_por_hash": lib["trio_fechou_por_hash"],
   "godot_procs": lib["godot_procs"], "godot_scripts": lib["godot_scripts"]},
}
(BASE/"out/metricas_v31.json").write_text(json.dumps(metricas, indent=1, ensure_ascii=False)+"\n")
(BASE/"out/contrato_render_v31.json").write_text(json.dumps(contrato, indent=1, ensure_ascii=False)+"\n")
print("preparo ok; lint 0 erros; liberado:", lib["liberado_compilar_renderizar"],
      "trio_fechou:", lib["trio_fechou_por_hash"], "godot_procs:", lib["godot_procs"])
