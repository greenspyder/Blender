#!/usr/bin/env python3
"""Folhas v2: close 8 poses A/B/C (renders v1, mesmo GLB/camera, declarados)
+ D w50/w100 (renders v2); 3/4+perfil A/C/D + DIAG sem cabelo rotulado.
V30 contexto sem equivalente direto de close (declarado)."""
import hashlib, json, os
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
BASE = Path(__file__).resolve().parent
SCR = Path.home()/"workspace/scratch"
V1 = SCR/"rosto-prioridade-2026-12-14/renders"
def font(sz):
    for p in ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"]:
        if Path(p).exists(): return ImageFont.truetype(p, sz)
    return ImageFont.load_default()
def sheet(cols, rows, titulo, nota, out, pw=300, ph=400):
    # cols: [(label, dir_renders, prefixo)]; rows: [(pose, view)]
    W = 150 + len(cols)*(pw+6); H = 110 + len(rows)*(ph+34) + 330
    im = Image.new("RGB", (W, H), (18,18,20)); d = ImageDraw.Draw(im)
    d.text((16,10), titulo, fill=(255,255,255), font=font(28))
    d.text((16,46), nota, fill=(255,220,120), font=font(18))
    d.text((16,72), "Validacao SEM ROUPA (hide dress_001*+panties_001*, body_010* MANTIDO/casaco visivel); "
           "V30 lado a lado mesma pose ou sem equivalente direto declarado; max_local em metricas.json; Lucas/PC/S25 portao final.",
           fill=(200,200,200), font=font(16))
    y = 110
    for pose, view in rows:
        d.text((10, y+ph//2), f"{pose}\n{view}", fill=(255,255,255), font=font(24))
        for ci, (label, rdir, prefix) in enumerate(cols):
            x = 150 + ci*(pw+6)
            d.text((x, y), f"{pose} {view} {label}", fill=(255,255,255), font=font(17))
            p = rdir/f"{prefix}_{pose}_{view}.png"
            if p.exists():
                im.paste(Image.open(p).convert("RGB").resize((pw, ph)), (x, y+26))
            else:
                d.rectangle([x, y+26, x+pw, y+26+ph], outline=(255,80,80))
                d.text((x+10, y+60), "SEM RENDER", fill=(255,80,80), font=font(26))
        y += ph + 34
    d.text((16, y+4), "V30 contexto (f_001 look-back vestido / f_045 oral frontal): SEM equivalente direto de close "
           "base/cum/titjob/amazon/ride/boner; ass/blow sem rosto no stage. So proporcao/tom/cabelo.",
           fill=(255,220,120), font=font(18))
    v30 = SCR/"rosto-varianteM-2026-12-14/sheets/folha_V30_contexto_M_sem_equivalente.png"
    if v30.exists():
        im.paste(Image.open(v30).convert("RGB").resize((min(W-32, 1400), 280)), (16, y+36))
    im.save(BASE/"sheets"/out)
    h = hashlib.sha256((BASE/"sheets"/out).read_bytes()).hexdigest()
    print(out, im.size, h); return h
(BASE/"sheets").mkdir(exist_ok=True)
hashes = {}
hashes["folha_close8_v30.png"] = sheet(
    [("A material+COLOR_0 (v1)", V1, "A_mat"),
     ("B A+boca bbox (v1)", V1, "B_mat_boca"),
     ("C B+bochecha (v1)", V1, "C_completa"),
     ("D morph expr w50", BASE/"renders", "D_w50"),
     ("D morph expr w100", BASE/"renders", "D_w100")],
    [(p, "face" if p not in ("ass","blow") else "front")
     for p in ["base","cum","titjob","amazon","ride","boner","ass","blow"]],
    "ROSE 0.0.10 rosto v2 - close 8 poses A/B/C/D (dose NAO decidida)",
    "D = A + morph autorado expr_rosto_M (labios/nariz/queixo/bochecha da M); w50/w100 comparaveis, Lucas decide.",
    "folha_close8_v30.png")
hashes["folha_tresquartos_perfil_v30.png"] = sheet(
    [("A material+COLOR_0", BASE/"renders", "A_mat"),
     ("C B+bochecha", BASE/"renders", "C_completa"),
     ("D morph expr w100", BASE/"renders", "D_w100")],
    [(p, v) for p in ["base","cum","titjob"] for v in ["tresquartos","perfil"]],
    "ROSE 0.0.10 rosto v2 - 3/4 + perfil base/cum/titjob (A/C/D)",
    "3/4 a 35 graus do frontal; perfil normal pode ocluir nos cards (ver folha DIAG).",
    "folha_tresquartos_perfil_v30.png", pw=360, ph=480)
hashes["folha_perfil_DIAGsemcabelo.png"] = sheet(
    [("C DIAG sem cabelo", BASE/"renders", "C_DIAGsemcabelo"),
     ("D w100 DIAG sem cabelo", BASE/"renders", "D_w100_DIAGsemcabelo")],
    [(p, "perfil") for p in ["base","cum","titjob"]],
    "DIAG ROTULADO - perfil sem cabelo (NAO e validacao normativa)",
    "DIAG: nos hair.* escondidos so para provar nariz/labio/queixo; hide normativo segue dress/panties, body_010 mantido.",
    "folha_perfil_DIAGsemcabelo.png", pw=420, ph=560)
# mtimes GLB x .scn importado x render (reimport conferido)
mt = {}
for p in sorted((BASE/"proj").glob("rosto_*.glb")):
    mt[f"proj/{p.name}"] = os.path.getmtime(p)
for p in sorted((BASE/"proj/.godot/imported").glob("*.scn")) if (BASE/"proj/.godot/imported").exists() else []:
    mt[f"proj/.godot/imported/{p.name}"] = os.path.getmtime(p)
renders = sorted((BASE/"renders").glob("*.png"))
if renders:
    mt["renders/mais_antigo"] = min(os.path.getmtime(p) for p in renders)
    mt["renders/mais_novo"] = max(os.path.getmtime(p) for p in renders)
    mt["renders_n"] = len(renders)
(BASE/"out/mtimes.json").write_text(json.dumps(mt, indent=1)+"\n")
# manifesto integro (estado vivo checkpoint/eventos fora, declarado no RELATORIO)
man = {}
for p in sorted(BASE.rglob("*")):
    if p.is_file() and ".godot" not in str(p) and p.name not in (
            "MANIFESTO.json", "checkpoint.json", "eventos.jsonl", "DONE", ".lock"):
        man[str(p.relative_to(BASE))] = hashlib.sha256(p.read_bytes()).hexdigest()
(BASE/"MANIFESTO.json").write_text(json.dumps(
    {"folhas_sha256": hashes, "arquivos_sha256": man,
     "fora_do_manifesto": "checkpoint.json/eventos.jsonl/DONE/.lock (estado vivo do checkpoint) e cache proj/.godot (regeneravel)"},
    indent=1)+"\n")
print("manifesto", len(man), "arquivos; renders", mt.get("renders_n"))
