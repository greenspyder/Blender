#!/usr/bin/env python3
"""04_testes: confere fontes/extracao/analise - hashes, contagens, rotulos."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes=json.loads((BASE/"out/fontes.json").read_text())
extr=json.loads((BASE/"out/extracao.json").read_text())
analise=(BASE/"out/analise.md").read_text()
checks=[]
def ck(nome,ok,detalhe=""): checks.append({"check":nome,"ok":bool(ok),"detalhe":detalhe})
for nome,v in fontes["videos"].items():
    ck(f"hash_nome_{nome}", v["nome_arquivo_e_o_hash"] and len(v["sha256"])==64, v["sha256"])
ck("spec_tem_os_dois", all(len(v)>=1 for v in fontes["spec"]["ocorrencias"].values()),
   str({k:len(v) for k,v in fontes["spec"]["ocorrencias"].items()}))
ck("reference_frames_v29_28", fontes["reference_frames"]["v29_frames"]==28)
ck("frames_14", len(extr["frames"])==14, str(len(extr["frames"])))
for m in extr["frames"]:
    p=BASE/m["arquivo"]; ck(f"frame_{m['arquivo']}", p.exists() and sha(p)==m["sha256"])
folha=BASE/extr["folha"]["arquivo"]
ck("folha_hash", folha.exists() and sha(folha)==extr["folha"]["sha256"], extr["folha"]["sha256"])
cats={m["categoria"] for m in extr["frames"]}
for precisa in ["tras/outline divisao","tres-quartos/perfil","abertura antes penetracao"]:
    ck(f"categoria_{precisa}", precisa in cats)
for termo in ["JA SALVO","V29","V25","sem equivalente","canal","v24","v25","Grok"]:
    ck(f"analise_contem_{termo}", termo in analise)
ok=all(c["ok"] for c in checks)
(BASE/"resultados").mkdir(exist_ok=True)
(BASE/"resultados/testes.json").write_text(json.dumps(
  {"ok":ok,"n_checks":len(checks),"checks":checks},indent=1,ensure_ascii=False)+"\n")
print(f"testes ok={ok} n={len(checks)} falhas={[c['check'] for c in checks if not c['ok']]}")
assert ok
