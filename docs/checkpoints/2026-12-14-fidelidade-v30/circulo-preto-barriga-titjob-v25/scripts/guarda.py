#!/usr/bin/env python3
"""Guarda v25 snapshot unico sem polling: base v24 por hash integral + trio + fila + GLB unico.
So libera render se trio (corpo-unificado/barriga-umbigo/titjob-squeeze, versoes
mais novas) fechado RELATORIO+MANIFESTO+DONE com manifesto conferido hash a hash,
folha em sheets/, fila Godot livre (0 processos Godot reais --script; wrappers
bash/timeout/xvfb que so citam o comando nao contam) e GLB unico no
corpo-unificado. Senao OFFLINE declarado, sem competir prioridades
perna/bracos/maos/rosto. Hide normativo: so dress_001*+panties_001*, nunca body_010*."""
import hashlib, json, os, re
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
def h(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest() if Path(p).is_file() else None
def trio(d):
    d = S / d
    rel = sorted(p.name for p in d.glob("RELATORIO*.md")); man = sorted(p.name for p in d.glob("MANIFESTO*"))
    folhas = sorted(p.name for p in (d / "sheets").glob("*.png")) if (d / "sheets").is_dir() else []
    glbs = sorted(str(p.relative_to(d)) for p in d.rglob("*.glb") if ".godot" not in p.parts)
    man_ok = None
    if man:
        linhas = [ln for ln in (d / man[0]).read_text().splitlines() if "  " in ln]
        ok = sum(1 for ln in linhas if h(d / ln.split("  ", 1)[1]) == ln.split("  ", 1)[0])
        man_ok = f"{ok}/{len(linhas)}"
    fechado = bool(rel and man and folhas and (d / "DONE").is_file()
                   and man_ok and man_ok.split("/")[0] == man_ok.split("/")[1] and int(man_ok.split("/")[1]) >= 1)
    return {"dir": str(d), "RELATORIO": rel, "RELATORIO_sha256": h(d / rel[0]) if rel else None,
            "MANIFESTO": man, "MANIFESTO_sha256": h(d / man[0]) if man else None,
            "manifesto_conferencia": man_ok, "folhas_sheets": folhas,
            "DONE": (d / "DONE").is_file(), "DONE_sha256": h(d / "DONE"),
            "checkpoint": (d / "checkpoint.json").is_file(), "checkpoint_sha256": h(d / "checkpoint.json"),
            "glbs": glbs, "glbs_n": len(glbs),
            "glbs_sha256": {g: h(d / g) for g in glbs}, "trio_fechado": fechado}
def mais_nova(padrao):
    cands = []
    for d in S.glob(padrao + "-v*-2026-12-14"):
        m = re.search(r"-v(\d+)-", d.name)
        if m: cands.append((int(m.group(1)), d.name))
    return max(cands)[1] if cands else None
godot = []
for pid in filter(str.isdigit, os.listdir("/proc")):
    try: toks = [t.decode(errors="ignore") for t in Path(f"/proc/{pid}/cmdline").read_bytes().split(b"\0") if t]
    except OSError: continue
    if toks and "Godot_v" in Path(toks[0]).name and "--script" in toks:
        godot.append({"pid": int(pid), "cmd": " ".join(toks)[:160]})
v24 = S / "circulo-preto-barriga-titjob-v24-2026-12-14"
esperado = {'RELATORIO.md': 'd62fc0b83e8b9a6f7aa630482462de32a34bb5a683aa17083c2211f0df3833f2', 'MANIFESTO.sha256': '8860aa481013b11e3f91cffca6247d231531abd5f40c06e39f66be8763349ba9', 'checkpoint.json': '3521803881bb478b07b2f7be25b057a49ee0887dc1b7d2c609558c0d503da41c', 'DONE': '71a39d22ee709b08305b96acd0d1988ae32ef5bb45e8f6e7ba055d734950d931', 'BRIEF.json': '553a01f9005f1224f381dea6a4a23798804901e892a985be9746e693244db350', 'front.json': 'ebefb12a05cddbcc655c647de389ec675268d77d1cf72f0f873c74b76f3c7621', 'out/guarda.json': '5bded6e65975a785c0da89734f2909445dc9605a4e6ab20ac89b7910a2fc9b93', 'out/decisao_v24.json': '9cb7f380d202cda0c6f654ffd8fe97f8a89afd66e3616e313d8a8c26e8bac74a', 'out/contrato_v24.md': '71428dd3afc6e3d71a5903bcc26689de2530ba4ac32e5f52fa13e8b7bd4ddc64', 'out/navel_mask_uniforms.gdshaderinc': '5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855', 'scripts/decisao_v24.py': 'f911f59b4acd5182832546bd4270cf87593174caef18cae8c9564c97c2499c1d', 'sheets/folha_v2_referencia.png': 'b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f'}
conf = {k: {"esperado": v, "medido": h(v24 / k), "ok": h(v24 / k) == v} for k, v in esperado.items()}
assert all(v["ok"] for v in conf.values()), conf
man = (v24 / "MANIFESTO.sha256").read_text().splitlines()
ok = sum(1 for ln in man if h(v24 / ln.split("  ", 1)[1]) == ln.split("  ", 1)[0])
nomes = {k: mais_nova(k) for k in ["corpo-unificado", "barriga-umbigo", "titjob-squeeze"]}
frentes = {n: trio(n) for n in nomes.values() if n}
trio_ok = bool(frentes) and len(frentes) == 3 and all(f["trio_fechado"] for f in frentes.values())
glb_unico = bool(nomes.get("corpo-unificado")) and frentes[nomes["corpo-unificado"]]["glbs_n"] == 1
libera = trio_ok and not godot and glb_unico
out = {"clausula": "Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"hide_normativo": "so dress_001*+panties_001*; nunca body_010* (DIAG com body_010 oculto nao e validacao normativa)",
"v24_conferencia": conf, "v24_manifesto": f"{ok}/{len(man)}", "versoes_mais_novas": nomes, "frentes": frentes,
"godot_rodando_n": len(godot), "godot_rodando": godot, "trio_final_fechado": trio_ok,
"glb_unico_corpo_unificado": glb_unico,
"decisao": "RENDERIZAR: trio fechado hash integral+folha, fila livre, GLB unico; reimport/mtime, hide so dress_001*+panties_001* nomes reais GLB nunca body_010*, centro re-medido, variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil max_local0,30 peito disp~0 olhar" if libera else
"OFFLINE: trio final nao fechado por RELATORIO/MANIFESTO/DONE hash integral e/ou fila Godot ocupada e/ou sem GLB unico, competindo prioridades (perna/bracos/maos/rosto/nadegas-domo); snapshot unico sem polling, nenhum Godot lancado/compilado, nenhum GLB empilhado, dose nao presumida; entrega = decidir_v25 (side x lado/inner-outer fora + folha v25 sem zoom/espelhada/invertida/girada/detalhe/macro/reduzida/pequena/esticada/deformada + duplicata digito/grupo numerico embutido no meio) + contrato v25"}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/guarda.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(out["decisao"]); print("v24 manifesto", out["v24_manifesto"], "godot", len(godot), "versoes", nomes, "glb_unico", glb_unico)
for n, f in frentes.items(): print(n, "fechado", f["trio_fechado"], "REL", bool(f["RELATORIO"]), "MAN", f["manifesto_conferencia"], "DONE", f["DONE"], "glbs", f["glbs_n"], "folhas", len(f["folhas_sheets"]))
