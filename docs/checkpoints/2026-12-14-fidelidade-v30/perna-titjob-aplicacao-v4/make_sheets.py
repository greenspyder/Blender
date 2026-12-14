from PIL import Image, ImageDraw, ImageFont
import os
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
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
# Folha 1: V30 lado a lado + doses de cauda (frontal/quarter)
sheet([
 [('V30 f080 (sem equiv. perna inteira)','v30_f080.png'),
  ('P4 base frontal','renders/D_p4base_front.png'),
  ('P5 cauda0 frontal','renders/D_cauda0_front.png'),
  ('P5 cauda0,5 frontal','renders/D_cauda05_front.png')],
 [('P5 cauda1 frontal','renders/D_cauda1_front.png'),
  ('P5 cauda0 quarter','renders/D_cauda0_quarter.png'),
  ('P5 cauda0,5 quarter','renders/D_cauda05_quarter.png'),
  ('P5 cauda1 f080close (equiv. parcial)','renders/D_cauda1_f080close.png')],
],'sheets/folha_v30_cauda_v4.png',cw=520)
# Folha 2: perfil + groin/centro por dose + face H16
sheet([
 [('P5 cauda0 perfil','renders/D_cauda0_profile.png'),
  ('P5 cauda0,5 perfil','renders/D_cauda05_profile.png'),
  ('P5 cauda1 perfil','renders/D_cauda1_profile.png'),
  ('P4 base perfil','renders/D_p4base_profile.png')],
 [('P5 cauda0 groin','renders/D_cauda0_groin.png'),
  ('P5 cauda0,5 groin','renders/D_cauda05_groin.png'),
  ('P5 cauda1 groin','renders/D_cauda1_groin.png'),
  ('P5 cauda1 face (H16 intacto?)','renders/D_cauda1_face.png')],
],'sheets/folha_perfil_groin_cauda_v4.png',cw=520)
# Folha 3: zoom pernas/virilha por dose
sheet([
 [('P4 zoom pernas','renders/D_p4base_front.png'),
  ('P5 cauda0 zoom','renders/D_cauda0_front.png'),
  ('P5 cauda0,5 zoom','renders/D_cauda05_front.png'),
  ('P5 cauda1 zoom','renders/D_cauda1_front.png')],
],'sheets/folha_zoom_cauda_v4.png',cw=520,ch=520,crop=(40,430,680,960))
# Folha 4: fusao P3xP5 V30 lado a lado (base x F5 x F10, cauda1)
sheet([
 [('V30 f080 (sem equiv. perna inteira)','v30_f080.png'),
  ('P5 base cauda1 frontal','renders/D_cauda1_front.png'),
  ('P5+F5 cauda1 frontal','renders/D_f5_cauda1_front.png'),
  ('P5+F10 cauda1 frontal','renders/D_f10_cauda1_front.png')],
 [('P5 base quarter','renders/D_cauda1_quarter.png'),
  ('P5+F5 quarter','renders/D_f5_cauda1_quarter.png'),
  ('P5+F10 quarter','renders/D_f10_cauda1_quarter.png'),
  ('P5+F10 f080close (equiv. parcial)','renders/D_f10_cauda1_f080close.png')],
],'sheets/folha_v30_fusao_p3p5_v4.png',cw=520)
# Folha 5: fusao doses cauda groin/perfil
sheet([
 [('F5 cauda0 groin','renders/D_f5_cauda0_groin.png'),
  ('F5 cauda0,5 groin','renders/D_f5_cauda05_groin.png'),
  ('F5 cauda1 groin','renders/D_f5_cauda1_groin.png'),
  ('F10 cauda1 groin','renders/D_f10_cauda1_groin.png')],
 [('F10 cauda0 frontal','renders/D_f10_cauda0_front.png'),
  ('F10 cauda0,5 frontal','renders/D_f10_cauda05_front.png'),
  ('F10 cauda1 perfil','renders/D_f10_cauda1_profile.png'),
  ('F10 cauda1 face (H16 intacto?)','renders/D_f10_cauda1_face.png')],
],'sheets/folha_fusao_cauda_groin_v4.png',cw=520)
# Folha 6: zoom pernas fusao
sheet([
 [('P5 base zoom','renders/D_cauda1_front.png'),
  ('P5+F5 cauda1 zoom','renders/D_f5_cauda1_front.png'),
  ('P5+F10 cauda0 zoom','renders/D_f10_cauda0_front.png'),
  ('P5+F10 cauda1 zoom','renders/D_f10_cauda1_front.png')],
],'sheets/folha_zoom_fusao_v4.png',cw=520,ch=520,crop=(40,430,680,960))
