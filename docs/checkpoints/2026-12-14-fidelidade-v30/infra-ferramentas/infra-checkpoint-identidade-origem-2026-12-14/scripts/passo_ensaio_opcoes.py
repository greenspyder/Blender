#!/usr/bin/env python3
"""Etapa 03: ensaio descartavel das 3 opcoes de identidade de origem.
(a) BRIEF/front em tools/  (b) modo origem puro (flag sem artefato,
simulado aqui, NAO implementado no v3)  (c) ORIGEM.json no pacote lido
pelo validador v3. Tudo em tmp_opcoes/ dentro desta frente, removido ao
fim e conferido ausente: a biblioteca nao fica copiada/forkada aqui.
Pacote base = 1b pacote/tools (11 arquivos, hashes da etapa 01)."""
import hashlib, importlib.util, json, os, shutil, subprocess, sys, time
sys.dont_write_bytecode = True
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
R = BASE.parent
BIB = R / "infra-checkpoint-frentes-2026-12-14"
PACOTE = R / "infra-checkpoint-integracao-2026-12-14/pacote/tools"
TMP = BASE / "tmp_opcoes"
BIB_ID = "infra-checkpoint-frentes-2026-12-14"
CKPT_SHA = "6b59a953b8b4ab4acb5661ee4f550223ab7d2860c530fcd29e21687833b51726"

def carrega(nome, caminho):
    sm = importlib.util.spec_from_file_location(nome, caminho)
    mod = importlib.util.module_from_spec(sm); sm.loader.exec_module(mod)
    return mod
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def monta_tools(destino, com_origem=False, com_brief_front=False, mod=None):
    tools = destino / "tools"
    shutil.copytree(PACOTE, tools)
    if com_origem:
        shutil.copyfile(BASE/"pacote-simulado/ORIGEM.json",
                        tools/"checkpoint_frentes/ORIGEM.json")
    if com_brief_front:
        brief, spec = mod.montar(BIB_ID, "infra",
                                 "biblioteca checkpoint (origem simulada)")
        (tools/"BRIEF.json").write_text(json.dumps(
            brief, indent=1, ensure_ascii=False, sort_keys=True) + "\n")
        (tools/"front.json").write_text(json.dumps(
            spec, indent=1, ensure_ascii=False, sort_keys=True) + "\n")
    return tools
def frente_comum(destino, mod, com_copia=False, com_origem_solto=False,
                 com_symlink_para=None):
    brief, spec = mod.montar("frente-sintetica-ensaio", "infra",
                             "frente comum do ensaio")
    destino.mkdir(parents=True)
    (destino/"BRIEF.json").write_text(json.dumps(
        brief, indent=1, ensure_ascii=False, sort_keys=True) + "\n")
    (destino/"front.json").write_text(json.dumps(
        spec, indent=1, ensure_ascii=False, sort_keys=True) + "\n")
    if com_copia or com_origem_solto or com_symlink_para:
        (destino/"checkpoint_frentes").mkdir()
    if com_copia:
        shutil.copyfile(BIB/"checkpoint_frentes/ckpt.py",
                        destino/"checkpoint_frentes/ckpt.py")
    if com_origem_solto:
        shutil.copyfile(BASE/"pacote-simulado/ORIGEM.json",
                        destino/"checkpoint_frentes/ORIGEM.json")
    if com_symlink_para:
        os.symlink(com_symlink_para, destino/"checkpoint_frentes/ckpt.py")
    return destino
def modo_origem_puro(d, origem):
    """Opcao (b) simulada: flag + caminho declarado + hash, sem artefato
    e sem front. E o desenho rejeitado; aqui so para medir o risco."""
    ckpt = Path(d)/"checkpoint_frentes/ckpt.py"
    ok = (Path(d).resolve() == Path(origem).resolve() and ckpt.exists()
          and sha(ckpt) == CKPT_SHA)
    return {"ok": ok, "biblioteca_origem": ok, "problemas": [] if ok else ["divergente"]}
def caso(casos, opcao, nome, obtido, esperado_ok, esperado_origem=None,
         trecho=None, nota=None):
    probs = obtido.get("problemas", [])
    ok = obtido.get("ok") == esperado_ok
    if esperado_origem is not None:
        ok = ok and obtido.get("biblioteca_origem") == esperado_origem
    if trecho:
        ok = ok and any(trecho in p for p in probs)
    c = {"opcao": opcao, "caso": nome, "passou": bool(ok),
         "ok": obtido.get("ok"),
         "biblioteca_origem": obtido.get("biblioteca_origem"),
         "identidade_origem": obtido.get("identidade_origem"),
         "formato_brief": obtido.get("formato_brief"),
         "problemas": probs, "avisos": obtido.get("avisos", [])}
    if nota: c["nota"] = nota
    casos.append(c); return c

