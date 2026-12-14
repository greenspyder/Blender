#!/usr/bin/env python3
"""Guarda v9 snapshot unico sem polling: base v8 por hash + trio + fila + GLB unico.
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
v8 = S / "circulo-preto-barriga-titjob-v8-2026-12-14"
esperado = {"RELATORIO.md": "b5c429cf8aab769c3a7cae1e32b228fd4d2e749198afec3e4eff4e77bbb867e7",
"MANIFESTO.sha256": "d1df16bdc838b6ae77614e7f2b8852b381cdf70d493057c8078381d145b382be",
"checkpoint.json": "4ea0dc81519c479997ccc9e3a47fb794272b63d68f5260130eb3863d3e02eb56",
"DONE": "fa257924c2460441d4d668ee0831615514c98432534e4b2d23d0072349bb43f6",
"out/guarda.json": "bc4d55ca19b2616bc43a2f7950c8dad45d170ce8b1fd8abb9ed3c1f93b3597fa",
"out/decisao_v8.json": "139275a855d168d805026ab52565c1c57244fe00ee7d22d572cbce0722ab4ebd",
"out/contrato_v8.md": "49eb85d0a7d0e9a34e41920bb0cf05ab704fdb4b3d30e96e66b14ab3f86ab1a3",
"out/navel_mask_uniforms.gdshaderinc": "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855",
"sheets/folha_v2_referencia.png": "b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
conf = {k: {"esperado": v, "medido": h(v8 / k), "ok": h(v8 / k) == v} for k, v in esperado.items()}
assert all(v["ok"] for v in conf.values()), conf
man = (v8 / "MANIFESTO.sha256").read_text().splitlines()
ok = sum(1 for ln in man if h(v8 / ln.split("  ", 1)[1]) == ln.split("  ", 1)[0])
nomes = {k: mais_nova(k) for k in ["corpo-unificado", "barriga-umbigo", "titjob-squeeze"]}
frentes = {n: trio(n) for n in nomes.values() if n}
trio_ok = bool(frentes) and all(f["trio_fechado"] for f in frentes.values())
glb_unico = bool(nomes.get("corpo-unificado")) and frentes[nomes["corpo-unificado"]]["glbs_n"] == 1
libera = trio_ok and not godot and glb_unico
out = {"clausula": "Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"v8_conferencia": conf, "v8_manifesto": f"{ok}/{len(man)}", "versoes_mais_novas": nomes, "frentes": frentes,
"godot_rodando_n": len(godot), "godot_rodando": godot, "trio_final_fechado": trio_ok,
"glb_unico_corpo_unificado": glb_unico,
"decisao": "RENDERIZAR: trio fechado hash+folha, fila livre, GLB unico; reimport/mtime, hide dress_001*+panties_001* body_010* mantido DIAG rotulado, centro re-medido, variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil max_local0,30 peito disp~0 olhar" if libera else
"OFFLINE: trio final nao fechado por hash+folha e/ou fila Godot ocupada e/ou sem GLB unico, competindo prioridades (perna/bracos/maos/rosto); snapshot unico sem polling, nenhum Godot lancado/compilado, nenhum GLB empilhado, dose nao presumida; entrega = decidir_v9 (dispensa NENHUMA_DOSE exige hide/V30; validar_aplicacao fill/flat/centro/sigma) + contrato v9"}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/guarda.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(out["decisao"]); print("v8 manifesto", out["v8_manifesto"], "godot", len(godot), "versoes", nomes, "glb_unico", glb_unico)
