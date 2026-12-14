#!/usr/bin/env python3
"""Guarda v28 snapshot unico sem polling: base v27 por hash integral + trio + fila + GLB unico.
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
v27 = S / "circulo-preto-barriga-titjob-v27-2026-12-14"
esperado = {'RELATORIO.md': 'cc8c7431509bde89c63688676c4470d0d19e626e4c9836a29ca5275a5ffc8919', 'MANIFESTO.sha256': 'bf4e5ec7346066df57b040c0b9d7f7e39a6623e5440db3bd11ae9d7460d15472', 'checkpoint.json': '015b85c7b8ef9566b8b5ded05ee1c848fd89b86343dc18f2749cc3639563ef3f', 'DONE': '0997cfff4d2ba46296d4c7a9c3f64a2dafeb50c2e2bd1e457df038e3786700ea', 'BRIEF.json': '05166cb02e9e9be5b175a67ff2f49fadfaedbf634c58796ac07b639ca470211c', 'front.json': 'b9745aff965747015f5172938212e4219e2476fd2f0657633db1256e2dc296ae', 'out/guarda.json': '2b030c6564c235f62498a389639521c8b46a9d6d4f3382d66741bbfbec1dddad', 'out/decisao_v27.json': '7e874753dabd20ee3f0948a62cb8adbc286c225fda3eb26196e980b81ef6d523', 'out/contrato_v27.md': 'a9d938e208f94d53575e30394378cb4a0ec6a15cf8a2009a987b5a50ed6f6c64', 'out/navel_mask_uniforms.gdshaderinc': '5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855', 'scripts/decisao_v27.py': '472c8b23442188cb2457034170ff6560fd85b2b9bd36a25fa2467356c2b9d16c', 'sheets/folha_v2_referencia.png': 'b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f'}
conf = {k: {"esperado": v, "medido": h(v27 / k), "ok": h(v27 / k) == v} for k, v in esperado.items()}
assert all(v["ok"] for v in conf.values()), conf
man = (v27 / "MANIFESTO.sha256").read_text().splitlines()
ok = sum(1 for ln in man if h(v27 / ln.split("  ", 1)[1]) == ln.split("  ", 1)[0])
nomes = {k: mais_nova(k) for k in ["corpo-unificado", "barriga-umbigo", "titjob-squeeze"]}
frentes = {n: trio(n) for n in nomes.values() if n}
trio_ok = bool(frentes) and len(frentes) == 3 and all(f["trio_fechado"] for f in frentes.values())
glb_unico = bool(nomes.get("corpo-unificado")) and frentes[nomes["corpo-unificado"]]["glbs_n"] == 1
libera = trio_ok and not godot and glb_unico
out = {"clausula": "Validacao SEM ROUPA de verdade, casaco oculto quando julgamento Lucas declarar; vista de julgamento legivel e afastada mostrando a parte (circulo: barriga frontal afastada legivel na titjob sem casaco cobrindo, zoom so complemento, render que nao mostra a parte nao conta); V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"hide_normativo": "so dress_001*+panties_001*; nunca body_010* no hide normativo; casaco body_010 oculto na vista de julgamento e excecao Lucas 17:22-17:26 rotulada a parte, nao hide normativo nem prova de dose (DIAG com body_010 oculto nao e validacao normativa)",
"v27_conferencia": conf, "v27_manifesto": f"{ok}/{len(man)}", "versoes_mais_novas": nomes, "frentes": frentes,
"godot_rodando_n": len(godot), "godot_rodando": godot, "trio_final_fechado": trio_ok,
"glb_unico_corpo_unificado": glb_unico,
"decisao": "RENDERIZAR: trio fechado hash integral+folha, fila livre, GLB unico; reimport/mtime, hide normativo so dress_001*+panties_001* nomes reais GLB nunca body_010*; casaco body_010 oculto so na vista de julgamento como excecao Lucas 17:22-17:26 rotulada, centro re-medido, variantes antes/fill10/fill10+flat0,5 barriga frontal afastada legivel titjob sem casaco cobrindo (zoom so complemento) + perfil max_local0,30 peito disp~0 olhar" if libera else
"OFFLINE: trio final nao fechado por RELATORIO/MANIFESTO/DONE hash integral e/ou fila Godot ocupada e/ou sem GLB unico, competindo prioridades (perna/bracos/maos/rosto/nadegas-domo); snapshot unico sem polling, nenhum Godot lancado/compilado, nenhum GLB empilhado, dose nao presumida; entrega = decidir_v28 (folha v28 declarando frontal+afastada+barriga+titjob+semcasaco+v30/semequivalente sem negacao, sem vista contraria costas/traseira/lateral/perfil, sem roupa sinonima macacao/onesie/top/traje, sem turva/embacada/cortada/longe/distante) + contrato v28"}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/guarda.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(out["decisao"]); print("v27 manifesto", out["v27_manifesto"], "godot", len(godot), "versoes", nomes, "glb_unico", glb_unico)
for n, f in frentes.items(): print(n, "fechado", f["trio_fechado"], "REL", bool(f["RELATORIO"]), "MAN", f["manifesto_conferencia"], "DONE", f["DONE"], "glbs", f["glbs_n"], "folhas", len(f["folhas_sheets"]))
