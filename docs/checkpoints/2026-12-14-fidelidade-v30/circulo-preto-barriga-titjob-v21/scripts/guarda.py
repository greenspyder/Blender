#!/usr/bin/env python3
"""Guarda v21 snapshot unico sem polling: base v20 por hash integral + trio + fila + GLB unico.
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
v19 = S / "circulo-preto-barriga-titjob-v20-2026-12-14"
esperado = {"RELATORIO.md": "efd746ff7ae4a913aeec4d26d8f0b3ac529e9b4c1fb0dd293eec1430e5f0cba1", "MANIFESTO.sha256": "fab724a33e9c3db323c5df9b5d57d4956ba1481a70ac20e34c5b193bd5e87348", "checkpoint.json": "d7eb8e40eecf40aa84da84fe75fca0fcbaf8bfa9e1f8c02256e6fe19163ed8b7", "DONE": "2937e76a17870f410e4315c9d196aae9cfb4a26bc2c9c4d57f5f858617425bfd", "BRIEF.json": "6c3a59b43f4b79cdef0b8cb3e6720b6a5ca686aa96c4aac0cc7652c7f6d78bde", "front.json": "a558f4fb07678d8fa062f9947c1b87dcec8385715000595b05f33966cb7fbdc9", "out/guarda.json": "9cfad24e7544c82d338c4b60d7fe6fdfe1c4cc47f2412a553a5fa672dec7d537", "out/decisao_v20.json": "1a18aaf4a69d264c4b522bc370c40c08733960c27ab077286e9b773098491aa4", "out/contrato_v20.md": "6a53f7c41e879a5bc086a207b71b5192047581014c482b115a1e35904f8e2d4e", "out/navel_mask_uniforms.gdshaderinc": "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", "scripts/decisao_v20.py": "fdbc569d5f0ec25c0017f963650b8de9841badf9b9b9a5fe2c19d8bc3effd1d8", "sheets/folha_v2_referencia.png": "b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
conf = {k: {"esperado": v, "medido": h(v19 / k), "ok": h(v19 / k) == v} for k, v in esperado.items()}
assert all(v["ok"] for v in conf.values()), conf
man = (v19 / "MANIFESTO.sha256").read_text().splitlines()
ok = sum(1 for ln in man if h(v19 / ln.split("  ", 1)[1]) == ln.split("  ", 1)[0])
nomes = {k: mais_nova(k) for k in ["corpo-unificado", "barriga-umbigo", "titjob-squeeze"]}
frentes = {n: trio(n) for n in nomes.values() if n}
trio_ok = bool(frentes) and len(frentes) == 3 and all(f["trio_fechado"] for f in frentes.values())
glb_unico = bool(nomes.get("corpo-unificado")) and frentes[nomes["corpo-unificado"]]["glbs_n"] == 1
libera = trio_ok and not godot and glb_unico
out = {"clausula": "Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"hide_normativo": "so dress_001*+panties_001*; nunca body_010* (DIAG com body_010 oculto nao e validacao normativa)",
"v20_conferencia": conf, "v20_manifesto": f"{ok}/{len(man)}", "versoes_mais_novas": nomes, "frentes": frentes,
"godot_rodando_n": len(godot), "godot_rodando": godot, "trio_final_fechado": trio_ok,
"glb_unico_corpo_unificado": glb_unico,
"decisao": "RENDERIZAR: trio fechado hash integral+folha, fila livre, GLB unico; reimport/mtime, hide so dress_001*+panties_001* nomes reais GLB nunca body_010*, centro re-medido, variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil max_local0,30 peito disp~0 olhar" if libera else
"OFFLINE: trio final nao fechado por RELATORIO/MANIFESTO/DONE hash integral e/ou fila Godot ocupada e/ou sem GLB unico, competindo prioridades (perna/bracos/maos/rosto/nadegas-domo); snapshot unico sem polling, nenhum Godot lancado/compilado, nenhum GLB empilhado, dose nao presumida; entrega = decidir_v21 (lados contraditorios/repetidos fora + folha v21 sem invisible/wip/scratch/temp/parcial/provisoria/preview/sample/demo/ghost + fold ordem trocada/mid) + contrato v21"}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/guarda.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(out["decisao"]); print("v20 manifesto", out["v20_manifesto"], "godot", len(godot), "versoes", nomes, "glb_unico", glb_unico)
for n, f in frentes.items(): print(n, "fechado", f["trio_fechado"], "REL", bool(f["RELATORIO"]), "MAN", f["manifesto_conferencia"], "DONE", f["DONE"], "glbs", f["glbs_n"], "folhas", len(f["folhas_sheets"]))
