#!/usr/bin/env python3
"""01_fontes v24: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v23-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v23-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v23-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v23-2026-12-14/DONE",
 "../barriga-umbigo-v23-2026-12-14/receita_contrato_v23.json",
 "../barriga-umbigo-v23-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v23-2026-12-14/metricas.json",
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
 "../circulo-preto-barriga-titjob-v25-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v25-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v25-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v25-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v23-2026-12-14/RELATORIO.md":"669ef6566e4d7055360201eea51d823c97c9939651f43ec26ec32288ca6611cb",
 "../barriga-umbigo-v23-2026-12-14/MANIFESTO.json":"5eee6fa7c8de970f8ad0b73705f95fec81324cd02c97becdfa230251fe055860",
 "../barriga-umbigo-v23-2026-12-14/checkpoint.json":"3410d8d6fbfd28094cc238b226708eb736ea60c4b0a8d62beabf75671904b201",
 "../barriga-umbigo-v23-2026-12-14/DONE":"9522a8efad0ceeea19d4a4738dc36800ac9ff2bda7a1f3c49828cc83314193c6",
 "../barriga-umbigo-v23-2026-12-14/receita_contrato_v23.json":"ae1f3440d030a456e68d0d2a0531f66f1e4f210e01e934a1d62dfc5e012d35f1",
 "../barriga-umbigo-v23-2026-12-14/out/guarda.json":"86781a3f8b34a8772ef4c5d526e174daa5a52c3637d921cd27070e56d5606a84",
 "../barriga-umbigo-v23-2026-12-14/metricas.json":"aef5e00c83242ee261a726aac42d5bbedc911982c8d145db7adad0add49e9ebe",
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
 "../circulo-preto-barriga-titjob-v25-2026-12-14/RELATORIO.md":"f80735186885598ebc0e4a5136696207b42f192b4cf145b7dd7dacdf43be36e7",
 "../circulo-preto-barriga-titjob-v25-2026-12-14/checkpoint.json":"18bd382d1c25ab6201f0ef933e484252a2e41ee3a99aee946ff41b7ba151bb71",
 "../circulo-preto-barriga-titjob-v25-2026-12-14/MANIFESTO.sha256":"8ed16da9cba6b2b2f6cfff67eea5967dfb918da5494e19593730db21d8270975",
 "../circulo-preto-barriga-titjob-v25-2026-12-14/sheets/folha_v2_referencia.png":"b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado/pelve vivas sao snapshot em guarda, nao input hash; circulo-v25 fechada e fonte/teto, mas v26 aberta+unificado/pelve abertas nao decidem; vista legivel Lucas 17:25 no avaliar_v24"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
