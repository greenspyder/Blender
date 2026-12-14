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
  ('F10 quad75tor ref frontal','renders/E_f10q75_front.png'),
  ('F10 q75 + yaw20 frontal','renders/E_f10q75yaw20_front.png'),
  ('F12,5 sem comp frontal','renders/E_f125sem_front.png')],
 [('F12,5 quad frontal','renders/E_f125quad_front.png'),
  ('F12,5 quad75tor frontal','renders/E_f125q75_front.png'),
  ('F12,5 q75 + yaw20 frontal','renders/E_f125q75yaw20_front.png'),
  ('F15 quad90tor frontal (q75 nao fecha)','renders/E_f15q90_front.png')],
],'sheets/folha_v30_alem_f10_v6.png',cw=520)
sheet([
 [('F10 quad75tor perfil','renders/E_f10q75_profile.png'),
  ('F12,5 sem perfil','renders/E_f125sem_profile.png'),
  ('F12,5 quad perfil','renders/E_f125quad_profile.png'),
  ('F12,5 quad75tor perfil','renders/E_f125q75_profile.png')],
 [('F12,5 q75+yaw10 perfil','renders/E_f125q75yaw10_profile.png'),
  ('F12,5 q75+yaw20 perfil','renders/E_f125q75yaw20_profile.png'),
  ('F15 quad perfil','renders/E_f15quad_profile.png'),
  ('F15 q90+yaw20 perfil','renders/E_f15q90yaw20_profile.png')],
],'sheets/folha_perfil_alem_f10_v6.png',cw=520)
sheet([
 [('F10 q75 zoom pernas/pe','renders/E_f10q75_front.png'),
  ('F10 q75+yaw20 zoom','renders/E_f10q75yaw20_front.png'),
  ('F12,5 q75 zoom','renders/E_f125q75_front.png'),
  ('F12,5 q75+yaw20 zoom','renders/E_f125q75yaw20_front.png')],
 [('F12,5 q90+yaw20 zoom','renders/E_f125q90yaw20_front.png'),
  ('F15 q90+yaw20 zoom','renders/E_f15q90yaw20_front.png'),
  ('F12,5 q90+yaw20 groin','renders/E_f125q90yaw20_groin.png'),
  ('F12,5 q90+yaw20 quarter','renders/E_f125q90yaw20_quarter.png')],
],'sheets/folha_zoom_pe_groin_v6.png',cw=520,ch=520,crop=(40,430,680,960))
