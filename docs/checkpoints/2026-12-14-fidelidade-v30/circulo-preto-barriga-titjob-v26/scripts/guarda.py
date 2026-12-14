#!/usr/bin/env python3
"""Guarda v26 snapshot unico sem polling: base v25 por hash integral + trio + fila + GLB unico.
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
v25 = S / "circulo-preto-barriga-titjob-v25-2026-12-14"
esperado = {'RELATORIO.md': 'f80735186885598ebc0e4a5136696207b42f192b4cf145b7dd7dacdf43be36e7', 'MANIFESTO.sha256': '8ed16da9cba6b2b2f6cfff67eea5967dfb918da5494e19593730db21d8270975', 'checkpoint.json': '18bd382d1c25ab6201f0ef933e484252a2e41ee3a99aee946ff41b7ba151bb71', 'DONE': '14743bbb7ee0d2c9d5c03d85cd32ad045809541bf424eaedff928b084aadc035', 'BRIEF.json': '49cfecf07d4f16f797f759708f871070c11bc9f56c23f591ddc9a92e5509c9a9', 'front.json': '33a2aacde9c344c33a401925558f6af3693ce12cd256aca746ecd834287f629d', 'out/guarda.json': 'b6eabf55a29ddad4c5aa04ab4b75f80f7954ce1b129fba8c4cd16eff2d024fe5', 'out/decisao_v25.json': '9b8a701f94592bc779123802958d5988738042adf8bd92e92bf31c8321bb446b', 'out/contrato_v25.md': '406e0f5fee6e02ac051fedc53b7f30ab6b11705086c1b00fbc600dcbf2fa9fa7', 'out/navel_mask_uniforms.gdshaderinc': '5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855', 'scripts/decisao_v25.py': 'd621fdd391bcb427b6985d5c2686a3e5b4a1eb66e227e32436dbd6ed6f39d0e3', 'sheets/folha_v2_referencia.png': 'b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f'}
conf = {k: {"esperado": v, "medido": h(v25 / k), "ok": h(v25 / k) == v} for k, v in esperado.items()}
assert all(v["ok"] for v in conf.values()), conf
man = (v25 / "MANIFESTO.sha256").read_text().splitlines()
ok = sum(1 for ln in man if h(v25 / ln.split("  ", 1)[1]) == ln.split("  ", 1)[0])
nomes = {k: mais_nova(k) for k in ["corpo-unificado", "barriga-umbigo", "titjob-squeeze"]}
frentes = {n: trio(n) for n in nomes.values() if n}
trio_ok = bool(frentes) and len(frentes) == 3 and all(f["trio_fechado"] for f in frentes.values())
glb_unico = bool(nomes.get("corpo-unificado")) and frentes[nomes["corpo-unificado"]]["glbs_n"] == 1
libera = trio_ok and not godot and glb_unico
out = {"clausula": "Validacao SEM ROUPA de verdade, casaco oculto quando julgamento Lucas declarar; vista de julgamento legivel e afastada mostrando a parte (circulo: barriga frontal afastada legivel na titjob sem casaco cobrindo, zoom so complemento, render que nao mostra a parte nao conta); V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"hide_normativo": "so dress_001*+panties_001*; nunca body_010*; excecao de julgamento Lucas rotulada a parte (DIAG com body_010 oculto nao e validacao normativa)",
"v25_conferencia": conf, "v25_manifesto": f"{ok}/{len(man)}", "versoes_mais_novas": nomes, "frentes": frentes,
"godot_rodando_n": len(godot), "godot_rodando": godot, "trio_final_fechado": trio_ok,
"glb_unico_corpo_unificado": glb_unico,
"decisao": "RENDERIZAR: trio fechado hash integral+folha, fila livre, GLB unico; reimport/mtime, hide so dress_001*+panties_001* nomes reais GLB nunca body_010*, centro re-medido, variantes antes/fill10/fill10+flat0,5 barriga frontal afastada legivel titjob sem casaco cobrindo (zoom so complemento) + perfil max_local0,30 peito disp~0 olhar" if libera else
"OFFLINE: trio final nao fechado por RELATORIO/MANIFESTO/DONE hash integral e/ou fila Godot ocupada e/ou sem GLB unico, competindo prioridades (perna/bracos/maos/rosto/nadegas-domo); snapshot unico sem polling, nenhum Godot lancado/compilado, nenhum GLB empilhado, dose nao presumida; entrega = decidir_v26 (folha v26 declarando frontal+afastada+barriga+titjob+semcasaco + sem casaco/jaqueta/perto/proxima contraditorio + v30 ou semequivalente declarado) + contrato v26"}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/guarda.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(out["decisao"]); print("v25 manifesto", out["v25_manifesto"], "godot", len(godot), "versoes", nomes, "glb_unico", glb_unico)
for n, f in frentes.items(): print(n, "fechado", f["trio_fechado"], "REL", bool(f["RELATORIO"]), "MAN", f["manifesto_conferencia"], "DONE", f["DONE"], "glbs", f["glbs_n"], "folhas", len(f["folhas_sheets"]))
