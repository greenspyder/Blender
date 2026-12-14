from PIL import Image, ImageDraw, ImageFont
import os
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
SMALL = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 16)
def sheet(rows, out, cw=520, ch=693, crop=None):
    W = cw*len(rows[0]); H = (ch+24)*len(rows) + 32
    im = Image.new('RGB', (W, H), (24, 24, 27)); dr = ImageDraw.Draw(im)
    for ri, row in enumerate(rows):
        for ci, (label, path) in enumerate(row):
            x, y = ci*cw, ri*(ch+24); dr.text((x+6, y+4), label, fill=(255, 210, 90), font=SMALL)
            if path and os.path.exists(path):
                p = Image.open(path).convert('RGB')
                if crop: p = p.crop(crop)
                p.thumbnail((cw, ch)); im.paste(p, (x+(cw-p.width)//2, y+24+(ch-p.height)//2))
            else:
                dr.text((x+6, y+40), 'AUSENTE '+str(path), fill=(255, 90, 90), font=SMALL)
    size = 19
    while size > 8:
        f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", size)
        if dr.textlength(CLAUSE, font=f) < W-16: break
        size -= 1
    dr.text((8, H-26), CLAUSE, fill=(200, 220, 255), font=f)
    im.save(out); print(out, im.size)
os.makedirs('sheets', exist_ok=True)
sheet([
 [('V30 f080 parcial (perna fora do close)', 'v30_f080.png'),
  ('base vigente frontal', 'renders/Rbase_front.png'),
  ('receita stack0.5 frontal', 'renders/Rstack05_front.png'),
  ('receita stack0 frontal', 'renders/Rstack0_front.png')],
 [('base quarter', 'renders/Rbase_quarter.png'), ('receita stack0.5 quarter', 'renders/Rstack05_quarter.png'),
  ('receita stack0 quarter', 'renders/Rstack0_quarter.png'), ('receita stack0 f080', 'renders/Rstack0_f080close.png')],
], 'sheets/folha_v30_perna.png', cw=520)
sheet([
 [('base perfil (sem equiv V30)', 'renders/Rbase_profile.png'),
  ('receita stack0.5 perfil', 'renders/Rstack05_profile.png'),
  ('receita stack0 perfil', 'renders/Rstack0_profile.png'),
  ('receita stack0 groin', 'renders/Rstack0_groin.png')],
 [('base groin', 'renders/Rbase_groin.png'), ('receita stack0.5 groin', 'renders/Rstack05_groin.png'),
  ('DIAG receita stack0 frontal sem body_010', 'renders/RDIAG_front.png'),
  ('DIAG receita stack0 perfil sem body_010', 'renders/RDIAG_profile.png')],
], 'sheets/folha_perfil_perna.png', cw=520)
sheet([
 [('base zoom pernas frontal', 'renders/Rbase_front.png'),
  ('receita stack0.5 zoom', 'renders/Rstack05_front.png'),
  ('receita stack0 zoom', 'renders/Rstack0_front.png')],
], 'sheets/folha_zoom_perna.png', cw=560, ch=520, crop=(40, 430, 680, 960))
