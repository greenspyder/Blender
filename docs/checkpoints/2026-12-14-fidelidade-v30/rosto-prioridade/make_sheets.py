#!/usr/bin/env python3
"""Folhas grandes: close 8 poses + perfil, variantes ref16b/A/B/C, V30 contexto."""
import hashlib, json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
BASE = Path(__file__).resolve().parent
SCR = Path.home()/"workspace/scratch"
VARIANTS = ["ref16b", "A_mat", "B_mat_boca", "C_completa"]
LABELS = {"ref16b": "ref cabelo16b (atual)", "A_mat": "A material+COLOR_0",
          "B_mat_boca": "B A+boca M", "C_completa": "C B+bochecha M"}
POSES = ["base", "cum", "titjob", "amazon", "ride", "boner", "ass", "blow"]
def font(sz):
    for p in ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"]:
        if Path(p).exists(): return ImageFont.truetype(p, sz)
    return ImageFont.load_default()
def sheet(rows, titulo, nota, out, pw=360, ph=480):
    W = 150 + len(VARIANTS)*(pw+6); H = 110 + len(rows)*(ph+34) + 330
    im = Image.new("RGB", (W, H), (18,18,20)); d = ImageDraw.Draw(im)
    d.text((16,10), titulo, fill=(255,255,255), font=font(30))
    d.text((16,48), nota, fill=(255,220,120), font=font(19))
    d.text((16,74), "Validacao SEM ROUPA (DIAG hide dress_001*+panties_001*, body_010* MANTIDO/casaco visivel); "
           "V30 lado a lado mesma pose ou sem equivalente direto declarado; max_local no metricas.json; Lucas/PC/S25 portao final.",
           fill=(200,200,200), font=font(17))
    y = 110
    for pose, view in rows:
        d.text((10, y+ph//2), f"{pose}\n{view}", fill=(255,255,255), font=font(26))
        for ci, v in enumerate(VARIANTS):
            x = 150 + ci*(pw+6)
            d.text((x, y), f"{pose} {view} {LABELS[v]}", fill=(255,255,255), font=font(19))
            p = BASE/"renders"/f"{v}_{pose}_{view}.png"
            if p.exists():
                im.paste(Image.open(p).convert("RGB").resize((pw, ph)), (x, y+26))
            else:
                d.rectangle([x, y+26, x+pw, y+26+ph], outline=(255,80,80))
                d.text((x+10, y+60), "SEM RENDER", fill=(255,80,80), font=font(28))
        y += ph + 34
    # V30 contexto (sem equivalente direto de close - declarado)
    d.text((16, y+4), "V30 contexto (f_001 look-back vestido / f_045 oral frontal): SEM equivalente direto de close "
           "base/cum/titjob/amazon/ride/boner; ass/blow sem rosto no stage. So proporcao/tom/cabelo.", fill=(255,220,120), font=font(19))
    v30 = SCR/"rosto-varianteM-2026-12-14/sheets/folha_V30_contexto_M_sem_equivalente.png"
    if v30.exists():
        im.paste(Image.open(v30).convert("RGB").resize((min(W-32, 1400), 280)), (16, y+36))
    im.save(BASE/"sheets"/out)
    h = hashlib.sha256((BASE/"sheets"/out).read_bytes()).hexdigest()
    print(out, im.size, h); return h
(BASE/"sheets").mkdir(exist_ok=True)
hashes = {}
hashes["folha_close_8poses_v30.png"] = sheet(
    [(p, "face" if p not in ("ass","blow") else "front") for p in POSES],
    "ROSE 0.0.10 rosto prioridade - close 8 poses (dose NAO decidida)",
    "ref16b perdeu COLOR_0/labio vermelho/pele palida vs pacote M; A/B/C restauram em degraus comparaveis.",
    "folha_close_8poses_v30.png")
hashes["folha_perfil_v30.png"] = sheet(
    [(p, "perfil") for p in ["base","cum","titjob"]] + [(p, "face") for p in ["base","cum","titjob"]],
    "ROSE 0.0.10 rosto prioridade - perfil + frontal base/cum/titjob",
    "cum aprovado nao pode regredir; perfil: labio/nariz/queixo por variante.",
    "folha_perfil_v30.png")
# manifesto integro
man = {}
for p in sorted(BASE.rglob("*")):
    if p.is_file() and ".godot" not in str(p) and p.name != "MANIFESTO.json":
        man[str(p.relative_to(BASE))] = hashlib.sha256(p.read_bytes()).hexdigest()
(BASE/"MANIFESTO.json").write_text(json.dumps({"folhas_sha256": hashes, "arquivos_sha256": man}, indent=1)+"\n")
print("manifesto", len(man), "arquivos")
