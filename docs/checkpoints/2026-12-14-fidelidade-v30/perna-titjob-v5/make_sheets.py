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
  ('F5 mix fusao ext FIXOS frontal','renders/M_f5mix_extfixo_front.png'),
  ('F5 mix ext SOBEM +7,9mm frontal','renders/M_f5mix_extsobe_front.png'),
  ('F10 mix ext SOBEM +30,1mm frontal','renders/M_f10mix_extsobe_front.png')],
 [('F10 mix ext FIXOS frontal (desalinha?)','renders/M_f10mix_extfixo_front.png'),
  ('F10 mix ext sobem quarter','renders/M_f10mix_extsobe_quarter.png'),
  ('F10 mix ext sobem f080close (parcial)','renders/M_f10mix_extsobe_f080close.png'),
  ('F10 mix ext fixos f080close','renders/M_f10mix_extfixo_f080close.png')],
],'sheets/folha_v30_perna_v5.png',cw=520)
sheet([
 [('F5 mix ext fixos perfil','renders/M_f5mix_extfixo_profile.png'),
  ('F5 mix ext sobem perfil','renders/M_f5mix_extsobe_profile.png'),
  ('F10 mix ext fixos perfil','renders/M_f10mix_extfixo_profile.png'),
  ('F10 mix ext sobem perfil','renders/M_f10mix_extsobe_profile.png')],
 [('F10 mix ext sobem groin (diamante?)','renders/M_f10mix_extsobe_groin.png'),
  ('F5 mix ext sobem groin','renders/M_f5mix_extsobe_groin.png'),
  ('F10 mix ext sobem gripclose (maos/peca)','renders/M_f10mix_extsobe_gripclose.png'),
  ('F10 mix ext fixos gripclose','renders/M_f10mix_extfixo_gripclose.png')],
],'sheets/folha_perfil_groin_perna_v5.png',cw=520)
sheet([
 [('F5 mix ext fixos zoom pernas/pe','renders/M_f5mix_extfixo_front.png'),
  ('F5 mix ext sobem zoom','renders/M_f5mix_extsobe_front.png'),
  ('F10 mix ext fixos zoom','renders/M_f10mix_extfixo_front.png'),
  ('F10 mix ext sobem zoom','renders/M_f10mix_extsobe_front.png')],
],'sheets/folha_zoom_perna_v5.png',cw=520,ch=520,crop=(40,430,680,960))
