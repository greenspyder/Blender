#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2k + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2k-2026-12-14/RELATORIO.md":
  "191029bd7398e1e0bd8c788b625554950be321f9d519cf14dac394157d3cf52d",
 "infra-render-slot-ack-2k-2026-12-14/PACOTE_RODADA_ACK.md":
  "88507d67e8152c5b3c6af43ae56c0d78ef068b868ff68b42dc728dccad4e6497",
 "infra-render-slot-ack-2k-2026-12-14/MANIFESTO.json":
  "99284c8d93b79f772fa828d1256411e08cdc2a1a375d7ab2acf178977d52a9c2",
 "infra-render-slot-ack-2k-2026-12-14/resultados/auditoria.json":
  "eb7410a7d292ec7b749fa98305067b858a4f174b058d51ab920ff9e4013d73cf",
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
     "herdado_2k": {"testes": "58/58", "ensaio_cenarios": 14,
                    "deriva_casos": 60, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000, "auditoria_vivas": 14,
                    "capacidade": "8 provavel + 6 possivel",
                    "adocao_gate_2g": "0/14", "store_real": "inexistente",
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
      "https://www.cruxly.in/learn/sdf-time"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
