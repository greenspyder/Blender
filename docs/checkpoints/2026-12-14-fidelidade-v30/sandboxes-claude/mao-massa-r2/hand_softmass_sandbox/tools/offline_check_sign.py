# Porta Python do sinal r2 (feição mais próxima + pseudonormal) e do teste r1 (plano da face, por triângulo).
# Verdade: paridade de raio. NÃO é execução Godot.
import math, random, collections
exec(open(__file__.replace('offline_check_sign.py','offline_check_topology_jiggle.py')).read().split('# jiggle')[0].split('for name,prof')[0])
def sub(a,b): return tuple(x-y for x,y in zip(a,b))
def addv(a,b): return tuple(x+y for x,y in zip(a,b))
def mulv(a,s): return tuple(x*s for x in a)
def nrm(a): l=math.sqrt(dot(a,a)); return mulv(a,1/l) if l>0 else a
def closest_tri(p,a,b,c):
    ab=sub(b,a);ac=sub(c,a);ap=sub(p,a);d1=dot(ab,ap);d2=dot(ac,ap)
    if d1<=0 and d2<=0: return a,(1,0,0)
    bp=sub(p,b);d3=dot(ab,bp);d4=dot(ac,bp)
    if d3>=0 and d4<=d3: return b,(0,1,0)
    vc=d1*d4-d3*d2
    if vc<=0 and d1>=0 and d3<=0: v=d1/(d1-d3); return addv(a,mulv(ab,v)),(1-v,v,0)
    cp=sub(p,c);d5=dot(ab,cp);d6=dot(ac,cp)
    if d6>=0 and d5<=d6: return c,(0,0,1)
    vb=d5*d2-d1*d6
    if vb<=0 and d2>=0 and d6<=0: w=d2/(d2-d6); return addv(a,mulv(ac,w)),(1-w,0,w)
    va=d3*d6-d5*d4
    if va<=0 and (d4-d3)>=0 and (d5-d6)>=0: w=(d4-d3)/((d4-d3)+(d5-d6)); return addv(b,mulv(sub(c,b),w)),(0,1-w,w)
    den=1/(va+vb+vc);v=vb*den;w=vc*den; return addv(addv(a,mulv(ab,v)),mulv(ac,w)),(1-v-w,v,w)
def setup(V,T):
    de={}
    for t,(a,b,c) in enumerate(T):
        for i,j in ((a,b),(b,c),(c,a)): de[(i,j)]=t
    adj=[[de.get((T[t][(k+1)%3],T[t][k]),-1) for k in range(3)] for t in range(len(T))]
    vt=collections.defaultdict(list)
    for t,tri in enumerate(T):
        for v in tri: vt[v].append(t)
    return adj,vt
def fnorm(V,T,t): a,b,c=(V[i] for i in T[t]); return nrm(cross(sub(b,a),sub(c,a)))
def vpn(V,T,vt,i):
    acc=(0,0,0)
    for t in vt[i]:
        a,b,c=T[t]; o=[v for v in (a,b,c) if v!=i]
        e1=nrm(sub(V[o[0]],V[i]));e2=nrm(sub(V[o[1]],V[i]))
        ang=math.acos(max(-1,min(1,dot(e1,e2)))); acc=addv(acc,mulv(fnorm(V,T,t),ang))
    return nrm(acc)
def pseudo(V,T,adj,vt,t,bw):
    z=[w<=1e-6 for w in bw]; nz=sum(z)
    if nz==0: return fnorm(V,T,t)
    if nz>=2: return vpn(V,T,vt,T[t][[i for i in range(3) if not z[i]][0]])
    k=1 if z[0] else (2 if z[1] else 0); nb=adj[t][k]
    return nrm(addv(fnorm(V,T,t), fnorm(V,T,nb) if nb>=0 else (0,0,0)))
def sign_r2(V,T,adj,vt,p):
    best=None
    for t,(a,b,c) in enumerate(T):
        cp,bw=closest_tri(p,V[a],V[b],V[c]); d=math.dist(p,cp)
        if best is None or d<best[0]: best=(d,t,cp,bw)
    d,t,cp,bw=best; return d if dot(sub(p,cp),pseudo(V,T,adj,vt,t,bw))>=0 else -d
def inside_r1_local(V,T,p,r):
    # r1: algum triângulo próximo (dist<r) com p atrás do plano e projeção no interior da face
    for (a,b,c) in T:
        cp,bw=closest_tri(p,V[a],V[b],V[c]); d=math.dist(p,cp)
        if d<r and dot(sub(p,cp),cross(sub(V[b],V[a]),sub(V[c],V[a])))<0 and min(bw)>1e-4: return True
    return False
def ray_inside(V,T,p):
    dirv=nrm((0.3712,0.8123,0.4497)); cnt=0
    for (a,b,c) in T:
        e1=sub(V[b],V[a]);e2=sub(V[c],V[a]);h=cross(dirv,e2);det=dot(e1,h)
        if abs(det)<1e-14: continue
        f=1/det;s=sub(p,V[a]);u=f*dot(s,h)
        if u<0 or u>1: continue
        q=cross(s,e1);v=f*dot(dirv,q)
        if v<0 or u+v>1: continue
        if f*dot(e2,q)>0: cnt+=1
    return cnt%2==1
random.seed(1)
for label,dent in [("esfera M",0.0),("esfera M amassada (côncava)",0.018)]:
    V,T=build(sphere_profile(0.05,10),16)
    if vol(V,T)<0: T=[(a,c,b) for a,b,c in T]
    if dent>0:  # empurra para dentro um cilindro horizontal (como um dedo deitado no topo)
        V=[(x, y-dent*max(0,1-(x*x)/(0.012**2+x*x))*max(0,(y-0.02)/0.03) if y>0.02 and abs(z)<0.03 else y, z) for x,y,z in V]
    adj,vt=setup(V,T)
    ok=0; bad=0; r1_wrong=0; N=1500
    for _ in range(N):
        p=(random.uniform(-.07,.07),random.uniform(-.07,.07),random.uniform(-.07,.07))
        truth=ray_inside(V,T,p)
        s2=sign_r2(V,T,adj,vt,p)<0
        if s2==truth: ok+=1
        else: bad+=1
        # r1 local para pontos perto da superfície (onde decide resposta): dist<12mm
        if abs(sign_r2(V,T,adj,vt,p))<0.012 and inside_r1_local(V,T,p,0.012)!=truth: r1_wrong+=1
    print(f"{label}: sinal r2 correto {ok}/{N} (erros {bad}); teste r1 errado em {r1_wrong} pontos a <12 mm da superfície")
