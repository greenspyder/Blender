from PIL import Image, ImageDraw, ImageFont
import hashlib, os, textwrap
ROOT = os.path.dirname(os.path.abspath(__file__))
V11 = "/home/hatch/workspace/scratch/nadegas-costura-v11-2026-12-14/out"
V12R = "/home/hatch/workspace/scratch/nadegas-costura-v12-2026-12-14/renders12"
V30 = "/home/hatch/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main/f_077.png"
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
cells = [("V30 f077 dois domos (SEM equivalente direto)", V30),
 ("ass V12 d55 close sem roupa (antes)", f"{V12R}/ass_v12_close.png"),
 ("ass V13 d55 close sem roupa FINAL", f"{ROOT}/renders13/ass_v13_close.png"),
 ("ass V13 d55 costas sem roupa", f"{ROOT}/renders13/ass_v13_costas.png"),
 ("ass V13 d55 perfil sem roupa", f"{ROOT}/renders13/ass_v13_perfil.png"),
 ("ass V13 d40 close sweep", f"{ROOT}/renders13/ass_v11d40_close.png"),
 ("ass V13 d70 close sweep", f"{ROOT}/renders13/ass_v11d70_close.png"),
 ("ass V13 DIAG close (body_010 oculto, so diag)", f"{ROOT}/renders13/ass_v11_diag_close.png"),
 ("ass V13 blend0 costas (fechado)", f"{ROOT}/renders13/ass_v11base_costas.png"),
 ("ride V11C d55 close sem roupa", f"{V11}/ride_v11_close.png"),
 ("ride V13 d55 close (spec v11C intacta)", f"{ROOT}/renders13/ride_v13_close.png"),
 ("ride V13 d55 costas sem roupa", f"{ROOT}/renders13/ride_v13_costas.png"),
 ("ride V13 d55 perfil sem roupa", f"{ROOT}/renders13/ride_v13_perfil.png"),
 ("ass V13 rosto regressao", f"{ROOT}/renders13/ass_v13_rosto.png"),
 ("ride V13 rosto regressao", f"{ROOT}/renders13/ride_v13_rosto.png")]
def font(sz):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"):
        if os.path.exists(p): return ImageFont.truetype(p, sz)
    return ImageFont.load_default()
W = 640; imgs = []
for label, p in cells:
    if not os.path.exists(p): print("missing", p); continue
    im = Image.open(p).convert("RGB"); im.thumbnail((W, W)); imgs.append((label, im))
cols = 3; rh = max(i.height for _, i in imgs) + 34
nrow = (len(imgs) + cols - 1) // cols
head = 64
sheet = Image.new("RGB", (cols*W, head + nrow*rh), (18, 18, 18)); d = ImageDraw.Draw(sheet)
d.text((10, 8), "Costura nadegas v13 - alvo posado + inversao skinning (0.0.10, scratch)", fill=(255,255,255), font=font(22))
d.text((10, 38), CLAUSE, fill=(255, 220, 120), font=font(13))
for k, (label, im) in enumerate(imgs):
    x, yy = (k % cols)*W, head + (k // cols)*rh
    sheet.paste(im, (x, yy+34)); d.text((x+8, yy+7), label, fill=(255, 255, 120), font=font(19))
path = f"{ROOT}/renders13/folha_costura_v13.png"; sheet.save(path)
print(path, sheet.size, hashlib.sha256(open(path,'rb').read()).hexdigest())
