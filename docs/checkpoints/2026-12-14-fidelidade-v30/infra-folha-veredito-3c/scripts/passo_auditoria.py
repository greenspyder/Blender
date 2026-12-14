#!/usr/bin/env python3
"""04_auditoria_adocao: auditoria SOMENTE LEITURA da adocao do manifesto.

Varredura limitada e declarada: dirs de topo de ~/workspace/scratch; por dir,
existencia de nomes de manifesto conhecidos (topo e out/) e, so nos dirs com
mtime de hoje (2026-12-14), marcadores textuais de adocao em README/RELATORIO
(<=200KB). Manifesto com vistas/variantes e validado --estrito em memoria.
Nada e escrito fora desta frente; nenhuma frente e tocada/migrada.
"""
import json, os, sys, time
from pathlib import Path
os.nice(10)  # baixa prioridade sem inanição total sob contenção
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE / "biblioteca"))
import kit_folha_id as kit

SCRATCH = Path("/home/hatch/workspace/scratch")
NOMES = ["manifesto_folha.json", "manifesto.json", "out/manifesto_folha.json",
         "out/manifesto.json", "folha/manifesto.json",
         "frente/out/manifesto.json", "frente/out/manifesto_demo.json"]
MARCADORES = ["validar_estrito", "validar_manifesto_estrito", "kit_folha_id",
              "manifesto_exemplo", "ADOCAO_MANIFESTO", "manifesto_folha"]
HOJE = time.mktime((2026, 12, 14, 0, 0, 0, 0, 0, -1))

t0 = time.time()
dirs = [p for p in SCRATCH.iterdir() if p.is_dir()]
com_front, manifestos, marcadores = 0, [], []
for d in sorted(dirs, key=lambda p: p.name):
    if d == BASE:
        continue
    if (d / "front.json").exists():
        com_front += 1
    for nome in NOMES:
        p = d / nome
        if not p.is_file():
            continue
        try:
            man = json.loads(p.read_text())
        except Exception as e:
            manifestos.append({"frente": d.name, "arquivo": nome, "erro_parse": str(e)[:120]})
            continue
        if isinstance(man, dict) and man.get("vistas") and man.get("variantes"):
            try:
                kit.validar_manifesto(man, estrito=True)
                veredito = "estrito_ok"
            except ValueError as e:
                veredito = f"estrito_recusa: {str(e)[:220]}"
            manifestos.append({"frente": d.name, "arquivo": nome, "folha": True,
                               "veredito": veredito,
                               "hide": man.get("hide"), "sem_roupa": man.get("sem_roupa")})
        else:
            manifestos.append({"frente": d.name, "arquivo": nome, "folha": False,
                               "nota": "manifesto de outro tipo (sem vistas/variantes)"})
    try:
        recente = d.stat().st_mtime >= HOJE
    except OSError:
        recente = False
    if recente:
        achados = []
        for doc in ("README.md", "RELATORIO.md", "ADOCAO_MANIFESTO.md"):
            p = d / doc
            if p.is_file() and p.stat().st_size <= 200_000:
                txt = p.read_text(errors="ignore")
                achados += [f"{doc}:{m}" for m in MARCADORES if m in txt]
        if achados:
            marcadores.append({"frente": d.name, "marcadores": sorted(set(achados))})

# exemplo 3b como controle positivo da auditoria
ex = json.loads(Path("/home/hatch/workspace/scratch/infra-folha-veredito-id-3b-2026-12-14"
                     "/out/manifesto_exemplo.json").read_text())
try:
    kit.validar_manifesto(ex, estrito=True); controle = "estrito_ok"
except ValueError as e:
    controle = f"estrito_recusa: {e}"

out = {"metodo": "somente leitura; dirs de topo do scratch; nomes conhecidos de "
                 "manifesto (topo/out/folha); marcadores so em dirs com mtime>=2026-12-14; "
                 "limite: manifesto com outro nome/caminho nao e visto",
       "duracao_s": round(time.time() - t0, 1),
       "dirs_topo": len(dirs), "com_front_json": com_front,
       "manifestos_encontrados": manifestos,
       "folhas_estrito_ok": sum(1 for m in manifestos if m.get("veredito") == "estrito_ok"),
       "folhas_estrito_recusa": sum(1 for m in manifestos
                                    if str(m.get("veredito", "")).startswith("estrito_recusa")),
       "marcadores_adocao_dirs_recentes": marcadores,
       "controle_positivo_exemplo_3b": controle}
(BASE / "out/auditoria_adocao.json").write_text(
    json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print("dirs", len(dirs), "front", com_front, "manifestos", len(manifestos),
      "folha_ok", out["folhas_estrito_ok"], "recusa", out["folhas_estrito_recusa"],
      "marcadores", len(marcadores), "duracao", out["duracao_s"])
