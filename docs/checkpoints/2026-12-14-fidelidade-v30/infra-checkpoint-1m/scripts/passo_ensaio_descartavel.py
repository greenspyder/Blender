#!/usr/bin/env python3
"""Etapa 04 (1m): ENSAIO descartavel focado nos NAO-PROVADOS da 1l, folha
SIMULADA = recomendados da 1l. Nao e decisao, nao integra: repo git
local so em tmp removido (sem push/fetch/clone/remote), montagem do
pacote+gerador/verificador so no descartavel (biblioteca/verificador
nao copiados/forkados para frente nem repo real), frentes vivas
intocadas, sem Godot/render. Prova: (a) nascimento da 1a frente
pos-troca com PYTHONPATH=<repo>/tools (marcador v3, --estrito, plan);
(b) sombreamento PYTHONPATH nos dois sentidos: primeiro caminho vence
silencioso em -m, deteccao por __file__/find_spec, e script direto
(repo/tools/gerar_frente.py) ancora sys.path[0] no destino mesmo com
PYTHONPATH velho na frente; (c) modelo de filtros de export
(include/exclude fnmatch x .gdignore) - SIMULACAO, nao prova PCK real;
(d) rollback revert e volta do PYTHONPATH scratch."""
import fnmatch, hashlib, importlib.util, json, os, shutil, subprocess, sys, tempfile, time
sys.dont_write_bytecode = True
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
I = RAIZ / "infra-checkpoint-inventario-v3-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
G = RAIZ / "infra-checkpoint-identidade-origem-2026-12-14"
INV = H / "pacote-simulado/PACOTE_DESTINO.json"
SNIP = H / "pacote-simulado/SNIPPET_GITIGNORE.txt"
VER = I / "scripts/verificar_inventario.py"
GER = G / "scripts/gerar_frente_v3.py"
SCRATCH_PP = str(RAIZ / "infra-checkpoint-frentes-2026-12-14")
INV_SHA = "b66a8b67ae089ccb0dd6d920142c33e60d05bd09eb9f04fc0ce2293ad41d46c2"
FOLHA = {
 "estado": "SIMULADA_NAO_DECISAO",
 "D1_repo": "(a) repo do jogo [simulado: repo git descartavel em tmp]",
 "D2_branch": "(b) branch nova so p/ infra [simulado: branch ensaio-1m no tmp]",
 "D3_executor": "(b) agente infra dedicado, janela exclusiva [simulado: esta etapa]",
 "D4_push": "(a) commit local, push depois [simulado: sem remote, push impossivel]",
 "D5_pythonpath": "(a) <repo>/tools no mesmo movimento [simulado: nascimento+sombreamento]",
 "D6_gdignore_export": "(a) .gdignore vazio + conferir export [simulado: modelo fnmatch; PCK real NAO provado]",
 "D7_gerador_verificador": "(a) tools/gerar_frente.py + tools/verificar_inventario.py fora do pacote",
 "decidido_por": "NINGUEM - simulacao 1m", "data": None,
 "baseline_pre": "1l (dirs 799, adocao 43, marcador v3 2/2 desde 1k)"}
spec = importlib.util.spec_from_file_location("verificar_inventario_1i", VER)
mod = importlib.util.module_from_spec(spec); spec.loader.exec_module(mod)
verificar = mod.verificar
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def montar(repo):
 inv = json.loads(INV.read_text())
 for i in inv["itens"]:
  if i["tipo"] == "snippet": continue
  d = repo / i["destino"]; d.parent.mkdir(parents=True, exist_ok=True)
  shutil.copyfile(RAIZ / i["fonte"], d)
 (repo / ".gitignore").write_bytes(b"# base descartavel 1m\n" + SNIP.read_bytes())
 shutil.copyfile(GER, repo / "tools/gerar_frente.py")
 shutil.copyfile(VER, repo / "tools/verificar_inventario.py")
 return repo
def git(repo, *args):
 r = subprocess.run(["git", "-C", str(repo), "-c", "user.name=ensaio-1m",
  "-c", "user.email=ensaio-1m@descartavel.invalid", *args],
  capture_output=True, text=True)
 if r.returncode != 0: raise RuntimeError(f"git {args}: {r.stdout} {r.stderr}")
 return r
def run_pp(pp, argv, cwd=None):
 env = dict(os.environ, PYTHONPATH=pp, PYTHONDONTWRITEBYTECODE="1")
 return subprocess.run(argv, capture_output=True, text=True, env=env, cwd=cwd)
PROBE = ("import checkpoint_frentes.ckpt as c, importlib.util, sys, json;"
 "print(json.dumps({'file': c.__file__,"
 " 'spec': importlib.util.find_spec('checkpoint_frentes').origin,"
 " 'path0': sys.path[0]}))")
def probe(pp, cwd):
 r = run_pp(pp, [sys.executable, "-c", PROBE], cwd=cwd)
 try: return r.returncode, json.loads(r.stdout.strip().splitlines()[-1])
 except Exception: return r.returncode, {"erro": (r.stdout + r.stderr)[:500]}
