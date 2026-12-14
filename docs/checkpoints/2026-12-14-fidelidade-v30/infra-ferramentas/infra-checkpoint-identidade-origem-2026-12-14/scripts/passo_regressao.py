#!/usr/bin/env python3
"""Etapa 04: regressao do validador v3 — nao pode afrouxar nada do v2.
unittest 19/19 importando do destino simulado (pacote 1b + ORIGEM.json,
descartavel removido), origem antiga scratch, nascimento v3, legado,
corpo sem julgamento e fork lidos igual ao v2."""
import importlib.util, json, os, shutil, subprocess, sys, time
sys.dont_write_bytecode = True
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
R = BASE.parent
BIB = R / "infra-checkpoint-frentes-2026-12-14"
PACOTE = R / "infra-checkpoint-integracao-2026-12-14/pacote/tools"
TMP = BASE / "tmp_regressao"

def carrega(nome, caminho):
    sm = importlib.util.spec_from_file_location(nome, caminho)
    mod = importlib.util.module_from_spec(sm); sm.loader.exec_module(mod)
    return mod
def escreve(d, brief, spec):
    d.mkdir(parents=True, exist_ok=True)
    (d/"BRIEF.json").write_text(json.dumps(brief, indent=1, sort_keys=True) + "\n")
    (d/"front.json").write_text(json.dumps(spec, indent=1, sort_keys=True) + "\n")
    return d
def main():
    t0 = time.time(); casos = []
    v2 = carrega("gerar_frente_v2",
                 R/"infra-checkpoint-brief-schema-2026-12-14/scripts/gerar_frente.py")
    v3 = carrega("gerar_frente_v3", BASE/"scripts/gerar_frente_v3.py")
    if TMP.exists(): shutil.rmtree(TMP)
    TMP.mkdir()
    try:
        # unittest do destino simulado atualizado (pacote + ORIGEM.json)
        tools = TMP/"repo/tools"; shutil.copytree(PACOTE, tools)
        shutil.copyfile(BASE/"pacote-simulado/ORIGEM.json",
                        tools/"checkpoint_frentes/ORIGEM.json")
        env = dict(os.environ, PYTHONPATH=str(tools),
                   PYTHONDONTWRITEBYTECODE="1")
        r = subprocess.run([sys.executable, "-m", "unittest", "discover",
                            "-s", str(tools/"checkpoint_frentes/testes")],
                           capture_output=True, text=True, env=env, timeout=600)
        casos.append({"caso": "unittest_destino_simulado_com_origem",
                      "passou": r.returncode == 0 and "Ran 19 tests" in r.stderr,
                      "exit": r.returncode,
                      "stderr_trecho": r.stderr.strip()[-300:]})
        # origem antiga (scratch, com front, sem ORIGEM) continua origem
        o = v3.validar(BIB)
        casos.append({"caso": "origem_antiga_scratch_v3",
                      "passou": o["ok"] and o["biblioteca_origem"],
                      "problemas": o["problemas"]})
        # esta frente em modo estrito com o v3
        e = v3.validar(BASE, estrito=True)
        casos.append({"caso": "esta_frente_estrito_v3", "passou": e["ok"],
                      "problemas": e["problemas"]})
        # nascimento v3: marcador novo, schema mesmo, estrito ok
        nasc = TMP/"nascimento"
        res = v3.gerar("frente-sintetica-v3", "infra", "nascimento v3",
                       nasc, TMP)
        brief = json.loads((nasc/"BRIEF.json").read_text())
        casos.append({"caso": "nascimento_v3_marcador",
                      "passou": brief.get("gerador", "").startswith("gerar_frente/3")
                                and brief.get("schema") == "brief-frente/1"
                                and res["validacao_estrita"] == "ok",
                      "gerador": brief.get("gerador")})
        # concordancia v2 x v3 onde nao ha identidade de pacote
        b, s = v2.montar("frente-sintetica-comum", "infra", "comum")
        comum = escreve(TMP/"comum", b, s)
        legado = escreve(TMP/"legado",
                         {"front": "frente-sintetica-legado",
                          "objetivo": "formato livre"},
                         v2.montar("frente-sintetica-legado", "infra",
                                   "formato livre")[1])
        b2, s2 = v2.montar("frente-sintetica-corpo", "corpo", "corpo")
        s2["steps"] = [x for x in s2["steps"]
                       if "julgamento" not in x["name"]]
        corpo = escreve(TMP/"corpo_sem_julgamento", b2, s2)
        fork = escreve(TMP/"fork", *v2.montar("frente-sintetica-fork",
                                              "infra", "fork"))
        (fork/"checkpoint_frentes").mkdir()
        shutil.copyfile(BIB/"checkpoint_frentes/ckpt.py",
                        fork/"checkpoint_frentes/ckpt.py")
        for nome, d in [("comum", comum), ("legado", legado),
                        ("corpo_sem_julgamento", corpo), ("fork", fork)]:
            a, c = v2.validar(d), v3.validar(d)
            casos.append({"caso": f"concordancia_v2_v3_{nome}",
                          "passou": a["ok"] == c["ok"]
                                    and a["problemas"] == c["problemas"],
                          "ok": c["ok"], "problemas": c["problemas"]})
    finally:
        shutil.rmtree(TMP, ignore_errors=True)
    removido = not TMP.exists()
    rel = {"casos": casos, "passaram": sum(c["passou"] for c in casos),
           "total": len(casos), "tmp_removido": removido,
           "duracao_s": round(time.time() - t0, 3)}
    (BASE/"resultados").mkdir(exist_ok=True)
    (BASE/"resultados/regressao.json").write_text(
        json.dumps(rel, indent=1, ensure_ascii=False) + "\n")
    print(f"regressao {rel['passaram']}/{rel['total']} tmp_removido={removido}")
    for c in casos:
        print(("OK " if c["passou"] else "FALHOU "), c["caso"])
    return 0 if rel["passaram"] == rel["total"] and removido else 1
if __name__ == "__main__":
    sys.exit(main())
