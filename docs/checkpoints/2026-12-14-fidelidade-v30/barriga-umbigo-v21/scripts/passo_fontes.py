#!/usr/bin/env python3
"""01_fontes v21: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v20-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v20-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v20-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v20-2026-12-14/DONE",
 "../barriga-umbigo-v20-2026-12-14/receita_contrato_v20.json",
 "../barriga-umbigo-v20-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v20-2026-12-14/metricas.json",
 "../barriga-umbigo-v20-2026-12-14/scripts/gerar_guarda.py",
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
 "../circulo-preto-barriga-titjob-v22-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v22-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v22-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v22-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v20-2026-12-14/RELATORIO.md":"de1d7a52b98ed077c3d92c3ba561901e9a388707a290017381ed0de9048aa61c",
 "../barriga-umbigo-v20-2026-12-14/MANIFESTO.json":"e8bff716b47104947a4531d9c09f45622c4e8a291b50b4fb6c3abfa5af0053a9",
 "../barriga-umbigo-v20-2026-12-14/checkpoint.json":"1643db6a58159d7c8901f1d47f02a4660d77de3b91ca90aee12600301c664360",
 "../barriga-umbigo-v20-2026-12-14/DONE":"997bc55415d5a40d0826f7edaf6ed5f575c57367f6df3b67faab26c41a520ea0",
 "../barriga-umbigo-v20-2026-12-14/receita_contrato_v20.json":"442b2dc4794851d5ff396cc0e4ad7243f6f945c7f73e15fec935f1ec817780a5",
 "../barriga-umbigo-v20-2026-12-14/out/guarda.json":"6d5dcbca8acfc0ed9b5ba389ef93b9a5e04628ff70bba4e02b7271e56ab31917",
 "../barriga-umbigo-v20-2026-12-14/metricas.json":"35ee49b5d4f8bb411293fe65dd48775a8ab1e05c39999374e80c82639eccf05f",
 "../barriga-umbigo-v20-2026-12-14/scripts/gerar_guarda.py":"c1f7574eddc5d24422c9aa9aa26203f600683641492bc90f449de5687b7bae04",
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
 "../circulo-preto-barriga-titjob-v22-2026-12-14/RELATORIO.md":"dc7549326adda5dfa37ef27c8751e1b86e5debd98272ed946fda0818a5b0abac",
 "../circulo-preto-barriga-titjob-v22-2026-12-14/checkpoint.json":"e3495c5db5bb7599e8d7a2c1d27e1aeeeac5d5a52fa5836c0826fd132a60d1b3",
 "../circulo-preto-barriga-titjob-v22-2026-12-14/MANIFESTO.sha256":"1d9c2946dda9d8dd568c5c15e2b6c7bdc0f0552324128501458617f902b4261b",
 "../circulo-preto-barriga-titjob-v22-2026-12-14/sheets/folha_v2_referencia.png":"b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado/pelve vivas sao snapshot em guarda, nao input hash; circulo-v22 fechada e fonte, mas nao decide sozinha"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
