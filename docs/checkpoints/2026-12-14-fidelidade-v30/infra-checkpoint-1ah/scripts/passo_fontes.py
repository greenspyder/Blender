#!/usr/bin/env python3
"""Etapa 01 (1ah): fontes FECHADAS da 1ag por sha256 integral + manifesto
1ag entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1ag-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1ag-2026-12-14/RELATORIO.md":
  "2281efd0326c7d73ea1b625fbea37835332890f471b346cc3104f5472b4bcc4c",
 "../infra-checkpoint-auditoria-1ag-2026-12-14/MANIFESTO.json":
  "6ec000de9f5ed7d93d479df83f5eaf89553f925fc936880a8ca90e8b0d7d34f6",
 "../infra-checkpoint-auditoria-1ag-2026-12-14/out/brief_decisao_atualizado.md":
  "a76184fab263413861de83d1519fbfa667c0d3679a981c44877e707a17906870",
 "../infra-checkpoint-auditoria-1ag-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "70ea4eb76412daefc83f33bf1be951a31faa452623ac5fbfd6c2b504cc66a625",
 "../infra-checkpoint-auditoria-1ag-2026-12-14/checkpoint.json":
  "0fda7f2f7dc4f63aa4e68582eea4251993761cddb36ac094f22c80e5c1c822f9",
 "../infra-checkpoint-auditoria-1ag-2026-12-14/DONE":
  "ac5aaed688540019d626c159d95053cc630cf4e9358ffed7084429fc59717139",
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
  "manifesto_1ag": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1ag": {"dirs": 887, "adocao_valida": 130, "sem_checkpoint": 757,
   "validador_v3": "129/130", "formatos": {"legado": 8, "schema": 118, "ausente": 4},
   "geradores": {"v3": 105, "v2": 4, "sem_campo": 21},
   "marcador_v3_adocoes_novas_desde_1af": "5/5 (99/100 janelas; squeeze-v36 sem campo gerador fechou DONE sem corrigir proveniencia)",
   "saude": {"done": 107, "em_andamento": 23, "manuais_pendentes": 37},
   "avisos_nomeados": 14,
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "problema": "titjob-squeeze-v28-2026-12-14 fechou DONE sem etapa manual julgamento visual, sem corrigir (unico problema 129/130, historico)",
   "janela_1ag": "nao limpa (snapshot 488, 3 mudados/2 novos alheios: front.json folha-3g, checkpoint.json nadegas-v15/peca-v15 mudados; DONE nadegas-v15/peca-v15 novos)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (DONE) e perna-titjob-v3-2026-12-14 (viva); avisos em 14 frentes",
   "d1_d7": "destino biblioteca pendente, folha nao preenchida; folha simulada nao e decisao"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1ag", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
