#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2w + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2w-2026-12-14/RELATORIO.md":
  "082c88ad4b31145ea7aa2ecb7f32579fad912d64227ae266e09c01f2ae5a390f",
 "infra-render-slot-ack-2w-2026-12-14/PACOTE_RODADA_ACK.md":
  "ac7d70293a70e3f3c2630495849bc41ebb24dc4d39ac90eb5c1f94c7ec9bbe15",
 "infra-render-slot-ack-2w-2026-12-14/MANIFESTO.json":
  "9fdd4914462487a19be3d6885ea0f941e0750c84806066eb1551cff3e331bd0b",
 "infra-render-slot-ack-2w-2026-12-14/checkpoint.json":
  "b64c75705d2f744d40922bd8ad8bc7e87da9014307c05bda01a8fbcf3af375c1",
 "infra-render-slot-ack-2w-2026-12-14/DONE":
  "c30d6919240333dcd1f5e58bd6cd86cc646b18eeff4896c932c2c6859b2bbdfe",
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
     "herdado_2w": {"testes": "138/138", "ensaio_cenarios": 14,
                    "deriva_casos": 123, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000,
                    "auditoria_snapshot_utc":
                    "2026-12-14T19:22:15.258768+00:00",
                    "auditoria_dirs": 920, "auditoria_vivas": 16,
                    "capacidade": "16 provavel + 0 possivel",
                    "adocao_gate_2g": "0/16", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "scan_incompleto": "4 vivas (boca-blow-v18/"
                    "cabelo-depois17/fluido-v26/pelve-v15)",
                    "indeterminadas": 11,
                    "godot_processos_proc": 7,
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://docs.python.org/3/library/subprocess.html",
      "https://docs.python.org/3/library/pickle.html",
      "https://docs.python.org/3/library/base64.html",
      "https://docs.python.org/3/library/zlib.html",
      "https://docs.python.org/3/library/multiprocessing.html",
      "https://docs.python.org/3/library/runpy.html",
      "https://specifications.freedesktop.org/desktop-entry-spec/latest/",
      "https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html",
      "https://docs.python.org/3/library/zipapp.html",
      "https://docs.python.org/3/library/os.html",
      "https://docs.python.org/3/library/importlib.html",
      "https://docs.npmjs.com/cli/v10/using-npm/scripts"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
