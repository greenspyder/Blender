#!/usr/bin/env python3
"""Etapa 01 (1ak): fontes FECHADAS da 1aj por sha256 integral + manifesto
1aj entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1aj-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1aj-2026-12-14/RELATORIO.md":
  "2a47a160ae2be64860eeb68a7f54201937141dfafb8a57b0220d4bc5180ab60b",
 "../infra-checkpoint-auditoria-1aj-2026-12-14/MANIFESTO.json":
  "53d386d2b72f8ef8175c49cdcf6fc82076cb40e8cd784584083751c5dc5f11e3",
 "../infra-checkpoint-auditoria-1aj-2026-12-14/out/brief_decisao_atualizado.md":
  "16999daaa53326791449f0cff0a7097fe3176f1de6adc4ac07c8d7730c588755",
 "../infra-checkpoint-auditoria-1aj-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "bbf955d7bc2e9abf53a3aa2cffdd09a56a6ad08a3da56735b8a6838ff432f0b6",
 "../infra-checkpoint-auditoria-1aj-2026-12-14/checkpoint.json":
  "b275fd38e2c6043d393e6eba2203406d89c3e59436fe16c5e1213462f8a4d4dc",
 "../infra-checkpoint-auditoria-1aj-2026-12-14/DONE":
  "3a1c621b9b3b8373f4e7acb6473215be847ff84e20da381d061bb443ffecdb8b",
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
  "manifesto_1aj": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1aj": {"dirs": 909, "adocao_valida": 152, "sem_checkpoint": 757,
   "validador_v3": "151/152", "formatos": {"legado": 8, "schema": 140, "ausente": 4},
   "geradores": {"v3": 127, "v2": 4, "sem_campo": 21},
   "marcador_v3_adocoes_novas_desde_1ai": "8/8 (121/122 janelas; squeeze-v36 sem campo gerador DONE unica quebra)",
   "saude": {"done": 128, "em_andamento": 24, "manuais_pendentes": 38},
   "avisos_nomeados": 14,
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "problema": "titjob-squeeze-v28-2026-12-14 fechou DONE sem etapa manual julgamento visual, sem corrigir (unico problema 151/152, historico)",
   "janela_1aj": "nao limpa (snapshot 575, 1 mudado/0 novos alheios)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (DONE) e perna-titjob-v3-2026-12-14 (DONE, sem corrigir); avisos em 14 frentes",
   "d1_d7": "destino biblioteca pendente, folha nao preenchida; folha simulada nao e decisao"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1aj", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
