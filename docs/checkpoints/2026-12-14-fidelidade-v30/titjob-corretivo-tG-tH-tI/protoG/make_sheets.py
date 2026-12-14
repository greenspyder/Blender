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
# V30 + C D E F G f080 / virilha / rosto
sheet([
 [('V30 f080 parcial','v30_f080.png'),('C f080 sem roupa','renders_D_ref/C_f080close.png'),
  ('D f080 sem roupa','renders_D_ref/D_f080close.png'),('E f080 sem roupa','renders_E_ref/E_f080close.png'),
  ('F f080 sem roupa','renders_F_ref/F_f080close.png'),('G11b f080 sem roupa','renders/G11b_f080close.png')],
 [('G11b rosto','renders/G11b_face.png'),('C virilha','renders_D_ref/C_groin.png'),
  ('D virilha','renders_D_ref/D_groin.png'),('E virilha','renders_E_ref/E_groin.png'),
  ('F virilha','renders_F_ref/F_groin.png'),('G11b virilha','renders/G11b_groin.png')],
],'folha_v30_C_D_E_F_G.png')
sheet([
 [(f'{t} frontal',p) for t,p in [('C','renders_D_ref/C_front.png'),('D','renders_D_ref/D_front.png'),
   ('E','renders_E_ref/E_front.png'),('F','renders_F_ref/F_front.png'),('G11b','renders/G11b_front.png')]],
 [(f'{t} quarter',p) for t,p in [('C','renders_D_ref/C_quarter.png'),('D','renders_D_ref/D_quarter.png'),
   ('E','renders_E_ref/E_quarter.png'),('F','renders_F_ref/F_quarter.png'),('G11b','renders/G11b_quarter.png')]],
 [(f'{t} perfil',p) for t,p in [('C','renders_D_ref/C_profile.png'),('D','renders_D_ref/D_profile.png'),
   ('E','renders_E_ref/E_profile.png'),('F','renders_F_ref/F_profile.png'),('G11b','renders/G11b_profile.png')]],
 [(f'{t} close grip',p) for t,p in [('C','renders_D_ref/C_gripclose.png'),('D','renders_D_ref/D_gripclose.png'),
   ('E','renders_E_ref/E_gripclose.png'),('F','renders_F_ref/F_gripclose.png'),('G11b','renders/G11b_gripclose.png')]],
],'folha_C_D_E_F_G_vistas.png')
sheet([
 [('F volume provisorio','renders_F_ref/F_f080close.png'),('G variante a vol1.0','renders/G11a_f080close.png'),
  ('G variante b vol1.45','renders/G11b_f080close.png'),('G variante c vol1.9','renders/G11c_f080close.png')],
 [('F grip','renders_F_ref/F_gripclose.png'),('G a grip','renders/G11a_gripclose.png'),
  ('G b grip','renders/G11b_gripclose.png'),('G c grip','renders/G11c_gripclose.png')],
],'folha_variantes_volume_G.png')
