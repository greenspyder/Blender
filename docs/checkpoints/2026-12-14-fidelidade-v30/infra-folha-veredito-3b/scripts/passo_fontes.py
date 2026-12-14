#!/usr/bin/env python3
"""01_fontes: confere hashes integrais dos originais infra3 (fechados).
Hash nao confere = parar. Nao toca trabalho de outra frente (so leitura)."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ORIG = Path("/home/hatch/workspace/scratch/infra-folha-veredito-id-2026-12-14")
ESPERADO = {
 "frente/out/RELATORIO.md": "0ab5ac9a40337be0f52119437269a0810e079dc070e24ec3cc1ec871327c9957",
 "frente/out/folha_demo.png": "abe203fb27047c3437dab405b9be0d20610fc82c8420194196a25782a53a9d5b",
 "frente/out/spec_c2_id.md": "1d9d6e87337c30139936aebd89a225b3d999fd21f102fc4bfbeb0c36b2b35daf",
 "codigo/PASSE_ID_GODOT.md": "2f7d8b1e97a7f5f25c92468287f6df9928ed6c83693d8906b5034eb63d419d87",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros = {}, []
for rel, esp in ESPERADO.items():
    got = sha(ORIG / rel); fontes[rel] = got
    if got != esp: erros.append(f"{rel}: {got} != {esp}")
# manifesto original 31/31: confere cada arquivo listado
man = json.loads((ORIG / "frente/out/manifesto.json").read_text())
ok = 0
for rel, esp in man["arquivos_sha256"].items():
    if sha(ORIG / rel) == esp: ok += 1
    else: erros.append(f"manifesto {rel} diverge")
fontes["BRIEF.json"] = sha(BASE / "BRIEF.json")
out = {"fontes_sha256": fontes, "manifesto_original": f"{ok}/{len(man['arquivos_sha256'])}",
       "origem": str(ORIG), "erros": erros}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(json.dumps(out, indent=1, ensure_ascii=False))
sys.exit(1 if erros else 0)
