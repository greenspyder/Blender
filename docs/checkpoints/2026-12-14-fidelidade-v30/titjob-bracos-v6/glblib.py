import json, struct, numpy as np, copy

DT={5120:np.int8,5121:np.uint8,5122:np.int16,5123:np.uint16,5125:np.uint32,5126:np.float32}
NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}

def load_glb(path):
    data=open(path,'rb').read()
    assert data[:4]==b'glTF'
    ln=struct.unpack('<I',data[12:16])[0]
    js=json.loads(data[20:20+ln])
    off=20+ln
    bln=struct.unpack('<I',data[off:off+4])[0]
    binbuf=bytearray(data[off+8:off+8+bln])
    return js,binbuf

def acc_data(js,binbuf,ai):
    a=js['accessors'][ai]
    if 'bufferView' not in a:
        dt=DT[a['componentType']]; n=NC[a['type']]
        arr=np.zeros((a['count'],n),dtype=np.float64 if dt==np.float32 else dt)
        if 'sparse' in a:
            sp=a['sparse']
            ibv=js['bufferViews'][sp['indices']['bufferView']]
            idt=DT[sp['indices']['componentType']]
            idx=np.frombuffer(bytes(binbuf),dtype=idt,count=sp['count'],
                offset=ibv.get('byteOffset',0)+sp['indices'].get('byteOffset',0))
            vbv=js['bufferViews'][sp['values']['bufferView']]
            vals=np.frombuffer(bytes(binbuf),dtype=dt,count=sp['count']*n,
                offset=vbv.get('byteOffset',0)+sp['values'].get('byteOffset',0)).reshape(sp['count'],n)
            arr[idx]=vals
        return arr
    bv=js['bufferViews'][a['bufferView']]
    dt=DT[a['componentType']]; n=NC[a['type']]
    stride=bv.get('byteStride')
    start=bv.get('byteOffset',0)+a.get('byteOffset',0)
    if stride and stride!=np.dtype(dt).itemsize*n:
        raw=np.frombuffer(bytes(binbuf),dtype=np.uint8)
        idx=start+np.arange(a['count'])[:,None]*stride+np.arange(np.dtype(dt).itemsize*n)[None,:]
        arr=raw[idx].copy().view(dt).reshape(a['count'],n)
    else:
        arr=np.frombuffer(bytes(binbuf),dtype=dt,count=a['count']*n,offset=start).reshape(a['count'],n).copy()
    if a.get('normalized'):
        arr=arr.astype(np.float64)/np.iinfo(dt).max
    return arr

