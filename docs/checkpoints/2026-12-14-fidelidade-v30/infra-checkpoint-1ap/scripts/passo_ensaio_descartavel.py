#!/usr/bin/env python3
"""Etapa 04 (1ap): ENSAIO descartavel LEVE de deriva desde a 1ao, folha
SIMULADA = recomendados da 1ao (nao e decisao, nao integra). Sem montar/
copiar/forkar biblioteca nem verificador: verificador importado por
spec somente leitura, gerador chamado pelo caminho, biblioteca unica
via PYTHONPATH scratch atual. Prova que nada derivou desde a 1ao:
fontes do pacote 13/13, nascimento atual v3/--estrito, plan
deterministico 2x, origem importada = scratch. Nao reprova o que a
1m ja provou 22/22, a 1n/1o/1p/1q/1r/1s/1t/1u/1v/1w/1x/1y/1z/1aa/1ab/1ac/1ad/1ae/1ag/1ah/1ai/1ak/1am/1an/1ao 10/10 cada (pos-troca/sombreamento/fnmatch/rollback) nem o
nao-provado (export/PCK real D6, repo/push reais, texto do kit)."""
import hashlib, importlib.util, json, os, shutil, subprocess, sys, tempfile, time
sys.dont_write_bytecode = True
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
INV = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14/pacote-simulado/PACOTE_DESTINO.json"
VER = RAIZ / "infra-checkpoint-inventario-v3-2026-12-14/scripts/verificar_inventario.py"
GER = RAIZ / "infra-checkpoint-identidade-origem-2026-12-14/scripts/gerar_frente_v3.py"
PP = str(RAIZ / "infra-checkpoint-frentes-2026-12-14")
INV_SHA = "b66a8b67ae089ccb0dd6d920142c33e60d05bd09eb9f04fc0ce2293ad41d46c2"
FOLHA = {"estado": "SIMULADA_NAO_DECISAO", "decidido_por": "NINGUEM - simulacao 1ap",
 "D1_repo": "(a) repo do jogo se D6 ok", "D2_branch": "(b) branch nova infra",
 "D3_executor": "(b) agente infra dedicado janela exclusiva",
 "D4_push": "(a) commit local, push apos varredura pos-integracao",
 "D5_pythonpath": "(a) <repo>/tools mesmo movimento, nunca dois vivos + origem",
 "D6_gdignore_export": "(a) .gdignore vazio + conferir PCK; (c) exclude tools/* so se vazar",
 "D7_gerador_verificador": "(a) tools/gerar_frente.py + tools/verificar_inventario.py",
 "baseline_pre": "1ao (dirs 945, adocao 188, validador 187/188, marcador v3 7/7 desde 1an, 157/158 janelas)"}
spec = importlib.util.spec_from_file_location("verificar_inventario_1i", VER)
mod = importlib.util.module_from_spec(spec); spec.loader.exec_module(mod)
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def run(argv, cwd=None):
 env = dict(os.environ, PYTHONPATH=PP, PYTHONDONTWRITEBYTECODE="1")
 return subprocess.run(argv, capture_output=True, text=True, env=env, cwd=cwd)
