#!/usr/bin/env python3
"""Etapa 01_fontes v31: confere base v30 FECHADA por hash (RELATORIO,
shader, receita, MANIFESTO integro linha a linha) e snapshot do trio
bracos v7/maos v16/unificado v11 (estado vivo, NAO fonte fechada).
Fechamento do trio por hash = cada frente com RELATORIO da sua versao
+ DONE + MANIFESTO; sem isso, compilar/renderizar proibido nesta frente."""
import hashlib, json, re
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
V30 = SCR / "titjob-squeeze-v30-2026-12-14"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
ESPERADO = {
 "v30/RELATORIO_V30.md": (V30/"RELATORIO_V30.md",
   "4b1f5a19881fc4da94b60141f5f65c804c55b6b1db468066a4359663fe98e584"),
 "v30/squeeze_v30.gdshader": (V30/"squeeze_v30.gdshader",
   "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06"),
 "v30/receita_shader_v30.json": (V30/"receita_shader_v30.json",
   "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b"),
 "v30/MANIFESTO_V30.txt": (V30/"MANIFESTO_V30.txt",
   "32f9bd33de7810741e6e2cfd15f947f4e69804f9bdfd35a2d4b312ff72752229"),
 "v31/squeeze_v31.gdshader(copia_identica_v30)": (BASE/"squeeze_v31.gdshader",
   "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06"),
 "v31/receita_base_v30.json(copia_identica)": (BASE/"receita_base_v30.json",
   "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b"),
}
fontes = {"BRIEF.json": sha(BASE/"BRIEF.json")}
for nome, (p, exp) in ESPERADO.items():
    h = sha(p); fontes[nome] = h
    assert h == exp, f"hash nao confere {nome}: {h} != {exp}"
# MANIFESTO v30 integro: toda linha e hash valido e confere no disco
linhas = (V30/"MANIFESTO_V30.txt").read_text().strip().splitlines()
for ln in linhas:
    m = re.fullmatch(r"([0-9a-f]{64})  (.+)", ln)
    assert m, f"linha malformada no manifesto v30: {ln!r}"
    assert sha(V30/m.group(2)) == m.group(1), f"manifesto v30 nao confere: {ln}"
trio = {}
for nome, d, rel in [("bracos_v7", "titjob-bracos-v7-2026-12-14", "RELATORIO*V7*.md"),
                     ("maos_v16", "maos-v16-2026-12-14", "RELATORIO*V16*.md"),
                     ("unificado_v11", "corpo-unificado-v11-2026-12-14", "RELATORIO*V11*.md")]:
    p = SCR/d
    rels = sorted(x.name for x in p.glob("RELATORIO*.md"))
    rels_versao = sorted(x.name for x in p.glob(rel)) + \
        sorted(x.name for x in p.glob(rel.lower().replace("relatorio", "RELATORIO")))
    trio[nome] = {
        "relatorios": rels,
        "relatorio_da_versao": sorted(set(rels_versao)),
        "done": (p/"DONE").exists(),
        "manifestos": sorted(x.name for x in p.glob("MANIFESTO*")),
        "out": sorted(x.name for x in (p/"out").glob("*")) if (p/"out").exists() else [],
        "sheets": sorted(x.name for x in (p/"sheets").glob("*")) if (p/"sheets").exists() else [],
    }
    trio[nome]["fechou_por_hash"] = bool(
        trio[nome]["relatorio_da_versao"] and trio[nome]["done"]
        and trio[nome]["manifestos"])
fechou = all(v["fechou_por_hash"] for v in trio.values())
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps(
  {"fontes_sha256": fontes,
   "manifesto_v30_linhas_conferidas": len(linhas),
   "manifesto_v30_integro": True,
   "trio_estado_snapshot": trio,
   "trio_fechou_por_hash": fechou},
  indent=1, ensure_ascii=False) + "\n")
print("fontes ok; manifesto v30 integro", len(linhas), "linhas; trio_fechou:", fechou)
