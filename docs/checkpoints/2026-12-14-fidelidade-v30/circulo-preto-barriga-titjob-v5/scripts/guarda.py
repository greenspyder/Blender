#!/usr/bin/env python3
"""Guarda v5 snapshot unico sem polling: base v4 por hash + trio + fila Godot."""
import hashlib, json, os, re
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent; S=BASE.parent
def h(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest() if Path(p).is_file() else None
def trio(d):
    d=S/d
    rel=sorted(p.name for p in d.glob("RELATORIO*.md")); man=sorted(p.name for p in d.glob("MANIFESTO*"))
    folhas=sorted(p.name for p in (d/"sheets").glob("*.png")) if (d/"sheets").is_dir() else []
    return {"dir":str(d),"RELATORIO":rel,"MANIFESTO":man,"folhas_sheets":folhas,
            "DONE":(d/"DONE").is_file(),"checkpoint":(d/"checkpoint.json").is_file(),
            "trio_fechado":bool(rel and man and folhas and (d/"DONE").is_file())}
def mais_nova(padrao):
    cands=[]
    for d in S.glob(padrao+"-v*-2026-12-14"):
        m=re.search(r"-v(\d+)-",d.name)
        if m: cands.append((int(m.group(1)),d.name))
    return max(cands)[1] if cands else None
godot=[]
for pid in filter(str.isdigit, os.listdir("/proc")):
    try: cmd=Path(f"/proc/{pid}/cmdline").read_bytes().replace(b"\0",b" ").decode(errors="ignore")
    except OSError: continue
    if "Godot_v" in cmd and "--script" in cmd: godot.append({"pid":int(pid),"cmd":cmd.strip()[:160]})
v4=S/"circulo-preto-barriga-titjob-v4-2026-12-14"
esperado={"RELATORIO.md":"7758ff20897505404510123abb03d7c4b312e70e0efbe20adef898ba1f23096b",
"MANIFESTO.sha256":"93f9ead26edd1ba277fa6d07062a4910a69442818ec94142c1ca37e06afd2559",
"checkpoint.json":"266ec429bf2385678060128e684c27857a54df4e1c5daf6fc3d313f6d6b4a8e8",
"DONE":"41bb874418187c1207e8aceb57fe166d50e200bc8e86006abe7339f3bb45b57d",
"out/recentrar_mask.json":"db87d3c451c3315d1baa1c064d98b08d90dd7793801e57341e4db297d6e8f2a2",
"out/navel_mask_uniforms.gdshaderinc":"5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855",
"out/contrato_v4.md":"66b725972cd7eb6592ee72ee16a6a4d0b537604343bf9c4d965175dc21ff14ef"}
conf={k:{"esperado":v,"medido":h(v4/k),"ok":h(v4/k)==v} for k,v in esperado.items()}
man=(v4/"MANIFESTO.sha256").read_text().splitlines()
ok=sum(1 for ln in man if h(v4/ln.split("  ",1)[1])==ln.split("  ",1)[0])
nomes={k:mais_nova(k) for k in ["corpo-unificado","barriga-umbigo","titjob-squeeze"]}
frentes={n:trio(n) for n in nomes.values() if n}
trio_ok=bool(frentes) and all(f["trio_fechado"] for f in frentes.values())
out={"clausula":"Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"v4_conferencia":conf,"v4_manifesto":f"{ok}/{len(man)}","versoes_mais_novas":nomes,"frentes":frentes,
"godot_rodando_n":len(godot),"godot_rodando":godot,"trio_final_fechado":trio_ok,
"decisao":"RENDERIZAR" if (trio_ok and not godot) else "OFFLINE: trio final nao fechado por hash e/ou fila Godot ocupada competindo prioridades (perna/bracos/maos/rosto); snapshot unico sem polling, nenhum Godot lancado/compilado, nenhum GLB empilhado, dose nao presumida; entrega = validar snippet estaticamente + contrato centro ancora"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/guarda.json").write_text(json.dumps(out,indent=1,ensure_ascii=False)+"\n")
print(out["decisao"]); print("v4 manifesto",out["v4_manifesto"],"godot",len(godot),"versoes",nomes)
