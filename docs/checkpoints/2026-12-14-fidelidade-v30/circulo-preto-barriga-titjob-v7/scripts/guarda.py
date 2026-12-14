#!/usr/bin/env python3
"""Guarda v7 snapshot unico sem polling: base v6 por hash + trio + fila + GLB unico.

So libera render se trio (corpo-unificado/barriga-umbigo/titjob-squeeze, versoes
mais novas) fechado por RELATORIO+MANIFESTO+folha em sheets/+DONE, fila Godot
livre (0 processos --script) e GLB unico candidato no corpo-unificado.
Senao OFFLINE declarado, sem competir prioridades perna/bracos/maos/rosto.
"""
import hashlib, json, os, re
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
def h(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest() if Path(p).is_file() else None
def trio(d):
    d = S / d
    rel = sorted(p.name for p in d.glob("RELATORIO*.md")); man = sorted(p.name for p in d.glob("MANIFESTO*"))
    folhas = sorted(p.name for p in (d / "sheets").glob("*.png")) if (d / "sheets").is_dir() else []
    glbs = sorted(str(p.relative_to(d)) for p in d.rglob("*.glb") if ".godot" not in p.parts)
    return {"dir": str(d), "RELATORIO": rel, "MANIFESTO": man, "folhas_sheets": folhas,
            "DONE": (d / "DONE").is_file(), "checkpoint": (d / "checkpoint.json").is_file(),
            "glbs": glbs, "glbs_n": len(glbs),
            "trio_fechado": bool(rel and man and folhas and (d / "DONE").is_file())}
def mais_nova(padrao):
    cands = []
    for d in S.glob(padrao + "-v*-2026-12-14"):
        m = re.search(r"-v(\d+)-", d.name)
        if m: cands.append((int(m.group(1)), d.name))
    return max(cands)[1] if cands else None
godot = []
for pid in filter(str.isdigit, os.listdir("/proc")):
    try: cmd = Path(f"/proc/{pid}/cmdline").read_bytes().replace(b"\0", b" ").decode(errors="ignore")
    except OSError: continue
    if "Godot_v" in cmd and "--script" in cmd: godot.append({"pid": int(pid), "cmd": cmd.strip()[:160]})
v6 = S / "circulo-preto-barriga-titjob-v6-2026-12-14"
esperado = {"RELATORIO.md": "0c84b77a9551c161c7ea81484417eb3d0589c3b9cdcd16e26eea996532c90ffa",
"MANIFESTO.sha256": "73579e68f5ffc2d1b7868ebff78776ae227c9d0ec84e7e9b1a2db236c9f7cfe4",
"checkpoint.json": "bdae67adf5cc6a8c4b10c3458c78f9b54050addca7491fbf35ade0e0c5055988",
"DONE": "4a58bf6b2f53fc080fe7a671eb64a5d69ccded45ca09778bd99b6a36f4696550",
"out/guarda.json": "30d8f311074891be0cb723e322fd11352c8b8fa06bbf982c5d6ade2608895cac",
"out/sensibilidade.json": "e37f1c5102585d401dfc33532ed9950a4bb360a8d377641a832bd28050d0be94",
"out/contrato_v6.md": "8bfe24d6bff26c16502ce4b2d5d305ffb5c7e81fe2a396dd71c4f5aa7302dc3c",
"out/navel_mask_uniforms.gdshaderinc": "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855",
"sheets/folha_v2_referencia.png": "b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
conf = {k: {"esperado": v, "medido": h(v6 / k), "ok": h(v6 / k) == v} for k, v in esperado.items()}
man = (v6 / "MANIFESTO.sha256").read_text().splitlines()
ok = sum(1 for ln in man if h(v6 / ln.split("  ", 1)[1]) == ln.split("  ", 1)[0])
nomes = {k: mais_nova(k) for k in ["corpo-unificado", "barriga-umbigo", "titjob-squeeze"]}
frentes = {n: trio(n) for n in nomes.values() if n}
trio_ok = bool(frentes) and all(f["trio_fechado"] for f in frentes.values())
glb_unico = bool(nomes.get("corpo-unificado")) and frentes[nomes["corpo-unificado"]]["glbs_n"] == 1
libera = trio_ok and not godot and glb_unico
out = {"clausula": "Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"v6_conferencia": conf, "v6_manifesto": f"{ok}/{len(man)}", "versoes_mais_novas": nomes, "frentes": frentes,
"godot_rodando_n": len(godot), "godot_rodando": godot, "trio_final_fechado": trio_ok,
"glb_unico_corpo_unificado": glb_unico,
"decisao": "RENDERIZAR: trio fechado hash+folha, fila livre, GLB unico; reimport/mtime, hide dress_001*+panties_001* body_010* mantido DIAG rotulado, centro re-medido, variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil max_local0,30 peito disp~0 olhar" if libera else
"OFFLINE: trio final nao fechado por hash+folha e/ou fila Godot ocupada e/ou sem GLB unico, competindo prioridades (perna/bracos/maos/rosto); snapshot unico sem polling, nenhum Godot lancado/compilado, nenhum GLB empilhado, dose nao presumida; entrega = validador executavel de decisao de dose + robustez deterministica da mask + contrato v7"}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/guarda.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(out["decisao"]); print("v6 manifesto", out["v6_manifesto"], "godot", len(godot), "versoes", nomes, "glb_unico", glb_unico)
