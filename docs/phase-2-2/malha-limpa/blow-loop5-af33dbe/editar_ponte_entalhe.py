import struct,json,sys
# Ponte do entalhe de testa (loop5): aplicar DEPOIS de
# blow-loop4-689ba02/editar_franja_fonte.py 1.695 sobre o GLB de 689ba02.
# Desce suave os verts do topo lateral da franja (0,055<|x|<0,100,
# y>1,72, z>0,05) fechando o vao de pele entre franja e massa lateral,
# sem cobrir o olho. Reproduz o GLB commitado byte a byte.
p=sys.argv[1]
d=bytearray(open(p,'rb').read()); ln=struct.unpack('<I',d[12:16])[0]; g=json.loads(d[20:20+ln])
boff=20+ln+8
def acc_off(i):
    a=g['accessors'][i]; bv=g['bufferViews'][a['bufferView']]
    return boff+bv.get('byteOffset',0)+a.get('byteOffset',0), a['count']
pr=g['meshes'][5]['primitives'][0]; po,n=acc_off(pr['attributes']['POSITION']); c=0
for k in range(n):
    x,y,z=struct.unpack_from('<3f',d,po+12*k); ax=abs(x)
    if z>0.05 and 0.055<ax<0.100 and y>1.72:
        fx=min(1.0,(ax-0.055)/0.025)*(1.0-max(0.0,min(1.0,(ax-0.085)/0.015)))
        fy=1.0-max(0.0,min(1.0,(y-1.80)/0.06))
        f=fx*fy
        struct.pack_into('<3f',d,po+12*k,x,y-0.028*f,z+0.006*f); c+=1
open(p,'wb').write(d); print('ponte',c)
