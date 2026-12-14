#!/usr/bin/env python3
"""Fontes v2: v1 verificada + candidato v11 por hash + barriga v9 (trio?)."""
import hashlib, json, time
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent; SCR=BASE.parent
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
esperados={
 "v1/RELATORIO.md":(SCR/"circulo-preto-barriga-titjob-2026-12-14/RELATORIO.md","8b924c93fa83a7899b065b57965afd26883a77a10e028a7ff6ad63ab62e10eab"),
 "v1/sheets/folha_fix.png":(SCR/"circulo-preto-barriga-titjob-2026-12-14/sheets/folha_fix.png","277cbf30f0762bdfe43d52cd56a339c0726b0f42b1305f4bff6da4efc7fc0bee"),
 "v1/sheets/folha_v30_lado_a_lado.png":(SCR/"circulo-preto-barriga-titjob-2026-12-14/sheets/folha_v30_lado_a_lado.png","4fa2775bbac6473d449b095017ddd7a59bd01eb30217132bca67d4a041bbe6de"),
 "v1/MANIFESTO.sha256":(SCR/"circulo-preto-barriga-titjob-2026-12-14/MANIFESTO.sha256","50f0a7f509548c57ddd7b4f1d7bcf5286acbfc9c6bfee75534c693f21eaa3ab6"),
 "v1/proj/cage.glb":(SCR/"circulo-preto-barriga-titjob-2026-12-14/proj/cage.glb","5d7bb3dd6a8bc3b2be8039f0752f485b3040c244ad47f5b708a1528229a41e62"),
 "v11/proj/v11_unificado.glb":(SCR/"corpo-unificado-v11-2026-12-14/proj/v11_unificado.glb","f18f018a72d6ef445980e3f023794fbadf1b356cb989d43f0d526579c3df677f"),
 "copia_local/proj/v11_unificado.glb":(BASE/"proj/v11_unificado.glb","f18f018a72d6ef445980e3f023794fbadf1b356cb989d43f0d526579c3df677f"),
}
fontes={}
for k,(p,exp) in esperados.items():
 h=sha(p); fontes[k]=h
 assert h==exp, f"hash diverge {k}: {h} != {exp}"
def trio(d):
 return {"RELATORIO.md":(d/"RELATORIO.md").exists(),
  "folhas_png":sorted(x.name for x in (d/"sheets").glob("*.png")) if (d/"sheets").exists() else [],
  "MANIFESTO":[x.name for x in d.glob("MANIFESTO*")]}
out={"fontes_sha256":fontes,"verificado_em_unix":time.time(),
 "trio_corpo_unificado_v11":trio(SCR/"corpo-unificado-v11-2026-12-14"),
 "trio_barriga_umbigo_v9":trio(SCR/"barriga-umbigo-v9-2026-12-14"),
 "decisao_base":"trio incompleto nos dois na verificacao => candidato v11 f18f018a usado SO como base de re-medicao declarada (nao fonte fechada, nao empilhado com v9); receita offline + render na copia local por hash",
 "clausula":"Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps(out,indent=1,ensure_ascii=False)+"\n")
print(json.dumps(out,indent=1,ensure_ascii=False))
