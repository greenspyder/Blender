#!/usr/bin/env python3
"""Guarda v4 sem polling: base v3 por hash + trio final + fila Godot (snapshot unico)."""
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
v3=S/"circulo-preto-barriga-titjob-v3-2026-12-14"
esperado={"RELATORIO.md":"a49bcc7055ac6e981c8e9f92b527639f8a348be1b35d85e69a1c144d84720d5e",
"MANIFESTO.sha256":"9b5998af8b4d12d50b8fcf0586e16d78e9f1abff142f6ec5cf947f8ad7722c8a",
"checkpoint.json":"0bbe281357862a53fc86e40c39e46c046a10e2ce514c4c84db6a4ef084a4a0dc",
"DONE":"1e2be72d4b38f2b5601c267815f08e2d8a21a0d9489241c6661bb9320068d2b5",
"out/contrato_remedicao_final.md":"8a36d00e2ff7339763e486248f2c1d3a04563fae46525aac6a42659a108191f7",
"out/auditoria_flat05.json":"088a9daf04531167352633a8597bddd62ca75339e9f53aa9a67ba192514bd5db",
"out/guarda.json":"7b6a8d9b7780693fbb65b365ff898c6c6d84e729858e1f44a03cc0b7c5d1de33"}
conf={k:{"esperado":v,"medido":h(v3/k),"ok":h(v3/k)==v} for k,v in esperado.items()}
man=(v3/"MANIFESTO.sha256").read_text().splitlines()
ok=sum(1 for ln in man if h(v3/ln.split("  ",1)[1])==ln.split("  ",1)[0])
nomes={k:mais_nova(k) for k in ["corpo-unificado","barriga-umbigo","titjob-squeeze"]}
frentes={n:trio(n) for n in nomes.values() if n}
trio_ok=bool(frentes) and all(f["trio_fechado"] for f in frentes.values())
out={"clausula":"Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"v3_conferencia":conf,"v3_manifesto":f"{ok}/{len(man)}","versoes_mais_novas":nomes,"frentes":frentes,
"godot_rodando_n":len(godot),"godot_rodando":godot,"trio_final_fechado":trio_ok,
"decisao":"RENDERIZAR" if (trio_ok and not godot) else "OFFLINE: trio final nao fechado por hash e/ou fila Godot ocupada competindo prioridades (perna/bracos/maos/rosto); sem polling, nenhum Godot lancado, nenhum GLB empilhado, dose nao presumida; entrega = recentrar mask base final offline"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/guarda.json").write_text(json.dumps(out,indent=1,ensure_ascii=False)+"\n")
print(out["decisao"]); print("v3 manifesto",out["v3_manifesto"],"godot",len(godot),"versoes",nomes)
