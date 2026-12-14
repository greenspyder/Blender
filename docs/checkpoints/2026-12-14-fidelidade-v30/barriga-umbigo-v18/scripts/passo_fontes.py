#!/usr/bin/env python3
"""01_fontes v18: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v17-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v17-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v17-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v17-2026-12-14/DONE",
 "../barriga-umbigo-v17-2026-12-14/receita_contrato_v17.json",
 "../barriga-umbigo-v17-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v17-2026-12-14/metricas.json",
 "../barriga-umbigo-v17-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v16-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v15-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v14-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png",
 "../circulo-preto-barriga-titjob-v19-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v19-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v19-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v19-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v17-2026-12-14/RELATORIO.md":"dcd29fbd1a9248db8983e3cc040dd3be3c86cac1b8eadd90176a5adb879fc684",
 "../barriga-umbigo-v17-2026-12-14/MANIFESTO.json":"c9e543690343bd42ff8a2ba93e11a36fb8865bec35d5daca5564ef48d76bdfe4",
 "../barriga-umbigo-v17-2026-12-14/checkpoint.json":"e19010cc7d5e4123c2a4836f81bffb1a03871baae65e338a84e207c2ff8cc614",
 "../barriga-umbigo-v17-2026-12-14/DONE":"b511956201ad1d1291766f863526104f26891f372d36d7afcf29a242faac56b1",
 "../barriga-umbigo-v17-2026-12-14/receita_contrato_v17.json":"2088b6fd9b1d7f4128cbbbb8bd837c327cbfd191c5648ca916584bd6697f694f",
 "../barriga-umbigo-v17-2026-12-14/out/guarda.json":"d5e5dbbd5318ca005883a66c0d44dd072f733375c4a17c427e80c3189aaf4ba5",
 "../barriga-umbigo-v17-2026-12-14/metricas.json":"e22b8e83037ca66384c60037ff166dafc9c261875a4b24bca2b9c0b0ad5b328c",
 "../barriga-umbigo-v17-2026-12-14/scripts/gerar_guarda.py":"31a395f8291ce41f7e4ca936744488059a5e3b187bd86ec494e02deeb631ec7f",
 "../barriga-umbigo-v16-2026-12-14/scripts/gerar_guarda.py":"a4ceba8f182def3fa5a908583426cd55bb5caf15f28e9dc10c33cfd0861b445a",
 "../barriga-umbigo-v15-2026-12-14/scripts/gerar_guarda.py":"b676ed1c3a30fb3f2b3866832db8c830ef537939d08dc6bbaee3ffa09fb0d676",
 "../barriga-umbigo-v14-2026-12-14/scripts/gerar_guarda.py":"85f28c8e5ecf77c47cea04e98fb5e92badde1a218622c8371aabe2ffbe227434",
 "../barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py":"23afedde3489e752490462be499387dc1f21b12cf84b542ee212f3a890c946ea",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py":"21ba9bebc587c407a284af19b61954a6a0640d2c90bb5be4e739f45b03ffeffa",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py":"e8a8c01ea76a094dd53deea91e9270f66369f3aed778ac68e82e8b27bc360a51",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png":"7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510",
 "../circulo-preto-barriga-titjob-v19-2026-12-14/RELATORIO.md":"76b03f00376e769dbcbd119a4dd7728930e40b0e78308a0888f1f747ccc5fdcc",
 "../circulo-preto-barriga-titjob-v19-2026-12-14/checkpoint.json":"899e27780c684a9276b2da7b4fed9e5814c204e62b2b9320fbb3aac19d834503",
 "../circulo-preto-barriga-titjob-v19-2026-12-14/MANIFESTO.sha256":"8972ceb358afe8414c056c8d41242765eaf1292183ba900a3cd07f37c3744715",
 "../circulo-preto-barriga-titjob-v19-2026-12-14/sheets/folha_v2_referencia.png":"b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado/pelve vivas sao snapshot em guarda, nao input hash"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
