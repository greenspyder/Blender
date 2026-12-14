#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2aa + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2aa-2026-12-14/RELATORIO.md":
  "7580c9c87fc6eaab514d527cd4e9ad5ddeade28160ec62030dce1356092cad7b",
 "infra-render-slot-ack-2aa-2026-12-14/PACOTE_RODADA_ACK.md":
  "4316535ae5c8ea1fd4736b225e316096ba55e70bae7757e01bdfa01c86633ec3",
 "infra-render-slot-ack-2aa-2026-12-14/MANIFESTO.json":
  "a02b40090acf46ee01ddbcde88d679dee9a3dde401958d9eac0161e129a346ca",
 "infra-render-slot-ack-2aa-2026-12-14/checkpoint.json":
  "cc65d218de11d880532eb2694a5c460defc47886441ab26ed8f8a0d8fe889a32",
 "infra-render-slot-ack-2aa-2026-12-14/DONE":
  "66437df8dce67799526cc96309415470d2b8b5ec3c26638bc8d70c8f4d1ab68f",
 "infra-render-slot-ack-2aa-2026-12-14/resultados/auditoria.json":
  "392be924dca140396e4150205196c284946e3d3c5384260be2cb4da736bc950c",
 "infra-render-slot-ack-2aa-2026-12-14/resultados/deriva.json":
  "09aca910391cd8d19f5f82d6e2464cbbec2380b68891744962ba5950ac6a8549",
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
     "herdado_2aa": {"testes": "153/153", "ensaio_cenarios": 14,
                    "deriva_casos": 139, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000,
                    "deriva_sha256_canonico":
                    "eedb58ab5577e5f7e66900119341c8945717887564966681e56b69be425a7f69",
                    "auditoria_snapshot_utc":
                    "2026-12-14T20:08:12.152981+00:00",
                    "auditoria_dirs": 981, "auditoria_vivas": 16,
                    "capacidade": "16 provavel + 0 possivel",
                    "adocao_gate_2g": "0/16", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "scan_incompleto": "5 vivas (barriga-umbigo-v20/cabelo-depois17/"
                    "fluido-v26/pacote-decisao-v22/pelve-v16)",
                    "indeterminadas": 16,
                    "godot_processos_proc": 4,
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://www.gnu.org/software/bash/manual/html_node/Lists.html",
      "https://www.gnu.org/software/bash/manual/html_node/Redirections.html",
      "https://man7.org/linux/man-pages/man1/timeout.1.html",
      "https://www.gnu.org/software/parallel/parallel_tutorial.html",
      "https://docs.podman.io/en/latest/markdown/podman-run.1.html",
      "https://nixos.org/manual/nix/stable/command-ref/new-cli/nix3-run.html",
      "https://manpages.debian.org/testing/util-linux/flock.1.en.html",
      "https://man.uex.se/1p/command",
      "https://docs.python.org/3/library/subprocess.html"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
