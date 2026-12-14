#!/usr/bin/env python3
"""Etapa 01 (1am): fontes FECHADAS da 1al por sha256 integral + manifesto
1al entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1al-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1al-2026-12-14/RELATORIO.md":
  "28b07b00a680b13387d002e7fe4ecaccb4b6683e4c2f3ee262e3ba25c30b9ac6",
 "../infra-checkpoint-auditoria-1al-2026-12-14/MANIFESTO.json":
  "026e23aec869e9b8f890bb2f97bbb43093d0900f93db57696bebdc638e724793",
 "../infra-checkpoint-auditoria-1al-2026-12-14/out/brief_decisao_atualizado.md":
  "b855baf7cb011777b4f3fd261c3fa51fc6f7a56a0dcf6e892d4005f55958063f",
 "../infra-checkpoint-auditoria-1al-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "8bdad164dfa968817df6db0ea8df82b87cdf0ba88445ab8481ac1129421cce42",
 "../infra-checkpoint-auditoria-1al-2026-12-14/checkpoint.json":
  "4a20817638bfeabc95c543d8b10c449ac8d1dbbaba06b8c268526d0a1010a1ec",
 "../infra-checkpoint-auditoria-1al-2026-12-14/DONE":
  "14387db3223437115f7e1f665f4cce0e968a95ed81a4c3ae3c23915dc7273580",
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
  "manifesto_1al": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1al": {"dirs": 924, "adocao_valida": 167, "sem_checkpoint": 757,
   "validador_v3": "166/167", "formatos": {"legado": 8, "schema": 155, "ausente": 4},
   "geradores": {"v3": 142, "v2": 4, "sem_campo": 21},
   "marcador_v3_adocoes_novas_desde_1ak": "8/8 (136/137 janelas; squeeze-v36 sem campo gerador DONE unica quebra)",
   "saude": {"done": 144, "em_andamento": 23, "manuais_pendentes": 40},
   "avisos_nomeados": 14,
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "problema": "titjob-squeeze-v28-2026-12-14 fechou DONE sem etapa manual julgamento visual, sem corrigir (unico problema 166/167, historico)",
   "janela_1al": "nao limpa (snapshot 636, 1 mudado/0 novos alheios: checkpoints-graduais-rodada12 front.json)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (DONE) e perna-titjob-v3-2026-12-14 (DONE, sem corrigir); avisos em 14 frentes",
   "d1_d7": "destino biblioteca pendente, folha nao preenchida; folha simulada nao e decisao"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1al", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
