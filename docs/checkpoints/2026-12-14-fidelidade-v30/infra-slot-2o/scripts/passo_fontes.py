#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2n + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2n-2026-12-14/RELATORIO.md":
  "e299fc7ea3538e731121d8a6b341972ce92434dc6e87ebbfd46d51afaf4e5fdf",
 "infra-render-slot-ack-2n-2026-12-14/PACOTE_RODADA_ACK.md":
  "3e8df26bbdb9054795a1c006c8c4984ec7840159b34c515cf08ef2569baefdeb",
 "infra-render-slot-ack-2n-2026-12-14/MANIFESTO.json":
  "0b2f19f882b9f56d2f2fdba2081bf8862fa6a04235848f1496ac01594336e70e",
 "infra-render-slot-ack-2n-2026-12-14/checkpoint.json":
  "4aa69f89e3e4dcaf7631cd60e1af6a94e84f187c998255537b688a579f07ea20",
 "infra-render-slot-ack-2n-2026-12-14/DONE":
  "17350778c9368ccb80a65c9c72b727149747f6861c24896192b86fcbaa50e1dc",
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
     "herdado_2n": {"testes": "78/78", "ensaio_cenarios": 14,
                    "deriva_casos": 83, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000, "auditoria_vivas": 16,
                    "capacidade": "10 provavel + 6 possivel",
                    "adocao_gate_2g": "0/16", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id",
                    "cordao": "NO-GO"},
     "fontes_web": [
      "https://programming.tamnd.com/uncontrolled-resource-consumption/",
      "https://safeguard.sh/resources/blog/cwe-400-uncontrolled-resource-consumption",
      "https://nalar.dev/canonicalize-resource-identifiers-before-authorization/",
      "https://nhimg.org/faq/how-do-developers-prevent-authentication-bypass-by-alternate-name/"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
