#!/usr/bin/env python3
"""Fontes fechadas v23/v22b (hash confere ou para). Scratch, sem integracao.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = Path.home()/"workspace/scratch"
EXP = {
 "v23/RELATORIO.md": ("nadegas-pose-deformacao-v23-2026-12-14/RELATORIO.md","b172b6156818e7125612ac9ffcc8d99a040fa51e73c6ec1d558ead63618f0d0b"),
 "v23/MANIFESTO.json": ("nadegas-pose-deformacao-v23-2026-12-14/MANIFESTO.json","a1e8b35a5986b7d7f0c7d627b4b88f860fff10328eb1141a1085766c5e1e6a3a"),
 "v23/proj/pb.glb": ("nadegas-pose-deformacao-v23-2026-12-14/proj/pb.glb","679cb562daad078045153624c4a4049ba5c8e9de70d067d4f9f5b6759a9a901f"),
 "v23/proj/pa.glb": ("nadegas-pose-deformacao-v23-2026-12-14/proj/pa.glb","bb47550e29ecae33313d6bf58396a0c313367030c1ac1309ad259804aebc48bf"),
 "v23/sheets/folha_manha_v22b_v23.png": ("nadegas-pose-deformacao-v23-2026-12-14/sheets/folha_manha_v22b_v23.png","d2bc8d990575f0b4ee0bef902dafc85e4abce2eea77da7983dd5905e3676b9de"),
 "v22b/RELATORIO.md": ("nadegas-pose-deformacao-v22-2026-12-14/RELATORIO.md","fc4504278c2651c4d256ba255203c811bebc1d9ea642516608abdd4afe0c0def"),
 "v22b/out/modelo.glb": ("nadegas-pose-deformacao-v22-2026-12-14/out/modelo.glb","8ec6387f0762a30312257f37163e1b10522b013740f7cc426a2b770525623e30"),
}
fontes={"BRIEF.json":hashlib.sha256((BASE/"BRIEF.json").read_bytes()).hexdigest()}
for k,(rel,exp) in EXP.items():
    h=hashlib.sha256((SCR/rel).read_bytes()).hexdigest()
    assert h==exp,(k,h,exp); fontes[k]=h
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"fontes_sha256":fontes},indent=1)+"\n")
print("fontes ok",len(fontes))
