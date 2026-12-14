#!/usr/bin/env python3
"""Guarda v6 snapshot unico sem polling: base v5 por hash + trio + fila Godot."""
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
v5=S/"circulo-preto-barriga-titjob-v5-2026-12-14"
esperado={"RELATORIO.md":"f012be5b791e1dd803b2693d7229591864dfaf1b71dc6a5bd9b62ca485edbf56",
"MANIFESTO.sha256":"de008e73ed81c4d47a9780fd916c90698f16848318bc69a831a69c897668c4de",
"checkpoint.json":"5030e17e2eeb581eed541cb57ec5bd1609fbd4be26fc8667dffb15cd6b8eaca9",
"DONE":"5751421f019ecec8bc4d680821c9985a7af7867e0ea9a8a2b10b2fb3c31d0c5e",
"out/validacao_snippet.json":"ce9321339b9c509a0588ee3c17d4c00c88c77325630e9dccd451bdd1f1ded8fb",
"out/contrato_v5.md":"2e2f0b5588cbdc351108b68a8737363c8a8e627418bae96f18b479334a20b7bb",
"out/navel_mask_uniforms.gdshaderinc":"5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855"}
conf={k:{"esperado":v,"medido":h(v5/k),"ok":h(v5/k)==v} for k,v in esperado.items()}
man=(v5/"MANIFESTO.sha256").read_text().splitlines()
ok=sum(1 for ln in man if h(v5/ln.split("  ",1)[1])==ln.split("  ",1)[0])
nomes={k:mais_nova(k) for k in ["corpo-unificado","barriga-umbigo","titjob-squeeze"]}
frentes={n:trio(n) for n in nomes.values() if n}
trio_ok=bool(frentes) and all(f["trio_fechado"] for f in frentes.values())
out={"clausula":"Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.",
"v5_conferencia":conf,"v5_manifesto":f"{ok}/{len(man)}","versoes_mais_novas":nomes,"frentes":frentes,
"godot_rodando_n":len(godot),"godot_rodando":godot,"trio_final_fechado":trio_ok,
"decisao":"RENDERIZAR" if (trio_ok and not godot) else "OFFLINE: trio final nao fechado por hash e/ou fila Godot ocupada competindo prioridades (perna/bracos/maos/rosto); snapshot unico sem polling, nenhum Godot lancado/compilado, nenhum GLB empilhado, dose nao presumida; entrega = sensibilidade 2D/3D da mask + preflight executavel da base final + contrato v6"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/guarda.json").write_text(json.dumps(out,indent=1,ensure_ascii=False)+"\n")
print(out["decisao"]); print("v5 manifesto",out["v5_manifesto"],"godot",len(godot),"versoes",nomes)
