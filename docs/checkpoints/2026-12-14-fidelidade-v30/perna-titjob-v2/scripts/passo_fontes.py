#!/usr/bin/env python3
"""Fontes fechadas pinadas (hash nao confere = parar)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
PIN = {
 "aplicacao_RELATORIO": (SCR/"perna-titjob-aplicacao-2026-12-14/RELATORIO.md",
   "e6b920409a4671626647fd303a5140a0c35f32e480485dbc827b528eb9978638"),
 "aplicacao_folha_v30": (SCR/"perna-titjob-aplicacao-2026-12-14/sheets/folha_v30_perna_aplicacao.png",
   "0c6e3aa7bbabf08f026bac0081015a04574f147d8e4243d0f1d9e472360c78c5"),
 "aplicacao_GLB_p012": (SCR/"perna-titjob-aplicacao-2026-12-14/proj/cage_perna_p012.glb",
   "92fb357367d6ae4250862702e88d8ce4af02954e606dd432a57cfdd9c3cee20b"),
 "aplicacao_MANIFESTO": (SCR/"perna-titjob-aplicacao-2026-12-14/MANIFESTO.sha256",
   "4ae9216f6f4685d3f3cff15363eb7235f6bd22e8760b9add430474bf63149782"),
 "prioridade_RELATORIO_PERNA": (SCR/"perna-titjob-prioridade-2026-12-14/RELATORIO_PERNA.md",
   "93f799cd1d9e39cba2481afa7882c210194c4e4c41b4fb6dd8ade5265a8e661f"),
 "prioridade_GLB_receita": (SCR/"perna-titjob-prioridade-2026-12-14/proj/cage_perna_receita.glb",
   "1296f16e45fac634196b1142899b24ebe26fc2e82ab4ab23d3207f5e19b5d943"),
 "copia_local_p012": (BASE/"proj/cage_perna_p012.glb",
   "92fb357367d6ae4250862702e88d8ce4af02954e606dd432a57cfdd9c3cee20b"),
 "BRIEF.json": (BASE/"BRIEF.json", None),
}
out = {}
for k, (p, exp) in PIN.items():
    h = hashlib.sha256(Path(p).read_bytes()).hexdigest()
    if exp and h != exp:
        raise SystemExit(f"FONTE DIVERGE {k}: {h} != {exp}")
    out[k] = h
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": out}, indent=1, ensure_ascii=False) + "\n")
print("fontes ok", len(out))
