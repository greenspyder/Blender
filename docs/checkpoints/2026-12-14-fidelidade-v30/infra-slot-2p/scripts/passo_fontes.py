#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2o + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2o-2026-12-14/RELATORIO.md":
  "c4264d0a2648c2677064fb71651fd50630896f20ebe70607e7be7f80f8c38771",
 "infra-render-slot-ack-2o-2026-12-14/PACOTE_RODADA_ACK.md":
  "7108cbe17495033f7ef0c55405e6a44e7292209a023b4c84846082e07c0195c0",
 "infra-render-slot-ack-2o-2026-12-14/MANIFESTO.json":
  "23dbb25ee9695cc3402d03324db58cd18c2fde5928d46380dd0a7e23c3c8f59e",
 "infra-render-slot-ack-2o-2026-12-14/checkpoint.json":
  "ffd47ea558f1255adc015c078e0f8437cdf2b1ea90b5bcce577a335f25ff6949",
 "infra-render-slot-ack-2o-2026-12-14/DONE":
  "dc09dd8c72488e1a5fd1695a1e9514e4ffac8ab1a9ba12ce5d5f22d02167fa15",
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
     "herdado_2o": {"testes": "86/86", "ensaio_cenarios": 14,
                    "deriva_casos": 89, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000, "auditoria_vivas": 15,
                    "capacidade": "8 provavel + 7 possivel",
                    "adocao_gate_2g": "0/15", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://cwe.mitre.org/data/definitions/770.html",
      "https://safeguard.sh/resources/blog/cwe-770-allocation-of-resources-without-limits",
      "https://nrtechstudio.com/tools/python-typeerror-unhashable-type-list/",
      "https://programming.tamnd.com/uncontrolled-resource-consumption/"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
