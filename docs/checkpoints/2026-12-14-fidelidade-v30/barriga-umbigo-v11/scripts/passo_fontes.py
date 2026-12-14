#!/usr/bin/env python3
"""01_fontes v11: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
import json
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v10-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v10-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v10-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v10-2026-12-14/receita_unificado_pelve_circulo.json",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_zoom_material_v9.png",
 "../pelve-v14-2026-12-14/RELATORIO_V14.md",
 "../pelve-v14-2026-12-14/checkpoint.json",
 "../pelve-v14-2026-12-14/MANIFESTO_V14.sha256",
 "../circulo-preto-barriga-titjob-v15-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v15-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v15-2026-12-14/out/contrato_v15.md",
 "../circulo-preto-barriga-titjob-v15-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v10-2026-12-14/RELATORIO.md":"14a5704f391ffc94c4a912420e161dcc08cd24b879d26390d09d81f5f8cef6ba",
 "../barriga-umbigo-v10-2026-12-14/MANIFESTO.json":"fe18d3f62a467b5386db63aa5d615a2c4ce5ee2e98e04fdc4de2a12700e700b2",
 "../barriga-umbigo-v10-2026-12-14/checkpoint.json":"881dab70f3ec1cd6a49e0992725641aa128fbc9215bce0f0b5e3e84fccdd57f8",
 "../barriga-umbigo-v10-2026-12-14/receita_unificado_pelve_circulo.json":"5f6d640631e0e15362199c5cd9d0a28319ae3369fd54bac44756a6546b66c505"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado-v11/pelve-v15 vivas sao snapshot em coordenacao, nao input hash"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
