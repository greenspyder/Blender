from PIL import Image, ImageDraw, ImageFont
import hashlib, os
ROOT = os.path.dirname(os.path.abspath(__file__))
V16R = "/home/hatch/workspace/scratch/nadegas-costura-v16-2026-12-14/renders"
V30 = "/home/hatch/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main/f_077.png"
CLAUSE = "Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao max_local; Lucas/PC/S25 portao final."
cells = [("V30 f077 dois domos (SEM equivalente direto)", V30),
 ("ass V16 d55 close sem roupa (antes)", f"{V16R}/ass_v16_close.png"),
 ("ass V17 d55 close sem roupa FINAL", f"{ROOT}/renders/ass_v17_close.png"),
 ("ass V17 d55 costas sem roupa", f"{ROOT}/renders/ass_v17_costas.png"),
 ("ass V17 d55 perfil sem roupa", f"{ROOT}/renders/ass_v17_perfil.png"),
 ("ass V17 d40 close sweep", f"{ROOT}/renders/ass_v11d40_close.png"),
 ("ass V17 d70 close sweep", f"{ROOT}/renders/ass_v11d70_close.png"),
 ("ass V17 DIAG close (body_010 oculto, so diag)", f"{ROOT}/renders/ass_v11_diag_close.png"),
 ("ass V17 blend0 costas (fechado)", f"{ROOT}/renders/ass_v11base_costas.png"),
 ("ride V16 d55 close sem roupa", f"{V16R}/ride_v16_close.png"),
 ("ride V17 d55 close (spec v16 intacta)", f"{ROOT}/renders/ride_v17_close.png"),
 ("ride V17 d55 costas sem roupa", f"{ROOT}/renders/ride_v17_costas.png"),
 ("ride V17 d55 perfil sem roupa", f"{ROOT}/renders/ride_v17_perfil.png"),
 ("ass V17 rosto regressao", f"{ROOT}/renders/ass_v17_rosto.png"),
 ("ride V17 rosto regressao", f"{ROOT}/renders/ride_v17_rosto.png")]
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
d.text((10, 8), "Costura nadegas v17 - apron recolhido + saia sobre borda + extensao lateral (0.0.10, scratch)", fill=(255,255,255), font=font(22))
d.text((10, 38), CLAUSE, fill=(255, 220, 120), font=font(13))
for k, (label, im) in enumerate(imgs):
    x, yy = (k % cols)*W, head + (k // cols)*rh
    sheet.paste(im, (x, yy+34)); d.text((x+8, yy+7), label, fill=(255, 255, 120), font=font(19))
os.makedirs(f"{ROOT}/sheets", exist_ok=True)
path = f"{ROOT}/sheets/folha_costura_v17.png"; sheet.save(path)
print(path, sheet.size, hashlib.sha256(open(path,'rb').read()).hexdigest())
