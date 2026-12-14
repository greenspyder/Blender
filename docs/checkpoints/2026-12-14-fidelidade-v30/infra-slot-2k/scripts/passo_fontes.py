#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2j + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2j-2026-12-14/RELATORIO.md":
  "2f6a464d04ef81e398a741ea64afe07336ad813794b97fd3c91f4c0463d125fb",
 "infra-render-slot-ack-2j-2026-12-14/PACOTE_RODADA_ACK.md":
  "f3d50d113dc173de6c1436d696a1d7624f820659f08754dbd980d264f2a47d84",
 "infra-render-slot-ack-2j-2026-12-14/MANIFESTO.json":
  "f51a6fc3c45db730bcfdaa7045202d26978b16922d8ae4f69f2c179193d8c3f5",
 "infra-render-slot-ack-2j-2026-12-14/resultados/auditoria.json":
  "3196beb20789cd1a248e58331469321716656b5e15c1b4c7bae9a6dbd9b7b51e",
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
     "herdado_2j": {"testes": "50/50", "ensaio_cenarios": 14,
                    "deriva_casos": 52, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000, "auditoria_vivas": 15,
                    "capacidade": "9 provavel + 6 possivel",
                    "adocao_gate_2g": "0/15", "store_real": "inexistente",
                    "cordao": "NO-GO"},
     "fontes_web": [
      "https://learn.programmingline.com/learn/system-design/system-design-consensus-membership-and-split-brain-prevention",
      "https://preproom.ai/guides-html/stale-leader.html",
      "http://topicspectrum.com/research/Articles/research-below-the-radar-attacks/read/01_parser-differentials.html",
      "https://cmagic.dev/lessons/safe-parsing",
      "https://nhimg.org/faq/what-breaks-when-an-application-parses-the-same-input-differently-at-each-layer/"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
