#!/usr/bin/env python3
"""01_fontes v26: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v25-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v25-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v25-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v25-2026-12-14/DONE",
 "../barriga-umbigo-v25-2026-12-14/receita_contrato_v25.json",
 "../barriga-umbigo-v25-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v25-2026-12-14/metricas.json",
 "../barriga-umbigo-v25-2026-12-14/scripts/gerar_guarda.py",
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
 "../circulo-preto-barriga-titjob-v28-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v28-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v28-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v28-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v25-2026-12-14/RELATORIO.md":"d54d63723a7a0419ac47eb001d5a5d08cd1f64f9b7ee5da56f47a9c8c7030d77",
 "../barriga-umbigo-v25-2026-12-14/MANIFESTO.json":"8da4f393e4af726f48b099771966667c6e7cefb0aab736963a94d09aece2f516",
 "../barriga-umbigo-v25-2026-12-14/checkpoint.json":"ab92286b67ddb56fdc1c8a9021def5c8a39225703dd1fade6356287f913e4252",
 "../barriga-umbigo-v25-2026-12-14/DONE":"43c61a12fe831bb3d72e4a79b009ad71183774c37f5182c8c2ca4472b889762d",
 "../barriga-umbigo-v25-2026-12-14/receita_contrato_v25.json":"ff489c9c0ef079fb2aa03c68ebf27a1c50486d085dca4a3dadb9ca7a4ab8bee1",
 "../barriga-umbigo-v25-2026-12-14/out/guarda.json":"8144a3e324f2801295bcfc8f360794ee22dd4c5badfe38e65cd904890f541d1c",
 "../barriga-umbigo-v25-2026-12-14/metricas.json":"fd3e6e965e75f3b1197bcb5300f9d3585e71ca45b2adfa0922beabac12219fb8",
 "../barriga-umbigo-v25-2026-12-14/scripts/gerar_guarda.py":"6de785aa009d0e2631db361e0ba667570406bd451937e0722af2f42898cb08de",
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
 "../circulo-preto-barriga-titjob-v28-2026-12-14/RELATORIO.md":"8ff56fd3d2c935f76e398564adcdc95291bb55351f1fb1dd10ed72bcfcbfc4a2",
 "../circulo-preto-barriga-titjob-v28-2026-12-14/checkpoint.json":"47cae43a34a0209974378891a02e58ddc3bab81934e41ddfaf6ddf36ee5ebbff",
 "../circulo-preto-barriga-titjob-v28-2026-12-14/MANIFESTO.sha256":"368a3794cccb9001b002e4e519d88339cbd500bf1ea7845c58864154fc86c7a2",
 "../circulo-preto-barriga-titjob-v28-2026-12-14/sheets/folha_v2_referencia.png":"b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado/pelve vivas sao snapshot em guarda, nao input hash; circulo-v28 fechada e fonte/teto no snapshot unico, unificado/pelve abertas nao decidem; vista legivel Lucas 17:22-17:26 body_010 oculto+afastado por camera frontal/perfil no avaliar_v26"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
