import struct,json,sys,math
p=sys.argv[1]; edge=float(sys.argv[2]) if len(sys.argv)>2 else 1.688
d=bytearray(open(p,'rb').read()); ln=struct.unpack('<I',d[12:16])[0]; g=json.loads(d[20:20+ln])
off=20+ln; bln=struct.unpack('<I',d[off:off+4])[0]; boff=off+8
skin=g['skins'][0]
spine006=[i for i,j in enumerate(skin['joints']) if g['nodes'][j].get('name')=='DEF-spine.006'][0]
print("spine006 joint idx",spine006)
def acc_off(i):
    a=g['accessors'][i]; bv=g['bufferViews'][a['bufferView']]
    return boff+bv.get('byteOffset',0)+a.get('byteOffset',0), a['count']
pr=g['meshes'][5]['primitives'][0]
po,n=acc_off(pr['attributes']['POSITION']); jo,_=acc_off(pr['attributes']['JOINTS_0']); wo,_=acc_off(pr['attributes']['WEIGHTS_0'])
changed=0; reweighted=0
for k in range(n):
    x,y,z=struct.unpack_from('<3f',d,po+12*k)
    if z>0.09 and y>1.60 and abs(x)<0.08:
        # franja na fonte: peso so na cabeca (sem mancha de sobrancelha/palpebra)
        struct.pack_into('<4H',d,jo+8*k,spine006,0,0,0)
        struct.pack_into('<4f',d,wo+16*k,1.0,0.0,0.0,0.0)
        reweighted+=1
        if y>=1.64 and abs(x)<0.075:
            f=1.0-max(0.0,min(1.0,(abs(x)-0.055)/0.020))
            f=f*f*(3-2*f)
            drop=(1.751-edge)*(1.0-max(0.0,min(1.0,(y-1.72)/0.13)))
            y2=y-drop*f; z2=z+0.008*f
            struct.pack_into('<3f',d,po+12*k,x,y2,z2); changed+=1
# accessor min/max update
a=g['accessors'][pr['attributes']['POSITION']]
ys=[struct.unpack_from('<f',d,po+12*k+4)[0] for k in range(n)]
a['min'][1]=min(ys); a['max'][1]=max(ys)
js=json.dumps(g,separators=(',',':')).encode(); js+=b' ' * ((4-len(js)%4)%4)
out=bytearray(); out+=b'glTF'+struct.pack('<II',2,12+8+len(js)+8+bln)
out+=struct.pack('<I',len(js))+b'JSON'+js
out+=struct.pack('<I',bln)+b'BIN\x00'+d[boff:boff+bln]
open(p,'wb').write(out)
print("reweighted",reweighted,"lowered",changed,"edge",edge)
