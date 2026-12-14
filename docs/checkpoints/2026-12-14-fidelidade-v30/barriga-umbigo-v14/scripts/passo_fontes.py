#!/usr/bin/env python3
"""01_fontes v14: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v13-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v13-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v13-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v13-2026-12-14/receita_contrato_v13.json",
 "../barriga-umbigo-v13-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png",
 "../pelve-v14-2026-12-14/RELATORIO_V14.md",
 "../pelve-v14-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v13-2026-12-14/RELATORIO.md":"de7aace0fc1393408dae10a0993d2d3e934ddeff04b084421495b4e04481aa49",
 "../barriga-umbigo-v13-2026-12-14/MANIFESTO.json":"4ffb688723a409efe84e64022b50697ad6d64740676bd828a5fecc6be21de4bc",
 "../barriga-umbigo-v13-2026-12-14/checkpoint.json":"14b3e0d9addf30242a119d1ab33e08f11aac492e944c3becc7416d6218871a79",
 "../barriga-umbigo-v13-2026-12-14/receita_contrato_v13.json":"11cddd2ae2d5e3b1bd3b6e36f92e19b4a2f9e14ba9e47c3b77db44deb54e934f",
 "../barriga-umbigo-v13-2026-12-14/out/guarda.json":"182292f9b1f2a55f9f093f3ea72045acc6d149e254f8881946eef8f2fe59f9a3",
 "../barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py":"23afedde3489e752490462be499387dc1f21b12cf84b542ee212f3a890c946ea",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py":"21ba9bebc587c407a284af19b61954a6a0640d2c90bb5be4e739f45b03ffeffa",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py":"e8a8c01ea76a094dd53deea91e9270f66369f3aed778ac68e82e8b27bc360a51",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png":"7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/checkpoint.json":"257d6920069f78fd2df53dafe08ff28dbd54f65a6b2069bd419173c3688027f3",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/sheets/folha_v2_referencia.png":"b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado-v11/pelve-v15 vivas sao snapshot em guarda, nao input hash"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
