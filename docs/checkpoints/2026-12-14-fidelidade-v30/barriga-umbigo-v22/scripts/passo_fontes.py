#!/usr/bin/env python3
"""01_fontes v22: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v21-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v21-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v21-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v21-2026-12-14/DONE",
 "../barriga-umbigo-v21-2026-12-14/receita_contrato_v21.json",
 "../barriga-umbigo-v21-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v21-2026-12-14/metricas.json",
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
 "../circulo-preto-barriga-titjob-v23-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v23-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v23-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v23-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v21-2026-12-14/RELATORIO.md":"d5ec8be9dc5abf34d8fb77c2f3c84debf31fb7bf0adf9e36de01be687420a9ef",
 "../barriga-umbigo-v21-2026-12-14/MANIFESTO.json":"126827bd3a2f0c6c7d161e10687ee881737d5b3df2902732be88c9d21c1cd57a",
 "../barriga-umbigo-v21-2026-12-14/checkpoint.json":"5fcd4c604c25cae40c92e225d5d3c45c230fa57048937d76b1eadef6dc7c9523",
 "../barriga-umbigo-v21-2026-12-14/DONE":"19b093541f499031f224af23d02fa8557a97d2d3fd32424f081b7d5f81d36e5a",
 "../barriga-umbigo-v21-2026-12-14/receita_contrato_v21.json":"a56185424c6b793e9097179729762dc2330e3527f261844016cb07fa5575981f",
 "../barriga-umbigo-v21-2026-12-14/out/guarda.json":"25e9fef030c72d61e8c9c17b54e7b2db18b1e0f9e36119800b375574b90297e3",
 "../barriga-umbigo-v21-2026-12-14/metricas.json":"836fe490a5fc133f4220366df21368101b84a81d68bb6e8ff67fb7529b41d69f",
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
 "../circulo-preto-barriga-titjob-v23-2026-12-14/RELATORIO.md":"cf01733d849cc4cf2c18216e07b34aa885c3f980f1f8f99b134b0687524a73a5",
 "../circulo-preto-barriga-titjob-v23-2026-12-14/checkpoint.json":"2151e825a3234d37a39281b3ca76f127ac61815e28a13fcc974e3eaa26661e68",
 "../circulo-preto-barriga-titjob-v23-2026-12-14/MANIFESTO.sha256":"0c6fc3f1cd3d823449abb85424640954e38b90e05c25037b3d4341eaf3b0fe89",
 "../circulo-preto-barriga-titjob-v23-2026-12-14/sheets/folha_v2_referencia.png":"b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado/pelve vivas sao snapshot em guarda, nao input hash; circulo-v23 fechada e fonte/teto, mas v24 aberta+unificado/pelve abertas nao decidem"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
