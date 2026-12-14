#!/usr/bin/env python3
"""Etapa 02_preparo_offline v32: guarda v31 (inicio, somente leitura)
+ guarda v32 endurecida + teste de fixtures + auditoria estatica.
SEM compilar/renderizar se bloqueado (esperado). Nao chama Godot."""
import hashlib, json, subprocess, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
CLAUSULA = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
  "pose/enquadramento do vídeo ou declarar sem equivalente direto; print "
  "isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.")
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def roda(script):
    r = subprocess.run([sys.executable, str(script)],
                       capture_output=True, text=True)
    return r
# guarda v31 original (somente leitura) -- snapshot desta etapa
r31 = roda(BASE.parent/"titjob-squeeze-v31-2026-12-14/scripts/checar_liberacao.py")
g31 = json.loads(r31.stdout)
# teste fixtures + auditoria (escrevem out/*.json proprios)
for s in ["teste_guarda_v32.py", "auditoria_v32.py"]:
    r = roda(BASE/"scripts"/s)
    assert r.returncode == 0, (s, r.stdout, r.stderr)
# guarda v32 endurecida ao vivo
r32 = roda(BASE/"scripts/checar_liberacao_v32.py")
g32 = json.loads(r32.stdout)
assert g32["liberado_compilar_renderizar"] == (r32.returncode == 0)
teste = json.loads((BASE/"out/teste_guarda_v32.json").read_text())
aud = json.loads((BASE/"out/auditoria_estatica_v32.json").read_text())
metricas = {
 "clausula": CLAUSULA,
 "metodo": "offline: guarda v31+v32 endurecida, teste fixtures, "
           "auditoria estatica alem do lint v31; SEM compilar Godot, "
           "SEM render (nao competir prioridades)",
 "guarda_v31_snapshot": {"exit": r31.returncode,
   "trio_fechou_por_hash": g31["trio_fechou_por_hash"],
   "godot_procs": g31["godot_procs"], "godot_scripts": g31["godot_scripts"]},
 "guarda_v32_snapshot": {"exit": r32.returncode,
   "trio_fechou_por_hash": g32["trio_fechou_por_hash"],
   "godot_procs": g32["godot_procs"],
   "motivos_bloqueio": g32["motivos_bloqueio"]},
 "teste_guarda_todos_como_esperado": teste["todos_como_esperado"],
 "auditoria_erros": aud["erros"], "auditoria_avisos": aud["avisos"],
 "centros_indent": aud["centros_indent"],
 "dose0_identidade": aud["dose0_identidade"],
 "shader_v32_sha256": sha(BASE/"squeeze_v32.gdshader"),
 "receita_base_sha256": sha(BASE/"receita_base_v30.json"),
 "equivalencia_herdada_v30": {"diff_max_mm_dose1_body011": 0.00038,
   "diff_max_mm_grade_aleatoria": 0.00045,
   "nota": "herdada v30/v31, NAO remedida; sintaxe Godot devendo"},
 "max_local_provisorio_herdado_v30": {"dose1": 9.69, "dose0.5": 4.85,
   "nota": "provisorio eixo v29; dose/Q18/tdose nao decididos"},
 "compilou_no_godot": False, "renderizou": False}
contrato = {
 "clausula": CLAUSULA,
 "condicao_para_compilar_renderizar": [
   "scripts/checar_liberacao_v32.py exit 0 (trio fechado por hash "
   "ENDURECIDO: relatorio>=200B + DONE/checkpoint + manifesto linha a "
   "linha incluindo relatorio + zero Godot /proc case-insensitive + "
   "shader/receita hash esperado)",
   "ANTI-TOCTOU: re-rodar a guarda v32 imediatamente antes de CADA "
   "chamada Godot; exit0 de snapshot antigo nao autoriza",
   "re-medir indent contra palma/dedos reais no frame H16 antes de "
   "empilhar qualquer GLB/decurl do trio",
   "um Godot/projeto via /proc, nunca pkill amplo; nao competir com "
   "perna/bracos/maos/rosto/circulo"],
 "sequencia_futura": [
   "clonar proj base do trio fechado p/ scratch da frente de render",
   "copiar squeeze_v32.gdshader (d9a60262), SOMENTE body.011, frame "
   "posado titjob_OH via MODEL_MATRIX",
   "reimport/mtime: .scn importado > GLB/shader ou --import --quit",
   "compilar dose 0/0.5/1.0 (comparacao, dose NAO decidida), grep "
   "SCRIPT ERROR/shader error; erro = parar e relatar",
   "render SEM ROUPA hide so dress_001*+panties_001*; body_010* "
   "visivel normativo (sem ele so DIAG rotulado)",
   "frontal mesma pose/enquadramento V30 + perfil; folha V30 lado a "
   "lado ou declarar sem equivalente direto",
   "julgamento visual manual apos olhar; max_local remedido frame real",
   "sem integracao/commit/push; H16 perfeito disp0 nao iterar; tL "
   "rejeitado; vestido ok; Lucas/PC/S25 portao final"],
 "estado_agora": {"liberado": g32["liberado_compilar_renderizar"],
   "guarda_v31_exit": r31.returncode, "guarda_v32_exit": r32.returncode,
   "godot_procs": g32["godot_procs"]}}
(BASE/"out/metricas_v32.json").write_text(
    json.dumps(metricas, indent=1, ensure_ascii=False)+"\n")
(BASE/"out/contrato_render_v32.json").write_text(
    json.dumps(contrato, indent=1, ensure_ascii=False)+"\n")
print("preparo v32 ok; guarda v31 exit", r31.returncode,
      "v32 exit", r32.returncode, "godot", g32["godot_procs"])
