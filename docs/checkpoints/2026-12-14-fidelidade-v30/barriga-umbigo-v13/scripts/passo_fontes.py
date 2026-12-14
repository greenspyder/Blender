#!/usr/bin/env python3
"""01_fontes v13: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v12-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v12-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v12-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v12-2026-12-14/receita_contrato_v12.json",
 "../barriga-umbigo-v12-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png",
 "../pelve-v14-2026-12-14/RELATORIO_V14.md",
 "../pelve-v14-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v16-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v16-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v16-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v16-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v12-2026-12-14/RELATORIO.md":"c22d2b18dc7ead533de7044c5a81e880fe8f1701e7a10329caa110757c9fa69d",
 "../barriga-umbigo-v12-2026-12-14/MANIFESTO.json":"f812e2ee713239e97d43833815b5f978cf2df0a024c12a23f2b4bc0a428c3ca9",
 "../barriga-umbigo-v12-2026-12-14/checkpoint.json":"a0429e457a7a43c1b259b5de0ed5976997fec26e03ec407f3f3d10a4c4246876",
 "../barriga-umbigo-v12-2026-12-14/receita_contrato_v12.json":"c29d8890e43fced82091f8e1ce7e1d62c5aecb958e0b7d6e0edd809420058c64",
 "../barriga-umbigo-v12-2026-12-14/out/guarda.json":"cbe8f267c646cb13d2cf0b2fc6ead9517ec736f21d2641e9a0a98f00bdb95e20",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py":"21ba9bebc587c407a284af19b61954a6a0640d2c90bb5be4e739f45b03ffeffa"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado-v11/pelve-v15/circulo-v17 vivas sao snapshot em guarda, nao input hash"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
