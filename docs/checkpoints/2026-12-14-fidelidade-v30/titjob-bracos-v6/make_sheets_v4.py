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
sheet('folha_v30_bracos_v4.png',[
 [('V30 f080 PARCIAL','v30_f080.png'),('V30 f083 PARCIAL','v30_f083.png'),
  ('OH v3 f080close',R+'OHv3_f080close.png'),('OH v4 alta f080close',R+'OHv4_f080close.png'),
  ('OH v4b baixa f080close',R+'OHv4b_f080close.png')],
 [('OH v3 front',R+'OHv3_front.png'),('OH v4 alta front',R+'OHv4_front.png'),
  ('OJ v4 alta front',R+'OJv4_front.png'),('OH v4b baixa front',R+'OHv4b_front.png'),
  ('OJ v4b baixa front',R+'OJv4b_front.png')],
 [('OH v3 gripclose',R+'OHv3_gripclose.png'),('OH v4 alta gripclose',R+'OHv4_gripclose.png'),
  ('OJ v4 alta gripclose',R+'OJv4_gripclose.png'),('OH v4b gripclose',R+'OHv4b_gripclose.png'),
  ('OJ v4b gripclose',R+'OJv4b_gripclose.png')],
])
sheet('folha_variantes_bracos_v4.png',[
 [(t+' front',R+t+'_front.png') for t in ['OHv4','OJv4','OHv4b','OJv4b']],
 [(t+' quarter',R+t+'_quarter.png') for t in ['OHv4','OJv4','OHv4b','OJv4b']],
 [(t+' profile',R+t+'_profile.png') for t in ['OHv4','OJv4','OHv4b','OJv4b']],
 [(t+' gripclose',R+t+'_gripclose.png') for t in ['OHv4','OJv4','OHv4b','OJv4b']],
])
sheet('folha_diag_bracos_v4.png',[
 [('OHv4 normativo front',R+'OHv4_front.png'),('OHv4 DIAG body010 oculto NAO normativo',R+'OHv4diag_front.png'),
  ('OHv4b normativo front',R+'OHv4b_front.png'),('OHv4b DIAG body010 oculto NAO normativo',R+'OHv4bdiag_front.png')],
 [('OHv4 normativo gripclose',R+'OHv4_gripclose.png'),('OHv4 DIAG gripclose NAO normativo',R+'OHv4diag_gripclose.png'),
  ('OHv4b normativo gripclose',R+'OHv4b_gripclose.png'),('OHv4b DIAG gripclose NAO normativo',R+'OHv4bdiag_gripclose.png')],
 [('V30 f083 PARCIAL','v30_f083.png'),('OHv4 f080close',R+'OHv4_f080close.png'),
  ('OHv4b f080close',R+'OHv4b_f080close.png'),('OJv4b DIAG f080close NAO normativo',R+'OJv4bdiag_f080close.png')],
])
