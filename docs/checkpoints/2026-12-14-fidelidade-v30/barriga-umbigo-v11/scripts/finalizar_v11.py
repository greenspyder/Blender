#!/usr/bin/env python3
"""05_manifesto v11: metricas+MANIFESTO (exclui checkpoint/eventos/DONE)."""
import hashlib, json
from pathlib import Path
import json
BASE=Path(__file__).resolve().parent.parent
CLAUSE='Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
coord=json.loads((BASE/"out/coordenacao.json").read_text())
fontes=json.loads((BASE/"out/fontes.json").read_text())
metricas={"clausula":CLAUSE,"fontes":fontes,"coordenacao":coord,
 "render_novo":"nenhum (folhas existentes olhadas)","dose_decidida":False,"d2_decidida":False}
(BASE/"metricas.json").write_text(json.dumps(metricas,indent=1,ensure_ascii=False)+"\n")
rels=["BRIEF.json","front.json","RELATORIO.md","receita_contrato_v11.json","metricas.json",
 "out/fontes.json","out/coordenacao.json","out/julgamento.md",
 "scripts/passo_fontes.py","scripts/gerar_contrato.py","scripts/finalizar_v11.py"]
arquivos=[{"path":r,"bytes":(BASE/r).stat().st_size,"sha256":sha(BASE/r)} for r in rels]
man={"clausula":CLAUSE,"scratch":str(BASE),"arquivos":arquivos,
 "nota":"sha256 integrais; checkpoint/eventos/DONE fora (DONE=sha checkpoint final)"}
(BASE/"MANIFESTO.json").write_text(json.dumps(man,indent=1,ensure_ascii=False)+"\n")
bad=[a["path"] for a in arquivos if sha(BASE/a["path"])!=a["sha256"]]
print("arquivos",len(arquivos),"divergentes",bad); assert not bad
