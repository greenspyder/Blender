#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2z + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2z-2026-12-14/RELATORIO.md":
  "6c66f2fc232e2a61f7daa2623ac96a79eee3195d7018e448dd6c1d74792f4c94",
 "infra-render-slot-ack-2z-2026-12-14/PACOTE_RODADA_ACK.md":
  "052a719719be18c469ce0cddec7ae1dd7ad01088224cfa7a2b48a3b463967bb0",
 "infra-render-slot-ack-2z-2026-12-14/MANIFESTO.json":
  "ad3a9a814df58c1fbe1fc05ce294276375868907366029457a0857cf2441aafb",
 "infra-render-slot-ack-2z-2026-12-14/checkpoint.json":
  "91bdb1ff84b757ba568b426fd029ae15f89ec80dd48fe27f5149e3760349030d",
 "infra-render-slot-ack-2z-2026-12-14/DONE":
  "f2ac13c0298549afec5c3adbecaecae60b72ebeca959dbcf329486e9a12db63d",
 "infra-render-slot-ack-2z-2026-12-14/resultados/auditoria.json":
  "c95f87d7f831a3100144187579e636c0805d4c8a4ca74b570c4189740c063acc",
 "infra-render-slot-ack-2z-2026-12-14/resultados/deriva.json":
  "959fc23f17dbf189d0a5b551f5e388f35d1b829c0af6453802bac9d56701eec7",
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
     "herdado_2z": {"testes": "150/150", "ensaio_cenarios": 14,
                    "deriva_casos": 135, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000,
                    "deriva_sha256_canonico":
                    "c4d2bfb59be9b2970b152affad32894c355a142d370253ef33bfee3a6bfbf87a",
                    "auditoria_snapshot_utc":
                    "2026-12-14T19:57:42.385403+00:00",
                    "auditoria_dirs": 970, "auditoria_vivas": 15,
                    "capacidade": "15 provavel + 0 possivel",
                    "adocao_gate_2g": "0/15", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "scan_incompleto": "4 vivas (cabelo-depois17/"
                    "fluido-v26/peca-pelve-v16/pelve-v16)",
                    "indeterminadas": 15,
                    "godot_processos_proc": 5,
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://www.gnu.org/software/bash/manual/html_node/Lists.html",
      "https://www.gnu.org/software/bash/manual/html_node/Redirections.html",
      "https://man7.org/linux/man-pages/man1/unshare.1.html",
      "https://man7.org/linux/man-pages/man1/nsenter.1.html",
      "https://docs.flatpak.org/en/latest/flatpak-command-reference.html",
      "https://manpages.debian.org/testing/util-linux/flock.1.en.html",
      "https://man.uex.se/1p/command",
      "https://docs.python.org/3/library/subprocess.html"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
