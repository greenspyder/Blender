#!/usr/bin/env python3
"""01_fontes v20: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v19-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v19-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v19-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v19-2026-12-14/DONE",
 "../barriga-umbigo-v19-2026-12-14/receita_contrato_v19.json",
 "../barriga-umbigo-v19-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v19-2026-12-14/metricas.json",
 "../barriga-umbigo-v19-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v18-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v17-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v16-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v15-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v14-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png",
 "../circulo-preto-barriga-titjob-v21-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v21-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v21-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v21-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v19-2026-12-14/RELATORIO.md":"2ebc8c1dfce32daefa7370021b43835ca4c9bd3aad8e851fd8f709c89cba1bbe",
 "../barriga-umbigo-v19-2026-12-14/MANIFESTO.json":"e458af648059d95dbc22d95ea3e1d2b31e901bf808898109c8bb201ba26534fd",
 "../barriga-umbigo-v19-2026-12-14/checkpoint.json":"b1f860a661fd838cbbe7be67a6a2f9b702d9105492a3192a496b5eeae3442543",
 "../barriga-umbigo-v19-2026-12-14/DONE":"fdacf3ac83acb7ca7a55f3a1480ff8e0db5c9726368c913a3f77cdc744bade30",
 "../barriga-umbigo-v19-2026-12-14/receita_contrato_v19.json":"933ed87e035e19991b33e7952e9e0366cb3d72608dafcfc4777544a70fc7b2fe",
 "../barriga-umbigo-v19-2026-12-14/out/guarda.json":"6d066a51f710ca0e35444f5e7bb9acc723d74ca47856d57083fa660520b3438a",
 "../barriga-umbigo-v19-2026-12-14/metricas.json":"d36d799bb539068d58b5e35b7138085849ff0b66aef807f8b1671b5b1fb15a6e",
 "../barriga-umbigo-v19-2026-12-14/scripts/gerar_guarda.py":"1dcaf49df64d1281188f90670b980a514d3277953c4b94ebb324b5ff2a56352f",
 "../barriga-umbigo-v18-2026-12-14/scripts/gerar_guarda.py":"e2cfdd5c38506ac87a885181d63649eca852e40fdff16f4927601069496afe3a",
 "../barriga-umbigo-v17-2026-12-14/scripts/gerar_guarda.py":"31a395f8291ce41f7e4ca936744488059a5e3b187bd86ec494e02deeb631ec7f",
 "../barriga-umbigo-v16-2026-12-14/scripts/gerar_guarda.py":"a4ceba8f182def3fa5a908583426cd55bb5caf15f28e9dc10c33cfd0861b445a",
 "../barriga-umbigo-v15-2026-12-14/scripts/gerar_guarda.py":"b676ed1c3a30fb3f2b3866832db8c830ef537939d08dc6bbaee3ffa09fb0d676",
 "../barriga-umbigo-v14-2026-12-14/scripts/gerar_guarda.py":"85f28c8e5ecf77c47cea04e98fb5e92badde1a218622c8371aabe2ffbe227434",
 "../barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py":"23afedde3489e752490462be499387dc1f21b12cf84b542ee212f3a890c946ea",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py":"21ba9bebc587c407a284af19b61954a6a0640d2c90bb5be4e739f45b03ffeffa",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py":"e8a8c01ea76a094dd53deea91e9270f66369f3aed778ac68e82e8b27bc360a51",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png":"7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510",
 "../circulo-preto-barriga-titjob-v21-2026-12-14/RELATORIO.md":"da88cdfbebdf39b2116e75a0f6c98524fcffded2fe76e67d1bd605032393ce4f",
 "../circulo-preto-barriga-titjob-v21-2026-12-14/checkpoint.json":"af7fda27dcdf19e36943351438425d8e4550d0cbbb97fe505a95dc457f2a3f9a",
 "../circulo-preto-barriga-titjob-v21-2026-12-14/MANIFESTO.sha256":"366207d00009dd71684d65a0dfd26c247dd1bc463c866764320d36c29fff558e",
 "../circulo-preto-barriga-titjob-v21-2026-12-14/sheets/folha_v2_referencia.png":"b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado/pelve/circulo vivas sao snapshot em guarda, nao input hash"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
