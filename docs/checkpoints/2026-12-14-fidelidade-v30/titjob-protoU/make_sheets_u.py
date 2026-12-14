from PIL import Image, ImageDraw, ImageFont
import os
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
try:
    FONT = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 17)
    SMALL = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 15)
except Exception:
    FONT = SMALL = ImageFont.load_default()
def sheet(rows, out, cw=360, ch=480):
    W = cw*len(rows[0]); H = (ch+22)*len(rows) + 30
    im = Image.new('RGB',(W,H),(24,24,27)); dr = ImageDraw.Draw(im)
    for ri,row in enumerate(rows):
        for ci,(label,path) in enumerate(row):
            x,y = ci*cw, ri*(ch+22); dr.text((x+6,y+4),label,fill=(255,210,90),font=SMALL)
            if path and os.path.exists(path):
                p = Image.open(path).convert('RGB'); p.thumbnail((cw,ch))
                im.paste(p,(x+(cw-p.width)//2,y+22+(ch-p.height)//2))
    size=17
    while size>8:
        f=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",size)
        if dr.textlength(CLAUSE,font=f) < W-16: break
        size-=1
    dr.text((8,H-24),CLAUSE,fill=(200,220,255),font=f)
    im.save(out); print(out,im.size)
sheet([
 [('V30 f080 parcial','v30_f080.png'),('T10b2 antes f080','renders/T10b2_f080close.png'),
  ('U ud0vd0=T denso f080','renders/Uud0vd0_f080close.png'),
  ('U ud0.6 vd1 f080','renders/Uud06_f080close.png'),
  ('U10b2 ud1 vd1 f080','renders/U10b2_f080close.png'),
  ('U ud1.4 vd1 f080','renders/Uud14_f080close.png'),
  ('U ud1 vd0 f080','renders/Uvd0_f080close.png'),
  ('U ud1 vd1.4 f080','renders/Uvd14_f080close.png')],
 [('T10b2 close grip','renders/T10b2_gripclose.png'),
  ('U ud0vd0 grip','renders/Uud0vd0_gripclose.png'),
  ('U ud0.6 grip','renders/Uud06_gripclose.png'),
  ('U10b2 grip','renders/U10b2_gripclose.png'),
  ('U ud1.4 grip','renders/Uud14_gripclose.png'),
  ('U vd0 grip','renders/Uvd0_gripclose.png'),
  ('U vd0.6 grip','renders/Uvd06_gripclose.png'),
  ('U vd1.4 grip','renders/Uvd14_gripclose.png')],
],'folha_v30_T_U.png',cw=330)
sheet([
 [(f'{t} frontal',f'renders/{t}_front.png') for t in ('T10b2','U10b2')],
 [(f'{t} quarter',f'renders/{t}_quarter.png') for t in ('T10b2','U10b2')],
 [(f'{t} perfil corpo (sem equiv V30)',f'renders/{t}_profile.png') for t in ('T10b2','U10b2')],
 [('T10b2 close grip','renders/T10b2_gripclose.png'),('U10b2 close grip','renders/U10b2_gripclose.png')],
],'folha_T_U_vistas.png',cw=480)
sheet([
 [('V30 f080 parcial (sem equiv perfil)','v30_f080.png'),
  ('T10b2 chestprof (sem equiv V30)','renders/T10b2_chestprof.png'),
  ('U ud0vd0 chestprof','renders/Uud0vd0_chestprof.png'),
  ('U10b2 chestprof','renders/U10b2_chestprof.png')],
 [('U ud0.6 chestprof','renders/Uud06_chestprof.png'),
  ('U ud1.4 chestprof','renders/Uud14_chestprof.png'),
  ('U vd0 chestprof','renders/Uvd0_chestprof.png'),
  ('U vd1.4 chestprof','renders/Uvd14_chestprof.png')],
],'folha_perfil_U.png')
sheet([
 [('DIAG U10b2 f080 sem body_010','renders/UDIAG_f080close.png'),
  ('DIAG U10b2 grip sem body_010','renders/UDIAG_gripclose.png'),
  ('DIAG U10b2 frontal sem body_010','renders/UDIAG_front.png'),
  ('DIAG U10b2 chestprof sem body_010','renders/UDIAG_chestprof.png')],
],'folha_DIAG_U.png')
# zoom bico/areola: crop gripclose (720x960) regiao dos dois bicos
def zoom(tag,label):
    p=Image.open(f'renders/{tag}_gripclose.png').convert('RGB')
    return (label,p.crop((40,350,680,750)))
rows=[[( 'T10b2 zoom bico',None),('U ud0vd0 zoom',None),('U ud0.6 zoom',None),('U10b2 ud1 zoom',None)],
      [('U ud1.4 zoom',None),('U vd0 zoom',None),('U vd1.4 zoom',None),('T10b2 rosto',None)]]
tags=[['T10b2','Uud0vd0','Uud06','U10b2'],['Uud14','Uvd0','Uvd14',None]]
cw,ch=450,300; W=cw*4; H=(ch+22)*2+30
im=Image.new('RGB',(W,H),(24,24,27)); dr=ImageDraw.Draw(im)
for ri,row in enumerate(rows):
    for ci,(label,_) in enumerate(row):
        x,y=ci*cw,ri*(ch+22); dr.text((x+6,y+4),label,fill=(255,210,90),font=SMALL)
        t=tags[ri][ci]
        if t:
            _,crop=zoom(t,label); crop.thumbnail((cw,ch)); im.paste(crop,(x+(cw-crop.width)//2,y+22))
        else:
            p=Image.open('renders/T10b2_face.png').convert('RGB'); p.thumbnail((cw,ch))
            im.paste(p,(x+(cw-p.width)//2,y+22))
size=17
while size>8:
    f=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",size)
    if dr.textlength(CLAUSE,font=f)<W-16: break
    size-=1
dr.text((8,H-24),CLAUSE,fill=(200,220,255),font=f)
im.save('folha_bico_U.png'); print('folha_bico_U.png',im.size)
