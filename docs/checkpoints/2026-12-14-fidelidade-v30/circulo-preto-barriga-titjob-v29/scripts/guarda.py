#!/usr/bin/env python3
"""Guarda v29 snapshot unico sem polling: base v28 por hash integral + trio + fila + GLB unico.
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
v28 = S / "circulo-preto-barriga-titjob-v28-2026-12-14"
esperado = {'RELATORIO.md': '8ff56fd3d2c935f76e398564adcdc95291bb55351f1fb1dd10ed72bcfcbfc4a2', 'MANIFESTO.sha256': '368a3794cccb9001b002e4e519d88339cbd500bf1ea7845c58864154fc86c7a2', 'checkpoint.json': '47cae43a34a0209974378891a02e58ddc3bab81934e41ddfaf6ddf36ee5ebbff', 'DONE': 'e0e0c68e120002966cbd532bf3403563a1ed4757e3b4ba15d117c5f1e6db8b19', 'BRIEF.json': '09e8408bc8dc43109899145155b8726d0e29224574101864601d8611f1250deb', 'front.json': '4d990274d90d0c54321125e31d3d72a1472fff342a197054cc14562fc9fd856c', 'out/guarda.json': '71214c772f4e439d668fbee650d333ad6c72c5e5b05fafa424957bab13760ad3', 'out/decisao_v28.json': '1e7199566541b3324658d1e6480a3cc9dbca969712b656aa0fd3fff60645e088', 'out/contrato_v28.md': 'c73c777e06697e18a66d3667e1aef3b2f8f2e3c0de0f151d8fbfb80b49b6fa66', 'out/navel_mask_uniforms.gdshaderinc': '5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855', 'scripts/decisao_v28.py': 'c59a3ad6245b780eebc9fe815075471cd97eaaafe775ecbf641a4e6ffd0bfbc0', 'sheets/folha_v2_referencia.png': 'b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f'}
conf = {k: {"esperado": v, "medido": h(v28 / k), "ok": h(v28 / k) == v} for k, v in esperado.items()}
assert all(v["ok"] for v in conf.values()), conf
man = (v28 / "MANIFESTO.sha256").read_text().splitlines()
ok = sum(1 for ln in man if h(v28 / ln.split("  ", 1)[1]) == ln.split("  ", 1)[0])
nomes = {k: mais_nova(k) for k in ["corpo-unificado", "barriga-umbigo", "titjob-squeeze"]}
frentes = {n: trio(n) for n in nomes.values() if n}
trio_ok = bool(frentes) and len(frentes) == 3 and all(f["trio_fechado"] for f in frentes.values())
glb_unico = bool(nomes.get("corpo-unificado")) and frentes[nomes["corpo-unificado"]]["glbs_n"] == 1
libera = trio_ok and not godot and glb_unico
out = {"clausula": "Validacao SEM ROUPA de verdade, casaco oculto quando julgamento Lucas declarar; vista de julgamento legivel e afastada mostrando a parte (circulo: barriga frontal afastada legivel na titjob sem casaco cobrindo, zoom so complemento, render que nao mostra a parte nao conta); V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"hide_normativo": "so dress_001*+panties_001*; nunca body_010* no hide normativo; casaco body_010 oculto na vista de julgamento e excecao Lucas 17:22-17:26 rotulada a parte, nao hide normativo nem prova de dose (DIAG com body_010 oculto nao e validacao normativa)",
"v28_conferencia": conf, "v28_manifesto": f"{ok}/{len(man)}", "versoes_mais_novas": nomes, "frentes": frentes,
"godot_rodando_n": len(godot), "godot_rodando": godot, "trio_final_fechado": trio_ok,
"glb_unico_corpo_unificado": glb_unico,
"decisao": "RENDERIZAR: trio fechado hash integral+folha, fila livre, GLB unico; reimport/mtime, hide normativo so dress_001*+panties_001* nomes reais GLB nunca body_010*; casaco body_010 oculto so na vista de julgamento como excecao Lucas 17:22-17:26 rotulada, centro re-medido, variantes antes/fill10/fill10+flat0,5 barriga frontal afastada legivel titjob sem casaco cobrindo (zoom so complemento) + perfil max_local0,30 peito disp~0 olhar" if libera else
"OFFLINE: trio final nao fechado por RELATORIO/MANIFESTO/DONE hash integral e/ou fila Godot ocupada e/ou sem GLB unico, competindo prioridades (perna/bracos/maos/rosto/nadegas-domo); snapshot unico sem polling, nenhum Godot lancado/compilado, nenhum GLB empilhado, dose nao presumida; entrega = decidir_v29 (folha v29 declarando frontal+afastada+barriga+titjob+semcasaco+v30/semequivalente sem negacao, sem vista contraria costas/posterior/dorsal/obliqua, sem roupa sinonima macacao/vestimenta/hoodie/kimono, sem turva/nebulosa/fosca/tampada/longe) + contrato v29"}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/guarda.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(out["decisao"]); print("v28 manifesto", out["v28_manifesto"], "godot", len(godot), "versoes", nomes, "glb_unico", glb_unico)
for n, f in frentes.items(): print(n, "fechado", f["trio_fechado"], "REL", bool(f["RELATORIO"]), "MAN", f["manifesto_conferencia"], "DONE", f["DONE"], "glbs", f["glbs_n"], "folhas", len(f["folhas_sheets"]))
