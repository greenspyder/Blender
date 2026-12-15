#!/usr/bin/env python3
"""01_fontes v8: confere hashes fechados v7 + ativos copiados. Hash nao
confere = parar. Biblioteca checkpoint unica, nunca copiada/forkada."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V7 = BASE.parent / "perna-titjob-aplicacao-v7-2026-12-14"
ESPERADO = {
    "../perna-titjob-aplicacao-v7-2026-12-14/RELATORIO.md":
        "2f8407c1808bd816b8a5a825f5e868fc93c5a999ba050b73522bf78dbdb80ac7",
    "../perna-titjob-aplicacao-v7-2026-12-14/MANIFESTO.sha256":
        "409c5c19815aec4d4b1eeab82d3b0f6fc489fa6f7c15b8a9862f560e4aeb69c7",
    "../perna-titjob-aplicacao-v7-2026-12-14/checkpoint.json":
        "a3f9d8a87e1b04747930752a7360da323b3d7d9a962faddcd8f8402752ef6c1a",
    "../perna-titjob-aplicacao-v7-2026-12-14/sheets/folha_decisao_matriz_v7.png":
        "fd8dbbe292167e55e1114e3e5ab749616edc8c66058f0203abda4e79b551af03",
    "../perna-titjob-aplicacao-v7-2026-12-14/sheets/folha_sem_casaco_v7.png":
        "f9bbde25d6798e080fc2ce6881f07625e244aadccae09d120d6a4334fe7a21d9",
    "../perna-titjob-aplicacao-v7-2026-12-14/sheets/folha_perfil_joelho_v7.png":
        "bf843c0cd29b1dec33f0f632847ea29bafabbb9ebb02978ee73639f3d3f52339",
    "BRIEF.json": "407f69f3cb826559b726469a6b163a4dea983b68104426f1d940afac3310a3d1",
    "proj/cage_perna_p5.glb": "6151b5898c81626d41579e2bfaa578dcdeb8e7aebd0f8bf1ef5087ea8f0649ba",
    "proj/hands_pov_Q10.glb": "4325ec61c8100f9a68e1107827c4089b0a278cd936a9d551c03540f4bb2ae66c",
    "proj/penis_hibana.glb": "8c7a74e11c441595382fca20b5fe813fef2af9b84f327132fb08942adba15f43",
    "proj/dicts/depoisO1.json": "368e74b49ce91cbe48c6d73f6dce8fdcec5b526523d36a93d6f0c232828ddebe",
    "v30_f080.png": "d8b89d76e4b00a18963a95f2c4efeab16faa80337726de284ecf2ff2a00d211b",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros = {}, []
for rel, esp in ESPERADO.items():
    p = (BASE / rel).resolve()
    got = sha(p) if p.exists() else "AUSENTE"
    fontes[rel] = got
    if got != esp:
        erros.append(f"{rel}: esperado {esp} obtido {got}")
man = V7 / "MANIFESTO.sha256"
n = len(man.read_text().splitlines()) if man.exists() else -1
fontes["manifesto_v7_linhas"] = n
if n != 406:
    erros.append(f"MANIFESTO v7 linhas {n} != 406")
if erros:
    print("FONTES NAO CONFEREM:\n" + "\n".join(erros)); sys.exit(1)
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(
    json.dumps({"fontes_sha256": fontes,
                "clausula": "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."},
               indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", len(fontes))
