from PIL import Image, ImageDraw
import os
os.makedirs('sheets',exist_ok=True)
def sheet(name,rows,cw=360,ch=480):
    cols=max(len(r) for r in rows)
    img=Image.new('RGB',(cols*cw,len(rows)*(ch+28)),(30,30,34)); dr=ImageDraw.Draw(img)
    for ri,row in enumerate(rows):
        for ci,(lab,path) in enumerate(row):
            x,y=ci*cw,ri*(ch+28); dr.text((x+6,y+6),lab,fill=(255,255,120))
            if path and os.path.exists(path):
                im=Image.open(path).convert('RGB'); im.thumbnail((cw,ch))
                img.paste(im,(x+(cw-im.width)//2,y+28+(ch-im.height)//2))
    img.save(f'sheets/{name}'); print(name,img.size)
R='renders/'
sheet('folha_v30_bracos_v3.png',[
 [('V30 f080 PARCIAL','v30_f080.png'),('V30 f083 PARCIAL','v30_f083.png'),
  ('OH v2 f080close',R+'OHv2_f080close.png'),('OH v3 f080close',R+'OHv3_f080close.png'),
  ('OJ v3 f080close',R+'OJv3_f080close.png')],
 [('OH v2 front',R+'OHv2_front.png'),('OH v3 front',R+'OHv3_front.png'),
  ('OJ v3 front',R+'OJv3_front.png'),('OH v3 gripclose',R+'OHv3_gripclose.png'),
  ('OJ v3 gripclose',R+'OJv3_gripclose.png')],
])
sheet('folha_variantes_bracos_v3.png',[
 [(t+' front',R+t+'_front.png') for t in ['OHv2','OJv2','OHv3','OJv3']],
 [(t+' quarter',R+t+'_quarter.png') for t in ['OHv2','OJv2','OHv3','OJv3']],
 [(t+' profile',R+t+'_profile.png') for t in ['OHv2','OJv2','OHv3','OJv3']],
 [(t+' gripclose',R+t+'_gripclose.png') for t in ['OHv2','OJv2','OHv3','OJv3']],
])
sheet('folha_diag_bracos_v3.png',[
 [('OHv3 normativo front',R+'OHv3_front.png'),('OHv3 DIAG body010 oculto NAO normativo',R+'OHv3diag_front.png'),
  ('OJv3 normativo front',R+'OJv3_front.png'),('OJv3 DIAG body010 oculto NAO normativo',R+'OJv3diag_front.png')],
 [('OHv3 normativo gripclose',R+'OHv3_gripclose.png'),('OHv3 DIAG gripclose NAO normativo',R+'OHv3diag_gripclose.png'),
  ('OJv3 normativo gripclose',R+'OJv3_gripclose.png'),('OJv3 DIAG gripclose NAO normativo',R+'OJv3diag_gripclose.png')],
 [('V30 f083 PARCIAL','v30_f083.png'),('OHv3 f080close',R+'OHv3_f080close.png'),
  ('OJv3 f080close',R+'OJv3_f080close.png'),('OJv3 DIAG f080close NAO normativo',R+'OJv3diag_f080close.png')],
])
