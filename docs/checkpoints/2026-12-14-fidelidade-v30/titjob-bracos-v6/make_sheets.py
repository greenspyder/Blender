from PIL import Image, ImageDraw
import os
os.makedirs('sheets',exist_ok=True)
def sheet(name, rows, cw=360, ch=480):
    cols=max(len(r) for r in rows)
    img=Image.new('RGB',(cols*cw, len(rows)*(ch+28)),(30,30,34))
    dr=ImageDraw.Draw(img)
    for ri,row in enumerate(rows):
        for ci,(lab,path) in enumerate(row):
            x,y=ci*cw,ri*(ch+28)
            dr.text((x+6,y+6),lab,fill=(255,255,120))
            if path and os.path.exists(path):
                im=Image.open(path).convert('RGB'); im.thumbnail((cw,ch))
                img.paste(im,(x+(cw-im.width)//2,y+28+(ch-im.height)//2))
    img.save(f'sheets/{name}'); print(name,img.size)
R='renders/'
sheet('folha_v30_bracos_v2.png',[
 [('V30 f080 PARCIAL','v30_f080.png'),('V30 f083 PARCIAL','v30_f083.png'),
  ('O1 base f080close',R+'O1base_f080close.png'),('OH refinado clip0 f080close',R+'OH_f080close.png'),
  ('OJ refinado clip0 f080close',R+'OJ_f080close.png')],
 [('O1 base front',R+'O1base_front.png'),('OH front',R+'OH_front.png'),
  ('OJ front',R+'OJ_front.png'),('OH gripclose',R+'OH_gripclose.png'),
  ('OJ gripclose',R+'OJ_gripclose.png')],
])
sheet('folha_variantes_bracos_v2.png',[
 [(t+' front',R+t+'_front.png') for t in ['O1base','OHporte','OJporte','OH','OJ']],
 [(t+' quarter',R+t+'_quarter.png') for t in ['O1base','OHporte','OJporte','OH','OJ']],
 [(t+' profile',R+t+'_profile.png') for t in ['O1base','OHporte','OJporte','OH','OJ']],
 [(t+' gripclose',R+t+'_gripclose.png') for t in ['O1base','OHporte','OJporte','OH','OJ']],
])
sheet('folha_diag_bracos_v2.png',[
 [('OH normativo front',R+'OH_front.png'),('OH DIAG body010 oculto NAO normativo',R+'OHdiag_front.png'),
  ('OJ normativo front',R+'OJ_front.png'),('OJ DIAG body010 oculto NAO normativo',R+'OJdiag_front.png')],
 [('OH normativo gripclose',R+'OH_gripclose.png'),('OH DIAG gripclose NAO normativo',R+'OHdiag_gripclose.png'),
  ('OJ normativo gripclose',R+'OJ_gripclose.png'),('OJ DIAG gripclose NAO normativo',R+'OJdiag_gripclose.png')],
 [('V30 f083 PARCIAL','v30_f083.png'),('OH refinado clip0 f080close',R+'OH_f080close.png'),
  ('OJ refinado clip0 f080close',R+'OJ_f080close.png'),('OJ DIAG f080close NAO normativo',R+'OJdiag_f080close.png')],
])
