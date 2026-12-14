#!/usr/bin/env python3
"""05_manifesto v10: metricas.json + MANIFESTO.json (sha256 integrais).
Exclui checkpoint.json/eventos.jsonl/DONE de proposito: sao escritos pelo
mark/run depois desta etapa e hashea-los aqui geraria divergencia falsa
(licao do manifesto v9). DONE carrega o sha256 do checkpoint final."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
CLAUSE = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
          "pose/enquadramento do vídeo ou declarar sem equivalente direto; "
          "print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.")
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
verif = json.loads((BASE / "out/verificacao_v9.json").read_text())
fontes = json.loads((BASE / "out/fontes.json").read_text())
metricas = {"clausula": CLAUSE, "fontes": fontes, "verificacao_v9": verif,
            "render_novo": "nenhum (folha v9 existente olhada)",
            "dose_decidida": False, "d2_decidida": False}
(BASE / "metricas.json").write_text(
    json.dumps(metricas, indent=1, ensure_ascii=False) + "\n")
rels = ["BRIEF.json", "front.json", "RELATORIO.md",
        "receita_unificado_pelve_circulo.json", "metricas.json",
        "out/fontes.json", "out/verificacao_v9.json", "out/julgamento.md",
        "scripts/passo_fontes.py", "scripts/gerar_receita.py",
        "scripts/finalizar_v10.py"]
arquivos = [{"path": rel, "bytes": (BASE / rel).stat().st_size,
             "sha256": sha(BASE / rel)} for rel in rels]
manifesto = {"clausula": CLAUSE, "scratch": str(BASE), "arquivos": arquivos,
             "nota": "sha256 integrais conferidos na geracao; checkpoint.json/"
                     "eventos.jsonl/DONE fora de proposito (escritos pelo "
                     "mark/run; DONE = sha256 do checkpoint final)"}
(BASE / "MANIFESTO.json").write_text(
    json.dumps(manifesto, indent=1, ensure_ascii=False) + "\n")
bad = [a["path"] for a in arquivos if sha(BASE / a["path"]) != a["sha256"]]
print("arquivos", len(arquivos), "divergentes", bad)
assert not bad