def append_accessor(js,binbuf,arr,atype='VEC3',normalized=False):
    arr=np.ascontiguousarray(arr)
    while len(binbuf)%4: binbuf.append(0)
    off=len(binbuf); raw=arr.tobytes(); binbuf.extend(raw)
    ct={np.dtype('float32'):5126,np.dtype('uint16'):5123,np.dtype('uint32'):5125,np.dtype('uint8'):5121}[arr.dtype]
    js['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(raw)})
    acc={'bufferView':len(js['bufferViews'])-1,'componentType':ct,'count':arr.shape[0],'type':atype}
    if normalized: acc['normalized']=True
    if atype in ('VEC3','SCALAR') and arr.dtype==np.float32:
        acc['min']=arr.min(axis=0).tolist() if arr.ndim>1 else [float(arr.min())]
        acc['max']=arr.max(axis=0).tolist() if arr.ndim>1 else [float(arr.max())]
    js['accessors'].append(acc)
    return len(js['accessors'])-1

def save_glb(path,js,binbuf):
    js=copy.deepcopy(js)
    js['buffers'][0]['byteLength']=len(binbuf)
    jraw=json.dumps(js).encode()
    while len(jraw)%4: jraw+=b' '
    braw=bytes(binbuf)
    while len(braw)%4: braw+=b'\x00'
    total=12+8+len(jraw)+8+len(braw)
    with open(path,'wb') as f:
        f.write(b'glTF'+struct.pack('<II',2,total))
        f.write(struct.pack('<I',len(jraw))+b'JSON'+jraw)
        f.write(struct.pack('<I',len(braw))+b'BIN\x00'+braw)

def quat_mat(q):
    x,y,z,w=q; n=np.sqrt(x*x+y*y+z*z+w*w); x,y,z,w=x/n,y/n,z/n,w/n
    return np.array([
      [1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],
      [2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],
      [2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])

def trs_mat(t,q,s):
    M=np.eye(4); M[:3,:3]=quat_mat(q)*np.array(s)[None,:]; M[:3,3]=t; return M

class Cage:
    def __init__(self,path):
        self.js,self.bin=load_glb(path)
        self.nodes=self.js['nodes']
        self.name2node={n.get('name'):i for i,n in enumerate(self.nodes)}
        self.parent={}
        for i,n in enumerate(self.nodes):
            for c in n.get('children',[]): self.parent[c]=i
        skin=self.js['skins'][0]
        self.joints=skin['joints']
        self.joint_names=[self.nodes[j].get('name') for j in self.joints]
        ibm=acc_data(self.js,self.bin,skin['inverseBindMatrices']).astype(np.float64)
        self.ibm=ibm.reshape(-1,4,4).transpose(0,2,1)  # column-major -> row
    def global_mats(self,pose_dict=None):
        # local from node rest, overridden by dict {name:{pos,rot,scale}}
        local=[]
        for n in self.nodes:
            t=n.get('translation',[0,0,0]); q=n.get('rotation',[0,0,0,1]); s=n.get('scale',[1,1,1])
            if pose_dict and n.get('name') in pose_dict:
                e=pose_dict[n['name']]; t=e['pos']; q=e['rot']; s=e['scale']
            if 'matrix' in n and not (pose_dict and n.get('name') in pose_dict):
                M=np.array(n['matrix'],dtype=np.float64).reshape(4,4).T
            else:
                M=trs_mat(np.array(t,float),np.array(q,float),np.array(s,float))
            local.append(M)
        glob=[None]*len(self.nodes)
        def rec(i):
            if glob[i] is not None: return glob[i]
            p=self.parent.get(i)
            glob[i]=local[i] if p is None else rec(p)@local[i]
            return glob[i]
        for i in range(len(self.nodes)): rec(i)
        return glob
    def skin_mats(self,pose_dict):
        glob=self.global_mats(pose_dict)
        return np.stack([glob[j]@self.ibm[k] for k,j in enumerate(self.joints)])
    def meshes(self):
        out=[]
        for ni,n in enumerate(self.nodes):
            if 'mesh' not in n: continue
            m=self.js['meshes'][n['mesh']]
            for pi,prim in enumerate(m['primitives']):
                out.append((ni,n.get('name'),pi,prim,m))
        return out
    def prim_arrays(self,prim):
        pos=acc_data(self.js,self.bin,prim['attributes']['POSITION']).astype(np.float64)
        idx=acc_data(self.js,self.bin,prim['indices']).reshape(-1).astype(np.int64) if 'indices' in prim else np.arange(len(pos))
        joints=acc_data(self.js,self.bin,prim['attributes']['JOINTS_0']).astype(np.int64) if 'JOINTS_0' in prim['attributes'] else None
        weights=acc_data(self.js,self.bin,prim['attributes']['WEIGHTS_0']).astype(np.float64) if 'WEIGHTS_0' in prim['attributes'] else None
        return pos,idx,joints,weights
    def posed(self,prim,skin_mats,morph_weights=None):
        pos,idx,joints,weights=self.prim_arrays(prim)
        p=pos.copy()
        if morph_weights and 'targets' in prim:
            names=prim.get('extras',{}).get('targetNames') or []
            # targetNames may live on mesh extras; caller passes names via prim['_names']
            names=prim.get('_names',names)
            for ti,t in enumerate(prim['targets']):
                w=morph_weights.get(names[ti],0.0) if ti<len(names) else 0.0
                if w and 'POSITION' in t:
                    p=p+w*acc_data(self.js,self.bin,t['POSITION']).astype(np.float64)
        if joints is None: return p
        # LBS
        M=skin_mats[joints]  # N,4,4,4
        ph=np.concatenate([p,np.ones((len(p),1))],axis=1)
        out=np.einsum('nk,nkij,nj->ni',weights,M,ph)[:,:3]
        return out
    def delta_to_rest(self,prim,skin_mats,posed_delta):
        # posed_delta approx sum w_k R_k delta_rest -> solve per-vertex 3x3
        pos,idx,joints,weights=self.prim_arrays(prim)
        A=np.einsum('nk,nkij->nij',weights,skin_mats[joints][:,:,:3,:3])
        return np.linalg.solve(A,posed_delta[:,:,None])[:,:,0]
