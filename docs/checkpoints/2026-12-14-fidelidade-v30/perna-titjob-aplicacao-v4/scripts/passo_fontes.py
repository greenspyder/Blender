#!/usr/bin/env python3
"""01_fontes v4: pinar fontes FECHADAS (hash integral esperado; nao confere=para).
Fusao P3+P4 (perna-titjob-v3) estava VIVA em 03_render ao nascer a v4
(2026-12-14 16:05 BRT, sem DONE/RELATORIO/sheets) -> nao e fonte, nao duplicar;
registra-se so o estado observado. Dicts P3long vem da v2 FECHADA (DONE)."""
import hashlib, json, os
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
ESPERADO = {
 "perna-titjob-aplicacao-v3-2026-12-14/RELATORIO.md":
  "ef94d81cd841c8a11459f6d3596cfc6d1229c855ee0e78e2690b9fdee20e8774",
 "perna-titjob-aplicacao-v3-2026-12-14/MANIFESTO.sha256":
  "c7e5bdb53ba33a4bc494ed92b21ab4b16f36b3fb8668b2501eb81581ba51c4ef",
 "perna-titjob-aplicacao-v3-2026-12-14/proj/cage_perna_p5.glb":
  "6151b5898c81626d41579e2bfaa578dcdeb8e7aebd0f8bf1ef5087ea8f0649ba",
 "perna-titjob-aplicacao-v3-2026-12-14/sheets/folha_v30_perna_p5.png":
  "e012290972a445dbee6d267e0daf58b4180440cbc59981c194946ef2aa7da1b3",
 "perna-titjob-aplicacao-v3-2026-12-14/sheets/folha_perfil_canela_p5.png":
  "6f97a577a6aa9308fdf8c8505753e9402efc81da3f045e9784ef2d8232b52c37",
 "perna-titjob-aplicacao-v3-2026-12-14/sheets/folha_zoom_pernas_p5.png":
  "2eb4e9cf56f94ff69489fed1392a8beac81c353260b62a723464a785860a8fbe",
 "perna-titjob-aplicacao-v3-2026-12-14/checkpoint.json":
  "31db48ea46a4018593e99d7ef02a283623fbe7aa0ea734af9d5878ac9088f859",
 "perna-titjob-aplicacao-v3-2026-12-14/DONE":
  "ac82baffcd3eb909aa860701609c9a5181d1de490f339a05c5f395afdd0a861b",
 "perna-titjob-aplicacao-v3-2026-12-14/proj/cage_perna_p4.glb":
  "02add5e887729149a85982cf71c7f36b650a2f4adb3468d91831a40f56fceda7",
 "perna-titjob-v2-2026-12-14/RELATORIO.md":
  "4ae7691d48b9e7116f314aac3f9b7cb3bfe4c47548f3b9d77a301e38168126bb",
 "perna-titjob-v2-2026-12-14/MANIFESTO.sha256":
  "da6522f82b6754b2909140684983473232f0113b867f55c0b50fce5934550351",
 "perna-titjob-v2-2026-12-14/proj/dicts/depoisO1_p3long5.json":
  "ccb930ad3d86c14dc3c45a9e2516886fda949d8f2b43d3b6c43c1dc4075f911b",
 "perna-titjob-v2-2026-12-14/proj/dicts/depoisO1_p3long10.json":
  "5a5e90e0583091e30516f6b98067ec99c38095cab001f825baf96dd9dd2eda4d",
 # fusao P3+P4 fechou 19:07 UTC durante a v4 (manifesto 139 OK + 2 estado vivo)
 "perna-titjob-v3-2026-12-14/RELATORIO.md":
  "879915364813c45761984d4af391c91e6ac9117ea0419e3be872942be178155e",
 "perna-titjob-v3-2026-12-14/MANIFESTO.sha256":
  "854c93115a72deb0eb2bb9a758800fdc83cc569fb6a046b484fbaa7bc5a7afdc",
 "perna-titjob-v3-2026-12-14/DONE":
  "2bd1555013caf0f5284a154b45e31229188ffd513b8d3da6ae3e852f6ccc9956",
 "perna-titjob-v3-2026-12-14/sheets/folha_v30_perna_v3.png":
  "9dd38245564de9a2cb47f1c7d50e2c91fed02d9c2491f706773f5b04b0c8e2be",
 "perna-titjob-v3-2026-12-14/out/metricas.json":
  "805a2581fc2492d01e293a3e9656d7957003ba369cc5335fabc606ca3e9f9036",
}
fontes = {}
for rel, esp in ESPERADO.items():
    got = sha(SCR / rel)
    assert got == esp, f"FONTE DIVERGE {rel}: {got} != {esp}"
    fontes[rel] = got
# copias locais usadas no build/render tem de ser byte-identicas as fontes
for local, rel in [("proj/cage_perna_p5.glb",
                    "perna-titjob-aplicacao-v3-2026-12-14/proj/cage_perna_p5.glb"),
                   ("proj/cage_perna_p4.glb",
                    "perna-titjob-aplicacao-v3-2026-12-14/proj/cage_perna_p4.glb"),
                   ("proj/dicts/depoisO1_p3long5.json",
                    "perna-titjob-v2-2026-12-14/proj/dicts/depoisO1_p3long5.json"),
                   ("proj/dicts/depoisO1_p3long10.json",
                    "perna-titjob-v2-2026-12-14/proj/dicts/depoisO1_p3long10.json")]:
    assert sha(BASE / local) == fontes[rel], f"COPIA DIVERGE {local}"
    fontes[local] = fontes[rel]
fusao = SCR / "perna-titjob-v3-2026-12-14"
estado = {"dir": "perna-titjob-v3-2026-12-14 (fusao P3+P4)",
          "DONE": (fusao / "DONE").exists(),
          "RELATORIO.md": (fusao / "RELATORIO.md").exists(),
          "sheets": sorted(os.listdir(fusao / "sheets")) if (fusao / "sheets").exists() else [],
          "nota": "viva ao nascer a v4 (16:05 BRT); fechou 19:07 UTC, hashes pinados acima"}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes, "fusao_P3P4_estado_observado": estado,
     "manifesto_v3_conferido": "20/20 OK (sha256sum -c na abertura da v4)"},
    indent=1, ensure_ascii=False) + "\n")
print("fontes ok", len(fontes), "fusao_P3P4", estado)
