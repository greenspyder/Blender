#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2u + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2u-2026-12-14/RELATORIO.md":
  "b2776fcb4a801c198f255f3fdd0f9352db378cb7faad803cf416ce0a9d2ce9b1",
 "infra-render-slot-ack-2u-2026-12-14/PACOTE_RODADA_ACK.md":
  "725e269d794da6f48bc96426a5d750b477c20617440d1c887068ba8396440591",
 "infra-render-slot-ack-2u-2026-12-14/MANIFESTO.json":
  "f9675319c350a2b75269f2b926bab880f238bffdf3d6c28d41f5a45253829846",
 "infra-render-slot-ack-2u-2026-12-14/checkpoint.json":
  "6427b9e04a259ddc5bf1bb468f3cf8f347a24c6f5c9ed286233a767af6334b7e",
 "infra-render-slot-ack-2u-2026-12-14/DONE":
  "8e5e4a504d196e66cd4e21c1df604a045afb0ffdc6692c8825231df9efb5fce3",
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
     "herdado_2u": {"testes": "127/127", "ensaio_cenarios": 14,
                    "deriva_casos": 115, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000,
                    "auditoria_snapshot_utc":
                    "2026-12-14T19:00:51.556583+00:00",
                    "auditoria_dirs": 886, "auditoria_vivas": 17,
                    "capacidade": "17 provavel + 0 possivel",
                    "adocao_gate_2g": "0/17", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "scan_incompleto": "2 vivas (cabelo-depois17/pelve-v15)",
                    "indeterminadas": 8,
                    "godot_processos_proc": 6,
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://specifications.freedesktop.org/desktop-entry-spec/latest/",
      "https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html",
      "https://docs.python.org/3/library/zipapp.html",
      "https://docs.python.org/3/library/os.html",
      "https://docs.python.org/3/library/importlib.html",
      "https://docs.npmjs.com/cli/v10/using-npm/scripts"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
