#!/usr/bin/env python3
"""Etapa 01 (1an): fontes FECHADAS da 1am por sha256 integral + manifesto
1am entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1am-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1am-2026-12-14/RELATORIO.md":
  "6bab88cea08df8b979fdd49dc62da6ae25f1143f46270b25a36d8a9d5bfaba0b",
 "../infra-checkpoint-auditoria-1am-2026-12-14/MANIFESTO.json":
  "9f39662c72fb97e11b2235612d4517ae4c12f9090ed976a3d7850a866211a381",
 "../infra-checkpoint-auditoria-1am-2026-12-14/out/brief_decisao_atualizado.md":
  "dfcd8fe705679302425add9309623b225e81b3810e2ff073a11fdbb276fe7ffe",
 "../infra-checkpoint-auditoria-1am-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "759f0950ad41c8f3b2a42652423da31e8cd37f8a8044190ec0b033ed1a7093e2",
 "../infra-checkpoint-auditoria-1am-2026-12-14/checkpoint.json":
  "1833511ca560a24e8f95f2eeaf6002cb72456b6910a3333bfd3b61cc1d188109",
 "../infra-checkpoint-auditoria-1am-2026-12-14/DONE":
  "200b9ff95baa1b00d9006ccc6ca48b8a5feaae3515874baf5e2c1683c2241f97",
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
  "manifesto_1am": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1am": {"dirs": 929, "adocao_valida": 172, "sem_checkpoint": 757,
   "validador_v3": "171/172", "formatos": {"legado": 8, "schema": 160, "ausente": 4},
   "geradores": {"v3": 147, "v2": 4, "sem_campo": 21},
   "marcador_v3_adocoes_novas_desde_1al": "5/5 (141/142 janelas; squeeze-v36 sem campo gerador DONE unica quebra)",
   "saude": {"done": 149, "em_andamento": 23, "manuais_pendentes": 41},
   "avisos_nomeados": 14,
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "problema": "titjob-squeeze-v28-2026-12-14 fechou DONE sem etapa manual julgamento visual, sem corrigir (unico problema 171/172, historico)",
   "janela_1am": "nao limpa (snapshot 658, 2 mudados/0 novos alheios: circulo-preto-barriga-titjob-v17 checkpoint.json, titjob-squeeze-v41 checkpoint.json)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (DONE) e perna-titjob-v3-2026-12-14 (DONE, sem corrigir); avisos em 14 frentes",
   "d1_d7": "destino biblioteca pendente, folha nao preenchida; folha simulada nao e decisao"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1am", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
