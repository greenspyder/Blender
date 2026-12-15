"""Folhas v22: controles AY/AZ/BA BB/BC/BD BE/BF/BG x orientacao
BH/BI/BJ, opcoes rotuladas separadas sem candidata presumida.
Principal V30 f080/f083 lado a lado + frontal afastada corpo
inteiro/f080close/perfil sem roupa verdade (body_010* oculto
excecao rotulada); variantes frontal/3-4/perfil; diag gripclose.
V30 PARCIAL."""
from PIL import Image, ImageDraw
import os
os.makedirs('sheets', exist_ok=True)
BG=(24,24,28); FG=(240,240,240); AC=(255,210,90)
def sheet(name,rows,cell_w=300):
    imgs=[]
    for label,cells in rows:
        row=[]
        for clabel,p in cells:
            im=Image.open(p).convert('RGB')
            h=int(im.height*cell_w/im.width)
            row.append((clabel,im.resize((cell_w,h))))
        imgs.append((label,row))
    W=cell_w*max(len(r) for _l,r in imgs)
    H=sum(max(i.height for _c,i in r)+48 for _l,r in imgs)
    out=Image.new('RGB',(W,H),BG); dr=ImageDraw.Draw(out); y=0
    for label,row in imgs:
        dr.text((8,y+6),label,fill=FG); y+=28
        rh=max(i.height for _c,i in row)
        for j,(clabel,im) in enumerate(row):
            dr.text((j*cell_w+8,y+4),clabel,fill=AC)
            out.paste(im,(j*cell_w,y+20))
        y+=rh+20
    out.save(f'sheets/{name}'); print(name,out.size)
L={'AY':'AY controle v21 prop','AZ':'AZ controle v21 comb backL0,30',
 'BA':'BA controle v21 comb backL0,45','BB':'BB controle v21 dedos+juntaY',
 'BC':'BC controle v21 dedos+juntaY','BD':'BD controle v21 dedos+juntaY',
 'BE':'BE controle v21 palma+empilhada','BF':'BF controle v21 palma+empilhada',
 'BG':'BG controle v21 palma+empilhada',
 'BH':'BH BE+back+0,20/back_r0,65','BI':'BI BF+back+0,20/back_r0,65',
 'BJ':'BJ BG+back+0,20/back_r0,65'}
def R(v,view): return (L[v]+' '+view,f'renders/OP{v}_{view}.png')
sheet('folha_principal_v22_orientacao_dorso_v30.png',[
 ('V30 f080/f083 mesma pose titjob (equivalencia PARCIAL: video com mangas/peitos maiores; jogo SEM ROUPA verdade, body_010 oculto excecao rotulada) | frontal afastada BE controle x BH orientacao',
  [('V30 f080','v30_f080.png'),('V30 f083','v30_f083.png'),R('BE','front'),R('BH','front')]),
 ('frontal afastada BF/BI backL0,30 | BG/BJ backL0,45 (dose sobre cada base, opcoes separadas)',
  [R('BF','front'),R('BI','front'),R('BG','front'),R('BJ','front')]),
 ('f080close BE controle x BH orientacao | BF x BI (dorso plano amplo p/ camera le?)',
  [R('BE','f080close'),R('BH','f080close'),R('BF','f080close'),R('BI','f080close')]),
 ('f080close BG x BJ | perfil BH (dobra cotovelo/punho) | perfil BE controle',
  [R('BG','f080close'),R('BJ','f080close'),R('BH','profile'),R('BE','profile')]),
],cell_w=300)
ALL=['AY','AZ','BA','BB','BC','BD','BE','BF','BG','BH','BI','BJ']
sheet('folha_variantes_v22_bracos.png',[
 ('frontal afastada controles AY-BG x BH/BI/BJ orientacao (sem roupa verdade, body_010 oculto)',
  [R(v,'front') for v in ALL]),
 ('3/4 controles x BH/BI/BJ',[R(v,'quarter') for v in ALL]),
 ('perfil controles x BH/BI/BJ (dobra cotovelo/punho)',[R(v,'profile') for v in ALL]),
],cell_w=200)
sheet('folha_diag_v22_grip.png',[
 ('gripclose BE x BH (grip dele contato e 0.2; mao dela ligada ao braco)',
  [R('BE','gripclose'),R('BH','gripclose')]),
 ('gripclose BF x BI | BG x BJ',
  [R('BF','gripclose'),R('BI','gripclose'),R('BG','gripclose'),R('BJ','gripclose')]),
],cell_w=300)
