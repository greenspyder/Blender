import struct,json,re
import numpy as np
DT={5120:'b',5121:'B',5122:'h',5123:'H',5125:'I',5126:'f'}; NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}
class GLB:
 def __init__(self,p):
  self.path=p; d=open(p,'rb').read(); self.raw=d
  ln=struct.unpack('<I',d[12:16])[0]; self.g=json.loads(d[20:20+ln])
  off=20+ln; bln=struct.unpack('<I',d[off:off+4])[0]; self.buf=bytearray(d[off+8:off+8+bln])
  self.new=bytearray()
 def acc(self,i):
  g=self.g; a=g['accessors'][i]
  if 'bufferView' not in a:
   n=NC[a['type']]; return np.zeros((a['count'],n)) if n>1 else np.zeros(a['count'])
  bv=g['bufferViews'][a['bufferView']]; n=NC[a['type']]
  # note: appended data lives in self.new beyond original buf; for reading original only
  src=bytes(self.buf)+bytes(self.new)
  arr=np.frombuffer(src,dtype=np.dtype(DT[a['componentType']]),count=a['count']*n,offset=bv.get('byteOffset',0)+a.get('byteOffset',0))
  return (arr.reshape(a['count'],n) if n>1 else arr).copy()
 def add_accessor(self,arr,comp,typ):
  raw=arr.astype(DT[comp]).tobytes()
  while (len(self.buf)+len(self.new))%4: self.new+=b'\0'
  off=len(self.buf)+len(self.new); self.new+=raw
  self.g['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(raw)})
  a={'bufferView':len(self.g['bufferViews'])-1,'componentType':comp,'count':int(arr.shape[0]),'type':typ}
  if typ=='VEC3' and comp==5126:
   a['min']=arr.min(axis=0).astype(float).tolist(); a['max']=arr.max(axis=0).astype(float).tolist()
  self.g['accessors'].append(a); return len(self.g['accessors'])-1
 def save(self,out):
  full=bytes(self.buf)+bytes(self.new); self.g['buffers'][0]['byteLength']=len(full)
  js=json.dumps(self.g).encode(); js+=b' '*((4-len(js)%4)%4)
  bb=full+b'\0'*((4-len(full)%4)%4)
  data=(b'glTF'+struct.pack('<II',2,12+8+len(js)+8+len(bb))+struct.pack('<I',len(js))+b'JSON'+js+struct.pack('<I',len(bb))+b'BIN\0'+bb)
  open(out,'wb').write(data); return data

def quat_mat(q):
 x,y,z,w=q; n=np.sqrt(x*x+y*y+z*z+w*w); x,y,z,w=x/n,y/n,z/n,w/n
 return np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
def mat_quat(m):
 # rigid
 t=np.trace(m)
 if t>0:
  s=np.sqrt(t+1)*2; w=0.25*s; x=(m[2,1]-m[1,2])/s; y=(m[0,2]-m[2,0])/s; z=(m[1,0]-m[0,1])/s
 elif m[0,0]>m[1,1] and m[0,0]>m[2,2]:
  s=np.sqrt(1+m[0,0]-m[1,1]-m[2,2])*2; w=(m[2,1]-m[1,2])/s; x=0.25*s; y=(m[0,1]+m[1,0])/s; z=(m[0,2]+m[2,0])/s
 elif m[1,1]>m[2,2]:
  s=np.sqrt(1+m[1,1]-m[0,0]-m[2,2])*2; w=(m[0,2]-m[2,0])/s; x=(m[0,1]+m[1,0])/s; y=0.25*s; z=(m[1,2]+m[2,1])/s
 else:
  s=np.sqrt(1+m[2,2]-m[0,0]-m[1,1])*2; w=(m[1,0]-m[0,1])/s; x=(m[0,2]+m[2,0])/s; y=(m[1,2]+m[2,1])/s; z=0.25*s
 q=np.array([x,y,z,w]); return q/np.linalg.norm(q)
def qmul(a,b):
 x1,y1,z1,w1=a; x2,y2,z2,w2=b
 return np.array([w1*x2+x1*w2+y1*z2-z1*y2, w1*y2-x1*z2+y1*w2+z1*x2, w1*z2+x1*y2-y1*x2+z1*w2, w1*w2-x1*x2-y1*y2-z1*z2])
def qinv(q): return np.array([-q[0],-q[1],-q[2],q[3]])/np.dot(q,q)
def qaxis(axis,ang):
 axis=np.asarray(axis,float); axis/=np.linalg.norm(axis)
 return np.array([axis[0]*np.sin(ang/2),axis[1]*np.sin(ang/2),axis[2]*np.sin(ang/2),np.cos(ang/2)])
def qangle(q):
 q=q/np.linalg.norm(q); return 2*np.arccos(np.clip(abs(q[3]),0,1))
def qpow(q,f):
 q=q/np.linalg.norm(q)
 if q[3]<0: q=-q
 ang=2*np.arccos(np.clip(q[3],-1,1))
 if ang<1e-9: return np.array([0,0,0,1.])
 axis=q[:3]/max(np.sin(ang/2),1e-12); return qaxis(axis,ang*f)
def decompose(q,axis):
 axis=np.asarray(axis,float); axis/=np.linalg.norm(axis)
 proj=np.dot(q[:3],axis); tw=2*np.arctan2(proj,q[3]); tw=(tw+np.pi)%(2*np.pi)-np.pi
 qt=qaxis(axis,tw); qs=qmul(q,qinv(qt)); qs/=np.linalg.norm(qs)
 return qs,tw
def rigid_q(m4):
 # orthonormalize columns like GDScript (Basis columns = m[:3,0] etc; numpy m rows?)
 # Godot Basis x,y,z are columns in math convention; our matrices column-vector.
 x=m4[:3,0]/np.linalg.norm(m4[:3,0])
 y=m4[:3,1]-x*np.dot(x,m4[:3,1]); y/=np.linalg.norm(y)
 z=np.cross(x,y)
 return mat_quat(np.column_stack([x,y,z]))

def parse_aux(path):
 txt=open(path).read()
 def rules(name):
  sec=txt.split(name)[1].split(']')[0]
  out=[]
  for line in sec.splitlines():
   if '"prox"' not in line and '"aux"' not in line: continue
   d={}
   for k in ('prox','mid','dist','aux'):
    m=re.search(r'"%s":\s*"([^"]+)"'%k,line)
    if m: d[k]=m.group(1)
   for k in ('rp_base','rd_base','rmid_base','rh_base'):
    m=re.search(r'"%s":\s*Quaternion\(([^)]+)\)'%k,line)
    if m: d[k]=np.array([float(v) for v in m.group(1).split(',')])
   m=re.search(r'"axis":\s*Vector3\(([^)]+)\)',line)
   d['axis']=np.array([float(v) for v in m.group(1).split(',')])
   out.append(d)
  return out
 return rules('TWIST_RULES'),rules('AUX_RULES')

class Poser:
 def __init__(self,glb,aux_path):
  self.glb=glb; g=glb.g
  self.skin=g['skins'][0]; self.joints=self.skin['joints']
  self.jname=[g['nodes'][j].get('name') for j in self.joints]
  self.name2joint={n:i for i,n in enumerate(self.jname)}
  ibm=glb.acc(self.skin['inverseBindMatrices'])  # count x16 column-major
  self.ibm=np.array([a.reshape(4,4,order='F') for a in ibm])
  self.parent={}
  for i,n in enumerate(g['nodes']):
   for c in n.get('children',[]): self.parent[c]=i
  self.twist,self.aux=parse_aux(aux_path)
 def global_poses(self,pose_dict,apply_aux=True):
  g=self.glb.g; glob={}
  def local(i):
   n=g['nodes'][i]; name=n.get('name')
   if name in pose_dict:
    e=pose_dict[name]; m=np.eye(4)
    m[:3,:3]=quat_mat(np.array(e['rot'],float))@np.diag(np.array(e['scale'],float))
    m[:3,3]=e['pos']; return m
   if 'matrix' in n: return np.array(n['matrix'],float).reshape(4,4,order='F')
   m=np.eye(4)
   if 'rotation' in n: m[:3,:3]=quat_mat(np.array(n['rotation'],float))
   if 'scale' in n: m[:3,:3]=m[:3,:3]@np.diag(np.array(n['scale'],float))
   if 'translation' in n: m[:3,3]=n['translation']
   return m
  def compute(i):
   if i in glob: return glob[i]
   m=local(i)
   if i in self.parent: m=compute(self.parent[i])@m
   glob[i]=m; return m
  for i in range(len(g['nodes'])): compute(i)
  # name -> global (joint nodes)
  by={self.jname[k]:glob[self.joints[k]].copy() for k in range(len(self.joints))}
  if apply_aux:
   # twist
   for r in self.twist:
    gp,gm,gd=by[r['prox']],by[r['mid']],by[r['dist']]
    a_p=qmul(rigid_q(gp),qinv(r['rp_base'])); a_p/=np.linalg.norm(a_p)
    a_d=qmul(rigid_q(gd),qinv(r['rd_base'])); a_d/=np.linalg.norm(a_d)
    q=qmul(qinv(a_p),a_d); q/=np.linalg.norm(q)
    dec_q,tw=decompose(q,r['axis'])
    a_mid=qmul(rigid_q(gm),qinv(r['rmid_base'])); a_mid/=np.linalg.norm(a_mid)
    q_mid=qmul(qinv(a_p),a_mid); q_mid/=np.linalg.norm(q_mid)
    prev=2*decompose(q_mid,r['axis'])[1]
    tw_u=tw+2*np.pi*np.round((prev-tw)/(2*np.pi))
    a_m=qmul(a_p,qaxis(r['axis'],tw_u*0.5)); a_m/=np.linalg.norm(a_m)
    r_mid=qmul(a_m,r['rmid_base']); r_mid/=np.linalg.norm(r_mid)
    new=np.eye(4); new[:3,:3]=quat_mat(r_mid); new[:3,3]=gm[:3,3]
    by[r['mid']]=new
    # dist restored (unchanged)
   for r in self.aux:
    gp,gd=by[r['prox']],by[r['dist']]
    a_p=qmul(rigid_q(gp),qinv(r['rp_base'])); a_p/=np.linalg.norm(a_p)
    a_d=qmul(rigid_q(gd),qinv(r['rd_base'])); a_d/=np.linalg.norm(a_d)
    q=qmul(qinv(a_p),a_d); q/=np.linalg.norm(q)
    swing,tw=decompose(q,r['axis']); swing_ang=qangle(swing)
    tw_u=tw  # prev=tw first frame
    qf=qmul(qpow(swing,0.5),qaxis(r['axis'],tw_u*0.5)); qf/=np.linalg.norm(qf)
    a_h=qmul(a_p,qf); a_h/=np.linalg.norm(a_h)
    r_h=qmul(a_h,r['rh_base']); r_h/=np.linalg.norm(r_h)
    s=min(1.0+0.6*(1-np.cos(swing_ang*0.5)),1.2)
    a_axis=quat_mat(a_h)@r['axis']; a_axis/=np.linalg.norm(a_axis)
    S=s*np.eye(3)-(s-1)*np.outer(a_axis,a_axis)
    new=np.eye(4); new[:3,:3]=S@quat_mat(r_h); new[:3,3]=gd[:3,3]
    by[r['aux']]=new
  # skin matrices per joint index
  self.by_name=by
  self.skin_mats=np.array([by[self.jname[k]]@self.ibm[k] for k in range(len(self.joints))])
  return by
 def skin_verts(self,pos,J,W,morph_delta=None):
  p=pos.copy()
  if morph_delta is not None: p=p+morph_delta
  ph=np.hstack([p,np.ones((len(p),1))])
  out=np.zeros((len(p),3))
  for s in range(4):
   mats=self.skin_mats[J[:,s]]  # N x4x4
   out+=W[:,s:s+1]*np.einsum('nij,nj->ni',mats,ph)[:,:3]
  return out
 def skin_matrix_blend(self,J,W):
  # per-vertex blended 4x4 (linear blend) for inverse: posed = M_blend @ bind_h
  return np.einsum('ns,nsij->nij',W,self.skin_mats[J])
