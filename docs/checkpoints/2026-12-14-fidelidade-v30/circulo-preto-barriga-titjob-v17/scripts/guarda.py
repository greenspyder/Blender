#!/usr/bin/env python3
"""Guarda v17 snapshot unico sem polling: base v16 por hash integral + trio + fila + GLB unico.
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
v16 = S / "circulo-preto-barriga-titjob-v16-2026-12-14"
esperado = {"RELATORIO.md": "86adee9f7be50dc782fc15ca492cfa0c69e250976bb22966775b48bcc2504912",
"MANIFESTO.sha256": "21df130164801e6707200852a9292be426ceaa078afe507123a8ec86cbbdb41b",
"checkpoint.json": "1a4c96adc6b0564d02d1cc81a28e209f559e9aeb73de8bed38d14459db049704",
"DONE": "b8051c07bd70ae42987e56f917b7908a7b528fac00cc2e8cda94c06b03179e7b",
"BRIEF.json": "81cd80d58da6db839ba1b00eab85ac756a6d05a532d7a097bea443a178c28e3b",
"front.json": "8f63da7ca564cc0c8b0f8f8138da2c7d0d5ec232f045495e049df7d6882b3c87",
"out/guarda.json": "c4250ff1127f0c637081311e147b4e19a4bf75b0a2aa0b2a3d57b34fae9d630b",
"out/decisao_v16.json": "9bbe67a0643ba38cfdb4a1c74952fa5175f2df2ba1719ebcc3a8ade7d25436c8",
"out/contrato_v16.md": "98c6a77ac0aefe73bebede1c3eafbf434aa1e19bea7a311f98f39aa7203c4ebe",
"out/navel_mask_uniforms.gdshaderinc": "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855",
"scripts/decisao_v16.py": "899ffe2d6cfbcbf3be9a13556fc9cf0f555b0ede7c1d08f75dc2efb5f5153386",
"sheets/folha_v2_referencia.png": "b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
conf = {k: {"esperado": v, "medido": h(v16 / k), "ok": h(v16 / k) == v} for k, v in esperado.items()}
assert all(v["ok"] for v in conf.values()), conf
man = (v16 / "MANIFESTO.sha256").read_text().splitlines()
ok = sum(1 for ln in man if h(v16 / ln.split("  ", 1)[1]) == ln.split("  ", 1)[0])
nomes = {k: mais_nova(k) for k in ["corpo-unificado", "barriga-umbigo", "titjob-squeeze"]}
frentes = {n: trio(n) for n in nomes.values() if n}
trio_ok = bool(frentes) and len(frentes) == 3 and all(f["trio_fechado"] for f in frentes.values())
glb_unico = bool(nomes.get("corpo-unificado")) and frentes[nomes["corpo-unificado"]]["glbs_n"] == 1
libera = trio_ok and not godot and glb_unico
out = {"clausula": "Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"hide_normativo": "so dress_001*+panties_001*; nunca body_010* (DIAG com body_010 oculto nao e validacao normativa)",
"v16_conferencia": conf, "v16_manifesto": f"{ok}/{len(man)}", "versoes_mais_novas": nomes, "frentes": frentes,
"godot_rodando_n": len(godot), "godot_rodando": godot, "trio_final_fechado": trio_ok,
"glb_unico_corpo_unificado": glb_unico,
"decisao": "RENDERIZAR: trio fechado hash integral+folha, fila livre, GLB unico; reimport/mtime, hide so dress_001*+panties_001* nomes reais GLB nunca body_010*, centro re-medido, variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil max_local0,30 peito disp~0 olhar" if libera else
"OFFLINE: trio final nao fechado por RELATORIO/MANIFESTO/DONE hash integral e/ou fila Godot ocupada e/ou sem GLB unico, competindo prioridades (perna/bracos/maos/rosto); snapshot unico sem polling, nenhum Godot lancado/compilado, nenhum GLB empilhado, dose nao presumida; entrega = decidir_v17 (allowlist de nos fora do hide/corpo unico + amarra da lista de nos + folha exatamente v17) + contrato v17"}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/guarda.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(out["decisao"]); print("v16 manifesto", out["v16_manifesto"], "godot", len(godot), "versoes", nomes, "glb_unico", glb_unico)
for n, f in frentes.items(): print(n, "fechado", f["trio_fechado"], "REL", bool(f["RELATORIO"]), "MAN", f["manifesto_conferencia"], "DONE", f["DONE"], "glbs", f["glbs_n"], "folhas", len(f["folhas_sheets"]))
