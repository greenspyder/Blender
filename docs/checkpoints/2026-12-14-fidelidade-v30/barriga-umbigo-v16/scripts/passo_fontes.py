#!/usr/bin/env python3
"""01_fontes v16: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v15-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v15-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v15-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v15-2026-12-14/DONE",
 "../barriga-umbigo-v15-2026-12-14/receita_contrato_v15.json",
 "../barriga-umbigo-v15-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v15-2026-12-14/metricas.json",
 "../barriga-umbigo-v15-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v14-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v15-2026-12-14/RELATORIO.md":"d2a2c78cdf86de5836a101a81cae7ba28302cad0bdc19223b3a8927e2906cfe5",
 "../barriga-umbigo-v15-2026-12-14/MANIFESTO.json":"62458c1a67e63fb585861dd1787acc02ae8b1b90e0521bb77ec3b8649ea33ac1",
 "../barriga-umbigo-v15-2026-12-14/checkpoint.json":"b27d284c4fe2a813d7ead4f3638aae7fee5eb85f394360f0f62a067bda7aaa72",
 "../barriga-umbigo-v15-2026-12-14/DONE":"f9e56a37bd35cc5655dd0d1775dacbb07e7df1f4e6e86cddf2db2f7f1db8947a",
 "../barriga-umbigo-v15-2026-12-14/receita_contrato_v15.json":"464e3e002026103964ee005528a1026478148b4c69f432a7381285af35f68a11",
 "../barriga-umbigo-v15-2026-12-14/out/guarda.json":"5940e74a29b6d47db3824dd768d7cfd30a8b3f4537f3e1067e9124efb0466e0d",
 "../barriga-umbigo-v15-2026-12-14/metricas.json":"d175f558f9c8e3aecfc9554661de8e0eefedbfed330a6eafced549065b7eceb2",
 "../barriga-umbigo-v15-2026-12-14/scripts/gerar_guarda.py":"b676ed1c3a30fb3f2b3866832db8c830ef537939d08dc6bbaee3ffa09fb0d676",
 "../barriga-umbigo-v14-2026-12-14/scripts/gerar_guarda.py":"85f28c8e5ecf77c47cea04e98fb5e92badde1a218622c8371aabe2ffbe227434",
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
 "nota":"somente fontes fechadas; unificado/pelve/circulo-v18 vivas sao snapshot em guarda, nao input hash"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
