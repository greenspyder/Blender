"""Deltas P (posed, dictO1/b2, sem indent3/underbulge O): canal/indent/
underbulge medial+inferior p/ domo redondo sem prateleira e oclusao real
dos dedos dele atras do domo. Forma estatica apertada mantida (nao
despremer; repouso = fisica 0.2). Cap r20/volume b/b2/c intactos."""
import numpy as np
from scipy.sparse import csr_matrix

def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)

def smoother(idx,n):
    tris=idx.reshape(-1,3)
    edges=np.unique(np.sort(np.vstack([tris[:,[0,1]],tris[:,[1,2]],tris[:,[2,0]]]),axis=1),axis=0)
    A=csr_matrix((np.ones(len(edges)*2),(np.concatenate([edges[:,0],edges[:,1]]),
                 np.concatenate([edges[:,1],edges[:,0]]))),shape=(n,n))
    deg=np.asarray(A.sum(1)).ravel(); deg[deg==0]=1
    def graph_smooth(delta,iters,lam=0.5,mask_min=0.00008):
        delta=delta.copy()
        for _ in range(iters):
            avg=A@delta/deg[:,None]
            m=(np.linalg.norm(delta,axis=1)>mask_min)[:,None]
            delta=delta+lam*m*(avg-delta)
        return delta
    return graph_smooth

def make_deltas(rest,base,idx):
    """base = posed sem indent3/underbulge (b2). Retorna dict de deltas posed."""
    graph_smooth=smoother(idx,len(rest))
    breast=(rest[:,1]>1.24)&(rest[:,1]<1.48)&(np.abs(rest[:,0])<0.13)
    def radial_of(side):
        C=np.array([side*0.055,0.71,0.185]); r=base-C
        return r/np.maximum(np.linalg.norm(r,axis=1,keepdims=True),1e-6)
    # indent4: canal lateral-inferior onde os dedos dele deitam (mais fundo/
    # largo/baixo que indent3) + bulge frontal-medial que fecha a frente
    def indent4(depth=0.017,bulge=0.005):
        delta=np.zeros_like(base)
        for side in (1,-1):
            radial=radial_of(side)
            patch=np.array([side*0.098,0.650,0.180])
            dp=np.linalg.norm((base-patch)/np.array([0.052,0.080,0.062]),axis=1)
            sel=breast&(np.sign(rest[:,0])==side)
            lat=ss(0.030,0.058,np.abs(base[:,0]))
            front_guard=1-ss(0.222,0.248,base[:,2])*(1-ss(0.052,0.082,np.abs(base[:,0])))
            w=np.exp(-0.5*dp**2)*lat*front_guard
            delta[sel]-=radial[sel]*(depth*w[sel])[:,None]
            patch_b=np.array([side*0.058,0.728,0.238])
            db=np.linalg.norm((base-patch_b)/np.array([0.048,0.058,0.042]),axis=1)
            w_b=np.exp(-0.5*db**2)*ss(0.19,0.225,base[:,2])
            delta[sel]+=radial[sel]*(bulge*w_b[sel])[:,None]
        return graph_smooth(delta,20,0.5)
    # underbulge2: bojo medial+inferior - massa desce/enche no quadrante
    # medial-inferior (arco inferior por peito, quebra a prateleira) e
    # cobre os dedos por cima/frente; guarda protege bico (z alto, |x|~0.033)
    def underbulge2(amp=0.009,down=0.007):
        delta=np.zeros_like(base)
        for side in (1,-1):
            radial=radial_of(side)
            patch=np.array([side*0.052,0.640,0.200])
            dp=np.linalg.norm((base-patch)/np.array([0.052,0.052,0.055]),axis=1)
            sel=breast&(np.sign(rest[:,0])==side)
            # nao encher a frente do bico: guarda radial perto do bico
            nip=np.array([side*0.033,0.712,0.246])
            dn=np.linalg.norm(base-nip,axis=1)
            guard=ss(0.018,0.045,dn)
            w=np.exp(-0.5*dp**2)*guard
            delta[sel]+=radial[sel]*(amp*w[sel])[:,None]
            delta[sel,1]-=down*w[sel]
            delta[sel,0]-=side*0.0025*w[sel]  # massa p/ medial (aperto)
            # arco: borda inferior medial desce mais, lateral sobe leve
            arc=np.exp(-0.5*((base[:,1]-0.655)/0.035)**2)
            med=np.exp(-0.5*((np.abs(base[:,0])-0.048)/0.030)**2)
            latb=np.exp(-0.5*((np.abs(base[:,0])-0.105)/0.028)**2)
            delta[sel,1]-=0.005*arc[sel]*med[sel]*guard[sel]
            delta[sel,1]+=0.003*arc[sel]*latb[sel]
        return graph_smooth(delta,16,0.5)
    # canal medial: vale entre os peitos (separacao medial, sem despremer:
    # parede medial recua em z, massa vai p/ baixo via underbulge2)
    def medialchannel(depth=0.008):
        delta=np.zeros_like(base)
        for side in (1,-1):
            patch=np.array([side*0.020,0.715,0.215])
            dp=np.linalg.norm((base-patch)/np.array([0.026,0.070,0.050]),axis=1)
            sel=breast&(np.sign(rest[:,0])==side)
            nip=np.array([side*0.033,0.712,0.246])
            guard=ss(0.020,0.048,np.linalg.norm(base-nip,axis=1))
            w=np.exp(-0.5*dp**2)*guard*ss(0.16,0.20,base[:,2])
            delta[sel,2]-=depth*w[sel]
            delta[sel,0]+=side*0.0015*w[sel]
        return graph_smooth(delta,16,0.5)
    return {'protoP_indent4':indent4(),
            'protoP_underbulge2':underbulge2(),
            'protoP_medialchannel':medialchannel()}
