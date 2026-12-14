#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2y + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2y-2026-12-14/RELATORIO.md":
  "c74c732e481fb255879d88676b8a349eaca8a969fcbd328d81445d0f23628e1f",
 "infra-render-slot-ack-2y-2026-12-14/PACOTE_RODADA_ACK.md":
  "ecab4c646d0f4523f5d66ec568bc3816ddd5259fc7c67c7449e1e402b936c617",
 "infra-render-slot-ack-2y-2026-12-14/MANIFESTO.json":
  "4af6d7d24cffad157bcc9f5965970ff17b925b7c886e106c1c3da4c23eefd12e",
 "infra-render-slot-ack-2y-2026-12-14/checkpoint.json":
  "b5a895643cd8b93674ac162683dd989bfada0a32a91816a8a64fa44aa861cae2",
 "infra-render-slot-ack-2y-2026-12-14/DONE":
  "7a7c942bf6ffd3ccc3ed604cff3fc4e279892f173bd8aef2a8d7c9a70eff4d97",
 "infra-render-slot-ack-2y-2026-12-14/resultados/auditoria.json":
  "27ff5b548f139ac266f8786e96030f551ea0baec9cbc982d9088330b1210d6da",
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
     "herdado_2y": {"testes": "146/146", "ensaio_cenarios": 14,
                    "deriva_casos": 131, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000,
                    "deriva_sha256_canonico":
                    "ab2300b3956ef8175aaaf2f26232237e9c9227027e362bf2451e269a4a7e184a",
                    "auditoria_snapshot_utc":
                    "2026-12-14T19:48:11.546877+00:00",
                    "auditoria_dirs": 956, "auditoria_vivas": 15,
                    "capacidade": "15 provavel + 0 possivel",
                    "adocao_gate_2g": "0/15", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "scan_incompleto": "4 vivas (barriga-umbigo-v17/"
                    "cabelo-depois17/fluido-v26/peca-pelve-v16)",
                    "indeterminadas": 12,
                    "godot_processos_proc": 4,
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://manpages.debian.org/testing/util-linux/flock.1.en.html",
      "https://man.uex.se/1p/command",
      "https://man.archlinux.org/man/exec.1p.en",
      "https://man7.org/linux/man-pages/man1/timeout.1.html",
      "https://man7.org/linux/man-pages/man1/env.1.html",
      "https://docs.python.org/3/library/subprocess.html",
      "https://docs.python.org/3/library/importlib.html",
      "https://specifications.freedesktop.org/desktop-entry-spec/latest/",
      "https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
