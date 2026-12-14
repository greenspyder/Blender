#!/usr/bin/env python3
"""Fontes FECHADAS da frente rosto v2 (hash esperado; divergiu = parar).
Nenhum arquivo de frente viva (cabelo depois17 em curso NAO entra: coordenacao
declarada, sem empilhar GLB/dose)."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = Path.home() / "workspace/scratch"
ESPERADO = {
 "BRIEF.json": None,  # proprio, so registra
 str(SCR/"rosto-prioridade-2026-12-14/RELATORIO.md"):
  "cdb9f4ec671ad09f8ad9caeaa28801163e0bc395da905e485263bd771e35d6a5",
 str(SCR/"rosto-prioridade-2026-12-14/out/rosto_A_mat.glb"):
  "4ad8263549824ac61e159c4847f5fbe765eb054b143a4c21c4a059a8ab9e20e0",
 str(SCR/"rosto-prioridade-2026-12-14/out/rosto_B_mat_boca.glb"):
  "a1074c255561c5f6ba00d1fcffd0bfefe79dd9fd22304c08dedb53789ab95719",
 str(SCR/"rosto-prioridade-2026-12-14/out/rosto_C_completa.glb"):
  "8d736d193609caa91aa785a110347b3fdb3cf7d4d43567013cf9d9100f44db24",
 str(SCR/"rosto-varianteM-2026-12-14/stash_glb/varianteL80M60.glb"):
  "5a0fce3a9a14e62ccc96e85aeada8c8e740989a730a839bf9091dfe6e0bfe2c5",
 str(SCR/"cabelo-depois16-2026-12-14/proj/depois16b.glb"):
  "708bc297a9951bdf622186af58378de2340cb3a1fc30bf1033bb3ef4b9402b23",
 str(SCR/"rosto-prioridade-2026-12-14/sheets/folha_close_8poses_v30.png"):
  "5871b6b3bcbf689b83ede2bc57dcce142bfbb9c5352572ad5bc3cae23b67996d",
 str(SCR/"rosto-prioridade-2026-12-14/sheets/folha_perfil_v30.png"):
  "b0608d632f238683f7de845d334a2804c8154cec2af41bfda69805a0aa9e176f",
 str(SCR/"rosto-varianteM-2026-12-14/sheets/folha_V30_contexto_M_sem_equivalente.png"):
  "21225e5ba8fe3a1e2c694106e441c4ea4ec7cda0e048d16b7c2701d28b30909f",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {}
for caminho, esperado in ESPERADO.items():
    p = BASE/caminho if caminho == "BRIEF.json" else Path(caminho)
    h = sha(p)
    if esperado and h != esperado:
        print("FONTE DIVERGIU", caminho, h, "!=", esperado); sys.exit(2)
    fontes[caminho] = h
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(
    json.dumps({"fontes_sha256": fontes,
                "nota": "cabelo depois17 vivo fora das fontes; sem empilhar GLB/dose"},
               indent=1, ensure_ascii=False)+"\n")
print("fontes ok", len(fontes))
