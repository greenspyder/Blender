#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2p + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2p-2026-12-14/RELATORIO.md":
  "dd9ab4ab3d5a5e68f4a520e5e50331fa4e90e362a5c34221efb3162fe75c2254",
 "infra-render-slot-ack-2p-2026-12-14/PACOTE_RODADA_ACK.md":
  "7a853f410bcd4752372d12ad4e094f7c3774a9696c66b783dacadce2ca09176f",
 "infra-render-slot-ack-2p-2026-12-14/MANIFESTO.json":
  "67a6c3f908a367f055d4aedea4283e2633f2369926e1ed61bce41ce3964b36b7",
 "infra-render-slot-ack-2p-2026-12-14/checkpoint.json":
  "2f1937923e2963620417ae9841f425fb20414c85cc0138308b92263eaee2560e",
 "infra-render-slot-ack-2p-2026-12-14/DONE":
  "8b654ce0f0bea5b9a4f140eaa9a504e526cd755ab894dda6211d73b82558f39d",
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
     "herdado_2p": {"testes": "94/94", "ensaio_cenarios": 14,
                    "deriva_casos": 94, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000, "auditoria_vivas": 17,
                    "capacidade": "10 provavel + 7 possivel",
                    "adocao_gate_2g": "0/17", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://www.jsonprettifier.com/blog/json-duplicate-keys",
      "https://www.jsonfyi.com/learn/duplicate-key-json",
      "https://docs.python.org/3.9/library/json.html#json.loads"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
