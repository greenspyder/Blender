#!/usr/bin/env python3
"""Etapa 01 (1al): fontes FECHADAS da 1ak por sha256 integral + manifesto
1ak entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1ak-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1ak-2026-12-14/RELATORIO.md":
  "75f230f29a7846e2bf5edf5abb0ea35f51cdf1283c95ad4e8bc41e3a64cfa392",
 "../infra-checkpoint-auditoria-1ak-2026-12-14/MANIFESTO.json":
  "1f1476d3d00f567e439133afa06058780975f449e0705f994cb2bdb8f68e6662",
 "../infra-checkpoint-auditoria-1ak-2026-12-14/out/brief_decisao_atualizado.md":
  "1226670840bd810e63f165acef24e4778d5d81dbcee54a0411d1e248604b6e38",
 "../infra-checkpoint-auditoria-1ak-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "f5060ef9bd850638b45300bda373df81d09094edcf3a8a97b5548212da328ffa",
 "../infra-checkpoint-auditoria-1ak-2026-12-14/checkpoint.json":
  "7c5031c60816371c8f3b8d9b231ea33b4263b8d8db763be1fcd71e7d43be02bc",
 "../infra-checkpoint-auditoria-1ak-2026-12-14/DONE":
  "f64f72b2b8aedaa632f01a1e0f1b710cbb0e6ac3df34827e36608cb8fb43b040",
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
  "manifesto_1ak": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1ak": {"dirs": 916, "adocao_valida": 159, "sem_checkpoint": 757,
   "validador_v3": "158/159", "formatos": {"legado": 8, "schema": 147, "ausente": 4},
   "geradores": {"v3": 134, "v2": 4, "sem_campo": 21},
   "marcador_v3_adocoes_novas_desde_1aj": "7/7 (128/129 janelas; squeeze-v36 sem campo gerador DONE unica quebra)",
   "saude": {"done": 137, "em_andamento": 22, "manuais_pendentes": 37},
   "avisos_nomeados": 14,
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "problema": "titjob-squeeze-v28-2026-12-14 fechou DONE sem etapa manual julgamento visual, sem corrigir (unico problema 158/159, historico)",
   "janela_1ak": "limpa (snapshot 604, 0 mudados/0 novos alheios)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (DONE) e perna-titjob-v3-2026-12-14 (DONE, sem corrigir); avisos em 14 frentes",
   "d1_d7": "destino biblioteca pendente, folha nao preenchida; folha simulada nao e decisao"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1ak", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
