#!/usr/bin/env python3
"""01_fontes: hashes das fontes FECHADAS (renders/relatorios entregues).
Hash nao confere = parar. Nao le arquivo que frente viva ainda escreve
(barriga v9 / unificado v11 / squeeze v26 relatorio em curso ficam fora;
squeeze v26 entram so renders+folhas ja no disco com hash registrado aqui
na primeira execucao e conferidos nas retomadas)."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = Path.home() / "workspace/scratch"
FONTES = {
 "BRIEF.json": BASE / "BRIEF.json",
 "cage.glb (copia local)": BASE / "proj/cage.glb",
 "depoisB.json (copia local)": BASE / "proj/dicts/depoisB.json",
 "squeeze_v26.gdshader (copia local)": BASE / "proj/squeeze_v26.gdshader",
 "barriga_v8_RELATORIO": SCR / "barriga-umbigo-v8-2026-12-14/RELATORIO.md",
 "barriga_v8_folha_zoom": SCR / "barriga-umbigo-v8-2026-12-14/sheets/folha_zoom_umbigo_v8.png",
 "squeeze_v26_folha_parte1": SCR / "titjob-squeeze-v26-2026-12-14/folha_v26_parte1.png",
 "squeeze_v26_folha_parte3": SCR / "titjob-squeeze-v26-2026-12-14/folha_v26_parte3.png",
 "squeeze_v26_OFF_frontal": SCR / "titjob-squeeze-v26-2026-12-14/renders/v26_OFF_frontal.png",
 "squeeze_v26_SQUEEZE_frontal": SCR / "titjob-squeeze-v26-2026-12-14/renders/v26_SQUEEZE_frontal.png",
 "unif_v10_folha_titjob": SCR / "corpo-unificado-v10-2026-12-14/sheets/folha_titjob_v10.png",
 "v30_f080": BASE / "v30_f080.png",
 "v30_f083": BASE / "v30_f083.png",
}
ESPERADO = {
 "cage.glb (copia local)": "5d7bb3dd6a8bc3b2be8039f0752f485b3040c244ad47f5b708a1528229a41e62",
 "depoisB.json (copia local)": "378588aa47698b3217941d621a2504b1e728fdf560f5d8b69532141c1e41b29a",
 "squeeze_v26.gdshader (copia local)": "f5f98ded4b045e751f33f7a02f0ab61893419c7ce988f0c9694449500d771847",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
out = {}
for nome, p in FONTES.items():
    if not p.exists():
        print("FONTE AUSENTE", nome, p); sys.exit(1)
    h = sha(p); out[nome] = {"path": str(p), "sha256": h, "bytes": p.stat().st_size}
    esp = ESPERADO.get(nome)
    if esp and esp != h:
        print("HASH NAO CONFERE", nome, h, "!=", esp); sys.exit(1)
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes": out, "nota": "barriga v9/unificado v11 em curso no disco: nao sao fonte fechada, nao empilhar GLB"},
    indent=1, ensure_ascii=False) + "\n")
print("fontes ok", len(out))
