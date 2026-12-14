#!/usr/bin/env python3
"""01_fontes v17: hasheia fontes FECHADAS; frentes vivas nao entram."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
REL=["BRIEF.json",
 "../barriga-umbigo-v16-2026-12-14/RELATORIO.md",
 "../barriga-umbigo-v16-2026-12-14/MANIFESTO.json",
 "../barriga-umbigo-v16-2026-12-14/checkpoint.json",
 "../barriga-umbigo-v16-2026-12-14/DONE",
 "../barriga-umbigo-v16-2026-12-14/receita_contrato_v16.json",
 "../barriga-umbigo-v16-2026-12-14/out/guarda.json",
 "../barriga-umbigo-v16-2026-12-14/metricas.json",
 "../barriga-umbigo-v16-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v15-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v14-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png",
 "../circulo-preto-barriga-titjob-v18-2026-12-14/RELATORIO.md",
 "../circulo-preto-barriga-titjob-v18-2026-12-14/checkpoint.json",
 "../circulo-preto-barriga-titjob-v18-2026-12-14/MANIFESTO.sha256",
 "../circulo-preto-barriga-titjob-v18-2026-12-14/sheets/folha_v2_referencia.png"]
ESPERADO={
 "../barriga-umbigo-v16-2026-12-14/RELATORIO.md":"0ec4d27a93b50f003d8d84a45a2af93bca1c41f09e584378d94cac5a48b60425",
 "../barriga-umbigo-v16-2026-12-14/MANIFESTO.json":"be6ba1bb8d5465b07b442ab39b8949022590765ea95da879f0a763a11afd75b5",
 "../barriga-umbigo-v16-2026-12-14/checkpoint.json":"55a0b60aee7d938d7c7ef0677d0e14cb38a2a0de574366c2b269b8a36f77aa69",
 "../barriga-umbigo-v16-2026-12-14/DONE":"c69667e93803dd0b5bb968b7810eb216999ee61b62f0c185043e9b07d9b55a48",
 "../barriga-umbigo-v16-2026-12-14/receita_contrato_v16.json":"69ecb360579e445f086b539f17d070d625a0ea866bc03141f7f7cbd7f324e978",
 "../barriga-umbigo-v16-2026-12-14/out/guarda.json":"c2d9b38a7474c6230a42e62dd3ef5985d70371bfe7ab3d914e249900c5a4a818",
 "../barriga-umbigo-v16-2026-12-14/metricas.json":"74964145dc411fabbed0bc4d4f650a3d83ef4de5177f00e383617ba06b2747e5",
 "../barriga-umbigo-v16-2026-12-14/scripts/gerar_guarda.py":"a4ceba8f182def3fa5a908583426cd55bb5caf15f28e9dc10c33cfd0861b445a",
 "../barriga-umbigo-v15-2026-12-14/scripts/gerar_guarda.py":"b676ed1c3a30fb3f2b3866832db8c830ef537939d08dc6bbaee3ffa09fb0d676",
 "../barriga-umbigo-v14-2026-12-14/scripts/gerar_guarda.py":"85f28c8e5ecf77c47cea04e98fb5e92badde1a218622c8371aabe2ffbe227434",
 "../barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py":"23afedde3489e752490462be499387dc1f21b12cf84b542ee212f3a890c946ea",
 "../barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py":"21ba9bebc587c407a284af19b61954a6a0640d2c90bb5be4e739f45b03ffeffa",
 "../barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py":"e8a8c01ea76a094dd53deea91e9270f66369f3aed778ac68e82e8b27bc360a51",
 "../barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png":"7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510",
 "../circulo-preto-barriga-titjob-v18-2026-12-14/RELATORIO.md":"fec75322ab95309958b7d3a7c268e09b8ab60aae21a5bb6f2053d3f75c9b7ae3",
 "../circulo-preto-barriga-titjob-v18-2026-12-14/checkpoint.json":"4953d6833d05afd371286956c567d769efbeb9a9ef46948df765a4d399dbbf35",
 "../circulo-preto-barriga-titjob-v18-2026-12-14/MANIFESTO.sha256":"557cea51642109dfaba4444e157bbd010358dee6e41b959b478ecab4283b50c0",
 "../circulo-preto-barriga-titjob-v18-2026-12-14/sheets/folha_v2_referencia.png":"b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
fontes={r:sha(BASE/r) for r in REL}
for k,v in ESPERADO.items(): assert fontes[k]==v,(k,fontes[k])
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"clausula":CLAUSE,"fontes_sha256":fontes,
 "nota":"somente fontes fechadas; unificado/pelve/circulo-v19 vivas sao snapshot em guarda, nao input hash"},indent=1,ensure_ascii=False)+"\n")
print("fontes",len(fontes),"ok")
