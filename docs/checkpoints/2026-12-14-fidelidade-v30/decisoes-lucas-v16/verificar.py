import hashlib, json, pathlib, subprocess, sys
out=pathlib.Path(__file__).parent
name="MANIFESTO_V15.sha256" if "pacote" in out.name else "MANIFESTO_V16.sha256"
EXCL={"checkpoint.json","DONE","eventos.jsonl",".lock","verificacao.json"}
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
lines=[]
for p in sorted(out.rglob("*")):
    if p.is_file() and p.name!=name and p.name not in EXCL and "__pycache__" not in p.parts:
        lines.append(f"{sha(p)}  {p.relative_to(out)}")
(out/name).write_text("\n".join(lines)+"\n")
r=subprocess.run(["sha256sum","-c",name],cwd=out,capture_output=True,text=True)
ok=r.stdout.count(": OK"); total=len(lines)
res={"manifesto":name,"arquivos":total,"sha256sum_c_ok":ok,"exit":r.returncode,
     "excluidos_declarados":sorted(EXCL),"indice_sha256":sha(out/"INDICE.md"),
     "manifesto_sha256":sha(out/name)}
(out/"verificacao.json").write_text(json.dumps(res,ensure_ascii=False,indent=1)+"\n")
print(res)
sys.exit(0 if r.returncode==0 and ok==total else 1)
