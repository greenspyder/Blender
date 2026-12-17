import struct,json,sys
import numpy as np
p=sys.argv[1]
d=bytearray(open(p,'rb').read()); ln=struct.unpack('<I',d[12:16])[0]; g=json.loads(d[20:20+ln]); off=20+ln
bln=struct.unpack('<I',d[off:off+4])[0]; bin_off=off+8
def acc_view(i):
 a=g['accessors'][i]; bv=g['bufferViews'][a['bufferView']]
 return np.frombuffer(d,dtype='f4',count=a['count']*3,offset=bin_off+bv.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,3)
def transf(pos):
 pos=pos.astype(np.float64).copy()
 t=np.clip((0.92-pos[:,1])/0.11,0,1); s=t*t*(3-2*t)
 pos[:,0]*=(1-0.65*s); pos[:,2]+=0.035*s; pos[:,1]+=0.025*s
 return pos
for node in g['nodes']:
 if 'mesh' not in node: continue
 for prim in g['meshes'][node['mesh']]['primitives']:
  mat=g['materials'][prim['material']].get('name','') if 'material' in prim else ''
  if 'patch' not in mat: continue
  base=acc_view(prim['attributes']['POSITION']); orig=base.copy().astype(np.float64)
  new=transf(orig); base[:]=new.astype('f4')
  for tgt in prim.get('targets',[]):
   delta=acc_view(tgt['POSITION']); open_new=transf(orig+delta.astype(np.float64))
   delta[:]=(open_new-new).astype('f4')
  print('patch edited',len(orig),'x max',np.abs(new[:,0]).max(),'y min',new[:,1].min())
open(p,'wb').write(d)
