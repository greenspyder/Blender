#!/usr/bin/env python3
"""Folhas decisao v6: V30 + rotas F5/F10 (renders pinados, sem roupa)."""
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
  ('F5 MIX+ext sobem frontal','renders/M_f5mix_extsobe_front.png'),
  ('F5 TORNOZELO frontal','renders/E_f5tor_front.png'),
  ('F5 QUAD+TOR frontal','renders/E_f5quadtor_front.png')],
 [('V30 f080 (sem equiv. perna inteira)','v30_f080.png'),
  ('F10 MIX+ext sobem frontal','renders/M_f10mix_extsobe_front.png'),
  ('F10 QUADRIL frontal (tor puro nao atinge)','renders/E_f10quad_front.png'),
  ('F10 QUAD75+TOR frontal','renders/E_f10quad75tor_front.png')],
],'sheets/folha_decisao_v30_perna_v6.png',cw=520)
sheet([
 [('F5 MIX perfil','renders/M_f5mix_extsobe_profile.png'),
  ('F5 TOR perfil','renders/E_f5tor_profile.png'),
  ('F10 MIX perfil','renders/M_f10mix_extsobe_profile.png'),
  ('F10 QUAD perfil','renders/E_f10quad_profile.png')],
 [('F5 MIX gripclose maos/peca','renders/M_f5mix_extsobe_gripclose.png'),
  ('F5 TOR gripclose','renders/E_f5tor_gripclose.png'),
  ('F10 MIX gripclose','renders/M_f10mix_extsobe_gripclose.png'),
  ('F10 QUAD75TOR gripclose','renders/E_f10quad75tor_gripclose.png')],
],'sheets/folha_perfil_grip_perna_v6.png',cw=520)
sheet([
 [('F5 MIX groin diamante','renders/M_f5mix_extsobe_groin.png'),
  ('F5 QUADTOR groin','renders/E_f5quadtor_groin.png'),
  ('F10 MIX groin','renders/M_f10mix_extsobe_groin.png'),
  ('F10 QUAD groin','renders/E_f10quad_groin.png')],
 [('F5 MIX zoom pernas/pe','renders/M_f5mix_extsobe_front.png'),
  ('F5 TOR zoom','renders/E_f5tor_front.png'),
  ('F10 MIX zoom','renders/M_f10mix_extsobe_front.png'),
  ('F10 QUAD75TOR zoom','renders/E_f10quad75tor_front.png')],
],'sheets/folha_groin_zoom_perna_v6.png',cw=520)
