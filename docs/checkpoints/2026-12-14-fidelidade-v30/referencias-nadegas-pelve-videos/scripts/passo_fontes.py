#!/usr/bin/env python3
"""01_fontes: verifica hashes/nomes dos 2 videos em spec, reference-frames,
memoria (topicos+diaria), documentacao v67 e estado v24/v25. Somente leitura
fora da frente; hash divergente = parar."""
import hashlib, json, re, subprocess
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
HOME=Path.home()
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
VIDEOS={
 "V29_b1": ("workspace/user/media_library/video/b1/b1dbcb3ed10323ee9dd14c7a93034176bce10a74353840522ff46d0518d25aa4.mp4",
            "b1dbcb3ed10323ee9dd14c7a93034176bce10a74353840522ff46d0518d25aa4"),
 "V25_81": ("workspace/user/media_library/video/81/81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7.mp4",
            "81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7"),
}
out={"videos":{},"spec":{},"reference_frames":{},"memoria":{},"documentacao_v67":{},"nadegas_v24_v25":{}}
for nome,(rel,esperado) in VIDEOS.items():
    p=HOME/rel; h=sha(p)
    assert h==esperado, f"hash divergente {nome}: {h} != {esperado} - PARAR"
    probe=subprocess.check_output(["ffprobe","-v","error","-show_entries",
      "format=duration,size","-show_entries","stream=width,height,r_frame_rate,codec_name",
      "-of","json",str(p)],text=True)
    out["videos"][nome]={"path":"~/"+rel,"sha256":h,"bytes":p.stat().st_size,
                         "nome_arquivo_e_o_hash":p.stem==h,"ffprobe":json.loads(probe)}
spec=HOME/"workspace/rose-1.4.10/phase-2-2/VIDEO_REPRODUCTION_SPEC.md"
txt=spec.read_text(errors="replace").splitlines()
out["spec"]={"path":"~/workspace/rose-1.4.10/phase-2-2/VIDEO_REPRODUCTION_SPEC.md",
             "sha256":sha(spec),"bytes":spec.stat().st_size,"ocorrencias":{}}
for nome,(_,h) in VIDEOS.items():
    out["spec"]["ocorrencias"][nome]=[
        {"linha":i+1,"trecho":l.strip()[:220]} for i,l in enumerate(txt) if h[:8] in l]
for d in ["reference-frames","reference_frames"]:
    p=HOME/"workspace/rose-1.4.10/phase-2-2"/d
    out["reference_frames"][d]=sorted(x.name for x in p.iterdir()) if p.exists() else None
v29=HOME/"workspace/rose-1.4.10/phase-2-2/reference-frames/v29"
out["reference_frames"]["v29_frames"]=len(list(v29.glob("*.png"))) if v29.exists() else 0
out["reference_frames"]["v25_dir_existe"]=(HOME/"workspace/rose-1.4.10/phase-2-2/reference-frames/v25").exists()
# memoria: topicos + diaria (grep hash curto)
for rotulo,alvos in [("topicos",sorted((HOME/"memory/topics").glob("*.md"))),
                     ("diaria",sorted((HOME/"memory").glob("2026-12-*.md")))]:
    hits=[]
    for f in alvos:
        for i,l in enumerate(f.read_text(errors="replace").splitlines()):
            if "b1dbcb3e" in l or "81209057" in l or re.search(r"\bV2[59]\b",l):
                hits.append({"arquivo":str(f.relative_to(HOME)),"linha":i+1,"trecho":l.strip()[:220]})
    out["memoria"][rotulo]=hits[:40]
doc=HOME/"workspace/scratch/documentacao-passagem-grok-01-v67-2026-12-14"
for f in ["RELATORIO.md","PASSAGEM_GROK_01.md","INDICE_PATHS_HASHES.md"]:
    p=doc/f
    if p.exists():
        t=p.read_text(errors="replace")
        out["documentacao_v67"][f]={"sha256":sha(p),"bytes":p.stat().st_size,
            "mencoes_hash_b1":t.count("b1dbcb3e"),"mencoes_hash_81":t.count("81209057")}
for v in ["v24","v25"]:
    d=HOME/f"workspace/scratch/nadegas-pose-deformacao-{v}-2026-12-14"
    info={"dir":str(d.relative_to(HOME)),"existe":d.exists(),
          "DONE":(d/"DONE").exists(),"RELATORIO":(d/"RELATORIO.md").exists(),
          "MANIFESTO":(d/"MANIFESTO.json").exists()}
    if (d/"RELATORIO.md").exists(): info["RELATORIO_sha256"]=sha(d/"RELATORIO.md")
    out["nadegas_v24_v25"][v]=info
out["BRIEF.json"]=sha(BASE/"BRIEF.json")
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps(out,indent=1,ensure_ascii=False)+"\n")
print(json.dumps({"videos":{k:v["sha256"] for k,v in out["videos"].items()},
  "spec_ocorrencias":{k:len(v) for k,v in out["spec"]["ocorrencias"].items()},
  "v29_frames":out["reference_frames"]["v29_frames"],
  "v25_dir":out["reference_frames"]["v25_dir_existe"],
  "doc_v67_hashes":{k:(v["mencoes_hash_b1"],v["mencoes_hash_81"]) for k,v in out["documentacao_v67"].items()},
  "v24_v25":out["nadegas_v24_v25"]},ensure_ascii=False))
