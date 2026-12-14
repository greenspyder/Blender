#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2ab + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2ab-2026-12-14/RELATORIO.md":
  "64fba5c2bb83495a2d71163730132578a0e078f39c5fe0fa190e9259b6d516f5",
 "infra-render-slot-ack-2ab-2026-12-14/PACOTE_RODADA_ACK.md":
  "45259300ac974479b9248ac6a7f189c03e740b0617de5e47c474b86911f5e08e",
 "infra-render-slot-ack-2ab-2026-12-14/MANIFESTO.json":
  "4680ba0857d45300a886e531f1394821b63f78e69e655c227e17b241c2e58267",
 "infra-render-slot-ack-2ab-2026-12-14/checkpoint.json":
  "bbb1f1f183274d3d289b3d944d99b297c1a056132efaa75231ac27a0b5712699",
 "infra-render-slot-ack-2ab-2026-12-14/DONE":
  "e0c842e083654cd12db1e1d882faa834637e3c96ababe5731614f0636f4bc4a1",
 "infra-render-slot-ack-2ab-2026-12-14/resultados/auditoria.json":
  "c55e220e0c1296f17aad84a793b161ea3eab717443e2ca35e43ffc291674d2ee",
 "infra-render-slot-ack-2ab-2026-12-14/resultados/deriva.json":
  "e31490c0a29e5cd954bc489fc98f6fe8a593fcdd935bf424499259fcf3c0c392",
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
     "herdado_2ab": {"testes": "156/156", "ensaio_cenarios": 14,
                    "deriva_casos": 143, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000,
                    "deriva_sha256_canonico":
                    "29b103b657f14352f03d982306dc8eb15baa2867417af707da98505584767d69",
                    "auditoria_snapshot_utc":
                    "2026-12-14T20:25:23.638993+00:00",
                    "auditoria_dirs": 1002, "auditoria_vivas": 16,
                    "capacidade": "16 provavel + 0 possivel",
                    "adocao_gate_2g": "0/16", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "scan_incompleto": "6 vivas (barriga-umbigo-v23/cabelo-depois17/"
                    "fluido-v26/pacote-decisao-v23/peca-pelve-v17/pelve-v16)",
                    "indeterminadas": 18,
                    "godot_processos_proc": 5,
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://www.GNU.org/software/findutils/manual/html_node/find_html/Single-File.html",
      "https://manpages.debian.org/testing/util-linux/runuser.1.en.html",
      "https://kubectl.docs.kubernetes.io/references/kubectl/exec/",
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
