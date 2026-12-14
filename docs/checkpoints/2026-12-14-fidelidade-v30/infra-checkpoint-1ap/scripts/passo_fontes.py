#!/usr/bin/env python3
"""Etapa 01 (1ap): fontes FECHADAS da 1ao por sha256 integral + manifesto
1ao entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1ao-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1ao-2026-12-14/RELATORIO.md":
  "7d14085712373e7376bfa46b074c7079369c90de0e578dbe1f0f46781effd7b8",
 "../infra-checkpoint-auditoria-1ao-2026-12-14/MANIFESTO.json":
  "a83bea6b1b3b1f674703b8c2906c05d2fdad2c000b965e40d00199b2818246c3",
 "../infra-checkpoint-auditoria-1ao-2026-12-14/out/brief_decisao_atualizado.md":
  "eb229ec13eecb08130797be364d474de7f5ca2bc5467e2ec264bb777ec6ee148",
 "../infra-checkpoint-auditoria-1ao-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "56a5d2c2f0cf57bd8571f3a7bec8e4dec19b9d61066e43b2f20331120a5d99b8",
 "../infra-checkpoint-auditoria-1ao-2026-12-14/checkpoint.json":
  "2667db391961f87c3ed0a7ded09b8ed7344a2f8a3be866f855e293a16119d007",
 "../infra-checkpoint-auditoria-1ao-2026-12-14/DONE":
  "d5bc8c37eef7ca72afdd6edcd6c85b6d62c62bbffcc30954aa672529cecb8cc3",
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
  "manifesto_1ao": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1ao": {"dirs": 945, "adocao_valida": 188, "sem_checkpoint": 757,
   "validador_v3": "187/188", "formatos": {"legado": 8, "schema": 176, "ausente": 4},
   "geradores": {"v3": 163, "v2": 4, "sem_campo": 21},
   "marcador_v3_adocoes_novas_desde_1ao_prev": "7/7 desde 1an (157/158 janelas; squeeze-v36 sem campo gerador DONE unica quebra)",
   "saude": {"done": 162, "em_andamento": 26, "manuais_pendentes": 45},
   "avisos_nomeados": 14,
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "problema": "titjob-squeeze-v28-2026-12-14 fechou DONE sem etapa manual julgamento visual, sem corrigir (unico problema 187/188, historico)",
   "janela_1ao": "nao limpa (snapshot 717, 1 mudado/0 novos alheio: barriga-umbigo-v15-2026-12-14/checkpoint.json)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (DONE) e perna-titjob-v3-2026-12-14 (DONE, sem corrigir); avisos em 14 frentes",
   "d1_d7": "destino biblioteca pendente, folha nao preenchida; folha simulada nao e decisao"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1ao", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
