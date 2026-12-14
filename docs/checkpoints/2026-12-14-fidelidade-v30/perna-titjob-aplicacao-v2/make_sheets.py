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
  ('P0+P1+P2 stack0 frontal','renders/B_base_front.png'),
  ('P4 AUX-knee+rotula1 frontal','renders/B_p4_front.png'),
  ('P4+legfix1 frontal (dose Lucas)','renders/B_p4leg_front.png')],
 [('P0+P1+P2 quarter','renders/B_base_quarter.png'),
  ('P4 quarter','renders/B_p4_quarter.png'),
  ('P4 rotula0 frontal','renders/B_p4rot0_front.png'),
  ('P4 f080close (equiv. parcial)','renders/B_p4_f080close.png')],
],'sheets/folha_v30_perna_p4.png',cw=520)
sheet([
 [('P0+P1+P2 perfil','renders/B_base_profile.png'),
  ('P4 perfil','renders/B_p4_profile.png'),
  ('P0+P1+P2 groin','renders/B_base_groin.png'),
  ('P4 groin','renders/B_p4_groin.png')],
 [('P4+legfix1 groin','renders/B_p4leg_groin.png'),
  ('P4+legfix1 perfil','renders/B_p4leg_profile.png'),
  ('P4 face (H16 intacto?)','renders/B_p4_face.png'),
  ('P0+P1+P2 face','renders/B_base_face.png')],
],'sheets/folha_perfil_joelho_p4.png',cw=520)
sheet([
 [('P0+P1+P2 zoom pernas','renders/B_base_front.png'),
  ('P4 zoom pernas','renders/B_p4_front.png'),
  ('P4+legfix1 zoom pernas','renders/B_p4leg_front.png')],
],'sheets/folha_zoom_pernas_p4.png',cw=560,ch=520,crop=(40,430,680,960))
