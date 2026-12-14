#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2l + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2l-2026-12-14/RELATORIO.md":
  "bb0e80311bd21b56bceef50c2d2319fd2497dbc4fa9f4f0fe7088dbb6f0b6012",
 "infra-render-slot-ack-2l-2026-12-14/PACOTE_RODADA_ACK.md":
  "4b4125ca6327583a80ff6e582958fb9307a97f2770143439cec2b19be0997463",
 "infra-render-slot-ack-2l-2026-12-14/MANIFESTO.json":
  "5677355c2c33426c83b074ce13d33e2680156502de29b8b4a72155c0199873b6",
 "infra-render-slot-ack-2l-2026-12-14/checkpoint.json":
  "8092d79be3e462d47db359754ca41df7d678130d4b8e7a5326383683d0509961",
 "infra-render-slot-ack-2l-2026-12-14/DONE":
  "30227324464e17480e88ab1de3f14acc9b45dacc9fe535aba4ddf36e0546c797",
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
     "herdado_2l": {"testes": "64/64", "ensaio_cenarios": 14,
                    "deriva_casos": 66, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000, "auditoria_vivas": 17,
                    "capacidade": "11 provavel + 6 possivel",
                    "adocao_gate_2g": "0/17", "store_real": "inexistente",
                    "cordao": "NO-GO"},
     "fontes_web": [
      "https://learn.programmingline.com/learn/system-design/system-design-consensus-membership-and-split-brain-prevention",
      "https://preproom.ai/guides-html/stale-leader.html",
      "http://topicspectrum.com/research/Articles/research-below-the-radar-attacks/read/01_parser-differentials.html",
      "https://cmagic.dev/lessons/safe-parsing",
      "https://nhimg.org/faq/what-breaks-when-an-application-parses-the-same-input-differently-at-each-layer/",
      "http://askarlabs.com/cwe/cwe-1287/",
      "https://nhimg.org/faq/how-do-developers-prevent-insufficient-type-distinction/",
      "https://atozofsoftwareengineering.blog/2026/12/10/designing-leader-lease-failover/",
      "https://www.cruxly.in/learn/sdf-time",
      "https://doc.laravel-iam-node.padosoft.com/concepts/fail-closed/",
      "https://soundscode.com/api-security/api-sec-resource-exhaustion",
      "https://www.compilenrun.com/docs/fundamental/security/sec-api-security/sec-api-input-validation/",
      "https://www.schemavalidation.org/mongodb-json-schema-validation-architecture/security-boundaries-in-schema-design/preventing-injection-with-additionalproperties-false/"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
