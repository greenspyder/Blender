#!/usr/bin/env python3
"""04_testes 3w: guarda do executor 3d sem disparar os 180 nem competir render.

Recusa/liberacao provadas por injecao deterministica (valores do snapshot
real da 01 para recusa; janela simulada livre so para o checklist do passe
de ID, que nao renderiza). Nunca invocacao desguardada do confirmatorio:
se a janela abrisse entre snapshot e teste, rodaria competindo. Stub
pequeno e isolado em resultados/stub_3w, sem evidencia C2. nice 19.
Reutilizacao registrada: metodo 3v adaptado em script proprio 3w.
"""
import json, os, subprocess, sys
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
EXEC = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14/executor/executar_c2_guardado.py"
snap = json.loads((BASE / "out/snapshot_guarda.json").read_text())
fontes = json.loads((BASE / "out/fontes.json").read_text())
checks = []
def ck(nome, cond, detalhe=""):
    checks.append({"check": nome, "ok": bool(cond), "detalhe": str(detalhe)[:300]})
def run(args):
    r = subprocess.run([sys.executable, str(EXEC)] + args,
                       capture_output=True, text=True, timeout=300)
    return r.returncode, (r.stdout + r.stderr).strip()

ck("snapshot_decisao_consistente",
   snap["janela_exclusiva_livre"] == (snap["godot_vivos"] == 0
                                      and snap["loadavg"][0] <= snap["ncpu"]),
   snap)
ck("base_3v_manifesto_integro",
   fontes["manifesto_3v"]["arquivos"] == fontes["manifesto_3v"]["integros"] == 21,
   fontes["manifesto_3v"])
ck("executor_sem_sleep", "sleep(" not in EXEC.read_text())

g = max(snap["godot_vivos"], 1)
saida_recusa = BASE / "resultados/recusa_sem_janela"
rc, out = run(["--saida", str(saida_recusa), "--simular-godot", str(g),
               "--simular-load1", str(snap["loadavg"][0])])
ck("c2_recusa_exit3_sem_janela", rc == 3 and "recusado" in out, f"rc={rc} {out[:160]}")
ck("c2_recusa_nao_cria_saida", not saida_recusa.exists())

rc, out = run(["--saida", str(saida_recusa), "--simular-godot", str(g),
               "--simular-load1", "0.5"])
ck("c2_recusa_so_por_godot", rc == 3 and not saida_recusa.exists(), f"rc={rc} {out[:160]}")
rc, out = run(["--saida", str(saida_recusa), "--simular-godot", "0",
               "--simular-load1", str(snap["ncpu"] + 1)])
ck("c2_recusa_so_por_load", rc == 3 and not saida_recusa.exists(), f"rc={rc} {out[:160]}")

rc, out = run(["--passe-id-checklist", "--simular-godot", "0",
               "--simular-load1", str(snap["ncpu"] + 1)])
ck("passe_id_recusa_so_por_load", rc == 3, f"rc={rc} {out[:160]}")

rc, out = run(["--passe-id-checklist", "--simular-godot", str(g),
               "--simular-load1", "0.5"])
ck("passe_id_recusa_so_por_godot", rc == 3, f"rc={rc} {out[:160]}")

rc, out = run(["--passe-id-checklist", "--simular-godot", str(g),
               "--simular-load1", str(snap["loadavg"][0])])
ck("passe_id_recusa_exit3_sem_janela", rc == 3, f"rc={rc} {out[:160]}")

rc, out = run(["--passe-id-checklist", "--simular-godot", "0",
               "--simular-load1", "0.5"])
ck("passe_id_libera_checklist_com_janela",
   rc == 0 and "dress_001" in out and "panties_001" in out
   and "body_010" in out, f"rc={rc} {out[:200]}")

stub = BASE / "resultados/stub_3w"
rc, out = run(["--stub", "--limite", "3", "--saida", str(stub)])
ck("stub_3_jobs", rc == 0 and "3/180" in out, f"rc={rc} {out[:160]}")
rc, out = run(["--stub", "--limite", "3", "--saida", str(stub)])
resumo = json.loads((stub / "resumo_stub.json").read_text())
ck("stub_retomada_sem_duplicar", rc == 0 and resumo["prontos"] == 6
   and resumo["evidencia_c2"] is False, resumo.get("prontos"))
ck("stub_estrutura_plano_180",
   resumo["estrutura_plano"].get("jobs") == 180
   if isinstance(resumo["estrutura_plano"], dict) else False,
   resumo["estrutura_plano"])
rc, out = run(["--stub", "--saida", str(BASE / "resultados/c2_confirmatorio")])
ck("stub_recusa_dir_confirmatorio", rc == 2, f"rc={rc}")
ck("nenhum_confirmatorio_criado",
   not (BASE / "resultados/c2_confirmatorio").exists()
   and not (SCRATCH / "infra-folha-veredito-id-3d-2026-12-14/resultados/c2_confirmatorio").exists())

front_txt = (BASE / "front.json").read_text()
brief_txt = (BASE / "BRIEF.json").read_text()
ck("correcao_lucas_1725_vistas_julgamento",
   all(s in front_txt for s in ["17:25", "legiveis", "casaco oculto",
       "camera afastada", "parte julgada", "sem equivalente direto",
       "nao mostra a parte nao conta", "excecao Lucas rotulada"])
   and "dress_001" in front_txt and "panties_001" in front_txt
   and "nunca body_010" in front_txt and "17:25" in brief_txt,
   "vistas legiveis sem roupa, casaco oculto excecao rotulada, camera afastada mostrando parte, angulo referencia/sem equivalente, render sem parte nao conta; hide normativo intacto")


ok = sum(c["ok"] for c in checks)
(BASE / "resultados").mkdir(exist_ok=True)
(BASE / "resultados/testes.json").write_text(json.dumps(
    {"checks": checks, "ok": ok, "total": len(checks),
     "snapshot_usado": {"godot_vivos": snap["godot_vivos"],
                        "loadavg": snap["loadavg"], "ncpu": snap["ncpu"],
                        "janela_exclusiva_livre": snap["janela_exclusiva_livre"]},
     "nota": "nenhum job confirmatorio, comparador real ou Godot executado; "
             "stub sem evidencia C2; liberacao so do checklist, sem render"},
    indent=1, ensure_ascii=False) + "\n")
print(f"testes: {ok}/{len(checks)}")
for c in checks:
    if not c["ok"]:
        print("FALHOU:", c)
raise SystemExit(0 if ok == len(checks) else 1)
