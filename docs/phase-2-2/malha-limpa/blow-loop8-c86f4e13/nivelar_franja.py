import struct,json,sys
# Nivelar borda da franja (loop8): perfil medido no GLB c86f4e13
# centro 1,727, +-0,04 em 1,691 (pontas) = arco/zigue-zague com
# entalhe. Desce o centro p/ borda reta ~1,698, fade no topo.
p=sys.argv[1]; alvo=float(sys.argv[2]) if len(sys.argv)>2 else 1.698
d=bytearray(open(p,'rb').read()); ln=struct.unpack('<I',d[12:16])[0]; g=json.loads(d[20:20+ln]); boff=20+ln+8
def acc(i):
    a=g['accessors'][i]; bv=g['bufferViews'][a['bufferView']]
    return boff+bv.get('byteOffset',0)+a.get('byteOffset',0),a['count']
pr=g['meshes'][5]['primitives'][0]; po,n=acc(pr['attributes']['POSITION']); c=0
for k in range(n):
    x,y,z=struct.unpack_from('<3f',d,po+12*k); ax=abs(x)
    if z>0.09 and ax<0.060 and 1.66<y<1.90:
        perfil=1.727-22.0*ax*ax
        drop=max(0.0,perfil-alvo)
        fx=1.0-max(0.0,min(1.0,(ax-0.040)/0.020)); fx=fx*fx*(3-2*fx)
        fy=1.0-max(0.0,min(1.0,(y-1.74)/0.12))
        f=fx*fy
        if f>0 and drop>0:
            struct.pack_into('<3f',d,po+12*k,x,y-drop*f,z+0.004*f); c+=1
open(p,'wb').write(d); print('nivelados',c,'alvo',alvo)
