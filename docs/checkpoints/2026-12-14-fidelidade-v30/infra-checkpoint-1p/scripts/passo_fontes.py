#!/usr/bin/env python3
"""Etapa 01 (1p): fontes FECHADAS da 1o por sha256 integral + manifesto
1o entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1o-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1o-2026-12-14/RELATORIO.md":
  "0fe7da1ba1f8ef5f0b7ca3b61454903be88d72fb149f4b0c3c66be330fbecc7f",
 "../infra-checkpoint-auditoria-1o-2026-12-14/MANIFESTO.json":
  "53d9a62b41dd097f38cab87b31ed99f707620db8845da9c3e3d6938546180bf2",
 "../infra-checkpoint-auditoria-1o-2026-12-14/out/brief_decisao_atualizado.md":
  "4eaced86e8098fd5876dedbe7218ac68823d1c950ca6e2cf344558db2109b413",
 "../infra-checkpoint-auditoria-1o-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "412b2227ee882d4c35d8cf633ab9b8392b6d0be4baf58a1bb34895d9bb736a10",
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
  "manifesto_1o": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1o": {"dirs": 806, "adocao_valida": 50, "sem_checkpoint": 756,
   "validador_v3": "50/50", "formatos": {"legado": 8, "schema": 38, "ausente": 4},
   "geradores": {"v3": 26, "v2": 4, "sem_campo": 20},
   "marcador_v3_adocoes_novas_desde_1n": "1/1 (20/20 janelas)",
   "saude": {"done": 28, "em_andamento": 22, "manuais_pendentes": 39},
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 da 1n herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (dono corrige)"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1o", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
