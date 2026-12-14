#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2h + gate 2g (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2h-2026-12-14/RELATORIO.md":
  "216b8ec2ea887bb3d7284dd46238a235a2724860a8dd30016d680aaccfb8432c",
 "infra-render-slot-ack-2h-2026-12-14/PACOTE_RODADA_ACK.md":
  "951009933ac304f910bae971134cf15c1a44930d8583dea2539edb8872f2821b",
 "infra-render-slot-ack-2h-2026-12-14/MANIFESTO.json":
  "b21cfd9db7d6156ec16ae2382f0a4c2acb5b17b1b87d58863396977e17f18ffa",
 "infra-render-slot-ack-2h-2026-12-14/resultados/auditoria.json":
  "6f602fafdd806445c650868ceff0d9cd7f301885ed6052d19546b7161b7d54d9",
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
     "herdado_2h": {"testes": "33/33", "ensaio_cenarios": 14,
                    "estresse_rodadas": 5000, "fuzz_parser": 20000,
                    "auditoria_vivas": 19, "capacidade": "13 provavel + 6 possivel",
                    "adocao_gate_2g": "0/19", "store_real": "inexistente",
                    "cordao": "NO-GO"},
     "fontes_web": [
      "https://www.engineer-atlas.dev/cloud/learn/infrastructure-drift",
      "https://www.plaintextsecurity.org/10-automation/modules/04-configuration-management/",
      "https://academy.redvolt.ai/learn/api-security/api-data-formats-and-parsing-attacks",
      "https://www.codereviewlab.com/learning/parser-differentials",
      "https://learn.programmingline.com/learn/system-design/system-design-consensus-membership-and-split-brain-prevention",
      "https://contentintech.com/learn/system-design/consensus-coordination"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
