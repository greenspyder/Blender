#!/usr/bin/env python3
"""03_auditoria_delta: adocao do manifesto de folha, somente leitura, delta vs 3c.

Mesmo metodo limitado declarado da 3c (dirs de topo do scratch, nomes
conhecidos de manifesto, marcadores em docs recentes <=200KB) para o delta
ser comparavel. Nada e escrito fora desta frente; frente viva nao e tocada.
Prioritaria = nome casa perna|braco|mao|rosto|circulo|titjob (heuristica
declarada, nao identidade). nice 19: nao compete com render.
"""
import json, os, re, sys, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3C = SCRATCH / "infra-folha-veredito-id-3c-2026-12-14"
sys.path.insert(0, str(B3C / "biblioteca"))
import kit_folha_id as kit

NOMES = ["manifesto_folha.json", "manifesto.json", "out/manifesto_folha.json",
         "out/manifesto.json", "folha/manifesto.json",
         "frente/out/manifesto.json", "frente/out/manifesto_demo.json"]
MARCADORES = ["validar_estrito", "validar_manifesto_estrito", "kit_folha_id",
              "manifesto_exemplo", "ADOCAO_MANIFESTO", "manifesto_folha",
              "executar_c2_guardado"]
HOJE = time.mktime((2026, 12, 14, 0, 0, 0, 0, 0, -1))
PRIO = re.compile(r"perna|braco|mao|rosto|circulo|titjob", re.I)
base3c = json.loads((B3C / "out/auditoria_adocao.json").read_text())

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
            manifestos.append({"frente": d.name, "arquivo": nome,
                               "erro_parse": str(e)[:120]})
            continue
        if isinstance(man, dict) and man.get("vistas") and man.get("variantes"):
            try:
                kit.validar_manifesto(man, estrito=True)
                veredito = "estrito_ok"
            except ValueError as e:
                veredito = f"estrito_recusa: {str(e)[:220]}"
            manifestos.append({"frente": d.name, "arquivo": nome, "folha": True,
                               "veredito": veredito,
                               "prioritaria_por_nome": bool(PRIO.search(d.name))})
        else:
            manifestos.append({"frente": d.name, "arquivo": nome, "folha": False})
    try:
        recente = d.stat().st_mtime >= HOJE
    except OSError:
        recente = False
    if recente and not d.name.startswith("infra-folha-veredito-id-3"):
        achados = []
        for doc in ("README.md", "RELATORIO.md", "ADOCAO_MANIFESTO.md"):
            p = d / doc
            if p.is_file() and p.stat().st_size <= 200_000:
                txt = p.read_text(errors="ignore")
                achados += [f"{doc}:{m}" for m in MARCADORES if m in txt]
        if achados:
            marcadores.append({"frente": d.name, "marcadores": sorted(set(achados)),
                               "prioritaria_por_nome": bool(PRIO.search(d.name))})

folhas_ok = [m for m in manifestos if m.get("veredito") == "estrito_ok"]
out = {
    "metodo": "somente leitura; mesmo metodo limitado da 3c + marcador do "
              "executor 3d; limite: manifesto com outro nome/caminho nao e visto; "
              "prioritaria por nome e heuristica declarada",
    "duracao_s": round(time.time() - t0, 1),
    "agora": {"dirs_topo": len(dirs), "com_front_json": com_front,
              "manifestos_encontrados": len(manifestos),
              "folhas_estrito_ok": len(folhas_ok),
              "folhas_estrito_recusa": sum(
                  1 for m in manifestos
                  if str(m.get("veredito", "")).startswith("estrito_recusa")),
              "marcadores_adocao_dirs_recentes": len(marcadores)},
    "base_3c": {"dirs_topo": base3c["dirs_topo"],
                "com_front_json": base3c["com_front_json"],
                "manifestos_encontrados": len(base3c["manifestos_encontrados"]),
                "folhas_estrito_ok": base3c["folhas_estrito_ok"],
                "folhas_estrito_recusa": base3c["folhas_estrito_recusa"],
                "marcadores_adocao_dirs_recentes":
                    len(base3c["marcadores_adocao_dirs_recentes"])},
    "folhas_estrito_ok_detalhe": folhas_ok,
    "marcadores_adocao": marcadores,
    "prioritarias_com_folha_ok": [m for m in folhas_ok
                                  if m["prioritaria_por_nome"]],
    "prioritarias_com_marcador": [m for m in marcadores
                                  if m["prioritaria_por_nome"]],
}
out["delta"] = {k: out["agora"][k] - out["base_3c"][k] for k in out["agora"]}
(BASE / "out/auditoria_adocao_delta.json").write_text(
    json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print("auditoria delta:", out["agora"], "delta", out["delta"],
      "prio_folha", len(out["prioritarias_com_folha_ok"]),
      "prio_marcador", len(out["prioritarias_com_marcador"]),
      "duracao", out["duracao_s"])