def main():
 t0 = time.time(); casos = []
 def caso(nome, passou, detalhe=""):
  casos.append({"caso": nome, "passou": bool(passou), "detalhe": str(detalhe)[:2000]})
  print(("PASS" if passou else "FAIL"), nome, str(detalhe)[:300])
 tmp = tempfile.mkdtemp(prefix="ensaio1m-")
 export_modelo = {}
 try:
  caso("folha_simulada_completa_nao_decisao",
       FOLHA["estado"] == "SIMULADA_NAO_DECISAO"
       and FOLHA["decidido_por"].startswith("NINGUEM")
       and all(FOLHA[k] for k in FOLHA if k.startswith("D")), FOLHA["estado"])
  caso("inventario_sha_autenticidade", sha(INV) == INV_SHA, sha(INV))
  rel = verificar(INV, RAIZ, modo="fontes")
  caso("fontes_reais_13_13", rel["ok"] and rel.get("conferidos") == 13,
       rel.get("conferidos"))
  repo = Path(tmp) / "repo"; repo.mkdir()
  git(repo, "init", "-q", "-b", "ensaio-1m")
  (repo / "project.godot").write_text("; descartavel 1m - nao e o projeto real\n")
  (repo / ".gitignore").write_text("# base descartavel 1m\n")
  git(repo, "add", "project.godot", ".gitignore")
  git(repo, "commit", "-q", "-m", "base descartavel 1m")
  montar(repo)
  rel = verificar(INV, repo, gitignore=repo / ".gitignore", snippet_arquivo=SNIP)
  caso("inventario_x_disco_ok", rel["ok"],
       sorted({p["codigo"] for p in rel["problemas"] if not p.get("aviso")}))
  tools_pp = str(repo / "tools")
  # (a) nascimento pos-troca: gerador do destino, PYTHONPATH do destino
  scratch_tmp = Path(tmp) / "scratch"; scratch_tmp.mkdir()
  destino = scratch_tmp / "frente-pos-troca-1m"
  r = run_pp(tools_pp, [sys.executable, str(repo / "tools/gerar_frente.py"),
   "--nome", "frente-pos-troca-1m", "--tipo", "infra",
   "--objetivo", "frente descartavel nascimento pos-troca 1m",
   "--destino", str(destino), "--raiz", str(scratch_tmp)], cwd=tmp)
  caso("nascimento_pos_troca_exit0", r.returncode == 0,
       f"exit={r.returncode} {r.stdout[-300:]} {r.stderr[:200]}")
  brief = json.loads((destino / "BRIEF.json").read_text()) if destino.exists() else {}
  caso("nascimento_marcador_v3",
       str(brief.get("gerador", "")).startswith("gerar_frente/3"),
       brief.get("gerador"))
  r = run_pp(tools_pp, [sys.executable, str(repo / "tools/gerar_frente.py"),
   "--validar", str(destino), "--estrito"], cwd=tmp)
  try: v = json.loads(r.stdout)
  except Exception: v = {}
  caso("nascimento_validar_estrito_ok",
       r.returncode == 0 and v.get("ok") is True and not v.get("avisos"),
       f"exit={r.returncode} ok={v.get('ok')} avisos={v.get('avisos')}")
  r = run_pp(tools_pp, [sys.executable, "-m", "checkpoint_frentes",
   "plan", "--json", str(destino)], cwd=tmp)
  caso("nascimento_plan_pythonpath_destino",
       r.returncode == 0 and len(r.stdout) > 2,
       f"exit={r.returncode} bytes={len(r.stdout)} {r.stderr[:200]}")
  # (b) sombreamento: ordem do PYTHONPATH decide, silencioso
  rc, p_velho = probe(SCRATCH_PP + os.pathsep + tools_pp, tmp)
  caso("sombra_scratch_primeiro_vence_silencioso",
       rc == 0 and p_velho.get("file", "").startswith(SCRATCH_PP),
       p_velho.get("file"))
  rc, p_novo = probe(tools_pp + os.pathsep + SCRATCH_PP, tmp)
  caso("sombra_destino_primeiro_vence",
       rc == 0 and p_novo.get("file", "").startswith(tools_pp),
       p_novo.get("file"))
  # deteccao: origem esperada != origem real quando ordem errada
  caso("sombra_detectavel_por_origem",
       bool(p_velho.get("spec")) and not p_velho["spec"].startswith(tools_pp)
       and bool(p_novo.get("spec")) and p_novo["spec"].startswith(tools_pp),
       f"velho={p_velho.get('spec')} novo={p_novo.get('spec')}")
  # script direto ancora sys.path[0]=tools/ mesmo com PYTHONPATH velho
  (repo / "tools/probe_1m.py").write_text(
   "import checkpoint_frentes.ckpt as c, sys, json\n"
   "print(json.dumps({'file': c.__file__, 'path0': sys.path[0]}))\n")
  r = run_pp(SCRATCH_PP, [sys.executable, str(repo / "tools/probe_1m.py")], cwd=tmp)
  try: p_script = json.loads(r.stdout.strip().splitlines()[-1])
  except Exception: p_script = {"erro": (r.stdout + r.stderr)[:500]}
  caso("script_direto_ancora_destino",
       r.returncode == 0 and p_script.get("file", "").startswith(tools_pp),
       p_script)
  (repo / "tools/probe_1m.py").unlink()
  # (c) modelo de filtros de export (fnmatch; NAO e o Godot)
  inv = json.loads(INV.read_text())
  arquivos = sorted([i["destino"] for i in inv["itens"] if i["tipo"] != "snippet"]
                    + ["tools/gerar_frente.py", "tools/verificar_inventario.py"])
  def casa(padroes, caminho):
   return any(fnmatch.fnmatch(caminho, p) or fnmatch.fnmatch(Path(caminho).name, p)
              for p in padroes)
  cenarios = {
   "include_*.json": [a for a in arquivos if casa(["*.json"], a)],
   "include_*.py": [a for a in arquivos if casa(["*.py"], a)],
   "include_*.txt": [a for a in arquivos if casa(["*.txt"], a)],
   "exclude_tools/*": [a for a in arquivos if casa(["tools/*"], a)],
   "sob_gdignore": [a for a in arquivos
                    if a.startswith("tools/checkpoint_frentes/")],
   "soltos_fora_gdignore": [a for a in arquivos
                            if a.startswith("tools/")
                            and not a.startswith("tools/checkpoint_frentes/")],
  }
  export_modelo = {"arquivos_tools": arquivos, "cenarios_fnmatch": cenarios,
   "nota": "modelo fnmatch de include/exclude; interacao real .gdignore x "
           "include_filter e PCK so se prova exportando no repo real (D6)"}
  caso("export_modelo_include_json_alcanca_origem",
       "tools/checkpoint_frentes/ORIGEM.json" in cenarios["include_*.json"],
       cenarios["include_*.json"])
  caso("export_modelo_soltos_fora_do_gdignore",
       cenarios["soltos_fora_gdignore"] == ["tools/gerar_frente.py",
                                            "tools/verificar_inventario.py"],
       cenarios["soltos_fora_gdignore"])
  caso("export_modelo_exclude_tools_cobre_tudo",
       cenarios["exclude_tools/*"] == arquivos,
       f"{len(cenarios['exclude_tools/*'])}/{len(arquivos)}")
  caso("gdignore_vazio_presente",
       (repo / "tools/checkpoint_frentes/.gdignore").stat().st_size == 0, "0 B")
  # (d) commit unico + rollback revert + volta PYTHONPATH scratch
  for pc in repo.rglob("__pycache__"): shutil.rmtree(pc, ignore_errors=True)
  status = sorted(git(repo, "status", "--porcelain").stdout.splitlines())
  caso("status_porcelain_exato", status == sorted([" M .gitignore", "?? tools/"]),
       status)
  git(repo, "add", "tools", ".gitignore")
  staged = sorted(git(repo, "diff", "--cached", "--name-only").stdout.split())
  caso("staged_15_arquivos", len(staged) == 15, f"{len(staged)} arquivos")
  git(repo, "commit", "-q", "-m", "tools/checkpoint_frentes (ensaio 1m descartavel)")
  caso("commit_unico_limpo",
       git(repo, "status", "--porcelain").stdout.strip() == "", "limpo")
  git(repo, "revert", "--no-edit", "HEAD")
  arvore = git(repo, "ls-tree", "-r", "--name-only", "HEAD").stdout.split()
  caso("rollback_revert_remove_destino",
       "tools/checkpoint_frentes/ckpt.py" not in arvore
       and "tools/gerar_frente.py" not in arvore
       and git(repo, "status", "--porcelain").stdout.strip() == "",
       arvore)
  hist = git(repo, "log", "--oneline").stdout.strip().splitlines()
  caso("historico_preservado_3_commits", len(hist) == 3, hist)
  r = run_pp(SCRATCH_PP, [sys.executable, "-m", "checkpoint_frentes",
   "plan", "--json", str(BASE)], cwd=tmp)
  caso("plan_volta_pythonpath_scratch", r.returncode == 0, f"exit={r.returncode}")
 finally:
  shutil.rmtree(tmp, ignore_errors=True)
 removido = not Path(tmp).exists()
 out = {"folha_simulada": FOLHA, "casos": casos, "total": len(casos),
  "passaram": sum(c["passou"] for c in casos),
  "export_modelo": export_modelo,
  "descartavel_removido": removido, "tmp": tmp,
  "duracao_s": round(time.time() - t0, 3),
  "nao_provado": ["export/PCK Godot real e .gdignore no editor (D6 conferencia real; modelo fnmatch nao substitui)",
   "repo/branch/push reais (D1/D2/D4 simulados, sem remote)",
   "texto do kit do coordenador trocado de fato (D5: ensaio prova mecanismo, nao o texto colado)",
   "varredura pos-integracao contra baseline 1l/1m"],
  "nota": "ensaio so em descartavel removido; nada integrado; folha simulada nao e decisao"}
 (BASE / "resultados").mkdir(exist_ok=True)
 (BASE / "resultados/ensaio_descartavel.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print(out["passaram"], "/", out["total"], "removido", removido)
 if out["passaram"] != out["total"] or not removido: sys.exit(1)
if __name__ == "__main__": main()
