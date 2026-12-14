#!/usr/bin/env python3
"""Guarda v8 snapshot unico sem polling: base v7 por hash + trio + fila + GLB unico.
So libera render se trio (corpo-unificado/barriga-umbigo/titjob-squeeze, versoes
mais novas) fechado RELATORIO+MANIFESTO+folha sheets/+DONE, fila Godot livre
(0 processos --script) e GLB unico no corpo-unificado. Senao OFFLINE declarado,
sem competir prioridades perna/bracos/maos/rosto."""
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
v7 = S / "circulo-preto-barriga-titjob-v7-2026-12-14"
esperado = {"RELATORIO.md": "1d347544534a1fdae763e1a92154332fc627100ec4e42cfe7537d5c3d93dcb86",
"MANIFESTO.sha256": "295466cd946d30a9820c1ef1858ef789d1a03cf161bbd1e8de702296d7c86894",
"checkpoint.json": "040fe94cf84f759e854a94323c86ae5bf1b7f2b1fcb7205fedf7e650d827bfc7",
"DONE": "3c0cf42a568f1f7fed085edef832ddb2c3803d9fc5d6abb36bbc8f260e00a0cb",
"out/guarda.json": "9a8cfb537e36f7b411d8625da0145846d2336eab9fdd1bd96766f07b721a287b",
"out/decisao.json": "85b0131b3539f19692429c404597e7e7d48c739d1ea1310e68e47761b51cea17",
"out/contrato_v7.md": "c736b512828e4211cf23e97c150528eab5ccbc93a6ccff345462286d0b5a221a",
"out/navel_mask_uniforms.gdshaderinc": "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855",
"sheets/folha_v2_referencia.png": "b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
conf = {k: {"esperado": v, "medido": h(v7 / k), "ok": h(v7 / k) == v} for k, v in esperado.items()}
assert all(v["ok"] for v in conf.values()), conf
man = (v7 / "MANIFESTO.sha256").read_text().splitlines()
ok = sum(1 for ln in man if h(v7 / ln.split("  ", 1)[1]) == ln.split("  ", 1)[0])
nomes = {k: mais_nova(k) for k in ["corpo-unificado", "barriga-umbigo", "titjob-squeeze"]}
frentes = {n: trio(n) for n in nomes.values() if n}
trio_ok = bool(frentes) and all(f["trio_fechado"] for f in frentes.values())
glb_unico = bool(nomes.get("corpo-unificado")) and frentes[nomes["corpo-unificado"]]["glbs_n"] == 1
libera = trio_ok and not godot and glb_unico
out = {"clausula": "Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"v7_conferencia": conf, "v7_manifesto": f"{ok}/{len(man)}", "versoes_mais_novas": nomes, "frentes": frentes,
"godot_rodando_n": len(godot), "godot_rodando": godot, "trio_final_fechado": trio_ok,
"glb_unico_corpo_unificado": glb_unico,
"decisao": "RENDERIZAR: trio fechado hash+folha, fila livre, GLB unico; reimport/mtime, hide dress_001*+panties_001* body_010* mantido DIAG rotulado, centro re-medido, variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil max_local0,30 peito disp~0 olhar" if libera else
"OFFLINE: trio final nao fechado por hash+folha e/ou fila Godot ocupada e/ou sem GLB unico, competindo prioridades (perna/bracos/maos/rosto); snapshot unico sem polling, nenhum Godot lancado/compilado, nenhum GLB empilhado, dose nao presumida; entrega = decidir_v8 fail-closed (fronteiras/NaN/inconsistencia, grade exaustiva) + orcamento de erro de centro invertido + contrato v8"}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/guarda.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(out["decisao"]); print("v7 manifesto", out["v7_manifesto"], "godot", len(godot), "versoes", nomes, "glb_unico", glb_unico)
