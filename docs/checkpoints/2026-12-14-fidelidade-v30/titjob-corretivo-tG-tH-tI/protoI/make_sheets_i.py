from PIL import Image, ImageDraw
import os
def sheet(rows, out, cw=360, ch=480):
    W=cw*len(rows[0]); H=(ch+22)*len(rows)
    im=Image.new('RGB',(W,H),(24,24,27)); dr=ImageDraw.Draw(im)
    for ri,row in enumerate(rows):
        for ci,(label,path) in enumerate(row):
            x,y=ci*cw,ri*(ch+22)
            dr.text((x+6,y+4),label,fill=(255,210,90))
            if path and os.path.exists(path):
                p=Image.open(path).convert('RGB')
                p.thumbnail((cw,ch))
                im.paste(p,(x+(cw-p.width)//2,y+22+(ch-p.height)//2))
    im.save(out); print(out,im.size)

sheet([
 [('V30 f080 parcial','v30_f080.png'),('H7b f080 sem roupa','renders/H7b_f080close.png'),
  ('I6b2 f080 sem roupa','renders/I6b2_f080close.png'),
  ('I6r2b2 grip alt f080','renders/I6r2b2_f080close.png')],
 [('I6b2 rosto','renders/I6b2_face.png'),('H7b virilha','renders/H7b_groin.png'),
  ('I6b2 virilha','renders/I6b2_groin.png'),('I6b2 close grip','renders/I6b2_gripclose.png')],
],'folha_v30_H_I.png')
sheet([
 [(f'{t} frontal',p) for t,p in [('H7b','renders/H7b_front.png'),('I6b2','renders/I6b2_front.png')]],
 [(f'{t} quarter',p) for t,p in [('H7b','renders/H7b_quarter.png'),('I6b2','renders/I6b2_quarter.png')]],
 [(f'{t} perfil',p) for t,p in [('H7b','renders/H7b_profile.png'),('I6b2','renders/I6b2_profile.png')]],
 [(f'{t} close grip',p) for t,p in [('H7b','renders/H7b_gripclose.png'),('I6b2','renders/I6b2_gripclose.png')]],
],'folha_H_I_vistas.png',cw=480)
sheet([
 [('I variante a vol1.0','renders/I7a_f080close.png'),('I variante b vol1.45','renders/I7b_f080close.png'),
  ('I variante b2 vol~1.68','renders/I6b2_f080close.png'),('I variante c vol1.9','renders/I7c_f080close.png')],
 [('I a grip','renders/I7a_gripclose.png'),('I b grip','renders/I7b_gripclose.png'),
  ('I b2 grip','renders/I6b2_gripclose.png'),('I c grip','renders/I7c_gripclose.png')],
],'folha_variantes_volume_I.png')
