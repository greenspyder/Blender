from PIL import Image, ImageDraw
import os
def sheet(rows,out,cw=360,ch=480):
    W=cw*len(rows[0]); H=(ch+22)*len(rows)
    im=Image.new('RGB',(W,H),(24,24,27)); dr=ImageDraw.Draw(im)
    for ri,row in enumerate(rows):
        for ci,(label,path) in enumerate(row):
            x,y=ci*cw,ri*(ch+22); dr.text((x+6,y+4),label,fill=(255,210,90))
            if path and os.path.exists(path):
                p=Image.open(path).convert('RGB'); p.thumbnail((cw,ch))
                im.paste(p,(x+(cw-p.width)//2,y+22+(ch-p.height)//2))
    im.save(out); print(out,im.size)
sheet([
 [('V30 f080 parcial','v30_f080.png'),('O3b2 f080','renders/O3b2_f080close.png'),
  ('P28b2 f080 principal','renders/P28b2_f080close.png'),('P23b2 f080 alt','renders/P23b2_f080close.png'),
  ('P3b2 cup REJEITADO espiga','renders/P3b2_f080close.png'),('P26b2 cup+thumb REJ','renders/P26b2_f080close.png'),
  ('P29b2 dose1.3 f080','renders/P29b2_f080close.png'),('P28O2 grip alt f080','renders/P28O2_f080close.png')],
 [('P28b2 rosto','renders/P28b2_face.png'),('O3b2 virilha a','renders/O3b2_groin.png'),
  ('P28b2 virilha a','renders/P28b2_groin.png'),('P28bb virilha b','renders/P28bb_groin.png'),
  ('O3b2 close grip','renders/O3b2_gripclose.png'),('P28b2 close grip','renders/P28b2_gripclose.png'),
  ('P23b2 close grip alt','renders/P23b2_gripclose.png'),('P28O2 close grip alt','renders/P28O2_gripclose.png')],
],'folha_v30_O_P.png',cw=330)
sheet([
 [(f'{t} frontal',f'renders/{t}_front.png') for t in ('O3b2','P28b2')],
 [(f'{t} quarter',f'renders/{t}_quarter.png') for t in ('O3b2','P28b2')],
 [(f'{t} perfil',f'renders/{t}_profile.png') for t in ('O3b2','P28b2')],
 [(f'{t} close grip',f'renders/{t}_gripclose.png') for t in ('O3b2','P28b2')],
],'folha_O_P_vistas.png',cw=480)
sheet([
 [('O3b2 grip','renders/O3b2_gripclose.png'),('P28b2 grip principal','renders/P28b2_gripclose.png'),('P23b2 grip alt','renders/P23b2_gripclose.png')],
 [('O3b2 f080','renders/O3b2_f080close.png'),('P28b2 f080','renders/P28b2_f080close.png'),('P26b2 cup REJEITADO','renders/P26b2_f080close.png')],
],'folha_maos_P.png')
sheet([
 [('P28 variante b f080','renders/P28b_f080close.png'),('P28 variante b2 f080','renders/P28b2_f080close.png'),('P28 variante c f080','renders/P28c_f080close.png')],
 [('P28 b grip','renders/P28b_gripclose.png'),('P28 b2 grip','renders/P28b2_gripclose.png'),('P28 c grip','renders/P28c_gripclose.png')],
],'folha_variantes_volume_P.png')
sheet([
 [('P28 grointopo_a virilha','renders/P28b2_groin.png'),('P28 grointopo_b virilha','renders/P28bb_groin.png'),('P28 dose1.3 grip','renders/P29b2_gripclose.png')],
 [('P28 frontal a','renders/P28b2_front.png'),('P28 frontal b','renders/P28bb_front.png'),('P28 dose1.3 f080','renders/P29b2_f080close.png')],
],'folha_coxa_dose_P.png')
