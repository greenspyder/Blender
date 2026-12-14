#!/usr/bin/env python3
"""04_testes: mecanica do executor guardado, offline e barata (nice 19).

Nenhum job confirmatorio, nenhum comparador real, nenhum Godot: guarda por
injecao deterministica, stub em namespace/diretorio de teste, retomada por
cache, substituicao de invalido, recusas. Pipeline real ja foi provado no
piloto 3c (18 jobs, excluidos); aqui prova-se a guarda/mecanica nova da 3d.
"""
import json, os, shutil, subprocess, sys
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
sys.path.insert(0, str(BASE / "executor"))
sys.path.insert(0, str(SCRATCH / "infra-folha-veredito-id-3c-2026-12-14/biblioteca"))
import executar_c2_guardado as ex
import kit_folha_id as kit

checks = {}
def reg(nome, ok): checks[nome] = bool(ok)

# guarda: livre so com 0 Godot e load baixo; sem polling por construcao
reg("guarda_livre", ex.snapshot_guarda(0, 0.5)["livre"])
reg("guarda_godot_recusa", not ex.snapshot_guarda(3, 0.5)["livre"])
reg("guarda_load_recusa", not ex.snapshot_guarda(0, 99.0)["livre"])
src = (BASE / "executor/executar_c2_guardado.py").read_text()
reg("sem_polling_no_codigo", "sleep(" not in src and "while True" not in
    src.split("def snapshot_guarda")[1].split("def ")[0])

# plano/estrutura/hashes conferem sem executar job
plano = json.loads((ex.B3C / "out/plano_c2.json").read_text())
est = ex.conferir_plano(plano)
reg("plano_180_estrutura", est["jobs"] == 180 and est["n_por_estrato"] == 30)
reg("hash_plano", ex.sha(ex.B3C / "out/plano_c2.json") == ex.HASH_PLANO)
reg("hash_biblioteca", ex.sha(ex.B3C / "biblioteca/kit_folha_id.py") == ex.HASH_BIB)

# CLI recusa sem janela (injecao), exit 3, e nao cria saida confirmatoria
r = subprocess.run([sys.executable, str(BASE / "executor/executar_c2_guardado.py"),
                    "--simular-godot", "5", "--simular-load1", "0.5",
                    "--saida", str(BASE / "resultados/c2_confirmatorio")],
                   capture_output=True, text=True)
reg("cli_recusa_sem_janela_exit3", r.returncode == 3 and "recusado" in r.stdout)
reg("cli_recusa_nao_cria_saida",
    not (BASE / "resultados/c2_confirmatorio").exists())
r = subprocess.run([sys.executable, str(BASE / "executor/executar_c2_guardado.py"),
                    "--passe-id-checklist", "--simular-godot", "5"],
                   capture_output=True, text=True)
reg("passe_id_recusa_sem_janela", r.returncode == 3)
r = subprocess.run([sys.executable, str(BASE / "executor/executar_c2_guardado.py"),
                    "--passe-id-checklist", "--simular-godot", "0",
                    "--simular-load1", "0.5"], capture_output=True, text=True)
reg("passe_id_checklist_janela_livre",
    r.returncode == 0 and "body_010" in r.stdout)
r = subprocess.run([sys.executable, str(BASE / "executor/executar_c2_guardado.py"),
                    "--stub", "--saida",
                    str(BASE / "resultados/c2_confirmatorio")],
                   capture_output=True, text=True)
reg("stub_recusa_dir_confirmatorio", r.returncode == 2)
r = subprocess.run([sys.executable, str(BASE / "executor/executar_c2_guardado.py"),
                    "--limite", "2", "--simular-godot", "0",
                    "--simular-load1", "0.5"], capture_output=True, text=True)
reg("confirmatorio_recusa_limite", r.returncode == 2)

# stub: interrupcao simulada por limite + retomada por cache, sem duplicar
teste = BASE / "resultados/stub_teste"
shutil.rmtree(teste, ignore_errors=True)
jobs_stub = [dict(j, chave=j["chave"].replace(ex.SEED_CONFIRMATORIO,
                                              "c2-3d-stub-v1"),
                  seed="c2-3d-stub-v1") for j in plano["jobs"][:12]]
f1, _, n1 = ex.rodar(jobs_stub, teste, ex.executar_job_stub,
                     limite=5, rotulo="stub")
f2, _, n2 = ex.rodar(jobs_stub, teste, ex.executar_job_stub, rotulo="stub")
f3, _, n3 = ex.rodar(jobs_stub, teste, ex.executar_job_stub, rotulo="stub")
reg("stub_limite_e_retomada", (len(f1), n1, len(f2), n2) == (5, 5, 12, 7))
reg("stub_retomada_repetida_noop", len(f3) == 12 and n3 == 0)
reg("stub_sem_chave_confirmatoria",
    all(ex.SEED_CONFIRMATORIO not in j["chave"] for j in f2))

# invalido: crash uma vez substitui e conta; desfecho nunca substitui
alvo = jobs_stub[0]["chave"]
teste2 = BASE / "resultados/stub_invalido"
shutil.rmtree(teste2, ignore_errors=True)
estado = {"falhou": False}
def fn_flaky(job):
    if job["chave"] == alvo and not estado["falhou"]:
        estado["falhou"] = True
        raise RuntimeError("crash simulado")
    return ex.executar_job_stub(job)
f, inv, _ = ex.rodar(jobs_stub[:3], teste2, fn_flaky, rotulo="stub")
reg("invalido_substitui_e_conta",
    len(f) == 3 and len(inv) == 1 and f[0]["substituicoes"] == 1)

# analise congelada continua recusando declarar sem dados (limiar None)
reg("analise_sem_dados_sem_limiar",
    kit.analisar_c2([])["limiar_confiavel_herdado"] is None)
# controle positivo de adocao: exemplo 3b estrito ok pela biblioteca 3c
exemplo = json.loads((SCRATCH / "infra-folha-veredito-id-3b-2026-12-14"
                      "/out/manifesto_exemplo.json").read_text())
try:
    kit.validar_manifesto(exemplo, estrito=True); reg("exemplo_3b_estrito_ok", True)
except ValueError:
    reg("exemplo_3b_estrito_ok", False)

out = {"checks": checks, "todos_passam": all(checks.values()),
       "nota": "stub/mecanica apenas; nenhum job confirmatorio executado; "
               "C2 180 e passe ID real pendentes de janela exclusiva"}
(BASE / "resultados/testes.json").write_text(
    json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print("testes", sum(checks.values()), "/", len(checks))
if not out["todos_passam"]:
    raise SystemExit(1)