def main():
 t0 = time.time(); casos = []
 def caso(nome, passou, detalhe=""):
  casos.append({"caso": nome, "passou": bool(passou), "detalhe": str(detalhe)[:2000]})
  print(("PASS" if passou else "FAIL"), nome, str(detalhe)[:300])
 tmp = tempfile.mkdtemp(prefix="ensaio1ap-")
 try:
  caso("folha_simulada_completa_nao_decisao",
       FOLHA["estado"] == "SIMULADA_NAO_DECISAO"
       and FOLHA["decidido_por"].startswith("NINGUEM")
       and all(FOLHA[k] for k in FOLHA if k.startswith("D")), FOLHA["estado"])
  caso("inventario_sha_autenticidade_sem_deriva", sha(INV) == INV_SHA, sha(INV))
  rel = mod.verificar(INV, RAIZ, modo="fontes")
  caso("fontes_reais_13_13_sem_deriva", rel["ok"] and rel.get("conferidos") == 13,
       rel.get("conferidos"))
  # nascimento atual (PYTHONPATH scratch) em descartavel
  scratch_tmp = Path(tmp) / "scratch"; scratch_tmp.mkdir()
  destino = scratch_tmp / "frente-descartavel-1ap"
  r = run([sys.executable, str(GER), "--nome", "frente-descartavel-1ap",
   "--tipo", "infra", "--objetivo", "frente descartavel deriva 1ap",
   "--destino", str(destino), "--raiz", str(scratch_tmp)], cwd=tmp)
  caso("nascimento_atual_exit0", r.returncode == 0,
       f"exit={r.returncode} {r.stdout[-300:]} {r.stderr[:200]}")
  brief = json.loads((destino / "BRIEF.json").read_text()) if destino.exists() else {}
  caso("nascimento_marcador_v3",
       str(brief.get("gerador", "")).startswith("gerar_frente/3"), brief.get("gerador"))
  caso("nascimento_sem_fork_biblioteca",
       not (destino / "checkpoint_frentes").exists(), "sem checkpoint_frentes/ na frente")
  r = run([sys.executable, str(GER), "--validar", str(destino), "--estrito"], cwd=tmp)
  try: v = json.loads(r.stdout)
  except Exception: v = {}
  caso("nascimento_validar_estrito_ok",
       r.returncode == 0 and v.get("ok") is True and not v.get("avisos"),
       f"exit={r.returncode} ok={v.get('ok')} avisos={v.get('avisos')}")
  plans = []
  for _ in range(2):
   r = run([sys.executable, "-m", "checkpoint_frentes", "plan", "--json", str(destino)], cwd=tmp)
   plans.append((r.returncode, r.stdout))
  caso("plan_exit0_deterministico_2x",
       plans[0][0] == 0 and plans[0] == plans[1], f"exit={plans[0][0]} bytes={len(plans[0][1])}")
  probe = ("import checkpoint_frentes.ckpt as c, importlib.util, json;"
   "print(json.dumps({'file': c.__file__,"
   " 'spec': importlib.util.find_spec('checkpoint_frentes').origin}))")
  r = run([sys.executable, "-c", probe], cwd=tmp)
  try: origem = json.loads(r.stdout.strip().splitlines()[-1])
  except Exception: origem = {}
  caso("origem_importada_e_scratch_atual",
       str(origem.get("file", "")).startswith(PP), origem.get("file"))
 finally:
  shutil.rmtree(tmp, ignore_errors=True)
 caso("tmp_removido", not Path(tmp).exists(), tmp)
 ok = sum(c["passou"] for c in casos)
 out = {"folha": FOLHA, "casos": casos, "ok": ok, "total": len(casos),
  "duracao_s": round(time.time() - t0, 3),
  "nao_provado": ["export/PCK real Godot e .gdignore no editor (D6)",
   "repo/branch/push reais (D1/D2/D4)", "troca do texto do kit (D5 texto)",
   "varredura pos-integracao"],
  "herdado_1m_22_22_e_1n_1o_1p_1q_1r_1s_1t_1u_1v_1w_1x_1y_1z_1aa_1ab_1ac_1ad_1ae_1ag_1ah_1ai_1ak_1am_1an_1ao_10_10": "nascimento pos-troca, sombreamento PYTHONPATH dois sentidos, script direto ancora sys.path[0], fnmatch export, commit unico, rollback revert",
  "nota": "biblioteca/verificador nao copiados/forkados/montados; tmp removido"}
 (BASE / "resultados").mkdir(exist_ok=True)
 (BASE / "resultados/ensaio_descartavel.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print(f"ensaio {ok}/{len(casos)}")
 if ok != len(casos): sys.exit(1)
if __name__ == "__main__": main()
