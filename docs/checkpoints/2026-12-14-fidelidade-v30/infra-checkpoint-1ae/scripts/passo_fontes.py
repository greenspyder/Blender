#!/usr/bin/env python3
"""Etapa 01 (1ae): fontes FECHADAS da 1ad por sha256 integral + manifesto
1ad entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1ad-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1ad-2026-12-14/RELATORIO.md":
  "e184bddf4b4579e9c62e9f10f9936355dc2ba9d545ac00844ba10e58dc1d62ff",
 "../infra-checkpoint-auditoria-1ad-2026-12-14/MANIFESTO.json":
  "6f437d364b5f43d1c18a5681158263a57013a304666b6de6df6dd74039a563d4",
 "../infra-checkpoint-auditoria-1ad-2026-12-14/out/brief_decisao_atualizado.md":
  "e7ab5b63fbe4f218ea6bea7b66be6f6573c705f580e5d1697f9e60931ba49cb7",
 "../infra-checkpoint-auditoria-1ad-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "43d3b9afba518063b41c77b4419a590d3d016f1f29e44c3ccb7a748561631dfe",
 "../infra-checkpoint-auditoria-1ad-2026-12-14/checkpoint.json":
  "451d383ef4675468336f350a9f95799fe349711c4172d00b1e5ba387b794471b",
 "../infra-checkpoint-auditoria-1ad-2026-12-14/DONE":
  "9bb901477353128489fde30cc06320f9fe866cf7298f62916d1a040427ce81c4",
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
  "manifesto_1ad": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1ad": {"dirs": 871, "adocao_valida": 114, "sem_checkpoint": 757,
   "validador_v3": "113/114", "formatos": {"legado": 8, "schema": 102, "ausente": 4},
   "geradores": {"v3": 90, "v2": 4, "sem_campo": 20},
   "marcador_v3_adocoes_novas_desde_1ac": "4/4 (84/84 janelas)",
   "saude": {"done": 90, "em_andamento": 24, "manuais_pendentes": 43},
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 da 1n/1o/1p/1q/1r/1s/1t/1u/1v/1w/1x/1y/1z/1aa/1ab/1ac herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "problema": "titjob-squeeze-v28-2026-12-14 fechou DONE sem etapa manual julgamento visual, sem corrigir (unico problema 113/114, historico); v29-v34 corrigiram declaracao e fecharam DONE; v35 nasceu com 04_julgamento_visual manual declarada e validador ok, viva em andamento na leitura 1ad",
   "janela_1ad": "nao limpa (snapshot 426, 3 mudados/0 novos alheios: boca-blow-v17, folha-veredito-3d, peca-pelve-v15 escrevendo checkpoint.json durante leitura)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (frente DONE, dono corrige se reabrir); avisos nas mesmas 13 frentes"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1ad", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
