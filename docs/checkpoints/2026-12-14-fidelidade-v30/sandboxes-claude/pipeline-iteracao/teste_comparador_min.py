import sys, time, random, math
sys.path.insert(0,'/home/hatch/workspace/claude-sandbox/pipeline-iteracao/pipeline_sandbox')
sys.path.insert(0,'/home/hatch/workspace/claude-sandbox/pipeline-iteracao')
from scene import mannequin as M
import comparador_real as CR
import numpy as np, cv2
pose=list(M.POSES)[0]
for view in ('frente','lado'):
    yaw,el=M.VIEWS[view]
    a,_,_=M.render({"pose":M.POSES[pose]},{"yaw":yaw,"elev":el})
    t=time.time(); d=CR.compare_real(a,a)["discrepancies"]
    print("identico",view,"disc",len(d),"s",round(time.time()-t,1),flush=True)
for size,cat in ((6,'borda'),(6,'pele'),(12,'borda'),(12,'pele')):
    rng=random.Random(size*7)
    for attempt in range(80):
        pose=rng.choice(list(M.POSES)); view=rng.choice(list(M.VIEWS)); prim=rng.choice(["tronco","coxa_d","braco_d"])
        yaw,el=M.VIEWS[view]; scene={"pose":M.POSES[pose]}
        c,nrm=M.surface_point(scene,prim,rng.uniform(.2,.8),rng.uniform(0,360))
        cam=-np.array([math.sin(math.radians(yaw)),0,math.cos(math.radians(yaw))]); facing=float(nrm@-cam)
        if cat=="pele" and facing<0.5: continue
        if cat=="borda" and abs(facing)>0.35: continue
        r=size*M.pixel_size()/2
        rgb_c,id_c,names=M.render({**scene,"defects":[{"center":c.tolist(),"radius":r}]},{"yaw":yaw,"elev":el})
        foot=id_c==max(names)
        if not foot.any(): continue
        tb=(cv2.dilate(foot.astype(np.uint8),np.ones((3,3),np.uint8))>0)&(id_c==0)
        if ("borda" if tb.any() else "pele")!=cat: continue
        rgb_r,_,_=M.render(scene,{"yaw":yaw,"elev":el})
        t=time.time(); ds=CR.compare_real(rgb_c,rgb_r)["discrepancies"]
        ys,xs=np.nonzero(foot); fb=[xs.min(),ys.min(),xs.max()+1,ys.max()+1]
        hit=[d for d in ds if d["visibilidade"]=="visivel" and not(d["bbox"][2]<fb[0]-2 or d["bbox"][0]>fb[2]+2 or d["bbox"][3]<fb[1]-2 or d["bbox"][1]>fb[3]+2)]
        print("defeito",size,cat,"hit",bool(hit),"tipos",[d["tipo"] for d in hit],"peak",[round(d["peak_max_local"],3) for d in hit],"s",round(time.time()-t,1),flush=True)
        break
