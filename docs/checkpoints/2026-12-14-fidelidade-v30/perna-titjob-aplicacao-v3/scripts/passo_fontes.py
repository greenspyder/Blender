#!/usr/bin/env python3
"""Etapa 01_fontes: fontes FECHADAS hash-pinadas (P4). Hash nao confere = parar.
P3 viva: hashes apenas OBSERVADOS (nao pinados), coordenar antes de fundir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
 "BRIEF.json": None,
 "../perna-titjob-aplicacao-v2-2026-12-14/RELATORIO.md":
   "88085c44f3b43b844a4d096219410ad69e77e96d513294662a46118f37c3f2dd",
 "../perna-titjob-aplicacao-v2-2026-12-14/MANIFESTO.sha256":
   "3f69f0bef4ad4ef467787e501378b368c44b51f6626788eb794778775c3b729f",
 "../perna-titjob-aplicacao-v2-2026-12-14/sheets/folha_v30_perna_p4.png":
   "6793fcd894b5b8dede4884d65905c309ae07fb658c9b6949912d03bcc28a23a4",
 "../perna-titjob-aplicacao-v2-2026-12-14/sheets/folha_perfil_joelho_p4.png":
   "c03da90d364d3ce9b173e5923a8bb13dee8738bbdb17e76d0a7603fb1188ea5a",
 "../perna-titjob-aplicacao-v2-2026-12-14/sheets/folha_zoom_pernas_p4.png":
   "32c3ab1e07d4ed7d4bd360a8567185d76d7e5efe322fb50a33172cf7dc44035f",
 "../perna-titjob-aplicacao-v2-2026-12-14/out/metricas.json":
   "8839409f8e04807cc3ec0e2d7d050e741faee49efb43d305aa9022be1fbba439",
 "../perna-titjob-aplicacao-v2-2026-12-14/checkpoint.json":
   "8bd386c9e99570b4d1e2df5f9bd19b72bc64744cd605c99cdee9943ea2dac101",
 "../perna-titjob-aplicacao-v2-2026-12-14/DONE":
   "380d558643d0071a992290d4e16d899f717dccf88138e68ccef3c8f4888e9a1d",
 "proj/cage_perna_p4.glb":
   "02add5e887729149a85982cf71c7f36b650a2f4adb3468d91831a40f56fceda7",
 "proj/dicts/depoisO1.json":
   "368e74b49ce91cbe48c6d73f6dce8fdcec5b526523d36a93d6f0c232828ddebe",
 "v30_f080.png":
   "d8b89d76e4b00a18963a95f2c4efeab16faa80337726de284ecf2ff2a00d211b",
}
OBSERVADO_P3 = [
 "../perna-titjob-v2-2026-12-14/proj/cage_perna_v2.glb",
 "../perna-titjob-v2-2026-12-14/out/metricas.json",
 "../perna-titjob-v2-2026-12-14/build.py",
]
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp:
        print(f"HASH NAO CONFERE {rel}: {h} != {esp}"); sys.exit(1)
p3 = {}
for rel in OBSERVADO_P3:
    p = BASE / rel
    p3[rel] = sha(p) if p.exists() else "AUSENTE"
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes,
     "p3_viva_hashes_observados_nao_pinados": p3,
     "nota": "base P4 verificada (manifesto 17/17 conferido nesta frente, "
             "folhas olhadas); P3 eixo/costura viva em perna-titjob-v2 sem "
             "RELATORIO ao fechar P5 - coordenar por hash, nao empilhar, "
             "receita de fusao em out/metricas.json; H16/pre-tL/vestido "
             "preservados; sem integracao/commit/push"},
    indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", fontes); print("p3 observado:", p3)
