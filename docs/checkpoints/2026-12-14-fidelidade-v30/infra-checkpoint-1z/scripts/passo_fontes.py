#!/usr/bin/env python3
"""Etapa 01 (1z): fontes FECHADAS da 1y por sha256 integral + manifesto
1y entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1y-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1y-2026-12-14/RELATORIO.md":
  "33e76d68e1956ea4a87a7ff65382007989dcfced8c6929e73f43a8034fe3a0b0",
 "../infra-checkpoint-auditoria-1y-2026-12-14/MANIFESTO.json":
  "4b109ce474deb8bf291a92430b2bdf01482c537154f7e46628f4f1c530fd2ce8",
 "../infra-checkpoint-auditoria-1y-2026-12-14/out/brief_decisao_atualizado.md":
  "93573fc111d38ff65910d7d9dfa432070b10a7ab4b9a090a749b5adf69e85fbe",
 "../infra-checkpoint-auditoria-1y-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "bd34a53286e7f804faa09c6b75615f3ac48c314ea97e262588fd4a6a7494bf0d",
 "../infra-checkpoint-auditoria-1y-2026-12-14/checkpoint.json":
  "4bdcdee1df2399dc9bbe1c88967f76fa8ed7bbdd300a1c3482f651712bbeeb3e",
 "../infra-checkpoint-auditoria-1y-2026-12-14/DONE":
  "7a43a28b751f2a99ae66358c4c02e7a29ffd14baf04783c3ef758863ccb92028",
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
  "manifesto_1y": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1y": {"dirs": 849, "adocao_valida": 92, "sem_checkpoint": 757,
   "validador_v3": "91/92", "formatos": {"legado": 8, "schema": 80, "ausente": 4},
   "geradores": {"v3": 68, "v2": 4, "sem_campo": 20},
   "marcador_v3_adocoes_novas_desde_1x": "4/4 (62/62 janelas)",
   "saude": {"done": 68, "em_andamento": 24, "manuais_pendentes": 41},
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 da 1n/1o/1p/1q/1r/1s/1t/1u/1v/1w/1x herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "problema": "titjob-squeeze-v28-2026-12-14 fechou DONE sem etapa manual julgamento visual, sem corrigir (unico problema 91/92); v29/v30/v31/v32/v33 corrigiram declaracao e fecharam DONE declarando sem render/sem julgamento visual na rodada; v34 nasceu com etapa manual declarada, validador ok, viva na leitura 1y",
   "janela_1y": "nao limpa (snapshot 335, 2 mudancas alheias durante a leitura)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (frente DONE, dono corrige se reabrir)"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1y", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
