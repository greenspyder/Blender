#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2r + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2r-2026-12-14/RELATORIO.md":
  "12f140f7abb23d537160cd5526dd346071d935a9719ca50f4cbe50bd8288b570",
 "infra-render-slot-ack-2r-2026-12-14/PACOTE_RODADA_ACK.md":
  "d9dfe14b12ec09e9074747467c0752f18b877cf6792880075e382756265844e3",
 "infra-render-slot-ack-2r-2026-12-14/MANIFESTO.json":
  "c0c0e87862e38bd20f53b914eaddd73da983490832a0d337be30231a6ab9608f",
 "infra-render-slot-ack-2r-2026-12-14/checkpoint.json":
  "68a62173f7b327731c1af7b55093572b40f388b48720355534049d3c0f5fec75",
 "infra-render-slot-ack-2r-2026-12-14/DONE":
  "2e5ef8dfbb07cd563793c0da4d2bce0733c281162dd41173f1be75179ba56f60",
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
     "herdado_2r": {"testes": "106/106", "ensaio_cenarios": 14,
                    "deriva_casos": 103, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000, "auditoria_vivas": 19,
                    "capacidade": "15 provavel + 4 possivel",
                    "adocao_gate_2g": "0/19", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "scan_incompleto": "3 vivas (boca-blow-v17/cabelo-depois17/pelve-v15)",
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://docs.python.org/3/library/pathlib.html",
      "https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html",
      "https://www.jsonprettifier.com/blog/json-duplicate-keys",
      "https://docs.python.org/3.9/library/json.html#json.loads"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
