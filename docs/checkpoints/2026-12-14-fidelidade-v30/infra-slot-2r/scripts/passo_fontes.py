#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2q + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2q-2026-12-14/RELATORIO.md":
  "3df5fa9f0f14545259c27f3cdf3df21a3004c7bc11758b7c323547c2ceb55ab8",
 "infra-render-slot-ack-2q-2026-12-14/PACOTE_RODADA_ACK.md":
  "7e9bee40901010a89c0955a305c469de8d5f0aa881fa1d49c3d91c2dbd7a11f2",
 "infra-render-slot-ack-2q-2026-12-14/MANIFESTO.json":
  "931da4e1d30fed28a25419c73e51fa0f90430ac2ae50b4844f93402f7730556e",
 "infra-render-slot-ack-2q-2026-12-14/checkpoint.json":
  "98b2c55c14752e1fd05b521f617d31c16cb5a860739b8f834b206ab262f9cf4f",
 "infra-render-slot-ack-2q-2026-12-14/DONE":
  "29ddf22d4a2370ebe14e2a56919933ab8d2956a95286e60fc18ebbe4166e2a76",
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
     "herdado_2q": {"testes": "101/101", "ensaio_cenarios": 14,
                    "deriva_casos": 100, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000, "auditoria_vivas": 14,
                    "capacidade": "8 provavel + 6 possivel",
                    "adocao_gate_2g": "0/14", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "scan_incompleto": "pelve-v14 (33 nao examinados)",
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://docs.python.org/3/library/pathlib.html",
      "https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html",
      "https://www.jsonprettifier.com/blog/json-duplicate-keys",
      "https://docs.python.org/3.9/library/json.html#json.loads"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
