#!/usr/bin/env python3
import json, hashlib
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont
HERE=Path(__file__).resolve().parent; R=HERE/'renders'
V30D=Path.home()/'workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main'
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
POSES=['base','ride','blow','amazon','ass','boner','cum','titjob']
V30={'base':(None,'SEM equivalente direto'),'ride':('f_020.png','aprox ato2; enquadramento diferente'),
'blow':('f_040.png','close rosto ato3 aprox; barriga sem equiv.'),'amazon':('f_077.png','aprox ato4 traseiro; enquadramento diferente'),
'ass':('f_077.png','aprox f077; close sem mesmo enquadramento'),'boner':('f_020.png','SEM equivalente direto (ato2 so ref.)'),
'cum':(None,'SEM equivalente direto'),'titjob':('f_083.png','PARCIAL FORTE f083 close torso')}
def font(sz,bold=False):
    try: return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if bold else ''}.ttf",sz)
    except Exception: return ImageFont.load_default()
FB,F=font(20,True),font(16)
def thumb(p,w=360,h=480):
    im=Image.open(p).convert('RGB'); im.thumbnail((w,h))
    out=Image.new('RGB',(w,h),(40,40,46)); out.paste(im,((w-im.width)//2,(h-im.height)//2)); return out
def sheet(rows,title,out_name,col_w=360,col_h=480):
    ncols=max(len(r[1]) for r in rows); W=ncols*col_w+10; H=78+len(rows)*(col_h+30)
    img=Image.new('RGB',(W,H),'white'); dr=ImageDraw.Draw(img)
    dr.text((10,8),title,font=FB,fill='black')
    sz=20
    while sz>8 and dr.textlength(CLAUSE,font=font(sz))>W-20: sz-=1
    dr.text((10,38),CLAUSE,font=font(sz),fill='darkred')
    y=78
    for label,cells in rows:
        dr.text((10,y+4),label,font=F,fill='black')
        for i,(cap,p) in enumerate(cells):
            x=5+i*col_w
            if p and Path(p).exists(): img.paste(thumb(p,col_w-6,col_h),(x,y+28))
            else:
                dr.rectangle([x,y+28,x+col_w-6,y+28+col_h],fill=(60,60,66))
                dr.text((x+12,y+28+col_h//2),'SEM EQUIVALENTE\nDIRETO V30' if cap.startswith('V30') else 'SEM RENDER\n(nesta variante)',font=FB,fill='white')
            dr.text((x+4,y+28+col_h-24),cap,font=F,fill='yellow')
        y+=col_h+30
    out=HERE/'sheets'/out_name; out.parent.mkdir(exist_ok=True); img.save(out)
    print(out.name,hashlib.sha256(out.read_bytes()).hexdigest(),out.stat().st_size)
    return out

Z=HERE/'renders'/'zoom'; Z.mkdir(exist_ok=True)
for var in ['xD','xE','yD','yE','diag_xD','diag_xE','diag_yD','diag_yE']:
    for pose in ['base','titjob']:
        p=R/f'{var}_{pose}_belly.png'
        if p.exists():
            im=Image.open(p); w,h=im.size
            im.crop((w//2-180,h//2-160,w//2+180,h//2+200)).resize((720,720),Image.LANCZOS).save(Z/f'zoom_{var}_{pose}_belly.png')
        p=R/f'{var}_{pose}_bellyside.png'
        if p.exists():
            im=Image.open(p); w,h=im.size
            im.crop((w//2-200,h//2-260,w//2+200,h//2+260)).resize((615,800),Image.LANCZOS).save(Z/f'zoom_{var}_{pose}_bellyside.png')

# 1 decisao: xD/xE (v6) x yD/yE (v7) x V30 + DIAG perfil (vale)
rows=[]
for pose,view,fr,note in [('base','belly',None,'base SEM equiv. V30'),
 ('base','belly34',None,'base 3/4 SEM equiv. V30'),
 ('base','front',None,'base frontal SEM equiv. V30'),
 ('base','profile',None,'base perfil normativo SEM equiv. V30'),
 ('titjob','belly','f_083.png','V30 f083 PARCIAL FORTE (umbigo nao visivel)'),
 ('titjob','torso','f_083.png','V30 f083 PARCIAL FORTE'),
 ('titjob','profile','f_083.png','V30 f083 parcial, perfil sem mesmo enquadramento')]:
    rows.append((f'{pose} {view} | {note} | dose yDyE (herd. xDxE) NAO decidida',[
        ('xD v6 medio',R/f'xD_{pose}_{view}.png'),('yD v7 medio',R/f'yD_{pose}_{view}.png'),
        ('xE v6 forte',R/f'xE_{pose}_{view}.png'),('yE v7 forte',R/f'yE_{pose}_{view}.png'),
        (f'V30 {fr or ""}',(V30D/fr) if fr else None)]))
rows.append(('DIAG body_010 oculto (NAO normativo, D2 pendente) base perfil - vale sob o peito',[
    ('DIAG xD perfil',R/'diag_xD_base_profile.png'),('DIAG yD perfil',R/'diag_yD_base_profile.png'),
    ('DIAG xE perfil',R/'diag_xE_base_profile.png'),('DIAG yE perfil',R/'diag_yE_base_profile.png'),
    ('V30 ',None)]))
rows.append(('DIAG body_010 oculto (NAO normativo) base bellyside - vale/contorno',[
    ('DIAG xD bellyside',R/'diag_xD_base_bellyside.png'),('DIAG yD bellyside',R/'diag_yD_base_bellyside.png'),
    ('DIAG xE bellyside',R/'diag_xE_base_bellyside.png'),('DIAG yE bellyside',R/'diag_yE_base_bellyside.png'),
    ('V30 ',None)]))
rows.append(('DIAG body_010 oculto (NAO normativo) titjob perfil/belly - vale',[
    ('DIAG xD titjob perfil',R/'diag_xD_titjob_profile.png'),('DIAG yD titjob perfil',R/'diag_yD_titjob_profile.png'),
    ('DIAG xE titjob belly',R/'diag_xE_titjob_belly.png'),('DIAG yE titjob belly',R/'diag_yE_titjob_belly.png'),
    ('V30 f_083.png',V30D/'f_083.png')]))
sheet(rows,'BARRIGA/UMBIGO v7: arco vale/cintura + circulo titjob + yE menor/claro - xD/xE(v6) x yD/yE(v7) x V30 - 0.0.10, NAO 0.1','folha_decisao_v7.png')

# 2 zoom umbigo/pontinho
rows=[]
for pose,note in [('base','SEM equiv. V30'),('titjob','V30 f083 parcial; umbigo nao visivel')]:
    rows.append((f'zoom umbigo/pontinho {pose} | {note}',[
        ('xD v6',Z/f'zoom_xD_{pose}_belly.png'),('yD v7',Z/f'zoom_yD_{pose}_belly.png'),
        ('xE v6',Z/f'zoom_xE_{pose}_belly.png'),('yE v7',Z/f'zoom_yE_{pose}_belly.png')]))
sheet(rows,'ZOOM umbigo base+titjob: v6 x v7 (circulo titjob / yE maior-escuro; pontinho fechado)','folha_zoom_umbigo_v7.png',col_w=360,col_h=360)

# 3 base/titjob 3 vistas xD/xE
rows=[]
for pose,fr,eq in [('base',None,'SEM equivalente direto'),('titjob','f_083.png','PARCIAL FORTE f083')]:
    for var in ['yD','yE']:
        rows.append((f'{pose} {var} frontal/perfil/3-4 | V30: {eq}',[
            (f'{var} frontal',R/f'{var}_{pose}_front.png'),(f'{var} perfil',R/f'{var}_{pose}_profile.png'),
            (f'{var} 3/4',R/f'{var}_{pose}_threequarter.png'),(f'{var} belly34',R/f'{var}_{pose}_belly34.png'),
            (f'V30 {fr or ""}',(V30D/fr) if fr else None)]))
sheet(rows,'base/titjob frontal+perfil+3/4 yD/yE(v7) x V30','folha_base_titjob_3vistas_v7.png')

# 4/5 regressao 8 poses
rows=[]
for pose in POSES:
    fr,eq=V30[pose]
    rows.append((f'{pose} frontal yD/yE | V30: {eq}',[
        ('yD frontal',R/f'yD_{pose}_front.png'),('yD close barriga',R/f'yD_{pose}_belly.png'),
        ('yE frontal',R/f'yE_{pose}_front.png'),
        (f'V30 {fr or ""}',(V30D/fr) if fr else None)]))
sheet(rows,'yD/yE frontal + close barriga 8 poses (regressao) x V30','folha_frontal_barriga_8poses_v7.png')
rows=[]
for pose in POSES:
    fr,eq=V30[pose]
    rows.append((f'{pose} perfil normativo (casaco body_010 visivel) yD/yE | V30: {eq}',[
        ('yD perfil',R/f'yD_{pose}_profile.png'),('yD bellyside',R/f'yD_{pose}_bellyside.png'),
        ('yE perfil',R/f'yE_{pose}_profile.png'),
        (f'V30 {fr or ""}',(V30D/fr) if fr else None)]))
sheet(rows,'yD/yE perfil + close barriga lateral 8 poses x V30','folha_perfil_barriga_8poses_v7.png')

def max_local(a,b,box=None):
    ia=np.asarray(Image.open(a).convert('RGB'),dtype=np.float64)/255
    ib=np.asarray(Image.open(b).convert('RGB'),dtype=np.float64)/255
    if box: ia,ib=ia[box[1]:box[3],box[0]:box[2]],ib[box[1]:box[3],box[0]:box[2]]
    d=np.abs(ia-ib).mean(axis=2); h,w=d.shape; bh,bw=24,24
    vals=[d[y:y+bh,x:x+bw].mean() for y in range(0,h-bh+1,bh) for x in range(0,w-bw+1,bw)]
    return round(float(max(vals)),4), round(float(d.mean()),4)
pairs={}
for pose in POSES:
    for view in ['front','profile','belly','bellyside']:
        for a_name,b_name in [('xD','yD'),('xE','yE'),('antes','yD'),('antes','yE')]:
            a,b=R/f'{a_name}_{pose}_{view}.png',R/f'{b_name}_{pose}_{view}.png'
            if a.exists() and b.exists():
                ml,mean=max_local(a,b)
                pairs[f'{a_name}_x_{b_name}_{pose}_{view}']={'max_local':ml,'mean':mean}
                if view=='front':
                    im=Image.open(a); w,h=im.size
                    pairs[f'{a_name}_x_{b_name}_{pose}_front_regiao_peito_topo35']={'max_local':max_local(a,b,(0,0,w,int(h*0.35)))[0]}
for pose in ['base','titjob']:
    for view in ['profile','belly','bellyside','front']:
        for a_name,b_name in [('diag_xD','diag_yD'),('diag_xE','diag_yE')]:
            a,b=R/f'{a_name}_{pose}_{view}.png',R/f'{b_name}_{pose}_{view}.png'
            if a.exists() and b.exists():
                ml,mean=max_local(a,b)
                pairs[f'{a_name}_x_{b_name}_{pose}_{view}']={'max_local':ml,'mean':mean}
out={'clausula':CLAUSE,'gate':0.30,'metodo':'blocos 24x24 max media |diff|/255; mudanca localizada intencional nao e PASS de fidelidade','pares':pairs}
(HERE/'max_local.json').write_text(json.dumps(out,indent=1,ensure_ascii=False))
for k in sorted(pairs):
    if any(s in k for s in ['base_belly','base_profile','titjob_belly','base_front','diag']) and 'topo' not in k:
        print(k,pairs[k])
print('peito topo35:',{k:v for k,v in pairs.items() if 'topo35' in k and ('base' in k or 'titjob' in k)})

# metrica mancha umbigo (xE maior/escuro): pixels escuros no close belly
umb={}
for var in ['xD','yD','xE','yE']:
    for pose in ['base','titjob']:
        pp=R/f'{var}_{pose}_belly.png'
        if not pp.exists(): continue
        im=np.asarray(Image.open(pp).convert('RGB')).astype(float); h,w,_=im.shape
        c=im[h//2-120:h//2+120,w//2-120:w//2+120]; lum=c.mean(2); skin=float(np.median(lum))
        dark=lum<skin-45; ys,xs=np.where(dark)
        umb[f'{var}_{pose}']={'dark_px':int(dark.sum()),'bbox_w':int(xs.max()-xs.min()+1),'bbox_h':int(ys.max()-ys.min()+1),
                              'min_lum':round(float(lum.min()),1),'skin_med':round(skin,1)}
out['umbigo_mancha']=umb
(HERE/'max_local.json').write_text(json.dumps(out,indent=1,ensure_ascii=False))
print('umbigo',umb)
