from PIL import Image, ImageDraw, ImageFont
import os
CLAUSE = "Validação SEM ROUPA (hide dress_001*+panties_001*, nunca body_010*); V30 lado a lado na mesma pose ou declarar sem equivalente direto (f080: sem equivalente de perna inteira); print isolado não basta; portão max_local; Lucas/PC/S25 portão final."
SMALL = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 16)
def sheet(rows, out, cw=520, ch=693, crop=None):
    W = cw*len(rows[0]); H = (ch+24)*len(rows) + 32
    im = Image.new('RGB', (W, H), (24,24,27)); dr = ImageDraw.Draw(im)
    for ri,row in enumerate(rows):
        for ci,(label,path) in enumerate(row):
            x,y = ci*cw, ri*(ch+24); dr.text((x+6,y+4), label, fill=(255,210,90), font=SMALL)
            if path and os.path.exists(path):
                p = Image.open(path).convert('RGB')
                if crop: p = p.crop(crop)
                p.thumbnail((cw,ch)); im.paste(p,(x+(cw-p.width)//2,y+24+(ch-p.height)//2))
            else:
                dr.text((x+6,y+40),'AUSENTE '+str(path),fill=(255,90,90),font=SMALL)
    size = 19
    while size > 8:
        f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", size)
        if dr.textlength(CLAUSE, font=f) < W-16: break
        size -= 1
    dr.text((8,H-26),CLAUSE,fill=(200,220,255),font=f)
    im.save(out); print(out, im.size)
os.makedirs('sheets',exist_ok=True)
sheet([
 [('V30 f080 (sem equiv. perna inteira)','v30_f080.png'),
  ('base vigente stack1 frontal','renders/A_base_front.png'),
  ('P1 stack0 frontal','renders/A_p1_front.png'),
  ('P0+P1+P2 stack0 frontal','renders/A_p012_front.png')],
 [('base quarter','renders/A_base_quarter.png'),
  ('P0+P1+P2 quarter','renders/A_p012_quarter.png'),
  ('P0+P1+P2 stack0.5 frontal','renders/A_p012s05_front.png'),
  ('P0+P1+P2 f080close (equiv. parcial)','renders/A_p012_f080close.png')],
],'sheets/folha_v30_perna_aplicacao.png',cw=520)
sheet([
 [('base perfil (sem equiv V30)','renders/A_base_profile.png'),
  ('P0+P1+P2 perfil','renders/A_p012_profile.png'),
  ('base groin','renders/A_base_groin.png'),
  ('P0+P1+P2 groin','renders/A_p012_groin.png')],
 [('P1 groin','renders/A_p1_groin.png'),
  ('P0+P1+P2 stack0.5 groin','renders/A_p012s05_groin.png'),
  ('base f080close','renders/A_base_f080close.png'),
  ('P0+P1+P2 face','renders/A_p012_face.png')],
],'sheets/folha_perfil_virilha_aplicacao.png',cw=520)
sheet([
 [('base zoom pernas','renders/A_base_front.png'),
  ('P1 zoom pernas','renders/A_p1_front.png'),
  ('P0+P1+P2 zoom pernas','renders/A_p012_front.png')],
],'sheets/folha_zoom_pernas_aplicacao.png',cw=560,ch=520,crop=(40,430,680,960))
