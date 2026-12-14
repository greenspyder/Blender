#!/usr/bin/env python3
"""01_fontes v25: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v24-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v24-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v24-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v24-2026-12-14/DONE",
 "../barriga-umbigo-v24-2026-12-14/receita_contrato_v24.json",
 "../barriga-umbigo-v24-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v24-2026-12-14/metricas.json",
 "../barriga-umbigo-v24-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v23-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v22-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v21-2026-12-14/scripts/gerar_guarda.py",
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
 "../circulo-preto-barriga-titjob-v27-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v27-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v27-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v27-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v24-2026-12-14/RELATORIO.md":"751456bcdd622042230785a109d6d56b7be6ae1c3ee9d1768c2a67c2918c9e29",
 "../barriga-umbigo-v24-2026-12-14/MANIFESTO.json":"7b6126ea2c9ce75d14afe85d53bfcc9b2a2f8f898beb378e86aa9bdc0acec6bb",
 "../barriga-umbigo-v24-2026-12-14/checkpoint.json":"37e87e5bf8b94aef0c30b202ddea5bcfe330596d7ec951663cbe43415bd0cd30",
 "../barriga-umbigo-v24-2026-12-14/DONE":"4b39dd222b0ac8deaf8045a362887d9f31859bb1113d6970b58b4c8af8ed6596",
 "../barriga-umbigo-v24-2026-12-14/receita_contrato_v24.json":"3dfbd639939101def00515a6ac7eb71f4c1b614e1ea335c78f2a5b892cad056c",
 "../barriga-umbigo-v24-2026-12-14/out/guarda.json":"512dab10d2f8357a78c860b4f5b801f642bd71ddcdd3e7b3cf1dc03c4e537979",
 "../barriga-umbigo-v24-2026-12-14/metricas.json":"797445cead1aedefefc38fd287335815e59b0b95be248b6047138daff86d01c0",
 "../barriga-umbigo-v24-2026-12-14/scripts/gerar_guarda.py":"0148ab2d79c016084f462ca9454436d3dbbaeecf500d718791483f0ef8cc7f90",
 "../barriga-umbigo-v23-2026-12-14/scripts/gerar_guarda.py":"f69c1e1d60a698a2b16022d9715e6da3058510c6a2e2d9825338b05ee77d5676",
 "../barriga-umbigo-v22-2026-12-14/scripts/gerar_guarda.py":"76793ffb0f430957e76be1f851a005f9a73694fe2d8e9171e8f0d17b044c5692",
 "../barriga-umbigo-v21-2026-12-14/scripts/gerar_guarda.py":"4c7804dbedb49eb8e852a3b5d654572431fe56d120488cfc7d90b813d122e765",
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
 "../circulo-preto-barriga-titjob-v27-2026-12-14/RELATORIO.md":"cc8c7431509bde89c63688676c4470d0d19e626e4c9836a29ca5275a5ffc8919",
 "../circulo-preto-barriga-titjob-v27-2026-12-14/checkpoint.json":"015b85c7b8ef9566b8b5ded05ee1c848fd89b86343dc18f2749cc3639563ef3f",
 "../circulo-preto-barriga-titjob-v27-2026-12-14/MANIFESTO.sha256":"bf4e5ec7346066df57b040c0b9d7f7e39a6623e5440db3bd11ae9d7460d15472",
 "../circulo-preto-barriga-titjob-v27-2026-12-14/sheets/folha_v2_referencia.png":"b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado/pelve vivas sao snapshot em guarda, nao input hash; circulo-v27 fechada e fonte/teto no snapshot unico, unificado/pelve abertas nao decidem; vista legivel Lucas 17:22-17:26 body_010 oculto+afastado no avaliar_v25"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
