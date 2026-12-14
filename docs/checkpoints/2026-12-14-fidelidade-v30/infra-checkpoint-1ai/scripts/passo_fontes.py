#!/usr/bin/env python3
"""Etapa 01 (1ai): fontes FECHADAS da 1ah por sha256 integral + manifesto
1ah entrada a entrada (somente leitura). Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
M = RAIZ / "infra-checkpoint-auditoria-1ah-2026-12-14"
H = RAIZ / "infra-checkpoint-kit-v3-adocao-2026-12-14"
ESPERADO = {
 "BRIEF.json": None,
 "../infra-checkpoint-auditoria-1ah-2026-12-14/RELATORIO.md":
  "a1a8a1673fe5d7ae370b4f1aad45d771d0940729439d0113edecf8af2720262e",
 "../infra-checkpoint-auditoria-1ah-2026-12-14/MANIFESTO.json":
  "18a99ff8b714d69255c4421a1084807a7e01d28b5724ca118710712a576be565",
 "../infra-checkpoint-auditoria-1ah-2026-12-14/out/brief_decisao_atualizado.md":
  "168716ffcdae5cd3287ff3fd4cab626eefd039f71d4203cd31c1d9774694687d",
 "../infra-checkpoint-auditoria-1ah-2026-12-14/RECEITA_COMMIT_FUTURO.md":
  "aeb275cb18b7327e44a01b07280b8272d5b3d8240faa73c3984ffc84199d3ae2",
 "../infra-checkpoint-auditoria-1ah-2026-12-14/checkpoint.json":
  "4b57eb911cf862fb41680a363678666fdaea35b3cf6107d1f295f6bb599aba09",
 "../infra-checkpoint-auditoria-1ah-2026-12-14/DONE":
  "158f8b8cc0dbb1e1e8905d2789c7b14752d2416d7bd8d2aa78d95a01e3005b1c",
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
  "manifesto_1ah": {"entradas": len(entradas), "ok": ok, "problemas": prob},
  "pacote": {"arquivos_pacote": pac.get("arquivos_pacote"),
   "snippet": pac.get("snippet"), "itens_commit": pac.get("itens_commit"),
   "bytes_pacote": pac.get("bytes_pacote"),
   "bytes_snippet": pac.get("bytes_snippet"),
   "itens": len(pac.get("itens", [])),
   "destinos": [i["destino"] for i in pac.get("itens", [])]},
  "baseline_1ah": {"dirs": 897, "adocao_valida": 140, "sem_checkpoint": 757,
   "validador_v3": "139/140", "formatos": {"legado": 8, "schema": 128, "ausente": 4},
   "geradores": {"v3": 115, "v2": 4, "sem_campo": 21},
   "marcador_v3_adocoes_novas_desde_1ag": "10/10 (109/110 janelas; squeeze-v36 sem campo gerador DONE unica quebra)",
   "saude": {"done": 117, "em_andamento": 23, "manuais_pendentes": 39},
   "avisos_nomeados": 14,
   "ensaio_descartavel": "10/10 leve deriva (fontes 13/13, nascimento atual, plan deterministico); 22/22 da 1m e 10/10 herdados",
   "rollback": "git revert (herdado 1m, historico preservado)",
   "problema": "titjob-squeeze-v28-2026-12-14 fechou DONE sem etapa manual julgamento visual, sem corrigir (unico problema 139/140, historico)",
   "janela_1ah": "limpa (snapshot 528, 0 mudados/0 novos alheios)",
   "aviso": "objetivo BRIEF!=params em perna-titjob-prioridade-2026-12-14 persiste (DONE) e perna-titjob-v3-2026-12-14 (viva); avisos em 14 frentes",
   "d1_d7": "destino biblioteca pendente, folha nao preenchida; folha simulada nao e decisao"}}
 (BASE / "out").mkdir(exist_ok=True)
 (BASE / "out/fontes.json").write_text(
  json.dumps(out, indent=1, ensure_ascii=False) + "\n")
 print("fontes", len(fontes), "problemas", problemas,
       "manifesto_1ah", f"{ok}/{len(entradas)}", prob)
 if problemas or prob: sys.exit(1)
if __name__ == "__main__": main()
