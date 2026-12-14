#!/usr/bin/env python3
"""01_fontes v19: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v18-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v18-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v18-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v18-2026-12-14/DONE",
 "../barriga-umbigo-v18-2026-12-14/receita_contrato_v18.json",
 "../barriga-umbigo-v18-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v18-2026-12-14/metricas.json",
 "../barriga-umbigo-v18-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v17-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v16-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v15-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v14-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png",
 "../circulo-preto-barriga-titjob-v20-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v20-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v20-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v20-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v18-2026-12-14/RELATORIO.md":"70c6462a9286b074f519cea6e470dced835b8f09109145980d15af7c4da042fd",
 "../barriga-umbigo-v18-2026-12-14/MANIFESTO.json":"120cbca1fccd3b0d62465e27424f5f7560accace1f03816b75721c31de0c6ebf",
 "../barriga-umbigo-v18-2026-12-14/checkpoint.json":"7747d9b255f1ec8c307bcb79b27717c1f7af944ad540952a569b46f35e5f39e7",
 "../barriga-umbigo-v18-2026-12-14/DONE":"992f637fbee0905bd9c22b085f40efe9890c62e669436ec7e125591b44301fe5",
 "../barriga-umbigo-v18-2026-12-14/receita_contrato_v18.json":"6ace9b41791e8c91283c70db679cca7e728b40fe5a49c7490d14d2aeebe6c6a7",
 "../barriga-umbigo-v18-2026-12-14/out/guarda.json":"ad2a9837be52300c332c4ef3a9373866c90e99b74ebe692e6b2ab0ecab03d37c",
 "../barriga-umbigo-v18-2026-12-14/metricas.json":"671712cd6cd46fc87298f0994a301a6ccd60f5aabc1fc29cb63e8e574a3b1064",
 "../barriga-umbigo-v18-2026-12-14/scripts/gerar_guarda.py":"e2cfdd5c38506ac87a885181d63649eca852e40fdff16f4927601069496afe3a",
 "../barriga-umbigo-v17-2026-12-14/scripts/gerar_guarda.py":"31a395f8291ce41f7e4ca936744488059a5e3b187bd86ec494e02deeb631ec7f",
 "../barriga-umbigo-v16-2026-12-14/scripts/gerar_guarda.py":"a4ceba8f182def3fa5a908583426cd55bb5caf15f28e9dc10c33cfd0861b445a",
 "../barriga-umbigo-v15-2026-12-14/scripts/gerar_guarda.py":"b676ed1c3a30fb3f2b3866832db8c830ef537939d08dc6bbaee3ffa09fb0d676",
 "../barriga-umbigo-v14-2026-12-14/scripts/gerar_guarda.py":"85f28c8e5ecf77c47cea04e98fb5e92badde1a218622c8371aabe2ffbe227434",
 "../barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py":"23afedde3489e752490462be499387dc1f21b12cf84b542ee212f3a890c946ea",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py":"21ba9bebc587c407a284af19b61954a6a0640d2c90bb5be4e739f45b03ffeffa",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py":"e8a8c01ea76a094dd53deea91e9270f66369f3aed778ac68e82e8b27bc360a51",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png":"7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510",
 "../circulo-preto-barriga-titjob-v20-2026-12-14/RELATORIO.md":"efd746ff7ae4a913aeec4d26d8f0b3ac529e9b4c1fb0dd293eec1430e5f0cba1",
 "../circulo-preto-barriga-titjob-v20-2026-12-14/checkpoint.json":"d7eb8e40eecf40aa84da84fe75fca0fcbaf8bfa9e1f8c02256e6fe19163ed8b7",
 "../circulo-preto-barriga-titjob-v20-2026-12-14/MANIFESTO.sha256":"fab724a33e9c3db323c5df9b5d57d4956ba1481a70ac20e34c5b193bd5e87348",
 "../circulo-preto-barriga-titjob-v20-2026-12-14/sheets/folha_v2_referencia.png":"b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado/pelve/circulo vivas sao snapshot em guarda, nao input hash"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
