#!/usr/bin/env python3
"""Guarda v30 snapshot unico sem polling: base v29 por hash integral + trio + fila + GLB unico.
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
v29 = S / "circulo-preto-barriga-titjob-v29-2026-12-14"
esperado = {'RELATORIO.md': 'a401919964e7e6cc4c826a2dc89fb4530e7f3ad2cbe382dec8f1644b44bb328e', 'MANIFESTO.sha256': '9fc72d8c27b2c19ba640647fd8e0ae9a9030f22b17f404fe14fd3b01f12df546', 'checkpoint.json': 'c7f6b8c42625072cbd13eee00ed3817ab0e6b06ec140852ba8e70fe2f04a4c90', 'DONE': 'f8ddf527db13917bd3549f2076fd513f16242f2db63bb6c4096392a216488910', 'BRIEF.json': '5919ff42d3c0a1be43ce1fb08c9fffbde06ae54f4c1fa3c06d3e543bcecf3ef3', 'front.json': '1e685175fe001cf94f903b32a3ebc24af2e029b33c2d1b45dc780745ff5aa331', 'out/guarda.json': 'e9d4d9112c60d0cc75d4079869f04a0240bc2103b7ded89f40169ce73539997a', 'out/decisao_v29.json': '926c32f48e14bbecd1f71b938f06bce34ebb2d5ae7cc49d486ddeacfdfdb0079', 'out/contrato_v29.md': '997d4ab034e1146353b27b2f900287fdf5d1be6d736ac31dee344b7b4c4e64ea', 'out/navel_mask_uniforms.gdshaderinc': '5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855', 'scripts/decisao_v29.py': '29bb26aa004bd9ea9befa277e62d68d4666ca6b52a15f3c7d6bc81531e42dac1', 'sheets/folha_v2_referencia.png': 'b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f'}
conf = {k: {"esperado": v, "medido": h(v29 / k), "ok": h(v29 / k) == v} for k, v in esperado.items()}
assert all(v["ok"] for v in conf.values()), conf
man = (v29 / "MANIFESTO.sha256").read_text().splitlines()
ok = sum(1 for ln in man if h(v29 / ln.split("  ", 1)[1]) == ln.split("  ", 1)[0])
nomes = {k: mais_nova(k) for k in ["corpo-unificado", "barriga-umbigo", "titjob-squeeze"]}
frentes = {n: trio(n) for n in nomes.values() if n}
trio_ok = bool(frentes) and len(frentes) == 3 and all(f["trio_fechado"] for f in frentes.values())
glb_unico = bool(nomes.get("corpo-unificado")) and frentes[nomes["corpo-unificado"]]["glbs_n"] == 1
libera = trio_ok and not godot and glb_unico
out = {"clausula": "Validacao SEM ROUPA de verdade, casaco oculto quando julgamento Lucas declarar; vista de julgamento legivel e afastada mostrando a parte (circulo: barriga frontal afastada legivel na titjob sem casaco cobrindo, zoom so complemento, render que nao mostra a parte nao conta); V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"hide_normativo": "so dress_001*+panties_001*; nunca body_010* no hide normativo; casaco body_010 oculto na vista de julgamento e excecao Lucas 17:22-17:26 rotulada a parte, nao hide normativo nem prova de dose (DIAG com body_010 oculto nao e validacao normativa)",
"v29_conferencia": conf, "v29_manifesto": f"{ok}/{len(man)}", "versoes_mais_novas": nomes, "frentes": frentes,
"godot_rodando_n": len(godot), "godot_rodando": godot, "trio_final_fechado": trio_ok,
"glb_unico_corpo_unificado": glb_unico,
"decisao": "RENDERIZAR: trio fechado hash integral+folha, fila livre, GLB unico; reimport/mtime, hide normativo so dress_001*+panties_001* nomes reais GLB nunca body_010*; casaco body_010 oculto so na vista de julgamento como excecao Lucas 17:22-17:26 rotulada, centro re-medido, variantes antes/fill10/fill10+flat0,5 barriga frontal afastada legivel titjob sem casaco cobrindo (zoom so complemento) + perfil max_local0,30 peito disp~0 olhar" if libera else
"OFFLINE: trio final nao fechado por RELATORIO/MANIFESTO/DONE hash integral e/ou fila Godot ocupada e/ou sem GLB unico, competindo prioridades (perna/bracos/maos/rosto/nadegas-domo); snapshot unico sem polling, nenhum Godot lancado/compilado, nenhum GLB empilhado, dose nao presumida; entrega = decidir_v30 (folha v30 declarando frontal+afastada+barriga+titjob+semcasaco+v30/semequivalente sem negacao, sem vista contraria costas/posterior/aerea/zenital, sem roupa sinonima macacao/vestimenta/camiseta/agasalho, sem turva/nebulosa/suja/tremida/longe) + contrato v30"}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/guarda.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(out["decisao"]); print("v29 manifesto", out["v29_manifesto"], "godot", len(godot), "versoes", nomes, "glb_unico", glb_unico)
for n, f in frentes.items(): print(n, "fechado", f["trio_fechado"], "REL", bool(f["RELATORIO"]), "MAN", f["manifesto_conferencia"], "DONE", f["DONE"], "glbs", f["glbs_n"], "folhas", len(f["folhas_sheets"]))