def main():
    t0 = time.time()
    v2 = carrega("gerar_frente_v2",
                 R/"infra-checkpoint-brief-schema-2026-12-14/scripts/gerar_frente.py")
    v3 = carrega("gerar_frente_v3", BASE/"scripts/gerar_frente_v3.py")
    if TMP.exists(): shutil.rmtree(TMP)
    TMP.mkdir(); casos = []
    try:
        # ---- (a) BRIEF/front em tools/ (provado na 1f; custo medido aqui)
        tools_a = monta_tools(TMP/"repo_a", com_brief_front=True, mod=v2)
        caso(casos, "a", "destino_a_brief_front_em_tools",
             v3.validar(tools_a, origem=str(tools_a)), True, True)
        spec_a = json.loads((tools_a/"front.json").read_text())
        entradas = [i for s in spec_a["steps"] for i in s["inputs"]]
        ausentes = [i for i in entradas if not (tools_a/i).exists()]
        caso(casos, "a", "destino_a_etapas_falsas_em_tools",
             {"ok": len(ausentes) > 0, "problemas": []}, True,
             nota=f"front em tools declara {len(spec_a['steps'])} etapas de "
                  f"frente infra; {len(ausentes)}/{len(entradas)} entradas "
                  f"declaradas nao existem em tools/ ({sorted(set(ausentes))}); "
                  "tools/ leria como frente executavel, nao como biblioteca")
        # ---- (b) modo origem puro: funciona, mas afrouxa
        tools_b = monta_tools(TMP/"repo_b")
        caso(casos, "b", "modo_puro_sem_artefato_reconhece",
             modo_origem_puro(tools_b, tools_b), True, True)
        f_copia_b = frente_comum(TMP/"frente_copia_b", v3, com_copia=True)
        caso(casos, "b", "modo_puro_copia_em_frente_passa_indevido",
             modo_origem_puro(f_copia_b, f_copia_b), True, True,
             nota="risco provado: se a flag vazar para o texto padrao ou a "
                  "origem for declarada errada, copia em frente comum vira "
                  "'origem' sem nenhum artefato no pacote para auditar")
        caso(casos, "b", "sem_modo_sem_artefato_falha_alto",
             v3.validar(tools_b, origem=str(tools_b)), False, False,
             "front.json ausente")
        # ---- (c) ORIGEM.json no pacote + validador v3 (recomendada)
        tools_c = monta_tools(TMP/"repo_c", com_origem=True)
        caso(casos, "c", "destino_c_pacote_com_origem",
             v3.validar(tools_c, origem=str(tools_c)), True, True)
        caso(casos, "c", "destino_c_v2_nao_reconhece",
             v2.validar(tools_c, origem=str(tools_c)), False, False,
             "front.json ausente",
             nota="validador precisa subir para v3 junto do pacote; v2 falha alto")
        caso(casos, "c", "destino_c_origem_velha_default",
             v3.validar(tools_c), False, False, "fork/copia")
        env = dict(os.environ, PYTHONPATH=str(BIB), PYTHONDONTWRITEBYTECODE="1")
        r = subprocess.run([sys.executable, str(BASE/"scripts/gerar_frente_v3.py"),
                            "--validar", str(tools_c), "--origem", str(tools_c)],
                           capture_output=True, text=True, env=env, timeout=120)
        cli = json.loads(r.stdout) if r.stdout.strip() else {"ok": False, "problemas": [r.stderr]}
        c = caso(casos, "c", "cli_v3_validar_destino_c", cli, True, True)
        c["exit"] = r.returncode; c["passou"] = c["passou"] and r.returncode == 0
        f_ok = frente_comum(TMP/"frente_ok", v3)
        env2 = dict(os.environ, PYTHONPATH=str(tools_c), PYTHONDONTWRITEBYTECODE="1")
        r2 = subprocess.run([sys.executable, "-m", "checkpoint_frentes",
                             "plan", str(f_ok)],
                            capture_output=True, text=True, env=env2, timeout=120)
        casos.append({"opcao": "c", "caso": "plan_importando_do_destino_c",
                      "passou": r2.returncode == 0, "exit": r2.returncode,
                      "stdout_trecho": r2.stdout.strip()[:300],
                      "stderr_trecho": r2.stderr.strip()[:300]})
        # ---- negativos/adulteracao da opcao (c): tudo falha alto
        def variante(nome, mexer):
            tools = monta_tools(TMP/nome, com_origem=True); mexer(tools)
            return v3.validar(tools, origem=str(tools))
        def adt_ckpt(tools):
            with open(tools/"checkpoint_frentes/ckpt.py", "ab") as f:
                f.write(b"\n# adulterado no ensaio\n")
        def reescreve_origem(tools, fn):
            p = tools/"checkpoint_frentes/ORIGEM.json"
            ident = json.loads(p.read_text()); fn(ident)
            p.write_text(json.dumps(ident, indent=1, sort_keys=True) + "\n")
        caso(casos, "c-neg", "ckpt_adulterado",
             variante("repo_adt_ckpt", adt_ckpt), False, False, "origem_divergente")
        caso(casos, "c-neg", "origem_hash_adulterado",
             variante("repo_adt_hash", lambda t: reescreve_origem(
                 t, lambda i: i.update(ckpt_sha256="0"*64))),
             False, False, "origem_divergente")
        def adt_ambos(tools):
            adt_ckpt(tools); h = sha(tools/"checkpoint_frentes/ckpt.py")
            reescreve_origem(tools, lambda i: (i.update(ckpt_sha256=h),
                             i["arquivos"].update(
                                 {"checkpoint_frentes/ckpt.py": h})))
        caso(casos, "c-neg", "ckpt_e_origem_adulterados_juntos_ancora_pega",
             variante("repo_adt_ambos", adt_ambos), False, False,
             "ancora do validador")
        caso(casos, "c-neg", "origem_front_id_trocado",
             variante("repo_adt_id", lambda t: reescreve_origem(
                 t, lambda i: i.update(front_id="frente-qualquer"))),
             False, False, "origem_divergente")
        caso(casos, "c-neg", "origem_schema_trocado",
             variante("repo_adt_schema", lambda t: reescreve_origem(
                 t, lambda i: i.update(schema="checkpoint-origem/99"))),
             False, False, "origem_divergente")
        caso(casos, "c-neg", "origem_removido",
             variante("repo_sem_origem", lambda t:
                      (t/"checkpoint_frentes/ORIGEM.json").unlink()),
             False, False, "front.json ausente")
        caso(casos, "c-neg", "origem_ilegivel",
             variante("repo_origem_ilegivel", lambda t:
                      (t/"checkpoint_frentes/ORIGEM.json").write_text("{quebrado")),
             False, False, "origem_divergente")
        def adt_main(tools):
            with open(tools/"checkpoint_frentes/__main__.py", "ab") as f:
                f.write(b"\n# adulterado no ensaio\n")
        caso(casos, "c-neg", "arquivo_do_pacote_adulterado_main",
             variante("repo_adt_main", adt_main), False, False,
             "__main__.py")
        caso(casos, "c-neg", "arquivo_do_pacote_removido",
             variante("repo_sem_readme", lambda t:
                      (t/"checkpoint_frentes/README.md").unlink()),
             False, False, "ausente")
        f_pacote = frente_comum(TMP/"frente_pacote_copiado", v3)
        shutil.copytree(tools_c/"checkpoint_frentes",
                        f_pacote/"checkpoint_frentes")
        caso(casos, "c-neg", "pacote_inteiro_copiado_para_frente",
             v3.validar(f_pacote, origem=str(tools_c)), False, False, "fork/copia")
        f_solto = frente_comum(TMP/"frente_origem_solto", v3,
                               com_origem_solto=True)
        caso(casos, "c-neg", "origem_solto_sem_biblioteca_em_frente",
             v3.validar(f_solto, origem=str(tools_c)), False, False,
             "identidade_origem_fora_da_origem")
        caso(casos, "c-neg", "frente_comum_sem_copia_ok",
             v3.validar(f_ok, origem=str(tools_c)), True, False)
        f_fork = frente_comum(TMP/"frente_fork", v3, com_copia=True)
        caso(casos, "c-neg", "frente_comum_com_copia_fork",
             v3.validar(f_fork, origem=str(tools_c)), False, False, "fork/copia")
        f_link = frente_comum(TMP/"frente_link", v3,
                              com_symlink_para=tools_c/"checkpoint_frentes/ckpt.py")
        caso(casos, "c-neg", "symlink_para_origem_nao_e_copia",
             v3.validar(f_link, origem=str(tools_c)), True, False)
    finally:
        shutil.rmtree(TMP, ignore_errors=True)
    removido = not TMP.exists()
    rel = {"casos": casos, "passaram": sum(c["passou"] for c in casos),
           "total": len(casos), "tmp_removido": removido,
           "duracao_s": round(time.time() - t0, 3),
           "leitura": "(c) ORIGEM.json no pacote + validador v3 reconhece a "
                      "origem em tools/ sem BRIEF/front falsos e sem afrouxar "
                      "fork: adulteracao (inclusive ckpt+artefato juntos, pela "
                      "ancora fora do pacote), remocao e copia falham alto. "
                      "(a) funciona mas declara etapas falsas em tools/. "
                      "(b) flag sem artefato reconhece copia em frente se a "
                      "origem for declarada nela: afrouxa, rejeitada."}
    (BASE/"resultados").mkdir(exist_ok=True)
    (BASE/"resultados/ensaio_opcoes.json").write_text(
        json.dumps(rel, indent=1, ensure_ascii=False) + "\n")
    print(f"ensaio {rel['passaram']}/{rel['total']} tmp_removido={removido}")
    for c in casos:
        print(("OK " if c["passou"] else "FALHOU "), c["opcao"], c["caso"],
              c.get("problemas", ""))
    return 0 if rel["passaram"] == rel["total"] and removido else 1
if __name__ == "__main__":
    sys.exit(main())
