#!/usr/bin/env python3
"""Guarda de liberacao v31 (offline, somente leitura): compilar/renderizar
o shader v30 SO se (a) trio bracos v7/maos v16/unificado v11 fechou por
hash (RELATORIO da versao + DONE + MANIFESTO em cada frente) E (b) fila
livre = zero processo Godot em /proc (exe). Exit 0 liberado, 2 bloqueado.
Nao compila, nao renderiza, nao escreve nada."""
import json, os, sys
from pathlib import Path
SCR = Path(__file__).resolve().parent.parent.parent
def trio_estado():
    trio = {}
    for nome, d, pat in [("bracos_v7", "titjob-bracos-v7-2026-12-14", "RELATORIO*v7*.md"),
                         ("maos_v16", "maos-v16-2026-12-14", "RELATORIO*v16*.md"),
                         ("unificado_v11", "corpo-unificado-v11-2026-12-14", "RELATORIO*v11*.md")]:
        p = SCR/d
        rels = sorted({x.name for x in p.glob(pat)} |
                      {x.name for x in p.glob(pat.upper().replace(".MD", ".md"))})
        trio[nome] = {"relatorio_da_versao": rels, "done": (p/"DONE").exists(),
                      "manifestos": sorted(x.name for x in p.glob("MANIFESTO*"))}
        trio[nome]["fechou_por_hash"] = bool(rels and trio[nome]["done"]
                                             and trio[nome]["manifestos"])
    return trio
def godot_procs():
    n, scripts = 0, set()
    for pid in os.listdir("/proc"):
        if not pid.isdigit():
            continue
        try:
            exe = os.readlink(f"/proc/{pid}/exe")
            if "Godot" not in exe:
                continue
            cmd = Path(f"/proc/{pid}/cmdline").read_bytes().replace(b"\0", b" ").decode(errors="replace")
        except OSError:
            continue
        n += 1
        for tok in cmd.split():
            if tok.endswith(".gd") or tok in ("--import",):
                scripts.add(tok)
    return n, sorted(scripts)
if __name__ == "__main__":
    trio = trio_estado()
    fechou = all(v["fechou_por_hash"] for v in trio.values())
    n, scripts = godot_procs()
    liberado = fechou and n == 0
    print(json.dumps({"trio": trio, "trio_fechou_por_hash": fechou,
                      "godot_procs": n, "godot_scripts": scripts,
                      "fila_livre": n == 0, "liberado_compilar_renderizar": liberado},
                     indent=1, ensure_ascii=False))
    sys.exit(0 if liberado else 2)
