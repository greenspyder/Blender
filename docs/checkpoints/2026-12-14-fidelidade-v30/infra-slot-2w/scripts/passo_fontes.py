#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2u + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2v-2026-12-14/RELATORIO.md":
  "57015590d9a2e254276ab551a3f3e4b3699214832a667c42fc9f871ef266d84a",
 "infra-render-slot-ack-2v-2026-12-14/PACOTE_RODADA_ACK.md":
  "76181ed74efb5b9edade5212991d3c321c5b4ec77d2a49b6a5471a1a50b0a4bf",
 "infra-render-slot-ack-2v-2026-12-14/MANIFESTO.json":
  "11fcc31429b45d90431a226b127c89bd8b14aeed3ba9c00c12fd105a14ed5387",
 "infra-render-slot-ack-2v-2026-12-14/checkpoint.json":
  "f95433ad8624d019784aa72d6960f7feb7b7ac66f6cf01605ed6d6d8a91ceeb3",
 "infra-render-slot-ack-2v-2026-12-14/DONE":
  "0cca7ee7cbbca4e546c6f18ae0593a43bf73aec787e73216d836c4a6a9abde03",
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
     "herdado_2v": {"testes": "134/134", "ensaio_cenarios": 14,
                    "deriva_casos": 119, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000,
                    "auditoria_snapshot_utc":
                    "2026-12-14T19:10:11.846193+00:00",
                    "auditoria_dirs": 898, "auditoria_vivas": 15,
                    "capacidade": "15 provavel + 0 possivel",
                    "adocao_gate_2g": "0/15", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "scan_incompleto": "4 vivas (cabelo-depois17/"
                    "fluido-v26/nadegas-costura-v16/pelve-v15)",
                    "indeterminadas": 9,
                    "godot_processos_proc": 7,
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://docs.python.org/3/library/subprocess.html",
      "https://docs.python.org/3/library/pickle.html",
      "https://docs.python.org/3/library/base64.html",
      "https://specifications.freedesktop.org/desktop-entry-spec/latest/",
      "https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html",
      "https://docs.python.org/3/library/zipapp.html",
      "https://docs.python.org/3/library/os.html",
      "https://docs.python.org/3/library/importlib.html",
      "https://docs.npmjs.com/cli/v10/using-npm/scripts"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
