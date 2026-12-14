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
sheet([
 [('V30 f080 (sem equiv. perna inteira)','v30_f080.png'),
  ('P4 base frontal','renders/C_base_front.png'),
  ('P5 canela1+cauda1 frontal','renders/C_p5_front.png'),
  ('P5+legfix1 frontal (dose Lucas)','renders/C_p5legfix_front.png')],
 [('P4 quarter','renders/C_base_quarter.png'),
  ('P5 quarter','renders/C_p5_quarter.png'),
  ('P5 canela0 frontal (dose)','renders/C_p5canela0_front.png'),
  ('P5 f080close (equiv. parcial)','renders/C_p5_f080close.png')],
],'sheets/folha_v30_perna_p5.png',cw=520)
sheet([
 [('P4 perfil','renders/C_base_profile.png'),
  ('P5 perfil','renders/C_p5_profile.png'),
  ('P4 groin','renders/C_base_groin.png'),
  ('P5 groin','renders/C_p5_groin.png')],
 [('P5 cauda0 groin (dose)','renders/C_p5cauda0_groin.png'),
  ('P5 cauda0 perfil','renders/C_p5cauda0_profile.png'),
  ('P5 face (H16 intacto?)','renders/C_p5_face.png'),
  ('P4 face','renders/C_base_face.png')],
],'sheets/folha_perfil_canela_p5.png',cw=520)
sheet([
 [('P4 zoom pernas','renders/C_base_front.png'),
  ('P5 zoom pernas','renders/C_p5_front.png'),
  ('P5 canela0 zoom (dose)','renders/C_p5canela0_front.png')],
],'sheets/folha_zoom_pernas_p5.png',cw=560,ch=520,crop=(40,430,680,960))
