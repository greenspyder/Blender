#!/usr/bin/env python3
"""Guarda condicoes finais v3: trio unificado/barriga/squeeze + fila + v2 por hash."""
import hashlib, json, os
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
godot=[]
for pid in filter(str.isdigit, os.listdir("/proc")):
    try: cmd=Path(f"/proc/{pid}/cmdline").read_bytes().replace(b"\0",b" ").decode(errors="ignore")
    except OSError: continue
    if "Godot_v" in cmd and "--script" in cmd: godot.append({"pid":int(pid),"cmd":cmd.strip()[:160]})
v2=S/"circulo-preto-barriga-titjob-v2-2026-12-14"
esperado={"RELATORIO.md":"02f8be35cb4d16d3884e72d3a66526e1f155e33db7777ecd862185fa89b9d7dc",
"sheets/folha_antes_depois_v30.png":"b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f",
"out/metricas.json":"44f0273fac56ab168b06532f4990559c8f90fed48a1db1e48b3aecb35040c69e",
"MANIFESTO.sha256":"6d197c7f0d3f33b51f83f793f5def130f1f6c4c415d91227a633a33eac2a32a6",
"checkpoint.json":"1339f66151561b6b15170f790e982c6afafd6d9e1c8fb2c22054dc6fc073f1d1",
"DONE":"058280b97f662f829c3fd02e862ab1a49244a68c114d3af368e9de3c7c6f40f4"}
conf={k:{"esperado":v,"medido":h(v2/k),"ok":h(v2/k)==v} for k,v in esperado.items()}
man=(v2/"MANIFESTO.sha256").read_text().splitlines()
ok=sum(1 for ln in man if h(v2/ln.split("  ",1)[1])==ln.split("  ",1)[0])
frentes={n:trio(n) for n in ["corpo-unificado-v11-2026-12-14","barriga-umbigo-v9-2026-12-14",
                             "titjob-squeeze-v33-2026-12-14","titjob-squeeze-v32-2026-12-14"]}
# squeeze final = versao mais nova (v33); v32 fechada nao e a final se v33 viva
trio_ok=all(frentes[n]["trio_fechado"] for n in list(frentes)[:3])
out={"clausula":"Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"v2_conferencia":conf,"v2_manifesto":f"{ok}/{len(man)}","frentes":frentes,
"godot_rodando_n":len(godot),"godot_rodando":godot,
"trio_final_fechado":trio_ok,
"decisao":"RENDERIZAR" if (trio_ok and not godot) else "OFFLINE: trio final nao fechado por hash e/ou fila Godot ocupada competindo prioridades (perna/bracos/maos/rosto); nenhum Godot lancado por esta frente, nenhum GLB empilhado, dose nao presumida"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/guarda.json").write_text(json.dumps(out,indent=1,ensure_ascii=False)+"\n")
print(out["decisao"]); print("v2 manifesto",out["v2_manifesto"],"godot",len(godot))
