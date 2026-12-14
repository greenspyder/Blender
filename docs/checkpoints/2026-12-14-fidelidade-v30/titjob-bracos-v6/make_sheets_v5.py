from PIL import Image, ImageDraw
import os
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
os.makedirs('sheets',exist_ok=True)
def sheet(name,rows,cw=360,ch=480):
    cols=max(len(r) for r in rows)
    img=Image.new('RGB',(cols*cw,len(rows)*(ch+28)+24),(30,30,34)); dr=ImageDraw.Draw(img)
    for ri,row in enumerate(rows):
        for ci,(lab,path) in enumerate(row):
            x,y=ci*cw,ri*(ch+28); dr.text((x+6,y+6),lab,fill=(255,255,120))
            if path and os.path.exists(path):
                im=Image.open(path).convert('RGB'); im.thumbnail((cw,ch))
                img.paste(im,(x+(cw-im.width)//2,y+28+(ch-im.height)//2))
    dr.text((6,len(rows)*(ch+28)+6),CLAUSE,fill=(255,255,255))
    img.save(f'sheets/{name}'); print(name,img.size)
R='renders/'
sheet('folha_v30_bracos_v5.png',[
 [('V30 f080 PARCIAL','v30_f080.png'),('V30 f083 PARCIAL','v30_f083.png'),
  ('OH v3 garra f080close',R+'OHv3_f080close.png'),('OH v4 alta f080close',R+'OHv4_f080close.png'),
  ('OH v5 palma f080close',R+'OHv5_f080close.png'),('OJ v5 palma f080close',R+'OJv5_f080close.png')],
 [('OH v3 front',R+'OHv3_front.png'),('OH v4 alta front',R+'OHv4_front.png'),
  ('OH v5 front',R+'OHv5_front.png'),('OJ v5 front',R+'OJv5_front.png'),
  ('OH v5b front',R+'OHv5b_front.png'),('OJ v5b front',R+'OJv5b_front.png')],
 [('OH v3 gripclose',R+'OHv3_gripclose.png'),('OH v4 alta gripclose',R+'OHv4_gripclose.png'),
  ('OH v5 gripclose',R+'OHv5_gripclose.png'),('OJ v5 gripclose',R+'OJv5_gripclose.png'),
  ('OH v5b gripclose',R+'OHv5b_gripclose.png'),('OJ v5b gripclose',R+'OJv5b_gripclose.png')],
])
sheet('folha_variantes_bracos_v5.png',[
 [(t+' front',R+t+'_front.png') for t in ['OHv5','OJv5','OHv5b','OJv5b']],
 [(t+' quarter',R+t+'_quarter.png') for t in ['OHv5','OJv5','OHv5b','OJv5b']],
 [(t+' profile',R+t+'_profile.png') for t in ['OHv5','OJv5','OHv5b','OJv5b']],
 [(t+' gripclose',R+t+'_gripclose.png') for t in ['OHv5','OJv5','OHv5b','OJv5b']],
])
sheet('folha_diag_bracos_v5.png',[
 [('OHv5 normativo front',R+'OHv5_front.png'),('OHv5 DIAG body010 oculto NAO normativo',R+'OHv5diag_front.png'),
  ('OHv5b normativo front',R+'OHv5b_front.png'),('OHv5b DIAG body010 oculto NAO normativo',R+'OHv5bdiag_front.png')],
 [('OHv5 normativo gripclose',R+'OHv5_gripclose.png'),('OHv5 DIAG gripclose NAO normativo',R+'OHv5diag_gripclose.png'),
  ('OHv5b normativo gripclose',R+'OHv5b_gripclose.png'),('OHv5b DIAG gripclose NAO normativo',R+'OHv5bdiag_gripclose.png')],
 [('V30 f083 PARCIAL','v30_f083.png'),('OHv5 f080close',R+'OHv5_f080close.png'),
  ('OHv5b f080close',R+'OHv5b_f080close.png'),('OJv5 DIAG f080close NAO normativo',R+'OJv5diag_f080close.png')],
])
