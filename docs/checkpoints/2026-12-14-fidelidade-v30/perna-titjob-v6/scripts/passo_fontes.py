#!/usr/bin/env python3
"""01_fontes: pinos v5 contato fechada + aplicacao-v5 viva (arquivos completos).
Hash diverge = parar. Nunca arquivo que outra frente ainda escreve."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
V5 = SCR/"perna-titjob-v5-2026-12-14"; AP = SCR/"perna-titjob-aplicacao-v5-2026-12-14"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
PINOS = {
 "v5/RELATORIO.md": (V5/"RELATORIO.md","6a886f2d691820fd9d78eafb2fefc2be6dd9b0e4e6e96355f87725eac428eff2"),
 "v5/MANIFESTO.sha256": (V5/"MANIFESTO.sha256","d015013bfc2c2d9e8f0d4452343d164ddbee8bae50b77532a20df5fa06586f71"),
 "v5/checkpoint.json": (V5/"checkpoint.json","39cc735c9503a65493695f5148639f209187898eeb50454cdd71cec083b002b2"),
 "v5/DONE": (V5/"DONE","457bc3d4bc8326bfc544629a1de6731661a2eea5352e0437bfec173ff9d62d73"),
 "v5/sheets/folha_v30_perna_v5.png": (V5/"sheets/folha_v30_perna_v5.png","e3d27f63de607667e5bd3a1167115da7cf8de404e7cad9ac06f295d5c0542495"),
 "v5/out/metricas.json": (V5/"out/metricas.json","80aaee5f901b0da6211bbc4abaa872afe2f5e152f77425f10cf4d8708f1144b7"),
 "aplicacao-v5/out/metricas.json": (AP/"out/metricas.json","d02f716ceac533c8a598333422d73ed455754f9a3d568a89ecfac9302fe4e10b"),
 "aplicacao-v5/REFERENCIAS.md": (AP/"REFERENCIAS.md","592f3b658cbb3c9e35118c37e51eba8c8eb3c976709e79b1ec48583c55192fbf"),
 "aplicacao-v5/dicts/tor_f5": (AP/"proj/dicts/depoisO1_p3long5_tor.json","f2883ecf076941dc871b4fbaade3468e95c9c25aeb04e5efd70dda1bb64f406a"),
 "aplicacao-v5/dicts/quad_f5": (AP/"proj/dicts/depoisO1_p3long5_quad.json","b33cc5539cdcdd3b0fea96c526e8699982d607dbd8743dbd335d268dfcb064b3"),
 "aplicacao-v5/dicts/quadtor_f5": (AP/"proj/dicts/depoisO1_p3long5_quadtor.json","e9f8686e1bdecf8d35feda28faee4967a727b343e03bbffa31a925d9f8071f28"),
 "aplicacao-v5/dicts/quad_f10": (AP/"proj/dicts/depoisO1_p3long10_quad.json","e3c2ba9b45a0b514985959e72dc8d2bc2c34b0a5279223b429fb46841b8e2de5"),
 "aplicacao-v5/dicts/quad75tor_f10": (AP/"proj/dicts/depoisO1_p3long10_quad75tor.json","d583daab72eaa2032ad1abaf89dfcc1c72c18467262aca3f6ddcb9e82c9ea4eb"),
 "v30_f080.png": (V5/"v30_f080.png","d8b89d76e4b00a18963a95f2c4efeab16faa80337726de284ecf2ff2a00d211b"),
 "BRIEF.json": (BASE/"BRIEF.json", None),
}
# renders usados: completos 9/9 por tag ao pinar; hash registrado, divergencia para
RENDERS = [("v5",V5,t) for t in ("M_f5mix_extsobe","M_f10mix_extsobe")] + \
          [("aplicacao-v5",AP,t) for t in ("E_f5tor","E_f5quadtor","E_f10quad","E_f10quad75tor")]
fontes, erros = {}, []
for nome,(p,esperado) in PINOS.items():
    h = sha(p); fontes[nome] = h
    if esperado and h != esperado: erros.append(f"{nome}: {h} != {esperado}")
for origem,root,tag in RENDERS:
    for view in ("front","profile","groin","gripclose","f080close","quarter"):
        p = root/"renders"/f"{tag}_{view}.png"
        fontes[f"{origem}/renders/{tag}_{view}.png"] = sha(p)
    probe = root/f"probe_{tag}.json"
    fontes[f"{origem}/probe_{tag}.json"] = sha(probe)
if erros:
    print("FONTES DIVERGEM:\n"+"\n".join(erros), file=sys.stderr); sys.exit(2)
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"fontes_sha256": fontes, "pinos_ok": True,
  "aplicacao_v5_estado_ao_pinar": "viva (sem RELATORIO/DONE); metricas/dicts/renders usados completos e pinados"},
  indent=1, ensure_ascii=False)+"\n")
print("fontes ok:", len(fontes))
