from PIL import Image, ImageDraw, ImageFont
import os
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
SMALL = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 16)
def sheet(rows, out, cw=520, ch=693, crop=None):
    W = cw*len(rows[0]); H = (ch+24)*len(rows) + 32
    im = Image.new('RGB', (W, H), (24, 24, 27)); dr = ImageDraw.Draw(im)
    for ri, row in enumerate(rows):
        for ci, (label, path) in enumerate(row):
            x, y = ci*cw, ri*(ch+24)
            dr.text((x+6, y+4), label, fill=(255, 210, 90), font=SMALL)
            if path and os.path.exists(path):
                p = Image.open(path).convert('RGB')
                if crop: p = p.crop(crop)
                p.thumbnail((cw, ch))
                im.paste(p, (x+(cw-p.width)//2, y+24+(ch-p.height)//2))
            else:
                dr.text((x+6, y+40), 'AUSENTE '+str(path), fill=(255,90,90), font=SMALL)
    size = 19
    while size > 8:
        f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", size)
        if dr.textlength(CLAUSE, font=f) < W-16: break
        size -= 1
    dr.text((8, H-26), CLAUSE, fill=(200, 220, 255), font=f)
    im.save(out); print(out, im.size)
os.makedirs('sheets', exist_ok=True)
sheet([
 [('V30 f080 parcial (sem equiv. perna inteira)', 'v30_f080.png'),
  ('base P0P2 stack0 frontal', 'renders/A_p012_front.png'),
  ('P3long5 stack0 frontal', 'renders/Vp3_5_front.png'),
  ('P3long10 stack0 frontal', 'renders/Vp3_10_front.png')],
 [('base stack0,5 frontal', 'renders/A_p012s05_front.png'),
  ('P3long5 stack0,5 frontal', 'renders/Vp3_5s05_front.png'),
  ('P3long5+costura/joelho frontal', 'renders/Vfull5_front.png'),
  ('P3long5 f080close (equiv. parcial)', 'renders/Vp3_5_f080close.png')],
], 'sheets/folha_v30_perna_v2.png')
sheet([
 [('base perfil (sem equiv V30)', 'renders/A_p012_profile.png'),
  ('P3long5 perfil', 'renders/Vp3_5_profile.png'),
  ('P3long10 perfil', 'renders/Vp3_10_profile.png'),
  ('P3long5+costura/joelho perfil', 'renders/Vfull5_profile.png')],
 [('base quarter', 'renders/A_p012_quarter.png'),
  ('P3long5 quarter', 'renders/Vp3_5_quarter.png'),
  ('P3long5 groin', 'renders/Vp3_5_groin.png'),
  ('DIAG P3long5+full frontal sem body_010', 'renders/VDIAG_front.png')],
], 'sheets/folha_perfil_perna_v2.png')
sheet([
 [('base zoom pernas', 'renders/A_p012_front.png'),
  ('P3long5 zoom', 'renders/Vp3_5_front.png'),
  ('P3long10 zoom', 'renders/Vp3_10_front.png'),
  ('P3long5+costura/joelho zoom', 'renders/Vfull5_front.png')],
 [('base groin close', 'renders/A_p012_groin.png'),
  ('P3long5 groin close', 'renders/Vp3_5_groin.png'),
  ('P3long10 groin close', 'renders/Vp3_10_groin.png'),
  ('full5 groin close', 'renders/Vfull5_groin.png')],
], 'sheets/folha_zoom_perna_v2.png', cw=560, ch=520, crop=(40, 430, 680, 960))
