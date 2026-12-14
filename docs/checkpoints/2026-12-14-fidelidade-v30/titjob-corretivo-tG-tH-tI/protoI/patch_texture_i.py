"""Patch cap I2: gradiente um pouco mais presente que I1 (I1 leu difuso
demais no render), ainda sem anel duro; fade p/ pele nas bordas u p/ o
CLAMP nao borrar rosa nas coxas (UV u>1)."""
from glblib import *
import numpy as np
from PIL import Image
def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
W=1024; yy,xx=np.mgrid[0:W,0:W].astype(float)
skin=np.array([0.851,0.705,0.581]); img=np.tile(skin,(W,W,1))
for cu in (0.0585,0.9415):
    dx=(xx/W-cu)*1000.0; dy=(yy/W-0.7157)*668.0
    r=np.sqrt(dx**2+dy**2)
    wa=0.92*(1-ss(15.0,21.0,r))
    areola=np.array([0.920,0.570,0.565])*(1-0.05*ss(0,21,r))[...,None]
    img=img*(1-wa[...,None])+areola*wa[...,None]
    wn=0.95*(1-ss(5.0,9.5,r))
    nipc=np.array([0.870,0.400,0.450])*(1-0.10*(1-ss(0,9.5,r)))[...,None]
    img=img*(1-wn[...,None])+nipc*wn[...,None]
    sh=np.exp(-(((dx-1.0)/7.0)**2+((dy-6.5)/4.5)**2))*(1-ss(8,14,r))
    img=np.clip(img-0.05*sh[...,None],0,1)
    hl=np.exp(-(((dx+3.0)/4.2)**2+((dy+3.8)/3.2)**2))
    img=np.clip(img+0.09*hl[...,None]*np.array([1.0,0.88,0.88])[None,None,:],0,1)
    mot=0.012*np.sin(dx*0.55+dy*0.31)*np.sin(dy*0.47-dx*0.22)*(1-ss(14,22,r))
    img=np.clip(img+mot[...,None],0,1)
# bordas u/v = pele pura (CLAMP smear vira pele)
edge=ss(0.0,0.018,xx/W)*(1-ss(0.982,1.0,xx/W))*ss(0.0,0.018,yy/W)*(1-ss(0.982,1.0,yy/W))
img=img*edge[...,None]+skin[None,None,:]*(1-edge[...,None])
Image.fromarray((np.clip(img,0,1)*255).astype(np.uint8)).save('skin_areola_I.png')
js,binb=load_glb('proj/cage.glb')
png=open('skin_areola_I.png','rb').read()
while len(binb)%4: binb.append(0)
off=len(binb); binb.extend(png)
js['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(png)})
for im in js['images']:
    if im.get('name')=='skin_areola_I':
        im['bufferView']=len(js['bufferViews'])-1; print('imagem substituida',im)
mat=[m for m in js['materials'] if m.get('name')=='skin.001_I_areola'][0]
tex=js['textures'][mat['pbrMetallicRoughness']['baseColorTexture']['index']]
js['samplers'][tex['sampler']].update({'wrapS':33071,'wrapT':33071})
print('sampler clamp',js['samplers'][tex['sampler']])
save_glb('proj/cage.glb',js,binb)
print('saved cage I patch textura')
