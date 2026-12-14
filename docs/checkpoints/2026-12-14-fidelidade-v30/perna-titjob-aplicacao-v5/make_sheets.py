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
  ('F5 sem comp (pe -21mm) frontal','renders/E_f5sem_front.png'),
  ('F5 tornozelo -12,6 frontal','renders/E_f5tor_front.png'),
  ('F5 quad+tor frontal','renders/E_f5quadtor_front.png')],
 [('F10 sem comp (pe -43mm) frontal','renders/E_f10sem_front.png'),
  ('F10 quadril -11,0 frontal','renders/E_f10quad_front.png'),
  ('F10 quad75+tor frontal','renders/E_f10quad75tor_front.png'),
  ('F10 mix-raiz (peito +30mm) frontal','renders/E_f10mixraiz_front.png')],
],'sheets/folha_v30_contato_v5.png',cw=520)
sheet([
 [('F5 sem perfil','renders/E_f5sem_profile.png'),
  ('F5 tornozelo perfil','renders/E_f5tor_profile.png'),
  ('F10 sem perfil','renders/E_f10sem_profile.png'),
  ('F10 quadril perfil','renders/E_f10quad_profile.png')],
 [('F10 quad75+tor perfil','renders/E_f10quad75tor_profile.png'),
  ('F10 mix-raiz perfil','renders/E_f10mixraiz_profile.png'),
  ('F10 quadril cauda1 frontal','renders/E_f10quad_cauda1_front.png'),
  ('F10 quadril face (H16)','renders/E_f10quad_face.png')],
],'sheets/folha_perfil_contato_v5.png',cw=520)
sheet([
 [('F5 sem zoom pernas/pe','renders/E_f5sem_front.png'),
  ('F5 tornozelo zoom','renders/E_f5tor_front.png'),
  ('F10 sem zoom','renders/E_f10sem_front.png'),
  ('F10 quadril zoom','renders/E_f10quad_front.png')],
 [('F10 quad75+tor zoom','renders/E_f10quad75tor_front.png'),
  ('F10 quadril groin','renders/E_f10quad_groin.png'),
  ('F10 sem groin','renders/E_f10sem_groin.png'),
  ('F10 quadril quarter','renders/E_f10quad_quarter.png')],
],'sheets/folha_zoom_pe_v5.png',cw=520,ch=520,crop=(40,430,680,960))
