#!/usr/bin/env python3
"""Etapa 01 (1ag): fontes FECHADAS da 1af por sha256 integral + manifesto
1af entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1af-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1af-2026-12-14/RELATORIO.md":
  "fdd484bc1395c67018a0828f92fff6378172b7e0ed639f42687a8d80318bd7d7",
 "../infra-checkpoint-auditoria-1af-2026-12-14/MANIFESTO.json":
  "7afdc2b07f3a49f80f5c066ccf3c369ee39af936b3e913a4154d41c239356245",
 "../infra-checkpoint-auditoria-1af-2026-12-14/out/brief_decisao_atualizado.md":
  "d28ca6f29e1fd63c09102061635d8caea0493f123912409f4fecc15026bcd82f",
 "../infra-checkpoint-auditoria-1af-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "98ea834ba0ab1e3a876e25cec26f0c0b62a7de42bcfeebdd4860ea73309d477e",
 "../infra-checkpoint-auditoria-1af-2026-12-14/checkpoint.json":
  "b81a0d06f92d6231d85d222f4a37383c478bd4746d492a8f6b536389d3984e97",
 "../infra-checkpoint-auditoria-1af-2026-12-14/DONE":
  "a23f2485d8a65c70433440dffc59048769cd4ff453873a68cec96a6ca85442a8",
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
  "manifesto_1af": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1af": {"dirs": 882, "adocao_valida": 125, "sem_checkpoint": 757,
   "validador_v3": "124/125", "formatos": {"legado": 8, "schema": 113, "ausente": 4},
   "geradores": {"v3": 100, "v2": 4, "sem_campo": 21},
   "marcador_v3_adocoes_novas_desde_1ae": "7/8 (94/95 janelas; squeeze-v36 sem campo gerador, schema presente, validador ok, viva na leitura)",
   "saude": {"done": 101, "em_andamento": 24, "manuais_pendentes": 41},
   "avisos_nomeados": 14,
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "problema": "titjob-squeeze-v28-2026-12-14 fechou DONE sem etapa manual julgamento visual, sem corrigir (unico problema 124/125, historico)",
   "janela_1af": "nao limpa (snapshot 468, 0 mudados/2 novos alheios: checkpoint.json de infra-folha-veredito-id-3f e titjob-squeeze-v36 nascendo durante leitura)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (DONE) e novo em perna-titjob-v3-2026-12-14 (viva); avisos em 14 frentes",
   "d1_d7": "destino biblioteca pendente, folha nao preenchida; folha simulada nao e decisao"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1af", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
