#!/usr/bin/env python3
"""01_fontes v12: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v11-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v11-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v11-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v11-2026-12-14/receita_contrato_v11.json",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png",
 "../pelve-v14-2026-12-14/RELATORIO_V14.md",
 "../pelve-v14-2026-12-14/checkpoint.json",
 "../pelve-v14-2026-12-14/MANIFESTO_V14.sha256",
 "../circulo-preto-barriga-titjob-v16-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v16-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v16-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v16-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v11-2026-12-14/RELATORIO.md":"e5cea4a49cc6b29680fac37089be39637b7d9e99707dce5e9c45c62735444102",
 "../barriga-umbigo-v11-2026-12-14/MANIFESTO.json":"03151edd4244dcac7592ac913fb1dffa41ee167f1ea1120e68713fdd679a20ab",
 "../barriga-umbigo-v11-2026-12-14/checkpoint.json":"a2177140dbb48645f2e83b466e8c12c21dce6a7577ad644f880f1831326f4c23",
 "../barriga-umbigo-v11-2026-12-14/receita_contrato_v11.json":"cfcbe2025a73c457088f6f1a37268c3a115b0c9cf14626a09407b15cdb4b881e"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado-v11/pelve-v15 vivas sao snapshot em guarda, nao input hash"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
