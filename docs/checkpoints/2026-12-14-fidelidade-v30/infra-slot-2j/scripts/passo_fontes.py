#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2i + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2i-2026-12-14/RELATORIO.md":
  "a6b6916480f002148618b0279f0b6982458cb23291df9a6e2d1d218d9bd8fbba",
 "infra-render-slot-ack-2i-2026-12-14/PACOTE_RODADA_ACK.md":
  "68e9dc057187fa8be057d6fabd7feb9418a5ec5c5aae5c4b184bc03616e7ab4f",
 "infra-render-slot-ack-2i-2026-12-14/MANIFESTO.json":
  "172de3a9aa74890c7652404ee40e57ace554509d46431e370f5eb41727b6ff5f",
 "infra-render-slot-ack-2i-2026-12-14/resultados/auditoria.json":
  "5bf3165aa08deb2bd277e74ebfae5d1fc6ef7877a261582a870ebdbf0655eb07",
 "infra-render-slot-rollback-fencing-2g-2026-12-14/gate_cliente.py":
  "3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9",
 "infra-render-slot-adocao-2e-2026-12-14/gate_cliente.py":
  "13238b4c8dd59f3fb32d82f95f61826a730e89191b0ab968cade96580cd93858",
}
fontes, ok = {}, True
for rel, esperado in ESPERADO.items():
    p = SCRATCH / rel
    h = hashlib.sha256(p.read_bytes()).hexdigest() if p.is_file() else None
    fontes[rel] = {"sha256": h, "esperado": esperado, "confere": h == esperado}
    ok = ok and h == esperado
fontes["BRIEF.json"] = {"sha256": hashlib.sha256(
    (BASE / "BRIEF.json").read_bytes()).hexdigest()}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes": fontes, "todas_conferem": ok,
     "herdado_2i": {"testes": "44/44", "ensaio_cenarios": 14,
                    "deriva_casos": 43, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000, "auditoria_vivas": 16,
                    "capacidade": "11 provavel + 5 possivel",
                    "adocao_gate_2g": "0/16", "store_real": "inexistente",
                    "cordao": "NO-GO"},
     "fontes_web": [
      "https://docs.rimedata.io/infrastructure/drift-detection/",
      "https://blog.habsi.net/infrastructure-as-code-drift-detection-explained-how-desired-state-plan-comparisons-reconciliation-and-policy-guardrails-keep-environments-consistent/",
      "https://academy.redvolt.ai/learn/api-security/api-data-formats-and-parsing-attacks",
      "https://cmagic.dev/lessons/safe-parsing",
      "https://thesystemround.com/learn/patterns/leader-election",
      "https://preproom.ai/guides-html/stale-leader.html"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
