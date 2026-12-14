#!/usr/bin/env python3
"""01_fontes v15: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v14-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v14-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v14-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v14-2026-12-14/receita_contrato_v14.json",
 "../barriga-umbigo-v14-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v14-2026-12-14/metricas.json",
 "../barriga-umbigo-v14-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png",
 "../pelve-v14-2026-12-14/RELATORIO_V14.md",
 "../pelve-v14-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v14-2026-12-14/RELATORIO.md":"0c8f80fc655ee4dfc64519d6b0035d4aab762ba3adc057e49f39c842cb4ad05e",
 "../barriga-umbigo-v14-2026-12-14/MANIFESTO.json":"3d8c29659adb7bf45c5dfef02b119ed7509f7ecf591ef850f878a7be768a56e4",
 "../barriga-umbigo-v14-2026-12-14/checkpoint.json":"3c428d44a0d57b67b7cd7d3a18afaf2115f143ac8ac8135fd92a390433bfa104",
 "../barriga-umbigo-v14-2026-12-14/receita_contrato_v14.json":"5edefac55f123e3e2953798b685657f7c8dc2b970e3b24f2ab3a1b3de12a0a5c",
 "../barriga-umbigo-v14-2026-12-14/out/guarda.json":"87bd3d4bd84ba64a55fee83c86f6274fec0ade40b122ded7ead944b86e1769ef",
 "../barriga-umbigo-v14-2026-12-14/metricas.json":"51c8af9918b15ff73b3c171b204a97d106ba9d51551cbe9067b15c74f3143305",
 "../barriga-umbigo-v14-2026-12-14/scripts/gerar_guarda.py":"85f28c8e5ecf77c47cea04e98fb5e92badde1a218622c8371aabe2ffbe227434",
 "../barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py":"23afedde3489e752490462be499387dc1f21b12cf84b542ee212f3a890c946ea",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py":"21ba9bebc587c407a284af19b61954a6a0640d2c90bb5be4e739f45b03ffeffa",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py":"e8a8c01ea76a094dd53deea91e9270f66369f3aed778ac68e82e8b27bc360a51",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png":"7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510",
 "../pelve-v14-2026-12-14/checkpoint.json":"d7ba3d88e7567a14624e320631ed7d4bcd32027aff1b951e87a6de14bfcbf5a6",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/checkpoint.json":"257d6920069f78fd2df53dafe08ff28dbd54f65a6b2069bd419173c3688027f3",
 "../circulo-preto-barriga-titjob-v17-2026-12-14/sheets/folha_v2_referencia.png":"b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado/pelve vivas sao snapshot em guarda, nao input hash"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
