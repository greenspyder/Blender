#!/usr/bin/env python3
import hashlib, json, pathlib
BASE=pathlib.Path(__file__).resolve().parent.parent
S=BASE.parent
def sha(p): return hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
esperado={"pacote_v15_indice":("pacote-decisao-v15-2026-12-14/INDICE.md","5967381f62c59b4b7bc041e8b585711f4504854e2331234299ac1b15d910bce2"),"pacote_v15_manifesto":("pacote-decisao-v15-2026-12-14/MANIFESTO_V15.sha256","b1d75c09ad85e5a9f2679e4b75d22c1d619eb68f4e13520818b58c50b29b981f"),"questionario_v16_indice":("decisoes-lucas-v16-2026-12-14/INDICE.md","d22f39079fe5cd982488dfd8fad7c87b19ed28cec8fbfe7c7226150208e94cc5"),"questionario_v16_manifesto":("decisoes-lucas-v16-2026-12-14/MANIFESTO_V16.sha256","45e352c3549597a9157aa89e55f701cef82cba66d46ac0dc26d5a856d50f0db0")}
fontes={}
for k,(rel,exp) in esperado.items():
    h=sha(S/rel); assert h==exp,(k,h,exp); fontes[k]={"path":"scratch/"+rel,"sha256":h}
fontes["BRIEF.json"]=sha(BASE/"BRIEF.json")
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"fontes_sha256":fontes},indent=1,ensure_ascii=False)+"\n")
print("fontes ok",list(fontes))
