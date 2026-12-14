#!/usr/bin/env python3
"""01_fontes v10: confere por sha256 integral os artefatos FECHADOS da v9
(pos-fechamento mecanico finalizar/mark/DONE). Hash nao confere = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V9 = BASE.parent / "barriga-umbigo-v9-2026-12-14"
CLAUSE = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
          "pose/enquadramento do vídeo ou declarar sem equivalente direto; "
          "print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.")
ESPERADO = {
 "RELATORIO.md": "9c2993c28bbf7b5491eafdddcc3e7616abe8a3f6dfcc21a356cd859b4ba4f324",
 "sheets/folha_decisao_v9.png": "7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510",
 "sheets/folha_zoom_material_v9.png": "cb0dddb76dc069c157958e63e402cb549c23c17ecb85edabb34a4b742590a4a2",
 "sheets/folha_8poses_v9.png": "e0b713a16b1a67e21599fdfa768c9496a801651d4b3c50a9d211372a1f5364b8",
 "receita_unificacao.json": "581e94e67f31504f326d39c4609565925e16978a1faf55418118f54c424472ba",
 "checkpoint_pre_fechamento_sha256": "8d07cd2e1fb347f12957f36ad8e625f7644dab0344157a95c9aeea0c40d9172c",
 "checkpoint.json": "58a7036238dfce2a4d7d3e344934272072d753f4ef971a8e25f01def1636c881",
 "manifesto.json": "f58c09ff77ddb379121515bdcbddaba6a0b0ee3b5b43bc2d1cd4ee24d815d338",
 "metricas.json": "6504d8c6a32bdc77a9a709d5fd2cbc67705de1ed0383d8cf91aed92ac9ea14c1",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros = {}, []
for rel, esp in ESPERADO.items():
    if rel.endswith("_pre_fechamento_sha256"):
        fontes[rel] = esp  # registro historico: hash citado na tarefa, pre-mark
        continue
    real = sha(V9 / rel)
    fontes["../barriga-umbigo-v9-2026-12-14/" + rel] = real
    if real != esp:
        erros.append(f"{rel}: esperado {esp} real {real}")
done = (V9 / "DONE").read_text().strip()
fontes["../barriga-umbigo-v9-2026-12-14/DONE_conteudo"] = done
if done != ESPERADO["checkpoint.json"]:
    erros.append(f"DONE {done} != sha256(checkpoint.json) {ESPERADO['checkpoint.json']}")
fontes["BRIEF.json"] = sha(BASE / "BRIEF.json")
if erros:
    print("FONTES DIVERGENTES:", *erros, sep="\n", file=sys.stderr); raise SystemExit(1)
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"clausula": CLAUSE, "fontes_sha256": fontes,
     "nota": "v9 fechada mecanicamente (finalizar.py+mark 06_relatorio+run DONE); "
             "nenhum arquivo v9 editado a mao; dose/D2 nao decididas"},
    indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", len(fontes))
