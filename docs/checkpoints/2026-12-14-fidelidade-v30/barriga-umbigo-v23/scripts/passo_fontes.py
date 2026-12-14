#!/usr/bin/env python3
"""01_fontes v23: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v22-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v22-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v22-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v22-2026-12-14/DONE",
 "../barriga-umbigo-v22-2026-12-14/receita_contrato_v22.json",
 "../barriga-umbigo-v22-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v22-2026-12-14/metricas.json",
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
 "../circulo-preto-barriga-titjob-v24-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v24-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v24-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v24-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v22-2026-12-14/RELATORIO.md":"a9d4dd77742740dca6c3b980454bbbe71e5c5adae4bf538c06980900b6dbff4e",
 "../barriga-umbigo-v22-2026-12-14/MANIFESTO.json":"6fba1e6cbd2149af74f0ec290641c93be7ed75a8c251624fffa4954b1b466ac7",
 "../barriga-umbigo-v22-2026-12-14/checkpoint.json":"dd3ab90a4ef1ecd110616d844f9db1ece87b38cbe32a7e635b7d162549775276",
 "../barriga-umbigo-v22-2026-12-14/DONE":"b10447cf446306b1b090e3bfd4a2d51b0f1884cf4edb59cccdb2b61d594b8dbf",
 "../barriga-umbigo-v22-2026-12-14/receita_contrato_v22.json":"bc39e46eec5014dc5f44d9581519a835eb9065daec463145f35aa29e41b49a7f",
 "../barriga-umbigo-v22-2026-12-14/out/guarda.json":"ac791f8e72673641f9bff8e7261c536ce5def8136db0c87ff4418f2534377fdf",
 "../barriga-umbigo-v22-2026-12-14/metricas.json":"aca2a2f9b0cd5676605f6f9c091f76ae2bed84c29a8b3a889981a382153263e6",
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
 "../circulo-preto-barriga-titjob-v24-2026-12-14/RELATORIO.md":"d62fc0b83e8b9a6f7aa630482462de32a34bb5a683aa17083c2211f0df3833f2",
 "../circulo-preto-barriga-titjob-v24-2026-12-14/checkpoint.json":"3521803881bb478b07b2f7be25b057a49ee0887dc1b7d2c609558c0d503da41c",
 "../circulo-preto-barriga-titjob-v24-2026-12-14/MANIFESTO.sha256":"8860aa481013b11e3f91cffca6247d231531abd5f40c06e39f66be8763349ba9",
 "../circulo-preto-barriga-titjob-v24-2026-12-14/sheets/folha_v2_referencia.png":"b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado/pelve vivas sao snapshot em guarda, nao input hash; circulo-v24 fechada e fonte/teto, mas v25 aberta+unificado/pelve abertas nao decidem"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
