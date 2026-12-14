#!/usr/bin/env python3
"""Etapa 01 (1af): fontes FECHADAS da 1ae por sha256 integral + manifesto
1ae entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1ae-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1ae-2026-12-14/RELATORIO.md":
  "4bdf38733f6fdfdcb6f418f24bf857be3ca9bc3aef832e57e0bd3a9c1b3fa5c8",
 "../infra-checkpoint-auditoria-1ae-2026-12-14/MANIFESTO.json":
  "3243ab08233a188cdac76971020224513a4022fb20d1e63915c436e4c2e1ad02",
 "../infra-checkpoint-auditoria-1ae-2026-12-14/out/brief_decisao_atualizado.md":
  "3a890fd6a59e8c9494883b828fd84a74fdc737f2c7b5ee5a3c6d5cd3aa46f4fd",
 "../infra-checkpoint-auditoria-1ae-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "b728ce955a23553b6a56cd1a28203cacbc1c0e3d94bdd150ad01e5c14e635f7b",
 "../infra-checkpoint-auditoria-1ae-2026-12-14/checkpoint.json":
  "efcb0ebe93705ca83d0891bda5db282f10e018233fbbafbbd0147725946f5bfd",
 "../infra-checkpoint-auditoria-1ae-2026-12-14/DONE":
  "22c2a3109d4191ee46da5df6ab945fdf57fd67d589fddd48f7c432afd2365691",
 "../infra-checkpoint-inventario-v3-2026-12-14/scripts/verificar_inventario.py":
  "356c423db90454eae319d6e2cc43f8c82c43a77f753f0cceaf7e89d7b25841a3",
 "../infra-checkpoint-kit-v3-adocao-2026-12-14/pacote-simulado/PACOTE_DESTINO.json":
  "b66a8b67ae089ccb0dd6d920142c33e60d05bd09eb9f04fc0ce2293ad41d46c2",
 "../infra-checkpoint-kit-v3-adocao-2026-12-14/pacote-simulado/ORIGEM.json":
  "8d0caa0d6dd1728a7117437c930097de4774d97af27cf0b923c4dfd77438fc9f",
 "../infra-checkpoint-kit-v3-adocao-2026-12-14/pacote-simulado/SNIPPET_GITIGNORE.txt":
  "69a3b168d9627bd2cd8633fb60e00cb7dd0d729e0a32d6efa4915932d5295c34",
 "../infra-checkpoint-identidade-origem-2026-12-14/scripts/gerar_frente_v3.py":
  "36b951e9ab4d28d90ec429b7a1e674ba6bb91276906d66ee9b975228dec8ffed",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def main():
 fontes, problemas = {}, []
 for rel, esp in ESPERADO.items():
  p = (BASE / rel).resolve()
  if not p.is_file(): problemas.append(f"ausente: {rel}"); continue
  h = sha(p); fontes[rel] = {"sha256": h, "bytes": p.stat().st_size}
  if esp and h != esp: problemas.append(f"hash diverge: {rel} {h} != {esp}")
 man = json.loads((M / "MANIFESTO.json").read_text())
 entradas = man.get("arquivos", {}); ok, prob = 0, []
 for rel, esp in sorted(entradas.items()):
  p = M / rel
  if p.is_file() and sha(p) == esp: ok += 1
  else: prob.append(rel)
 pac = json.loads((H / "pacote-simulado/PACOTE_DESTINO.json").read_text())
 out = {"fontes": fontes, "problemas": problemas,
  "manifesto_1ae": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1ae": {"dirs": 874, "adocao_valida": 117, "sem_checkpoint": 757,
   "validador_v3": "116/117", "formatos": {"legado": 8, "schema": 105, "ausente": 4},
   "geradores": {"v3": 93, "v2": 4, "sem_campo": 20},
   "marcador_v3_adocoes_novas_desde_1ae_prev": "3/3 desde 1ad (87/87 janelas)",
   "saude": {"done": 94, "em_andamento": 23, "manuais_pendentes": 40},
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 da 1n/1o/1p/1q/1r/1s/1t/1u/1v/1w/1x/1y/1z/1aa/1ab/1ac/1ad/1ae herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "problema": "titjob-squeeze-v28-2026-12-14 fechou DONE sem etapa manual julgamento visual, sem corrigir (unico problema 116/117, historico); v29-v34 corrigiram declaracao e fecharam DONE; v35 fechou DONE durante a leitura 1ae com 04_julgamento_visual manual marcada e validador ok",
   "janela_1ae": "nao limpa (snapshot 438, 2 mudados/1 novo alheio: perna-titjob-v2 e titjob-squeeze-v35 checkpoint.json mudados, DONE da v35 novo durante leitura)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (frente DONE, dono corrige se reabrir); avisos nas mesmas 13 frentes"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1ae", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
