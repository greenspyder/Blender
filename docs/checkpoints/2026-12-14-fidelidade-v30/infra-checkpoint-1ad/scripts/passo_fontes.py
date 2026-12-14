#!/usr/bin/env python3
"""Etapa 01 (1ad): fontes FECHADAS da 1ac por sha256 integral + manifesto
1ac entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1ac-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1ac-2026-12-14/RELATORIO.md":
  "c6e18f8dfb1afc6ef971056330b827831cfe688def3da3aaa53bc05dbdb834ce",
 "../infra-checkpoint-auditoria-1ac-2026-12-14/MANIFESTO.json":
  "45704711a1220b454c1240f59e02f76ad28d44d78ad4512ec90fdb1ea614050f",
 "../infra-checkpoint-auditoria-1ac-2026-12-14/out/brief_decisao_atualizado.md":
  "ae18425442a2db51c518afe6ad6feb4b7cb38bda64511c914ae1d1e57ea5a93c",
 "../infra-checkpoint-auditoria-1ac-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "a53861b91ae6220747bf761b21e2de207032198d86997c654c7f8976768b548f",
 "../infra-checkpoint-auditoria-1ac-2026-12-14/checkpoint.json":
  "9901772ead24462c4cb0ae6b89460dec1405dcd96e8cfd9dc1ffb8773d5c63d8",
 "../infra-checkpoint-auditoria-1ac-2026-12-14/DONE":
  "f080f253496ceb132043f6edc3afbd93817c7d71ac6866a09616e4c9e4e6fd15",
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
  "manifesto_1ac": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1ac": {"dirs": 867, "adocao_valida": 110, "sem_checkpoint": 757,
   "validador_v3": "109/110", "formatos": {"legado": 8, "schema": 98, "ausente": 4},
   "geradores": {"v3": 86, "v2": 4, "sem_campo": 20},
   "marcador_v3_adocoes_novas_desde_1ab": "3/3 (80/80 janelas)",
   "saude": {"done": 86, "em_andamento": 24, "manuais_pendentes": 42},
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 da 1n/1o/1p/1q/1r/1s/1t/1u/1v/1w/1x/1y/1z/1aa/1ab herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "problema": "titjob-squeeze-v28-2026-12-14 fechou DONE sem etapa manual julgamento visual, sem corrigir (unico problema 109/110, historico); v29-v34 corrigiram declaracao e fecharam DONE; v35 nasceu com 04_julgamento_visual manual declarada e validador ok, viva em andamento na leitura 1ac",
   "janela_1ac": "nao limpa (snapshot 410, 4 mudados/2 novos alheios: circulo-v8, folha-veredito-3c, slot-ack-2r fechando/mudando durante leitura)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (frente DONE, dono corrige se reabrir); avisos nas mesmas 13 frentes"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1ac", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
