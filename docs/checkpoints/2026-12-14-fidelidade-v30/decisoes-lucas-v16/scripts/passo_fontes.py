#!/usr/bin/env python3
import hashlib, json, pathlib
BASE=pathlib.Path(__file__).resolve().parent.parent
S=BASE.parent
def sha(p): return hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
esperado={"pacote_v14_indice":("pacote-decisao-v14-2026-12-14/INDICE.md","689d831c0a84819984d6cfe3a3da45bc46218cb3ba7b8dbf90caf003b720f67c"),"pacote_v14_manifesto":("pacote-decisao-v14-2026-12-14/MANIFESTO_V14.sha256","913002cbe539f2f440c1c03471c16725ebd2105528aefeb05c95367c8bd30234"),"questionario_v15_indice":("decisoes-lucas-v15-2026-12-14/INDICE.md","54da7b8ee4f9a4bd5c4529bfc4e6c993a50219a1464cc92fe8a181f429111fbd"),"questionario_v15_manifesto":("decisoes-lucas-v15-2026-12-14/MANIFESTO_V15.sha256","dd393cec9839677ecc2d3e13f26cc93262227b823ef09b22a884f70d1a288b89")}
fontes={}
for k,(rel,exp) in esperado.items():
    h=sha(S/rel); assert h==exp,(k,h,exp); fontes[k]={"path":"scratch/"+rel,"sha256":h}
fontes["BRIEF.json"]=sha(BASE/"BRIEF.json")
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"fontes_sha256":fontes},indent=1,ensure_ascii=False)+"\n")
print("fontes ok",list(fontes))
