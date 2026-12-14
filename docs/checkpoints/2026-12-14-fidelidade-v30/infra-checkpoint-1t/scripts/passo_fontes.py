#!/usr/bin/env python3
"""Etapa 01 (1t): fontes FECHADAS da 1s por sha256 integral + manifesto
1s entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1s-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1s-2026-12-14/RELATORIO.md":
  "93edf620591225462fe155fb65653b96a84797e60447e161a070bf050a44f185",
 "../infra-checkpoint-auditoria-1s-2026-12-14/MANIFESTO.json":
  "e6aac37124e213fe4265165ad32029c8efdad55c15115e87b7f44ab915b2e4e1",
 "../infra-checkpoint-auditoria-1s-2026-12-14/out/brief_decisao_atualizado.md":
  "97b383560bb94560d585b9589f4af7e7bb0a43a33f9a1fee55c6b8abccef9578",
 "../infra-checkpoint-auditoria-1s-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "c162ba70ec8f1e2f6fe12e4d306c241aa0c490111a97ee230f941912d068eff4",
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
  "manifesto_1s": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1s": {"dirs": 820, "adocao_valida": 64, "sem_checkpoint": 756,
   "validador_v3": "63/64", "formatos": {"legado": 8, "schema": 52, "ausente": 4},
   "geradores": {"v3": 40, "v2": 4, "sem_campo": 20},
   "marcador_v3_adocoes_novas_desde_1r": "4/4 (34/34 janelas)",
   "saude": {"done": 41, "em_andamento": 23, "manuais_pendentes": 41},
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 da 1n/1o/1p/1q/1r herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "problema_novo": "titjob-squeeze-v28-2026-12-14 sem etapa manual julgamento visual; v29 steer verificar sem presumir",
   "janela_1s": "nao limpa (snapshot 226, 1 checkpoint alheio mudado durante leitura)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (dono corrige)"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1s", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
