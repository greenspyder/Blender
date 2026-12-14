#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2x + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2x-2026-12-14/RELATORIO.md":
  "8581d838329eb3bdc4460892c3281c2546ec810b72545c237b062f66416610a5",
 "infra-render-slot-ack-2x-2026-12-14/PACOTE_RODADA_ACK.md":
  "cd704366742f84627a7d1293031ca2cbd1b36a87a0c33b463a5eb09e567f2a02",
 "infra-render-slot-ack-2x-2026-12-14/MANIFESTO.json":
  "d00a3db5f7874c648e4dc8a9eb6b7a13dbd2c468e63ba604acba97f133efc103",
 "infra-render-slot-ack-2x-2026-12-14/checkpoint.json":
  "f624f5f0986487f92aac035bf69f13920d1a635454a6f6ab4ae66f1b44222b5f",
 "infra-render-slot-ack-2x-2026-12-14/DONE":
  "de41ac41978e54d57e6e23b4c93209e2999912145ac646d736476b400aa0e802",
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
     "herdado_2x": {"testes": "142/142", "ensaio_cenarios": 14,
                    "deriva_casos": 127, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000,
                    "auditoria_snapshot_utc":
                    "2026-12-14T19:33:22.088809+00:00",
                    "auditoria_dirs": 937, "auditoria_vivas": 19,
                    "capacidade": "19 provavel + 0 possivel",
                    "adocao_gate_2g": "0/19", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "scan_incompleto": "5 vivas (boca-blow-v18/"
                    "cabelo-depois17/fluido-v26/nadegas-costura-v17/"
                    "pelve-v15)",
                    "indeterminadas": 12,
                    "godot_processos_proc": 8,
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://docs.python.org/3/library/subprocess.html",
      "https://docs.python.org/3/library/pickle.html",
      "https://docs.python.org/3/library/base64.html",
      "https://docs.python.org/3/library/zlib.html",
      "https://docs.python.org/3/library/multiprocessing.html",
      "https://docs.python.org/3/library/runpy.html",
      "https://docs.python.org/3/library/importlib.html",
      "https://specifications.freedesktop.org/desktop-entry-spec/latest/",
      "https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html",
      "https://docs.python.org/3/library/zipapp.html",
      "https://docs.python.org/3/library/os.html",
      "https://docs.npmjs.com/cli/v10/using-npm/scripts",
      "https://man7.org/linux/man-pages/man1/timeout.1.html",
      "https://man7.org/linux/man-pages/man1/env.1.html"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
